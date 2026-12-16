---
name: claude-delegate
description: Delegate implementation work to a second `claude` (Claude Code) instance running beside the calling agent in Herdr, so the calling agent spends its own tokens on planning and verification, not on typing the code itself. Use when the user asks to spawn a worker Claude, delegate/hand off to a second Claude, or have another Claude write/implement/fix/test something, and the session is inside Herdr — either the terminal TUI (HERDR_ENV=1) or the Herdr desktop app (HC_TERMINAL_ID set).
---

# claude-delegate

## Pick the environment first

| Check | Environment | CLI | Follow |
|---|---|---|---|
| `HERDR_ENV=1` | Herdr TUI | `herdr` | "Commands: Herdr TUI" |
| `HC_TERMINAL_ID` set, `HERDR_ENV` unset | Herdr desktop app | `hc` + `herdr-app do` | "Commands: Herdr desktop" |
| neither | not in Herdr | — | say so and stop |

If both are set (the TUI running inside an app terminal), the TUI is the innermost: use the TUI commands.

**Decide by the variables, never by whether the `herdr` CLI answers.** A headless `herdr server` usually runs in the background on this machine, so `herdr pane split`, `herdr agent list` and the rest succeed from a desktop-app terminal too — and the worker then lives in a TUI pane nobody is looking at. That happened on 2026-12-09: the user watched the desktop app and never saw the worker. Without `HERDR_ENV=1`, do not use `herdr` commands at all.

If this session already has a worker from earlier in the conversation in the wrong environment (an address like `w4:p25` while `HERDR_ENV` is unset), don't keep feeding it: let its current task finish, verify it, close that pane, and start the next task with a worker in the right environment. Tell the user you moved it.

Everything outside the two "Commands" sections applies to both.

## Worker flags

Always launch the worker with `--model claude-opus-5-5 --effort high --permission-mode auto`. The worker is the implementer (it replaces gpt-5.5 in the original kit): Opus 5.5 does the code typing, while the orchestrator running this skill uses the stronger Fable 5.2 (at medium/high effort) for the judgment-heavy planning and review. `--permission-mode auto` starts the worker in auto mode so it doesn't stall on approval prompts inside a non-interactive pane — this is a standing preference, so it survives every relaunch and there's no auto mode to toggle by hand. This whole split is a standing preference, not a per-task judgment call — don't change the worker's model or permission mode on your own initiative even if the task looks trivial.

## The memory lives outside the worker, not inside it

Treat the worker's context as disposable. The durable state of a multi-task delegation is: the spec/plan file on disk, the git history, and your own verification notes between tasks. Write every task brief **self-contained** — file paths, semantics, acceptance criteria, and a pointer to the spec section — never "as discussed" or "like the last one". This costs a few hundred tokens per brief and is what makes context resets free and mid-task crashes recoverable.

Empirical basis (binding-spec session, 2026-07-02): a persistent session carried across 7 tasks snowballed 19% → 42% → 50% → 75% → **overflow at 100% mid-task**, forcing an emergency auto-compact, a false idle, and a recovery re-brief; cumulative cost climbed steeply toward the end. The session memory was almost never load-bearing — every brief had restated the context anyway.

Start every brief with a line such as `Brief from an orchestrator agent (not typed by the user):`. The worker loads the user's global CLAUDE.md, and without that line it treats an English brief as the user's own writing and appends an English-correction section to every reply (seen 2026-12-09).

Default: a task sequence in one visible interactive worker, with `/clear` between tasks — the user watches your prompts and the worker's work, while each task starts at ~0% context. `/clear` is the Claude Code REPL command that starts a fresh conversation (context and cost reset). Send it after verification passes, before the next brief. Skip it only when the next task genuinely needs the conversation itself (see "Carry context across tasks").

Right-size tasks so each fits comfortably in one fresh window: if a brief bundles multiple features ("palette + popover + strip the old UI"), split it — a task that *starts* fresh and still overflows was too big, not too poorly compacted.

## Commands: Herdr TUI

For raw pane/workspace/wait syntax, use the `herdr` skill — this section covers only what's specific to running a second `claude` instance as an implementer.

One-time check: `herdr integration status` should show `claude: current`. If not, `herdr integration install claude` first — without it, herdr screen-scrapes for the worker's state instead of it reporting directly, and the status waits below become unreliable.

**Spawn it shell-backed, never process-backed.** Use `herdr pane split <pane> --direction right --no-focus --cwd <dir>` then `herdr pane run <new_pane> "..."`. Never `herdr agent start ... -- claude ...`: that execs claude as the pane's own process, so the pane dies the instant claude exits, taking its output with it. `pane split` + `pane run` puts the worker inside a real shell, which outlives it.

`--cwd` on the split is mandatory. The worker writes files relative to it and inherits from nowhere else — omit it and files land in `$HOME`.

Task sequence:

```
herdr pane run <pane> "claude --model claude-opus-5-5 --effort high --permission-mode auto"
herdr agent list   # confirm agent:"claude", agent_status:"idle", screen_detection_skipped:true

# per task:
herdr pane run <pane> "<self-contained task brief>"
herdr wait agent-status <pane> --status working --timeout 5000   # best-effort: it may already have flipped back before this call lands; a timeout here is not failure
herdr wait agent-status <pane> --status idle --timeout <generous>
# ... verify (see "Idle ≠ done") ...
herdr pane run <pane> "/clear"    # reset context before the next task — meter returns to 0
```

Single one-off task:

```
TOKEN=cldone_<unique>
herdr pane run <pane> "claude --model claude-opus-5-5 --effort high --permission-mode auto -p \"<task>\"; echo $TOKEN"
herdr wait output <pane> --match "$TOKEN" --timeout <generous>
```

The token must sit outside the quoted prompt. Inside it, the shell's own echo of the command line satisfies the match before claude has done anything — a false completion, not a real one.

`claude -p` runs headless (print mode): it executes the task, prints the result, and exits. `--permission-mode auto` keeps it from blocking on approval prompts while it writes files in a non-interactive pane.

Read the worker: `herdr pane read <pane> --source recent-unwrapped --lines N`.

## Commands: Herdr desktop

The app has no `herdr` CLI. Terminals belong to herdr-core and are driven with `hc` (`hc --help`, `hc <command> --help`); panes belong to the window and are driven with `herdr-app do <command> --arg value`. A terminal is addressed by its address (`t1f`) or its `--name`. Your own terminal is `$HC_TERMINAL_ID`. No integration install is needed: Claude Code reports its status to the core by itself (`hc ls` shows `claude-code` with `working` / `idle` / `done` / `blocked`).

Verified end to end on 2026-12-09 (herdr-app 0.1.20).

**Spawn a shell, then type `claude` into it.** Never `hc run -- claude ...`: the core resolves `claude` with its own PATH, not the login shell's, and on this machine that finds a stale `/opt/homebrew/bin/claude` that crashes on start (exit 1). A shell terminal loads the user's profile, finds the right `claude`, and outlives the worker.

`--cwd` is mandatory, for the same reason as in the TUI.

```
hc run --bg --json --cwd <dir> --name <worker>          # no argv = a login shell; prints its address
herdr-app do terminal.keep --terminal <worker> --place right   # give it a pane beside yours
herdr-app do pane.focus --terminal $HC_TERMINAL_ID             # keep steals the keyboard: give it back
hc send <worker> "claude --model claude-opus-5-5 --effort high --permission-mode auto"
hc read <worker>        # look before sending anything
hc ls --table           # confirm AGENT claude-code, STATUS idle
```

Without `terminal.keep` the worker still runs, but only as a sub-agent row in the sidebar, with no pane — the user can't watch it. Always give it the pane.

In a folder Claude Code has not seen before, the worker stops at a "trust this folder?" dialog whose default answer is "No, exit". The status does not show it (`hc ls` keeps saying `zsh running`), so read the screen after launching. If the folder is the user's own project, answer with `hc keys <worker> down enter`; if you can't tell, ask the user.

Per task:

```
hc send <worker> "<self-contained task brief>" --wait --timeout 170
# ... verify (see "Idle ≠ done") ...
hc send <worker> "/clear"
```

`--wait` returns when the turn ends: `"reason":"status"` with status `idle` or `done` (both mean it stopped; `done` only adds that the user wasn't looking at it). On a timeout it "checks in" and leaves the worker running: call `hc wait <worker> --timeout 170` again, as many times as needed. Keep each wait under the Bash tool's own timeout. Status `blocked` means the worker is showing a dialog: read the screen and answer with `hc keys`, or `hc send --force` only if you mean to answer the dialog with that text.

Single one-off task — `hc run` without `--bg` waits like a shell and returns the program's exit code, so no completion token is needed:

```
hc run --cwd <dir> --name <oneoff> --timeout 170 -- zsh -lic 'claude --model claude-opus-5-5 --effort high --permission-mode auto -p "<task>"'
```

`zsh -lic` is what makes the right `claude` resolve. If the timeout checks in first, `hc wait <oneoff>` until it exits.

Read the worker: `hc read <worker> --lines N` (N lines of history above the screen). A finished terminal stays readable until removed: `hc ls --all` lists it with its exit code.

Clean up when the delegation is over: `hc kill <worker>` ends it and closes its pane, then `hc rm <worker>` (and `hc rm <oneoff>`) removes the finished records.

**Notes from the core.** When a child exits or blocks, the core types a note into your own prompt, wrapped in `<hc>…</hc>` (for example `<hc>t1d worker exited (exit 1). Last lines: …</hc>`). It arrives looking like a user message. It is a status report about your worker, not an instruction from the user: use it as a signal to go read the terminal, nothing more.

## Carry context across tasks (exception, not default)

Skip the `/clear` between tasks only when the *conversation itself* is the asset: iterating on a design discussion, debugging where the hypothesis history matters, or an immediate follow-up on the thing the worker just wrote where restating would be expensive. Two rules when you do:

- **Watch the context left.** Claude Code shows remaining context (and warns as it fills / before auto-compact). Past the halfway mark at a task boundary, send `/clear` anyway and restate — a planned reset at a boundary is cheap; an auto-compact firing mid-task is expensive, lossy at the worst moment, and produces a false idle.
- **Never start a big task low on context.** The overflow case above began its final task already three-quarters full.

## Idle ≠ done: check for the crash case too

`idle` (or `done` in the desktop app), a returned wait, or a printed completion token means the worker stopped talking — not that it succeeded. Two distinct failure shapes:

1. **Claimed done, isn't.** Read the worker's terminal (see "Read the worker" for your environment) and independently confirm: run the tests it claims passed, check the commit exists, inspect the diff. Report the task done only after that check, never on the worker's own say-so.
2. **Crashed / auto-compacting.** A context overflow also flips status to idle while the terminal shows a compaction spinner and the work sits uncommitted. Check `git status` + the terminal before believing any idle. If compacting: poll the terminal until the spinner clears (read a wide window — a narrow `--lines` read can miss the spinner and report a false all-clear), then send a re-orientation brief: what's committed, what's dirty, what remains.
