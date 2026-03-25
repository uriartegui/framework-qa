@echo off
echo ==========================================
echo     FRAMEWORK QA - EXECUCAO DE TESTES
echo ==========================================

:: Cria pastas de saída se não existirem
if not exist "relatorio\output"     mkdir relatorio\output
if not exist "relatorio\evidencias" mkdir relatorio\evidencias

:: Roda todos os testes
echo.
echo [1/3] Rodando testes...
robot --outputdir relatorio/output tests/

:: Verifica se os testes rodaram
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [AVISO] Alguns testes falharam. Gerando relatorio mesmo assim...
)

:: Gera relatório
echo.
echo [2/3] Gerando relatorio...
python relatorio/generator.py relatorio/output/output.xml

:: Abre o relatório Excel
echo.
echo [3/3] Abrindo relatorio...
start relatorio\output\relatorio.xlsx

echo.
echo ==========================================
echo     CONCLUIDO! Verifique relatorio/output
echo ==========================================
pause
