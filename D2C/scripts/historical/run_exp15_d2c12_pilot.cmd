@echo off
setlocal EnableExtensions
cd /d "%~dp0.."
if not defined DEEPSEEK_API_KEY (
  echo D2C: DEEPSEEK_API_KEY is not set.
  exit /b 1
)
set "ALLOW_EXISTING="
for %%A in (%*) do if /I "%%A"=="--resume" set "ALLOW_EXISTING=1"
if exist "nova_exp\exp15_d2c_pilot" if not defined ALLOW_EXISTING (
  echo D2C: nova_exp\exp15_d2c_pilot already exists.
  echo Use --resume to continue checkpoints or rename the directory for a clean pilot.
  exit /b 1
)
if defined CONDA_PREFIX (
  set "PYTHON_EXE=%CONDA_PREFIX%\python.exe"
) else (
  set "PYTHON_EXE=python"
)
echo D2C entity-first pilot: nova_exp\exp15_d2c_pilot
"%PYTHON_EXE%" -m d2c.experiment --out-root nova_exp\exp15_d2c_pilot --corpus both --runs 3 --temperature 0.3 --max-parallel 6 --verification-policy balanced --progress --progress-interval 2 --progress-heartbeat 10 %*
exit /b %ERRORLEVEL%