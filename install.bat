@echo off
setlocal enabledelayedexpansion

:: Configuration
set "download_url=https://strascode-distribution.s3.eu-west-3.amazonaws.com/strasevent_win_package.zip"  :: Remplacez par l'URL du fichier .zip
set "install_dir=%ProgramFiles%\StrasEvent"         :: Dossier d'installation (modifiable)
set "zip_file=%temp%\temp_install.zip"                    :: Fichier temporaire pour le téléchargement
set "shortcut_name=StrasEvent"                      :: Nom des raccourcis

:: Vérification des droits admin (nécessaire pour écrire dans Program Files)
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Ce script nécessite les droits administrateur.
    pause
    exit /b 1
)

:: Création du dossier d'installation
if not exist "%install_dir%" (
    mkdir "%install_dir%"
)

:: Téléchargement du fichier .zip (utilise bitsadmin ou powershell)
echo Téléchargement du fichier...
if exist "bitsadmin.exe" (
    bitsadmin /transfer "DownloadApp" /download /priority normal "%download_url%" "%zip_file%"
) else (
    powershell -command "(New-Object Net.WebClient).DownloadFile('%download_url%', '%zip_file%')"
)

if not exist "%zip_file%" (
    echo Échec du téléchargement.
    pause
    exit /b 1
)

:: Décompression du .zip (utilise PowerShell car Windows natif ne gère pas bien les .zip en batch)
echo Décompression du fichier...
powershell -command "Expand-Archive -Path '%zip_file%' -DestinationPath '%install_dir%' -Force"

:: Vérification que start.bat existe
if not exist "%install_dir%\start.bat" (
    echo Fichier start.bat introuvable dans l'archive.
    pause
    exit /b 1
)

:: Création des raccourcis
echo Création des raccourcis...

:: Raccourci sur le bureau
set "desktop=%USERPROFILE%\Desktop\%shortcut_name%.lnk"
set "start_menu=%APPDATA%\Microsoft\Windows\Start Menu\Programs\%shortcut_name%.lnk"

:: Utilisation de PowerShell pour créer les raccourcis
powershell -command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%desktop%'); $Shortcut.TargetPath = '%install_dir%\start.bat'; $Shortcut.WorkingDirectory = '%install_dir%'; $Shortcut.Save()"
powershell -command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%start_menu%'); $Shortcut.TargetPath = '%install_dir%\start.bat'; $Shortcut.WorkingDirectory = '%install_dir%'; $Shortcut.Save()"

:: Nettoyage du fichier temporaire
del "%zip_file%" >nul 2>&1

echo Installation terminée avec succès !
echo Vous pouvez maintenant lancer l'application depuis le bureau ou le menu Démarrer.
pause
