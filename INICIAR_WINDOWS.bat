@echo off
chcp 65001 >nul
title GSO - Gestion de Stock Odontologico
cd /d "%~dp0"

rem --- Buscar un Python que funcione (evita el acceso directo de Microsoft Store) ---
set "PY="
py -3 --version >nul 2>nul && set "PY=py -3"
if not defined PY (
  python --version >nul 2>nul && set "PY=python"
)
if not defined PY (
  for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do (
    if exist "%%D\python.exe" set "PY="%%D\python.exe""
  )
)
if not defined PY (
  echo.
  echo  No se encontro Python instalado en esta computadora.
  echo.
  echo  1. Descarguelo de https://www.python.org/downloads/
  echo  2. En la primera pantalla marque "Add python.exe to PATH".
  echo     Si pide permisos de administrador: "Customize installation"
  echo     y desmarque "for all users".
  echo  3. Vuelva a ejecutar este archivo.
  echo.
  pause
  exit /b
)

rem --- Si quedo un entorno roto de un intento anterior, se borra ---
if exist ".venv" if not exist ".venv\Scripts\python.exe" rmdir /s /q ".venv"

if not exist ".venv\Scripts\python.exe" (
  echo Preparando el sistema por primera vez, espere...
  %PY% -m venv .venv
  if not exist ".venv\Scripts\python.exe" (
    echo No se pudo crear el entorno de Python. Reinstale Python y vuelva a intentar.
    pause
    exit /b
  )
)

rem --- Instalar dependencias si faltan (primero sin internet, desde la carpeta paquetes) ---
".venv\Scripts\python.exe" -c "import flask, waitress, openpyxl" >nul 2>nul
if errorlevel 1 (
  echo Instalando dependencias...
  ".venv\Scripts\python.exe" -m pip install --no-index --find-links paquetes -r requirements.txt
  ".venv\Scripts\python.exe" -c "import flask, waitress, openpyxl" >nul 2>nul
  if errorlevel 1 (
    echo Instalando desde internet...
    ".venv\Scripts\python.exe" -m pip install -r requirements.txt
  )
  ".venv\Scripts\python.exe" -c "import flask, waitress, openpyxl" >nul 2>nul
  if errorlevel 1 (
    echo.
    echo  No se pudieron instalar las dependencias.
    echo  Verifique la conexion a internet o consulte al area de sistemas.
    pause
    exit /b
  )
)
".venv\Scripts\python.exe" app.py
pause
