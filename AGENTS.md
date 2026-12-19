# AGENTS.md

This is a [yadm](https://yadm.io) dotfiles repository for my personal and work Macs; `README.md` describes the layout and the setup of a new Mac.

## Workflow

The live copy is `$HOME`, tracked by yadm. You work in this clone, a separate copy:

1. Edit and check files here (see Checks).
2. Commit here, with a [Conventional Commits](https://www.conventionalcommits.org) message scoped to the area changed, e.g. `fix(zsh): load antidote by full path`, `feat(brew): add ripgrep`. Commits are GPG-signed automatically.
3. Stop and ask the user before `git push`.
4. After the push, apply it to this machine with `yadm pull`, and show `yadm status`. Other machines pull on their own.

In `$HOME`, `yadm pull` and read-only commands (`yadm status`, `yadm diff`, `yadm log`) are yours; every change to a file reaches `$HOME` through a commit and that pull. Steps that need a passphrase or sudo, such as `yadm encrypt` or running the bootstrap, go to the user as commands to run.

Exception: a file a tool writes in `$HOME` is committed there with yadm, not in this clone. So far that is only `.config/nvim/lazy-lock.json`, rewritten by `nvim --headless "+Lazy! update" +qa`. Commit it with `yadm add` and `yadm commit`, ask before `yadm push`, then `git pull` here.

## Public repository

The repository is public on GitHub, so private information never goes into a committed file: email addresses, work project or company names, hostnames, IP addresses, keys.

Private values belong in the encrypted files listed in `.config/yadm/encrypt`; their plaintext is in `.gitignore`. The archive (`.local/share/yadm/archive`) is GPG-encrypted and can only be rebuilt in `$HOME` with `yadm encrypt`. To make something private, hand the user the steps: add the path to `.config/yadm/encrypt` and `.gitignore`, then `yadm encrypt`.

## Machines and alternates

- Personal machines: no yadm class, use `##default` files.
- Work machines: class `Work`, use `##class.Work` files.

A file named `name##default` or `name##class.Work` is a yadm alternate: on each machine, `name` is a symlink to the matching version. Edit the `##` files; `name` itself is never committed.

## Brewfiles

- `Brewfile` lists packages for every Mac; `Brewfile.extra##default` and `Brewfile.extra##class.Work` list per-Mac extras.
- List only packages installed on purpose. A package that is installed only as a dependency of another stays out (check with `brew uses --installed <name>`).
- A formula from a third-party tap also needs its full name (`tap/name`) in `.config/homebrew/trust.json`.
- A cask Homebrew has disabled comes out of the Brewfile; the user installs it by hand.

## Bootstrap

`.config/yadm/bootstrap` must stay safe to re-run: each step checks before it acts or is harmless when repeated. Steps needing sudo or a passphrase run in the user's interactive terminal.

Repo-only files (`README.md`, `LICENSE`, `AGENTS.md`, `CLAUDE.md`) are kept out of `$HOME` by the `yadm sparse-checkout set` line in the bootstrap. Add any new file meant only for the repository to that line. A `CLAUDE.md` or `AGENTS.md` in `$HOME` would load into every agent session under the home folder.

## Shell gotchas

- Homebrew is on `PATH` only in login shells (`.zprofile`). `.zshrc` refers to Homebrew files by full path (`/opt/homebrew/...`).
- `GPG_TTY` is set from `$TTY`: the p10k instant prompt redirects stdin, so `$(tty)` prints "not a tty".

## Checks

Run what applies before committing:

```sh
zsh -n .zshrc .zshenv .zprofile .aliases
bash -n .config/yadm/bootstrap .config/macos/defaults .config/iterm2/defaults
brew bundle check --file Brewfile
jq . .config/homebrew/trust.json >/dev/null
```
