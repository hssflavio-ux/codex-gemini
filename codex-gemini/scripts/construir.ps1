# Manda o Gemini, pelo Antigravity CLI (agy), construir o que esta descrito no arquivo de pedido.
# Quem chama escreve antes o pedido em codex-gemini-pedido.md, na raiz do projeto.
# Aqui o Gemini CRIA e ALTERA arquivos desta pasta.
param([string]$Pedido = 'codex-gemini-pedido.md', [string]$ModeloGemini = 'gemini-4-neon-medium')
if (-not (Get-Command agy -ErrorAction SilentlyContinue)) { Write-Output 'ERRO: o Antigravity CLI (agy) nao esta instalado.'; exit 1 }
if (-not (Test-Path -LiteralPath $Pedido)) { Write-Output "ERRO: nao achei o arquivo $Pedido. Escreva o pedido nele antes de rodar."; exit 1 }
$instrucao = "Leia o arquivo $Pedido, na raiz desta pasta, e construa exatamente o que ele pede, criando e alterando os arquivos necessarios. Se houver testes, rode e so termine com todos passando. Nao faca perguntas, faca direto. Nao mexa em nada fora desta pasta e nao faca commit. No fim, liste os arquivos que criou ou alterou e diga como rodar o projeto. Responda em portugues do Brasil."
# Pelo cmd, com os avisos do terminal descartados: no PowerShell 5.1 eles viram erro e escondem a resposta.
$saida = cmd /c "agy --sandbox --model $ModeloGemini -p `"$instrucao`" 2>nul"
if (-not $saida) { Write-Output 'ERRO: o Gemini nao respondeu. Abra o agy uma vez no terminal para conferir o login.'; exit 1 }
$saida
