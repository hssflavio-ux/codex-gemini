#!/usr/bin/env bash
# Manda o Gemini, pelo Antigravity CLI (agy), construir o que esta descrito no arquivo de pedido.
# Codex ou Claude Code escreve o pedido em codex-gemini-pedido.md no checkout da tarefa.
# Aqui o Gemini CRIA e ALTERA arquivos desta pasta.
# Uso: bash construir.sh [arquivo-do-pedido] [modelo]
PEDIDO="${1:-codex-gemini-pedido.md}"
MODELO_GEMINI="${2:-gemini-4-neon-medium}"
if ! command -v agy >/dev/null 2>&1; then echo "ERRO: o Antigravity CLI (agy) nao esta instalado."; exit 1; fi
if [ ! -f "$PEDIDO" ]; then echo "ERRO: nao achei o arquivo $PEDIDO. Escreva o pedido nele antes de rodar."; exit 1; fi
INSTRUCAO="Leia o arquivo $PEDIDO, na raiz desta pasta, e construa exatamente o que ele pede, criando e alterando os arquivos necessarios. Se houver testes, rode e so termine com todos passando. Nao faca perguntas, faca direto. Nao mexa em nada fora desta pasta e nao faca commit. No fim, liste os arquivos que criou ou alterou e diga como rodar o projeto. Responda em portugues do Brasil."
SAIDA="$(agy --sandbox --model "$MODELO_GEMINI" -p "$INSTRUCAO" < /dev/null 2>/dev/null)"
if [ -z "$SAIDA" ]; then echo "ERRO: o Gemini nao respondeu. Abra o agy uma vez no terminal para conferir o login."; exit 1; fi
echo "$SAIDA"
