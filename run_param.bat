@echo off
rem Run the parametrized sample_api_test_param.jmx with configurable threads/ramp/iterations
setlocal
if "%1"=="" (set THREADS=1) else (set THREADS=%1)
if "%2"=="" (set RAMP=1) else (set RAMP=%2)
if "%3"=="" (set ITERS=1) else (set ITERS=%3)

echo Running parametrized test with %THREADS% threads, ramp %RAMP% sec, iterations %ITERS%

pushd "%~dp0"
if exist results_param.jtl del /f /q results_param.jtl
if exist report_param_html rmdir /s /q report_param_html
mkdir report_param_html

if defined JMETER_HOME (
  set JMETER_CMD=%JMETER_HOME%\bin\jmeter.bat
) else (
  set JMETER_CMD=%~dp0\..\..\bin\jmeter.bat
)

call "%JMETER_CMD%" -n -t "%~dp0sample_api_test_param.jmx" -l "%~dp0results_param.jtl" -e -o "%~dp0report_param_html" -Jthreads=%THREADS% -Jramp=%RAMP% -Jiterations=%ITERS%

popd
endlocal
