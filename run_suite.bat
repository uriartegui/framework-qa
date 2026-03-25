@echo off
:: Uso: run_suite.bat pericia
::      run_suite.bat agendamento
::      run_suite.bat profissional

if "%1"=="" (
    echo Uso: run_suite.bat [pericia^|agendamento^|profissional]
    exit /b 1
)

if not exist "relatorio\output"     mkdir relatorio\output
if not exist "relatorio\evidencias" mkdir relatorio\evidencias

echo Rodando suite: %1
robot --outputdir relatorio/output tests/%1/

python relatorio/generator.py relatorio/output/output.xml

start relatorio\output\relatorio.xlsx
pause
