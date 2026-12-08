# dotfiles

My macOS setup, managed with [yadm](https://yadm.io): zsh (antidote + powerlevel10k), git, Neovim, iTerm2, mise, Homebrew packages and macOS defaults.

yadm keeps the repository in `~/.local/share/yadm/repo.git` and uses `$HOME` as its working tree, so the files live where the programs expect them. Every `yadm` command is a `git` command run on that repository.

## Machines

| Machine | yadm class | Extras installed |
|---|---|---|
| Personal | none | `Brewfile.extra##default` |
| Work | `Work` | `Brewfile.extra##class.Work` |

A file named `name##default` or `name##class.Work` is a yadm [alternate](https://yadm.io/docs/alternates): yadm links `name` to the version that matches the machine's class.

## What's here

| Path | What it is |
|---|---|
| `Brewfile` | Packages for every Mac: only what I install on purpose, no dependencies |
| `Brewfile.extra##*` | Per-Mac extras (see Machines) |
| `.zshenv`, `.zprofile`, `.zshrc`, `.zsh_plugins.txt`, `.p10k.zsh` | zsh setup |
| `.aliases` | Aliases and functions; sources `~/.aliases.work` if present |
| `.config/git/` | Git config and global ignore; name, email and signing key come from the encrypted `identity` |
| `.config/nvim/` | Neovim (lazy.nvim) |
| `.config/iterm2/` | iTerm2 preferences and Gruvbox colours |
| `.config/mise/config.toml` | Global runtimes and CLI tools |
| `.config/homebrew/trust.json` | Third-party tap formulae Homebrew may install |
| `.config/macos/defaults` | macOS settings |
| `.config/yadm/bootstrap` | Sets up a Mac (see below) |
| `.config/yadm/encrypt` | Files stored encrypted in `.local/share/yadm/archive` |

`README.md`, `LICENSE`, `AGENTS.md` and `CLAUDE.md` describe the repository and are kept out of `$HOME` by sparse-checkout.

## Secrets

The repository is public. Files listed in `.config/yadm/encrypt` (SSH config, work aliases, git identity) are stored in one GPG-encrypted archive, `.local/share/yadm/archive`, and their plaintext is git-ignored.

- The GPG key that encrypts them is backed up in 1Password (main key and `[E]` subkey).
- SSH keys are never in the repository: each Mac has its own key, added to GitHub and saved in 1Password.

After editing an encrypted file, re-create the archive and commit it:

```sh
yadm encrypt
yadm add ~/.local/share/yadm/archive && yadm commit -m "Update encrypted files"
```

## Set up a new Mac

1. Sign in to the App Store (Brewfiles install App Store apps with `mas`).
2. Install Homebrew from <https://brew.sh>, then the tools needed before the clone:
   ```sh
   brew install yadm gnupg
   ```
3. Import the GPG key, exported from 1Password:
   ```sh
   gpg --import key.asc && rm key.asc
   ```
   Choose how gpg asks for the passphrase in `~/.gnupg/gpg-agent.conf` (this file is not in the repository):
   ```
   pinentry-program /opt/homebrew/bin/pinentry-mac
   ```
   `pinentry-mac` can save the passphrase in the Keychain. On work machines I use `pinentry-curses`, which asks in the terminal.
4. Clone over HTTPS (no SSH key on GitHub yet) and skip the automatic bootstrap:
   ```sh
   yadm clone --no-bootstrap https://github.com/igkuz/dotfiles.git
   ```
   yadm leaves files that already exist in `$HOME` (for example a default `.zshrc`) untouched, and `yadm status` shows them as modified. Back up any you want to keep, then take the repository versions with `yadm checkout -- <file>`.
5. Work machines only: set the class, so yadm picks the Work alternates:
   ```sh
   yadm config local.class Work && yadm alt
   ```
6. Run the bootstrap from an interactive terminal; it asks for your password and the GPG passphrase:
   ```sh
   yadm bootstrap 2>&1 | tee ~/bootstrap.log
   ```
   It installs Homebrew packages, decrypts the archive, installs mise tools and Neovim plugins, applies macOS and iTerm2 settings, and hides repo-only files from `$HOME`. It is safe to re-run.
7. Create this Mac's SSH key, add it to GitHub and 1Password, then switch the remote to SSH:
   ```sh
   ssh-keygen -t ed25519
   yadm remote set-url origin git@github.com:igkuz/dotfiles.git
   ```
8. Open a new terminal window, then log out and back in so all macOS settings apply.

## Everyday use

```sh
yadm status                    # what changed in $HOME
yadm add ~/.zshrc && yadm commit -m "..." && yadm push
yadm pull                      # get changes made on another machine
brew bundle --file ~/Brewfile  # install what a Brewfile lists
brew bundle cleanup --file ~/Brewfile --file ~/Brewfile.extra  # list what is installed but not listed
```

Adding a package: add it to `Brewfile` (every Mac) or the right `Brewfile.extra##…`, then run `brew bundle`. A formula from a third-party tap also needs an entry in `.config/homebrew/trust.json`.

## Working on the repo with an agent

Agents work in a normal git clone of this repository, never in `$HOME`: instructions are in [`AGENTS.md`](AGENTS.md). Their commits reach a Mac through `yadm pull`.
