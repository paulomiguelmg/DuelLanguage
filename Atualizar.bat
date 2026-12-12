@echo off
setlocal
title DuelLanguage - Atualizar dev
pushd "%~dp0" || goto erro
if not exist ".git" (
    echo Esta pasta nao e um clone Git. Abra o Atualizar.bat na copia clonada do projeto.
    goto erro
)
git --version >nul 2>&1 || (
    echo Instale o Git para Windows em https://git-scm.com/download/win
    goto erro
)
git diff --quiet HEAD -- || (
    echo Atualizacao interrompida. Confira suas alteracoes locais antes de continuar.
    git status --short
    goto erro
)
git switch dev || goto erro
echo Atualizando DuelLanguage pela dev...
(
    git pull --ff-only origin dev || goto erro
    echo Projeto atualizado. Versao local da dev
    git log -1 --oneline
    pause
    exit /b 0
)

:erro
echo Nao foi possivel concluir a atualizacao. Confira a mensagem acima.
pause
exit /b 1
