---
name: codex-gemini
description: Runs a Gemini second opinion, independent paired review, or implementation through Antigravity CLI from Codex or Claude Code. Use for codex-gemini, second opinion, paired review, build with Gemini, segunda opinião, revisão em dupla ou implementação com Gemini.
---

# Codex com Gemini

O agente que recebeu o pedido coordena o trabalho. O Gemini participa pela CLI Antigravity (`agy`). Responda no idioma do usuário. Trate `second opinion`, `paired review` e `build` como as formas em inglês dos modos abaixo.

Escolha o modo pelo pedido:

| O pedido | Modo |
|---|---|
| "construir", "criar", "implementar com o Gemini" | **Construir** |
| nada além do nome, "segunda opinião", "revisar" | **Segunda opinião** (o padrão) |
| "em dupla", "os dois", "compare" | **Revisão em dupla** |

No Claude Code ou no Codex, o outro agente é o Gemini. Quando o Gemini conduz uma revisão, pode chamar o Claude Code pelo argumento `claude`.

## Uso no Codex

- Use `$codex-gemini`, `$codex-gemini em dupla` ou `$codex-gemini construir`. O Codex assume a coordenação, valida os resultados localmente e apresenta o que cada agente fez. No Claude Code, a chamada é `/codex-gemini`.
- Resolva os scripts na pasta desta skill e execute-os com o diretório de trabalho no checkout da tarefa. Os scripts Bash aceitam `pedir-revisao.sh gemini [base] [modelo]` e `construir.sh [pedido] [modelo]`. Em uma `main` limpa, passe uma revisão-base explícita para revisar commits já gravados.
- Prepare um checkout de trabalho isolado com a alteração e os arquivos de contexto necessários. Mantenha fora dele `.env`, credenciais, logs reais, dados de cliente e outros artefatos locais. Em **Construir**, use um checkout próprio para as escritas do Gemini, confira seu diff e integre as alterações aprovadas no projeto.

## Construir

Planeje a entrega, delegue a implementação ao Gemini e confira o resultado.

1. **Prepare a pasta.** Se ela ainda não tem Git, rode `git init`.
2. **Escreva o pedido** num arquivo `codex-gemini-pedido.md`, na raiz do projeto. Seja específico, porque o Gemini não viu a conversa: o que construir, as regras, a tecnologia, como rodar e como testar. Peça testes automatizados.
3. **Mande construir.** Rode `scripts/construir.ps1` no Windows, ou `bash scripts/construir.sh` no macOS e no Linux. Leva de 5 a 10 minutos: use um tempo limite de 10 minutos, ou rode em segundo plano, e espere terminar. Enquanto espera, não escreva código.
4. **Confira o que voltou.** Rode os testes e suba o projeto. Se faltar algo pequeno, ajuste você mesmo. Se faltar muito, reescreva o pedido e mande de novo.
5. **Finalize.** Remova apenas o pedido temporário criado para a tarefa. Faça commit se o usuário tiver solicitado.
6. **Conte o que foi feito**, em linguagem simples, e como abrir o projeto.

## Segunda opinião (padrão)

Só o outro modelo revisa. É o modo rápido e que gasta menos do seu limite.

1. **Peça a revisão do outro modelo.** Rode o script dizendo quem é o OUTRO revisor:
   - Você é o Claude Code ou o Codex: `scripts/pedir-revisao.ps1 -Outro gemini` no Windows, ou `bash scripts/pedir-revisao.sh gemini` no macOS e no Linux.
   - Você é o Gemini: `scripts/pedir-revisao.ps1 -Outro claude` no Windows, ou `bash scripts/pedir-revisao.sh claude` no macOS e no Linux.
   A comparação usa a `main` local quando ela existe e o checkout está em outra branch. Nos demais casos, usa `HEAD`. O pedido orienta o revisor a apenas ler. Confira o estado do checkout após a execução. Aguarde a resposta antes de fazer uma revisão própria. Se o CLI bloquear uma ferramenta em modo sem interação, informe que a revisão ficou incompleta.
2. **Confira cada apontamento que voltar.** Para cada um, escreva um teste rápido ou rode o código com o exemplo. Apague os arquivos de teste que você criar.
3. **Mostre uma tabela** com estas colunas: o problema, em linguagem simples; se foi **confirmado** ou **descartado**; e a prova (o que você rodou e o que saiu).
4. **Não corrija nada ainda.** Pergunte quais dos confirmados devem ser corrigidos.

## Revisão em dupla

Faça os passos da segunda opinião, com estas diferenças:

- Depois de disparar o script, faça a SUA revisão, sem olhar a do outro: leia o que mudou e anote os problemas reais, com arquivo, linha e exemplo. Feche a sua lista ANTES de ler a resposta do outro modelo, e não mude a lista depois. Se você consegue rodar comandos em segundo plano, rode o script assim e revise enquanto espera.
- Confira os apontamentos das duas listas.
- Identifique na tabela o agente que apontou cada item. Quando os dois apontarem o mesmo problema, reúna as evidências em uma linha.
- Informe quantos problemas cada agente encontrou, quantos apareceram nas duas listas e quantos foram confirmados.

## Regras

- Apontamento sem prova não entra como confirmado.
- Estilo, nome de variável e preferência não são problema: descarte.
- Explique cada problema de um jeito que alguém que não programa entenda o que dá errado para o usuário do sistema.
- Se um script falhar (o outro modelo não está instalado ou não está logado, ou não há nada novo para revisar), diga isso com clareza e pare. Não finja o trabalho do outro.
