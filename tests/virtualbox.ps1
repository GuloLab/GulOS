# Démarre une ISO en live sous VirtualBox (hôte Windows) et vérifie le rapport de gulos-selftest, comme tests/boot.sh.
# Complète boot.sh (QEMU) : autre micrologiciel UEFI, carte VMSVGA, lecteur optique au lieu d'une clé USB.
# Usage : powershell -File tests\virtualbox.ps1 <iso> [bios|uefi|uefi-sb ...] ; sans mode, les trois l'un après l'autre.
# Aucun disque virtuel : la VM ne démarre que l'ISO, puis elle est supprimée.
param([Parameter(Mandatory)][string]$Iso, [string[]]$Modes = @('bios', 'uefi', 'uefi-sb'), [int]$Limite = 600)
$ErrorActionPreference = 'Continue'  # PowerShell 5.1 : le stderr de VBoxManage (progression) ne doit pas interrompre le script
$vbm = "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe"
$Iso = (Resolve-Path $Iso).Path
$base = Join-Path $env:TEMP ("gulos-vb-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory $base | Out-Null
function VB { & $vbm @args 2>&1 | Out-Null; if ($LASTEXITCODE) { throw "VBoxManage $args : code $LASTEXITCODE" } }
$rc = 0

foreach ($mode in $Modes) {
  $nom = "gulos-vb-$mode"; $dir = Join-Path $base $mode; New-Item -ItemType Directory $dir | Out-Null
  $serie = Join-Path $dir 'serial.log'; $ecran = Join-Path $dir 'ecran.png'
  $fw = if ($mode -eq 'bios') { 'bios' } else { 'efi' }
  VB createvm --name $nom --ostype Debian_64 --basefolder $dir --register
  VB modifyvm $nom --memory 4096 --cpus 4 --firmware $fw --graphicscontroller vmsvga --vram 64 `
    --nic1 nat --audio-enabled off --uart1 0x3F8 4 --uartmode1 file $serie
  VB storagectl $nom --name SATA --add sata
  VB storageattach $nom --storagectl SATA --port 0 --device 0 --type dvddrive --medium $Iso
  # Le rapport s'active par une chaîne SMBIOS de type 11, comme -smbios type=11 dans boot.sh.
  $dev = if ($fw -eq 'bios') { 'pcbios' } else { 'efi' }
  VB setextradata $nom "VBoxInternal/Devices/$dev/0/Config/DmiOEMVBoxVer" 'io.systemd.credential:gulos.selftest=1'
  if ($mode -eq 'uefi-sb') {
    VB modifynvram $nom inituefivarstore
    VB modifynvram $nom enrollmssignatures
    VB modifynvram $nom enrollorclpk
    VB modifynvram $nom secureboot --enable
  }
  $t0 = Get-Date
  VB startvm $nom --type headless
  # Lecture en partage complet : ne jamais gêner VirtualBox, qui écrit dans ce fichier.
  function Lire($f) {
    try { $s = [IO.File]::Open($f, 'Open', 'Read', 'ReadWrite'); try { (New-Object IO.StreamReader $s).ReadToEnd() } finally { $s.Close() } } catch { '' }
  }
  do { Start-Sleep 2; $fini = (Lire $serie) -match 'GULOS-END' }
  until ($fini -or ((Get-Date) - $t0).TotalSeconds -gt $Limite)
  $s = [int]((Get-Date) - $t0).TotalSeconds
  # Même règle que boot.sh : un écran uni se compresse en quelques Ko, notre fond d'écran en dépasse 60.
  if (-not $fini) {
    # Échec : Échap masque l'animation de démarrage et montre la console, pour voir où le démarrage s'arrête.
    & $vbm controlvm $nom screenshotpng $ecran 2>&1 | Out-Null
    & $vbm controlvm $nom keyboardputscancode 01 81 2>&1 | Out-Null; Start-Sleep 3
    & $vbm controlvm $nom screenshotpng (Join-Path $dir 'console.png') 2>&1 | Out-Null
  }
  for ($j = 0; $fini -and $j -lt 36; $j++) {
    & $vbm controlvm $nom screenshotpng $ecran 2>&1 | Out-Null
    if ((Test-Path $ecran) -and (Get-Item $ecran).Length -gt 60000) { break }; Start-Sleep 5
  }
  & $vbm controlvm $nom poweroff 2>&1 | Out-Null; Start-Sleep 3
  $txt = (Lire $serie) -replace "`r", ''
  $r = if ($txt -match '(?s)GULOS-BEGIN.*?GULOS-END') { $Matches[0] -split "`n" } else { @() }
  $fail = 0
  function Want($re, $libelle) {
    if ($r | Where-Object { $_ -match $re }) { "  OK    $libelle" } else { "  ECHEC $libelle"; $script:fail = 1 }
  }
  "== $mode (${s}s)"
  Want 'GULOS-END' 'démarrage complet'
  Want '^live=oui' 'mode live'
  Want '^session=oui' 'session ouverte'
  if ((Test-Path $ecran) -and (Get-Item $ecran).Length -gt 60000) { '  OK    image à l''écran' } else { '  ECHEC écran noir ou uni'; $fail = 1 }
  Want '^os=GulOS' 'identité GulOS'
  Want '^failed=$' 'aucun service en échec'
  Want '^nft=[2-9]' 'pare-feu actif'
  if ($mode -eq 'bios') { Want '^firmware=bios' 'BIOS' } else { Want '^firmware=uefi' 'UEFI' }
  if ($mode -eq 'uefi-sb') { Want '^secureboot=SecureBoot enabled' 'Secure Boot actif' }
  $r | Where-Object { $_ -match '^(os|kernel|ram_mo|failed|listen)' } | ForEach-Object { "  $_" }
  & $vbm unregistervm $nom 2>&1 | Out-Null  # garde les journaux et la capture dans $dir
  $rc = $rc -bor $fail
}
"Captures et journaux : $base"
exit $rc

