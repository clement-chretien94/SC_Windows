@echo off
setlocal enabledelayedexpansion

:: ===== CONFIGURATION =====
set "download_url=https://strascode-distribution.s3.eu-west-3.amazonaws.com/strasevent_win_package.zip"  :: URL du .zip à télécharger
set "install_dir=%ProgramFiles%\StrasEvent"              :: Dossier d'installation
set "zip_file=%temp%\temp_strasevent.zip"                :: Fichier temporaire
set "shortcut_name=StrasEvent"                           :: Nom des raccourcis
set "nodejs_dir=%install_dir%\nodejs"                    :: Dossier Node.js extrait
set "app_dir=%install_dir%\strasevent"                   :: Dossier de l'application
:: ==========================

:: Vérification des droits admin (nécessaire pour %ProgramFiles%)
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Ce script nécessite les droits administrateur.
    pause
    exit /b 1
)

:: Création du dossier d'installation
if not exist "%install_dir%" mkdir "%install_dir%"

:: ===== TÉLÉCHARGEMENT =====
echo [1/4] Téléchargement du fichier...
if exist "bitsadmin.exe" (
    bitsadmin /transfer "DownloadStrasEvent" /download /priority normal "%download_url%" "%zip_file%"
) else (
    powershell -command "(New-Object Net.WebClient).DownloadFile('%download_url%', '%zip_file%')"
)

if not exist "%zip_file%" (
    echo Erreur : Téléchargement échoué.
    pause
    exit /b 1
)

:: ===== EXTRACTION =====
echo [2/4] Extraction du fichier...

:: Recherche de 7-Zip installé
set "sevenzip="
if exist "%ProgramFiles%\7-Zip\7z.exe" set "sevenzip=%ProgramFiles%\7-Zip\7z.exe"
if exist "%ProgramFiles(x86)%\7-Zip\7z.exe" set "sevenzip=%ProgramFiles(x86)%\7-Zip\7z.exe"

:: Si 7-Zip n'est pas trouvé, télécharger la version portable
if not defined sevenzip (
    echo 7-Zip non trouvé, téléchargement de la version portable...
    set "sevenzip_portable=%temp%\7za.exe"
    set "sevenzip_url=https://www.7-zip.org/a/7zr.exe"
    
    if exist "bitsadmin.exe" (
        bitsadmin /transfer "Download7Zip" /download /priority high "!sevenzip_url!" "!sevenzip_portable!"
    ) else (
        powershell -command "(New-Object Net.WebClient).DownloadFile('!sevenzip_url!', '!sevenzip_portable!')"
    )
    
    if exist "!sevenzip_portable!" (
        set "sevenzip=!sevenzip_portable!"
        echo Version portable de 7-Zip téléchargée.
    )
)

:: Extraction avec 7-Zip ou PowerShell en fallback
if defined sevenzip (
    echo Extraction avec 7-Zip...
    "%sevenzip%" x "%zip_file%" -o"%install_dir%" -aoa -y
) else (
    echo Utilisation de PowerShell pour l'extraction...
    powershell -command "Expand-Archive -Path '%zip_file%' -DestinationPath '%install_dir%' -Force"
)

:: Vérification des dossiers extraits
if not exist "%nodejs_dir%" (
    echo Erreur : Le dossier "nodejs" est manquant dans l'archive.
    pause
    exit /b 1
)
if not exist "%app_dir%" (
    echo Erreur : Le dossier "strasevent" est manquant dans l'archive.
    pause
    exit /b 1
)
if not exist "%app_dir%\start.bat" (
    echo Erreur : Le fichier "start.bat" est introuvable dans strasevent\.
    pause
    exit /b 1
)

:: ===== INSTALLATION DES DÉPENDANCES NPM =====
echo [3/4] Installation des dépendances npm...
cd /d "%app_dir%"
set "npm_cmd=%nodejs_dir%\npm.cmd"
if not exist "%npm_cmd%" (
    echo Erreur : npm.cmd introuvable dans %nodejs_dir%.
    pause
    exit /b 1
)

:: Exécution de npm install avec le Node.js local
echo Exécution de : "%npm_cmd% install"
call "%npm_cmd%" install
if %errorLevel% neq 0 (
    echo Erreur : L'installation npm a échoué.
    pause
    exit /b 1
)

:: ===== Génération base de données =====
echo [3/4] Initialisation de la base de données...
cd /d "%app_dir%"
set "npx_cmd=%nodejs_dir%\npx.cmd"
if not exist "%npx_cmd%" (
    echo Erreur : npx.cmd introuvable dans %nodejs_dir%.
    pause
    exit /b 1
)

echo Exécution de : "%npx_cmd% prisma generate"
call "%npx_cmd%" prisma generate
if %errorLevel% neq 0 (
    echo Erreur : La génération Prisma a échoué.
    pause
    exit /b 1
)

echo Exécution de : "%npx_cmd% prisma db push"
call "%npx_cmd%" prisma db push
if %errorLevel% neq 0 (
    echo Erreur : La génération Prisma a échoué.
    pause
    exit /b 1
)

:: ===== CRÉATION DES RACCOURCIS =====
echo [4/4] Création des raccourcis...
set "desktop=%USERPROFILE%\Desktop\%shortcut_name%.lnk"
set "start_menu=%APPDATA%\Microsoft\Windows\Start Menu\Programs\%shortcut_name%.lnk"

:: Raccourci sur le bureau
powershell -command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%desktop%'); $Shortcut.TargetPath = '%app_dir%\start.bat'; $Shortcut.WorkingDirectory = '%app_dir%'; $Shortcut.Save()"

:: Raccourci dans le menu Démarrer
powershell -command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%start_menu%'); $Shortcut.TargetPath = '%app_dir%\start.bat'; $Shortcut.WorkingDirectory = '%app_dir%'; $Shortcut.Save()"

:: Nettoyage
del "%zip_file%" >nul 2>&1

echo ===== INSTALLATION TERMINÉE =====
echo - L'application est installée dans : %app_dir%
echo - Un raccourci a été créé sur le bureau et dans le menu Démarrer.
pause
