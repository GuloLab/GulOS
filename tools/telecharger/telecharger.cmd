@echo off
rem Télécharge une ISO de GulOS, réunit ses morceaux et vérifie sa somme. À lancer d'un double-clic (Windows 10 ou 11).
chcp 65001 >nul
setlocal
title Télécharger GulOS
cd /d "%~dp0"
if not defined GULOS_URL set "GULOS_URL=https://github.com/GuloLab/GulOS/releases/download/v0.1.0"
echo.
echo   Quelle édition de GulOS télécharger dans ce dossier ?
echo.
echo   1  Kit          minimaliste                            1,5 Go
echo   2  Den          généraliste                            2,1 Go
echo   3  Frenzy       jeu                                    2,0 Go
echo   4  Hunter       forensic, pentest, OSINT               3,5 Go
echo   5  Ghost        anonymat                               4,1 Go
echo   6  Master       toutes les éditions, à installer       3,7 Go
echo   7  Burrow       serveur domestique, sans bureau        1,3 Go
echo   8  Clé Master   cinq éditions en live sur une clé      7,7 Go
echo.
echo   Pour Hunter, Ghost et Master, prévoyez deux fois cette place pendant le téléchargement.
echo.
choice /c 12345678 /n /m "  Votre choix, de 1 à 8 : "
set "C=%errorlevel%"
set "E="
if %C%==1 set "E=kit"
if %C%==2 set "E=den"
if %C%==3 set "E=frenzy"
if %C%==4 set "E=hunter"
if %C%==5 set "E=ghost"
if %C%==6 set "E=master"
if %C%==7 set "E=burrow"
if %C%==8 set "E=master-cle"
if not defined E exit /b 1
set "F=gulos-%E%-0.1.0-debian-amd64.iso"
set "L=%F%"
if %C%==4 set "L=%F%.001 %F%.002"
if %C%==5 set "L=%F%.001 %F%.002"
if %C%==6 set "L=%F%.001 %F%.002"
if %C%==8 set "L=%F%.001 %F%.002 %F%.003 %F%.004"
echo.
curl.exe -fsSL --retry 5 -o SHA256SUMS "%GULOS_URL%/SHA256SUMS" || (echo   Pas de réponse du site. Vérifiez la connexion, puis relancez ce fichier. & pause & exit /b 1)
if not exist "%F%" for %%f in (%L%) do if not exist "%%f" (
  echo   %%f
  curl.exe -fL --retry 5 --retry-delay 3 -C - -o "%%f.part" "%GULOS_URL%/%%f" || (echo   Téléchargement interrompu. Relancez ce fichier : il reprendra où il s'est arrêté. & pause & exit /b 1)
  ren "%%f.part" "%%f"
)
if not exist "%F%" (
  echo   Réunion des morceaux...
  copy /b "%L: ="+"%" "%F%.part" >nul || (echo   Réunion impossible : place insuffisante sur le disque ? & pause & exit /b 1)
  ren "%F%.part" "%F%"
)
echo   Vérification, une minute environ...
set "H="
for /f "skip=1 delims=" %%h in ('certutil -hashfile "%F%" SHA256') do if not defined H set "H=%%h"
if not defined H set "H=absente"
findstr /i /c:"%H%  %F%" SHA256SUMS >nul
if errorlevel 1 (echo. & echo   FICHIER ABÎMÉ : ne l'utilisez pas. Effacez les fichiers gulos-%E%-0.1.0, puis relancez. & pause & exit /b 1)
if not "%L%"=="%F%" for %%f in (%L%) do if exist "%%f" del "%%f"
echo.
echo   Terminé, somme conforme : %F%
echo   Copiez-la sur une clé USB, par exemple avec Ventoy, Rufus ou balenaEtcher.
echo.
pause
