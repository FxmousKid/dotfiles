# zsh

Shell config, split by when zsh loads each file, for several machines.

## Files

| File | Loaded | What's in it |
| --- | --- | --- |
| `zshenv` | every shell | env vars, PATH, `$EDITOR`, device helpers |
| `zprofile` | login shells | Homebrew, PATH again, fastfetch |
| `zshrc` | interactive shells | plugins, prompt, aliases, functions, then the host file |
| `p10k.zsh` | from `zshrc` | prompt theme (`p10k configure` to change) |
| `hosts/` | one file, from `zshrc` | per-machine paths and aliases |
| `test-startup.sh` | by hand, and from `install/test-install.sh` | fails if starting a shell prints an error |

Install zsh first, then `./install/install.sh` links these and makes zsh the
default shell. `zshenv` is linked to both `~/.zshenv` and `~/.config/zsh/.zshenv`:
nested shells read `$ZDOTDIR/.zshenv`.

## Startup errors

Each machine has a different set of tools installed, so these files only read
a file or run a tool after checking it is there (`[[ -r file ]]`, `[[ -s file ]]`,
`command -v tool`). Putting `2>/dev/null` on a read is not enough: it comes too
late to hide the error for a missing file.

```sh
zsh/test-startup.sh   # run after editing these files
```

It starts interactive shells through a terminal, the way a new tab does: with
nothing installed, with partial nvm installs, and on this machine as it is.
It fails on any error line, such as
`(anon):1: no such file or directory: ~/.nvm/alias/default`. That error came
from a Mac where nvm was installed but had never installed a Node (node came
from Homebrew).

## PATH

Built in `zshenv` with `typeset -U` (no duplicates). macOS `path_helper` resets
PATH after `zshenv`, so `zprofile` rebuilds it. bob's Neovim
(`$RELEASES/nvim/nvim-bin`) is on it in every shell; `BOB_CONFIG` makes bob read
`~/.config/bob` on macOS too.

## Editor

`EDITOR`/`VISUAL` is `nvim` (else `vim`, else `vi`), as a command name: git,
Lazygit and Yazi run `$EDITOR file` through a shell, which breaks on paths with
spaces. `lvim` (legacy LunarVim) is a function that runs it on Neovim 0.10.4.

## Plugins and history

- Zap loads zsh-autosuggestions, supercharge (history/keybind defaults and
  cached compinit), fast-syntax-highlighting (styled like
  zsh-syntax-highlighting's defaults, no per-command chromas) and powerlevel10k.
- Atuin records history in a background job per command, so commands don't
  wait on `atuin history start`.
- Autosuggestions come from zsh's own history file, not atuin (one process per
  keystroke). `hist-from-atuin` rewrites that file from atuin (old copy kept as `.bak`).
- nvm is loaded on first use; the default node is on PATH from the start.
- nvm and SDKMAN are installed without editing these files; `zshrc` loads them.

## Functions

- `share <file>` uploads to `share.iyan.nz` and prints the URL;
  `share --qa-pass <file> --project … --title …` also writes the `.qap.json` the
  share dashboard reads.
- `y` runs Yazi and cds to where you quit it.

## Per-machine config (`hosts/`)

Machine-only paths and aliases go in `hosts/<name>.zsh`, loaded last.
`get_device_id` hashes a hardware id (only the hash is committed) and
`device_name` maps it to a name; unknown machines load nothing.

```sh
get_device_id                 # on the new machine, copy the hash
# add to device_name() in zshenv:   <hash>) printf <name> ;;
# create zsh/hosts/<name>.zsh
```

Mapped: `macm1`, `coachm5pro`. `asahim1` needs its hash added on that box.
