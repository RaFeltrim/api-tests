@echo off
rem Run JMeter without generating the dashboard (debug mode).
rem Usage: run-local.cmd [threads] [ramp] [iterations]
setlocal
if "%1"=="" (set THREADS=1) else (set THREADS=%1)
if "%2"=="" (set RAMP=1) else (set RAMP=%2)
if "%3"=="" (set ITERS=1) else (set ITERS=%3)

set SCRIPT_DIR=%~dp0
set JMETER_RUN="%~dp0..\..\run_jmeter.bat"
echo Running local debug: threads=%THREADS% ramp=%RAMP% iterations=%ITERS%
call %~dp0..\..\run_jmeter.bat -n -t "%~dp0sample_api_test_param.jmx" -l "%~dp0results_param.jtl" -j "%~dp0jmeter-run.log" -Jthreads=%THREADS% -Jramp=%RAMP% -Jiterations=%ITERS%
endlocal
