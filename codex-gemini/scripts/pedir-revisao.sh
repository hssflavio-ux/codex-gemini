#!/usr/bin/env bash
# Pede a outro modelo uma revisao do que mudou no projeto e mostra a resposta.
#   bash pedir-revisao.sh gemini : chama o Gemini pelo Antigravity CLI (agy). Use no Claude Code ou Codex.
#   bash pedir-revisao.sh claude : chama o Claude pelo Claude Code (claude). Use quando quem pede e o Gemini.
# Opcionais: com o que comparar (padrao: a main, ou o ultimo commit) e o modelo do Gemini.
# No Antigravity, a revisão roda em modo plano e com sandbox.
OUTRO="$1"
BASE="$2"
MODELO_GEMINI="${3:-gemini-4-neon-medium}"
NOME="segunda-opiniao.diff"

case "$OUTRO" in
  gemini) COMANDO="agy"; NOME_DO_OUTRO="o Antigravity CLI (agy)" ;;
  claude) COMANDO="claude"; NOME_DO_OUTRO="o Claude Code (claude)" ;;
  *) echo "ERRO: diga quem e o outro revisor: gemini ou claude."; exit 1 ;;
esac
if ! command -v "$COMANDO" >/dev/null 2>&1; then echo "ERRO: $NOME_DO_OUTRO nao esta instalado."; exit 1; fi
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then echo 'ERRO: esta pasta nao tem Git. Rode "git init", faca um commit do que ja existe e tente de novo depois da proxima mudanca.'; exit 1; fi

# Com o que comparar: a branch main, se voce esta em outra branch; senao, o ultimo commit.
if [ -z "$BASE" ]; then
  if git rev-parse --verify --quiet main >/dev/null 2>&1 && [ "$(git branch --show-current)" != "main" ]; then BASE="main"; else BASE="HEAD"; fi
fi
REVISAO="$(git rev-parse --verify --quiet --end-of-options "$BASE^{commit}")" || {
  echo "ERRO: base de revisão inválida: $BASE."; exit 1;
}
INDICE_ORIGINAL="$(git rev-parse --git-path index)" || exit 1
TEMP_REVISAO="$(mktemp -d)" || exit 1
trap 'rm -f "$TEMP_REVISAO/index" "$TEMP_REVISAO/novos"; rmdir "$TEMP_REVISAO"' EXIT
if ! (set -o noclobber; : > "$NOME") 2>/dev/null; then
  echo "ERRO: $NOME já existe ou não pode ser criado."; exit 1
fi
trap 'rm -f "$NOME" "$TEMP_REVISAO/index" "$TEMP_REVISAO/novos"; rmdir "$TEMP_REVISAO"' EXIT

# Inclui arquivos novos sem alterar o stage do usuário.
FORA=(':(exclude).claude' ':(exclude).agents' ':(exclude).codex' ':(exclude).aws' ':(exclude).env' ':(exclude).env.ai'
      ':(exclude)segunda-opiniao.diff' ':(exclude)claude-gemini-pedido.md' ':(exclude)codex-gemini-pedido.md')
(
  export GIT_INDEX_FILE="$TEMP_REVISAO/index"
  if [ -f "$INDICE_ORIGINAL" ]; then
    cp "$INDICE_ORIGINAL" "$GIT_INDEX_FILE" || exit 1
  else
    git read-tree HEAD || exit 1
  fi
  git ls-files --others --exclude-standard -z -- . "${FORA[@]}" > "$TEMP_REVISAO/novos" || exit 1
  if [ -s "$TEMP_REVISAO/novos" ]; then
    xargs -0 git add -N -- < "$TEMP_REVISAO/novos" || exit 1
  fi
  git diff "$REVISAO" -- . "${FORA[@]}"
) > "$NOME" || exit 1
if [ ! -s "$NOME" ]; then echo "ERRO: nao ha nada novo para revisar (comparei com $BASE). A revisao olha o que mudou desde a main ou desde o ultimo commit."; exit 1; fi

PEDIDO="Revise as mudanças em $NOME e leia só as regras ou o código necessário deste checkout. Consulte AGENTS.md quando existir. Ignore arquivos de ambiente, credenciais, logs e dados locais. Para cada problema de comportamento, indique arquivo, linha e um exemplo concreto. Preserve todos os arquivos e o índice Git. Responda em português do Brasil."
if [ "$OUTRO" = "gemini" ]; then
  SAIDA="$(agy --sandbox --mode plan --model "$MODELO_GEMINI" -p "$PEDIDO" < /dev/null)" || exit $?
else
  SAIDA="$(claude -p "$PEDIDO" --allowedTools "Read,Grep,Glob" < /dev/null)" || exit $?
fi
if [ -z "$SAIDA" ]; then echo "ERRO: $NOME_DO_OUTRO nao respondeu. Abra ele uma vez no terminal para conferir o login."; exit 1; fi
echo "$SAIDA"
