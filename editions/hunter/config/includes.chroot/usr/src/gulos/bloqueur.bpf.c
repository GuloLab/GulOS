// SPDX-License-Identifier: GPL-2.0
// Couche 4 du bloqueur de GulOS Hunter : commandes envoyées droit au disque. Elles ignorent l'état « lecture seule »,
// que l'on passe par /dev/sdX, /dev/sgX, /dev/bsg ou /dev/nvmeX. Seules les commandes connues pour ne rien écrire
// passent ; tout le reste est refusé, sur tous les disques, celui de GulOS compris.
#include <linux/bpf.h>
#include <linux/ioctl.h>
#include <linux/hdreg.h>
#include <linux/nvme_ioctl.h>
#include <linux/raid/md_u.h>
#include <linux/raid/md_p.h>
#include <linux/major.h>
#include <bpf/bpf_helpers.h>
#include <bpf/bpf_tracing.h>

#define SG_IO 0x2285
#define SCSI_IOCTL_SEND_COMMAND 1
#define EPERM 1
#define S_IFMT 0170000
#define S_IFCHR 0020000
#define S_IFBLK 0060000
#define FMODE_WRITE 2
#define MAJEUR(d) ((d) >> 20)

#pragma clang attribute push(__attribute__((preserve_access_index)), apply_to = record)
struct inode { unsigned short i_mode; __u32 i_rdev; };
struct file { struct inode *f_inode; unsigned int f_mode; };
struct io_uring_cmd { __u32 cmd_op; };
#pragma clang attribute pop

char LICENSE[] SEC("license") = "GPL";

static __always_inline int est_peripherique(struct file *f)
{
	unsigned short t = f->f_inode->i_mode & S_IFMT;
	return t == S_IFBLK || t == S_IFCHR;
}

// Lectures, identification, SMART en lecture, étendue native (HPA) et DCO.
static __always_inline int ata_lit(__u8 cmd, __u8 fonction)
{
	switch (cmd) {
	case 0x20: case 0x24: case 0x25: case 0x27: case 0x2f: case 0x47: case 0x60: case 0xc8:
	case 0xa1: case 0xe5: case 0xec: case 0xf8:
		return 1;
	case 0xb0: return fonction == 0xd0 || fonction == 0xd1 || fonction == 0xd5 || fonction == 0xda;
	case 0xb1: return fonction == 0xc2;
	}
	return 0;
}

static __always_inline int scsi_lit(const __u8 c[16])
{
	switch (c[0]) {
	case 0x00: case 0x03: case 0x08: case 0x12: case 0x1a: case 0x1b: case 0x25: case 0x28: case 0x37: case 0x3c:
	case 0x42: case 0x43: case 0x46: case 0x4a: case 0x4d: case 0x51: case 0x52: case 0x5a: case 0x88: case 0xa0:
	case 0xa3: case 0xa8: case 0xad: case 0xb7: case 0xbd:
		return 1;
	case 0x9e: return (c[1] & 0x1f) == 0x10; // READ CAPACITY(16)
	case 0x85: return ata_lit(c[14], c[4]);
	case 0xa1: return ata_lit(c[9], c[3]);
	}
	return 0;
}

static __always_inline int nvme_lit(int admin, __u8 op)
{
	return admin ? op == 0x02 || op == 0x06 || op == 0x0a : op == 0x02 || op == 0x05 || op == 0x0c;
}

SEC("lsm.s/file_ioctl")
int BPF_PROG(bloquer_ioctl, struct file *f, unsigned int cmd, unsigned long arg, int ret)
{
	const void *u = (const void *)arg;
	__u64 entete[4];
	mdu_disk_info_t membre;
	__u8 c[16] = {};

	if (ret || !est_peripherique(f))
		return ret;
	if ((cmd >> 8 & 0xff) == MMC_BLOCK_MAJOR) // eMMC et cartes SD : commandes brutes (MMC_IOC_CMD, MMC_IOC_MULTI_CMD)
		return -EPERM;
	switch (cmd) {
	case SG_IO: // v3 (« S ») ou v4 (« Q ») : adresse de la commande à l'octet 24 ou 16
		if (bpf_copy_from_user(entete, sizeof(entete), u) ||
		    bpf_copy_from_user(c, sizeof(c), (void *)((__u32)entete[0] == 'S' ? entete[3] : entete[2])))
			return -EPERM;
		return scsi_lit(c) ? 0 : -EPERM;
	case HDIO_DRIVE_CMD: // commande, secteur, fonction, nombre
		return !bpf_copy_from_user(c, 4, u) && ata_lit(c[0], c[2]) ? 0 : -EPERM;
	case NVME_IOCTL_ADMIN_CMD: case NVME_IOCTL_ADMIN64_CMD:
		return !bpf_copy_from_user(c, 1, u) && nvme_lit(1, c[0]) ? 0 : -EPERM;
	case NVME_IOCTL_IO_CMD: case NVME_IOCTL_IO64_CMD: case NVME_IOCTL_IO64_CMD_VEC: case NVME_IOCTL_SUBMIT_IO:
		return !bpf_copy_from_user(c, 1, u) && nvme_lit(0, c[0]) ? 0 : -EPERM;
	case HDIO_DRIVE_TASK: case HDIO_DRIVE_TASKFILE: case NVME_IOCTL_RESET: case NVME_IOCTL_SUBSYS_RESET:
		return -EPERM;
	case SCSI_IOCTL_SEND_COMMAND:
		return (f->f_inode->i_mode & S_IFMT) == S_IFBLK || MAJEUR(f->f_inode->i_rdev) == SCSI_GENERIC_MAJOR ? -EPERM : 0;
	case ADD_NEW_DISK: // un RAID ne s'assemble que sur des copies (gulo-blocker copie), jamais sur les disques
		if (bpf_copy_from_user(&membre, sizeof(membre), u))
			return -EPERM;
		return membre.major == SCSI_DISK0_MAJOR || membre.major == BLOCK_EXT_MAJOR || membre.major == MMC_BLOCK_MAJOR ||
		       (membre.major >= SCSI_DISK1_MAJOR && membre.major <= SCSI_DISK7_MAJOR) ||
		       (membre.major >= SCSI_DISK8_MAJOR && membre.major <= SCSI_DISK15_MAJOR) ? -EPERM : 0;
	}
	return 0;
}

// Programmes 32 bits : rien de tout cela, sans détail.
SEC("lsm/file_ioctl_compat")
int BPF_PROG(bloquer_ioctl_32, struct file *f, unsigned int cmd, unsigned long arg, int ret)
{
	if (ret || !est_peripherique(f))
		return ret;
	return cmd == SG_IO || (cmd >> 8 & 0xff) == 'N' || (cmd >> 8 & 0xff) == MMC_BLOCK_MAJOR || cmd == HDIO_DRIVE_CMD || cmd == HDIO_DRIVE_TASK ||
	       cmd == HDIO_DRIVE_TASKFILE || cmd == ADD_NEW_DISK ? -EPERM : 0;
}

// /dev/sgX accepte aussi des commandes par write() : il ne s'ouvre qu'en lecture.
SEC("lsm/file_open")
int BPF_PROG(bloquer_sg, struct file *f, int ret)
{
	if (ret || (f->f_inode->i_mode & S_IFMT) != S_IFCHR)
		return ret;
	return MAJEUR(f->f_inode->i_rdev) == SCSI_GENERIC_MAJOR && f->f_mode & FMODE_WRITE ? -EPERM : 0;
}

// Commandes NVMe par io_uring (« N », 0x80 à 0x83).
SEC("lsm/uring_cmd")
int BPF_PROG(bloquer_uring, struct io_uring_cmd *i, int ret)
{
	__u32 op = i->cmd_op;
	return ret ?: (op >> 8 & 0xff) == 'N' && (op & 0xfc) == 0x80 ? -EPERM : 0;
}
