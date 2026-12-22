# Codex Gemini

[Português (Brasil)](README.pt-BR.md)

Use Gemini from Codex for a second opinion, an independent paired review, or implementation. Codex coordinates the work and checks the result. The skill calls Gemini through Google Antigravity CLI (`agy`) and also works from Claude Code.

## Requirements

- Git and a project with a commit for review. Pass an explicit base when your changes are already committed on `main`.
- Codex or Claude Code, plus [Antigravity CLI](https://antigravity.google/) installed and signed in. Run `agy models` to verify access. The default model is `gemini-4-neon-medium`. The scripts accept a different model.
- PowerShell on Windows, or Bash on macOS, Linux, or Git Bash for Windows.

## Install in a project

Clone this repository in a separate directory. Copy the entire [`codex-gemini/`](codex-gemini/) directory into `.agents/skills/` for Codex or `.claude/skills/` for Claude Code. The installed directory should contain `SKILL.md`, `LICENSE`, and `scripts/` directly. Open a new session in the target project.

## Use

| Task | Codex |
| --- | --- |
| Gemini reviews your changes | `$codex-gemini` |
| Codex and Gemini review independently | `$codex-gemini paired review` |
| Gemini implements a task and Codex checks it | `$codex-gemini build <task>` |

In Claude Code, use `/codex-gemini` with the same mode arguments. The coordinator verifies findings against the code or tests and reports the evidence. Review modes report findings for you to act on.

### Run the scripts directly

Run these commands from the root of the project being reviewed. The examples use the Codex installation path. For Claude Code, replace `.agents/skills` with `.claude/skills`.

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

Review compares the working checkout with the local `main` branch when it exists and you are on another branch. In other cases it uses `HEAD`. Use `HEAD~1` to include the latest commit on a clean `main`. The review scripts assemble a temporary `segunda-opiniao.diff`. Direct script output is requested in Brazilian Portuguese. The coordinating agent can summarize in your language.

For implementation, create `codex-gemini-pedido.md` in the target checkout with the task, constraints, and test instructions. Use a separate checkout, then inspect its diff and run the tests. You can pass another task file as the first Bash argument or with `-Pedido` in PowerShell.

## Data and troubleshooting

- Gemini can receive the diff or task and read relevant files in the checkout. Use an isolated checkout with only the needed files. Keep credentials, real logs, customer data, and sensitive Git history out of it.
- The Bash review uses a temporary Git index and starts Gemini in sandboxed plan mode. If Antigravity denies a tool request in a non-interactive run, treat the review as incomplete. The PowerShell script uses Antigravity's default mode with `--sandbox` and asks the model to read only. Check the checkout state after using either entry point.
- If the CLI cannot find your model or session, run `agy models` under the same Windows profile or shell used to launch the skill. If there is no diff, check the base and whether your changes are already committed.

## License and credits

MIT. Adapted from Matheus Battisti's [Claude Gemini Segunda Opinião](https://github.com/matheusbattisti/claude-gemini-segunda-opiniao). [License](LICENSE)