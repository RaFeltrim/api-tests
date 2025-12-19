@echo off
rem Executa o sample_api_test.jmx em modo não-GUI e gera relatório HTML
set "ROOT=%~dp0..\.."
rem Ajuste se você preferir paths absolutos
"%~dp0\..\..\run_jmeter.bat" -n -t "%~dp0sample_api_test.jmx" -l "%~dp0results.jtl" -e -o "%~dp0report_html"
echo Resultado em: %~dp0report_html\index.html
