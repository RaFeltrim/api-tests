@echo off
rem Run sample_api_test_all_codes.jmx with configurable VUs (threads), ramp and iterations
setlocal
if "%1"=="" (set THREADS=1) else (set THREADS=%1)
if "%2"=="" (set RAMP=1) else (set RAMP=%2)
if "%3"=="" (set ITERS=1) else (set ITERS=%3)

echo Running with %THREADS% threads, ramp %RAMP% sec, iterations %ITERS%

pushd "%~dp0"
if exist results.jtl del /f /q results.jtl
if exist report_html rmdir /s /q report_html
mkdir report_html

rem Prefer JMETER_HOME if set, otherwise use relative path to repository
if defined JMETER_HOME (
  set JMETER_CMD=%JMETER_HOME%\bin\jmeter.bat
) else (
  set JMETER_CMD=%~dp0\..\..\bin\jmeter.bat
)

call "%JMETER_CMD%" -n -t "%~dp0sample_api_test_all_codes.jmx" -l "%~dp0results.jtl" -e -o "%~dp0report_html" -Jthreads=%THREADS% -Jramp=%RAMP% -Jiterations=%ITERS%

popd
endlocal
