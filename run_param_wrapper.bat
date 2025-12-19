@echo off
rem Wrapper to ensure JMETER_HOME is set correctly for this invocation
setlocal
set "JMETER_HOME=C:\Users\RafaelFeltrim\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3"
if "%1"=="" (set THREADS=1) else (set THREADS=%1)
if "%2"=="" (set RAMP=1) else (set RAMP=%2)
if "%3"=="" (set ITERS=1) else (set ITERS=%3)

echo Running parametrized test (wrapper) with %THREADS% threads, ramp %RAMP% sec, iterations %ITERS%

call "%~dp0\..\..\run_jmeter.bat" -n -t "%~dp0sample_api_test_param.jmx" -l "%~dp0results_param.jtl" -e -o "%~dp0report_param_html" -Jthreads=%THREADS% -Jramp=%RAMP% -Jiterations=%ITERS%

endlocal
