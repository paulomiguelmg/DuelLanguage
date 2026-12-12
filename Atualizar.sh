#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ ! -e .git ]; then
    echo "Execute o script na cópia clonada do projeto." >&2
    exit 1
fi
command -v git >/dev/null || { echo "Instale o Git para atualizar o projeto." >&2; exit 1; }
if ! git diff --quiet HEAD --; then
    echo "Atualização interrompida. Confira suas alterações locais antes de continuar." >&2
    git status --short
    exit 1
fi
git switch dev
echo "Atualizando DuelLanguage pela dev..."
{
    git pull --ff-only origin dev
    echo "Projeto atualizado. Versão local da dev"
    git log -1 --oneline
}
