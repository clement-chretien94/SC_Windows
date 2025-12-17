      @echo off
      SET NODE_ENV=production
      SET PATH=%~dp0nodejs;%PATH%
      cd /d %~dp0
      nodejs\node.exe node_modules\.bin\prisma generate
      nodejs\node.exe index.js
      EOF
