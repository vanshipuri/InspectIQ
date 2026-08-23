@echo off
REM ============================================================
REM  run_windows.bat  -  Start all ProspectIQ services on Windows
REM  Double-click this file, OR run it from Command Prompt.
REM ============================================================
setlocal
cd /d "%~dp0"

REM --- Check the virtual environment exists -------------------
if not exist ".venv\Scripts\python.exe" (
  echo.
  echo  [!] Virtual environment not found.
  echo      Create it first:
  echo          python -m venv .venv
  echo          .venv\Scripts\activate
  echo          pip install -r requirements.txt
  echo.
  pause
  exit /b 1
)

REM --- Load variables from .env (skips # comments) ------------
if exist ".env" (
  for /f "usebackq eol=# tokens=1,* delims==" %%a in (".env") do set "%%a=%%b"
) else (
  echo  [!] No .env file found - services will run in mock mode.
  echo      Create one with:  copy config.template .env
)

REM --- Start each service in its OWN window -------------------
echo  Starting services (each opens its own window)...
start "ProspectIQ - Lead Finder (8081)"   cmd /k ".venv\Scripts\python.exe -m lead_finder"
start "ProspectIQ - Lead Manager (8082)"  cmd /k ".venv\Scripts\python.exe -m lead_manager --port 8082"
start "ProspectIQ - SDR (8084)"           cmd /k ".venv\Scripts\python.exe -m sdr"
start "ProspectIQ - Dashboard (8000)"     cmd /k ".venv\Scripts\python.exe -m ui_client"

echo.
echo  ==========================================================
echo   Services are starting. Wait ~10-20 seconds to initialize.
echo   Dashboard:  http://localhost:8000
echo.
echo   To STOP: close each of the 4 service windows.
echo  ==========================================================
echo.

REM --- Open the dashboard in your browser ---------------------
timeout /t 6 >nul
start "" http://localhost:8000

endlocal
