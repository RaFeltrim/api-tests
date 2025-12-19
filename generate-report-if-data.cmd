@echo off
rem Generate HTML report only if the JTL contains sample lines (more than header)
setlocal
set JTL=%~dp0results_param.jtl
if not exist "%JTL%" (
  echo JTL file not found: %JTL%
  exit /b 1
)

rem Count lines using PowerShell; require > 1 (header + at least one sample)
powershell -NoProfile -Command "if((Get-Content -LiteralPath '%JTL%' | Measure-Object -Line).Lines -le 1){exit 1}else{exit 0}"
if errorlevel 1 (
  echo No samples found in %JTL% — aborting report generation.
  exit /b 1
)

set OUTDIR=%~dp0report_param_html
if exist "%OUTDIR%" rd /s /q "%OUTDIR%"
echo Generating dashboard to %OUTDIR%
rem Use run_jmeter.bat helper to ensure JMETER_HOME is set correctly
call %~dp0..\..\run_jmeter.bat -g "%JTL%" -o "%OUTDIR%"
endlocal
