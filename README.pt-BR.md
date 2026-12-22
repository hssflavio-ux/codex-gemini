# Codex Gemini

[English](README.md)

Use o Gemini pelo Codex para pedir uma segunda opinião, comparar duas revisões independentes ou delegar uma implementação. O Codex coordena o trabalho e valida o resultado. A skill chama o Gemini pela CLI Antigravity do Google (`agy`) e também funciona no Claude Code.

## Pré-requisitos

- Git e um projeto com pelo menos um commit para revisão. Informe a base quando as mudanças já estiverem commitadas na `main`.
- Codex ou Claude Code e [Antigravity CLI](https://antigravity.google/) instalada e autenticada. Rode `agy models` para conferir o acesso. O modelo padrão é `gemini-4-neon-medium`. Os scripts aceitam outro modelo.
- PowerShell no Windows, ou Bash no macOS, no Linux ou no Git Bash para Windows.

## Instalação no projeto

Clone este repositório em uma pasta separada. Copie a pasta inteira [`codex-gemini/`](codex-gemini/) para `.agents/skills/` no Codex ou `.claude/skills/` no Claude Code. A pasta instalada deve conter diretamente `SKILL.md`, `LICENSE` e `scripts/`. Abra uma nova sessão no projeto de destino.

## Uso

| Tarefa | Codex |
| --- | --- |
| Pedir ao Gemini uma segunda opinião | `$codex-gemini` |
| Comparar revisões independentes do Codex e do Gemini | `$codex-gemini em dupla` |
| Pedir ao Gemini uma implementação que o Codex vai validar | `$codex-gemini construir <tarefa>` |

No Claude Code, use `/codex-gemini` com os mesmos argumentos. O agente coordenador confere os apontamentos no código ou nos testes e apresenta as evidências. Os modos de revisão entregam os achados para você decidir como tratá-los.

### Executar os scripts diretamente

Execute os comandos na raiz do projeto em revisão. Os exemplos usam o caminho da instalação no Codex. No Claude Code, troque `.agents/skills` por `.claude/skills`.

```bash
bash .agents/skills/codex-gemini/scripts/pedir-revisao.sh gemini
bash .agents/skills/codex-gemini/scripts/pedir-revisao.sh gemini HEAD~1
bash .agents/skills/codex-gemini/scripts/construir.sh
```

```powershell
& ./.agents/skills/codex-gemini/scripts/pedir-revisao.ps1 -Outro gemini
& ./.agents/skills/codex-gemini/scripts/pedir-revisao.ps1 -Outro gemini -Base 'HEAD~1'
& ./.agents/skills/codex-gemini/scripts/construir.ps1
```

A revisão compara o checkout com a `main` local quando ela existe e o checkout está em outra branch. Nos demais casos, usa `HEAD`. Use `HEAD~1` para incluir o último commit em uma `main` limpa. Os scripts montam o arquivo temporário `segunda-opiniao.diff` e pedem respostas em português do Brasil quando executados diretamente. O agente coordenador pode resumir no seu idioma.

Para implementar, crie `codex-gemini-pedido.md` no checkout de destino com a tarefa, as restrições e os testes esperados. Use um checkout separado, confira o diff e rode os testes. Você pode indicar outro arquivo como primeiro argumento no Bash ou com `-Pedido` no PowerShell.

## Dados e solução de problemas

- O Gemini pode receber o diff ou o pedido e ler arquivos relevantes do checkout. Use um checkout isolado com apenas os arquivos necessários. Deixe de fora credenciais, logs reais, dados de clientes e histórico Git sensível.
- A revisão Bash usa um índice Git temporário e inicia o Gemini em modo de plano com sandbox. Se o Antigravity barrar uma ferramenta em execução sem interação, considere a revisão incompleta. O PowerShell usa o modo padrão do Antigravity com `--sandbox` e orienta o modelo a apenas ler. Confira o estado do checkout após usar qualquer um dos scripts.
- Se o CLI não localizar seu modelo ou sua sessão, execute `agy models` no mesmo perfil do Windows ou shell que inicia a skill. Se o diff estiver vazio, confira a base e se as mudanças já estão commitadas.

## Licença e créditos

MIT. Adaptada de [Claude Gemini Segunda Opinião](https://github.com/matheusbattisti/claude-gemini-segunda-opiniao), de Matheus Battisti. [Licença](LICENSE)