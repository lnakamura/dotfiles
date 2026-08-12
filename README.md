# My Dotfiles

macOS (Apple Silicon) zsh setup: oh-my-zsh, starship, RVM, pyenv, nvm, mise, direnv.

## Install

```bash
git clone https://github.com/lnakamura/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh --dry-run   # see what it will do
./bootstrap.sh             # symlink into $HOME
```

`bootstrap.sh` symlinks each dotfile into `$HOME`. Anything already there is
moved into `~/.dotfiles-backup/<timestamp>/` rather than overwritten, and
re-running is safe. Pass `--brew` to also run `brew bundle`.

Because the files are symlinks, editing `~/.zshrc` edits this repo. Changes
show up as `git status` diffs instead of silently drifting out of sync.

## Secrets

API keys live in `~/.zsh_secrets`, which is gitignored and sourced by
`.zshrc.local` if present:

```bash
touch ~/.zsh_secrets && chmod 600 ~/.zsh_secrets
echo 'export SOME_API_KEY=...' >> ~/.zsh_secrets
```

## Layout

| File | Purpose |
| --- | --- |
| `.zprofile` | Login shells. Homebrew `shellenv`, after macOS `path_helper`. |
| `.zshrc` | All interactive shells. oh-my-zsh, history, guarded Homebrew fallback for non-login shells. Sources RVM **last**. |
| `.zshrc.local` | Version managers: lazy nvm, mise, direnv, pyenv. Sources `~/.zsh_secrets`. |
| `.zlogin` | Intentionally empty of setup. It runs after `.zshrc`, so tools that need a shell function belong in `.zshrc`. |
| `.aliases` | Shell aliases, sourced from `.zshrc`. |
| `.gitconfig` | git config, incl. git-lfs and the Heroku credential helper. |
| `starship.toml` | Prompt config. Loaded via `$STARSHIP_CONFIG`, set in `.zshrc`. |
| `Brewfile` | Homebrew taps, formulae, casks and VS Code extensions. Generated. |

## Brewfile

Machine-generated — don't hand-edit, regenerate instead:

```bash
brew bundle dump --force --file=~/dotfiles/Brewfile
```

Install it with `./bootstrap.sh --brew`. Apps installed outside Homebrew are
not covered: iTerm2, Postgres.app and Xcode all have to be installed by hand.

## Feedback

Suggestions/improvements [welcome](https://github.com/lnakamura/dotfiles/issues).
