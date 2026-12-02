@echo off
setlocal EnableExtensions
cd /d "%~dp0..\.."
set "D2C_DIR=%~dp0.."
set "PYTHONPATH=%D2C_DIR%;%PYTHONPATH%"
if not defined PYTHON set "PYTHON=python"
set "OUT_ROOT=nova_exp\exp20_d2c_clean"

if not defined DEEPSEEK_API_KEY (
  echo D2C: DEEPSEEK_API_KEY is not set.
  exit /b 1
)
if exist "%OUT_ROOT%" (
  echo %* | findstr /I /C:"--resume" >nul
  if errorlevel 1 (
    echo D2C: %OUT_ROOT% already exists.
    echo Remove or rename it before a clean run, or pass --resume.
    exit /b 1
  )
)
"%PYTHON%" --version >nul 2>&1
if errorlevel 1 (
  echo D2C: Python not found: %PYTHON%
  exit /b 1
)

echo D2C clean main run: %OUT_ROOT%
"%PYTHON%" -m d2c.experiment ^
  --out-root "%OUT_ROOT%" ^
  --corpus both ^
  --runs 9 ^
  --temperature 0.3 ^
  --max-parallel 18 ^
  --verification-policy balanced ^
  --config "D2C\config.zihang-deepseek-v4.1-flash-1017.json" ^
  %*
exit /b %ERRORLEVEL%
