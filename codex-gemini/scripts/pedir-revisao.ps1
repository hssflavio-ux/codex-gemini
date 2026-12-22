# Pede a outro modelo uma revisao do que mudou no projeto e mostra a resposta.
#   -Outro gemini : chama o Gemini pelo Antigravity CLI (agy). Use quando quem pede e o Claude.
#   -Outro claude : chama o Claude pelo Claude Code (claude). Use quando quem pede e o Gemini.
# O outro modelo roda so para ler: ele nao altera nenhum arquivo.
param(
  [Parameter(Mandatory = $true)][ValidateSet('gemini', 'claude')][string]$Outro,
  [string]$Base = '',
  [string]$ModeloGemini = 'gemini-4-neon-medium'
)
$comando = if ($Outro -eq 'gemini') { 'agy' } else { 'claude' }
$nomeDoOutro = if ($Outro -eq 'gemini') { 'o Antigravity CLI (agy)' } else { 'o Claude Code (claude)' }
if (-not (Get-Command $comando -ErrorAction SilentlyContinue)) { Write-Output "ERRO: $nomeDoOutro nao esta instalado."; exit 1 }
if (-not (git rev-parse --is-inside-work-tree 2>$null)) { Write-Output 'ERRO: esta pasta nao tem Git. Rode "git init", faca um commit do que ja existe e tente de novo depois da proxima mudanca.'; exit 1 }

# Com o que comparar: a branch main, se voce esta em outra branch; senao, o ultimo commit.
if (-not $Base) {
  $atual = git branch --show-current
  $temMain = git rev-parse --verify --quiet main 2>$null
  if ($temMain -and $atual -ne 'main') { $Base = 'main' } else { $Base = 'HEAD' }
}
# Entra o que ja foi commitado na branch e o que ainda esta so nos arquivos.
# Os arquivos novos entram no diff so durante a comparacao, e as pastas de skills ficam de fora.
$fora = @(':(exclude).claude', ':(exclude).agents')
$novos = @(git ls-files --others --exclude-standard -- . $fora)
if ($novos) { git add -N -- $novos 2>$null }
$diff = git diff $Base -- . $fora
if ($novos) { git reset -q -- $novos 2>$null }
if (-not $diff) { Write-Output "ERRO: nao ha nada novo para revisar (comparei com $Base). A revisao olha o que mudou desde a main ou desde o ultimo commit."; exit 1 }

# O diff vai num arquivo temporario dentro do projeto, apagado no fim.
$nome = 'segunda-opiniao.diff'
[IO.File]::WriteAllLines((Join-Path (Get-Location) $nome), $diff, (New-Object Text.UTF8Encoding($false)))
$pedido = "Revise as mudancas que estao no arquivo $nome, na raiz deste projeto. As regras do negocio estao no README. Aponte so problemas reais, que mudam o comportamento do sistema: para cada um, diga o arquivo, a linha e um exemplo concreto que mostra o erro. Nao corrija nada, nao altere nenhum arquivo e nao comente estilo. Responda em portugues do Brasil. Voce pode ler os outros arquivos do projeto."
# Pelo cmd, com os avisos do terminal descartados: no PowerShell 5.1 eles viram erro e escondem a resposta.
try {
  if ($Outro -eq 'gemini') { $saida = cmd /c "agy --sandbox --model $ModeloGemini -p `"$pedido`" 2>nul" }
  else { $saida = cmd /c "claude -p `"$pedido`" --allowedTools Read,Grep,Glob 2>nul" }
}
finally { Remove-Item $nome -ErrorAction SilentlyContinue }
if (-not $saida) { Write-Output "ERRO: $nomeDoOutro nao respondeu. Abra ele uma vez no terminal para conferir o login."; exit 1 }
$saida
