# install

| File | Purpose |
| --- | --- |
| `install.sh` | Symlink the configs into place. |
| `install-tools.sh` | Install the CLI programs listed in `manifests/tools.sh`. |
| `install-lvim.sh` | Install LunarVim on its own Neovim. Run by `install-tools.sh` or alone. |
| `manifests/tools.sh` | Tool table and version pins. |
| `lib/` | Shared helpers: menu/output, eget/bob, package-manager adapters. |
| `test-manifest.sh` | Network-free check of the manifest. |
| `test-install.sh` | Post-install smoke test (links, commands, editors, zellij, tmux). |
| `test-lvim-lsps.sh` | Checks that every configured LunarVim LSP client attaches. |

The installers are POSIX sh and safe to re-run: correct links and present tools are skipped.

## Run it

A fresh machine needs only `sh`, `git` and `curl`; zsh is installed by `install-tools.sh`.

```sh
git clone <repo> ~/.dotfiles
cd ~/.dotfiles
./install/install.sh -y
./install/install-tools.sh -y
```

Link first, so bob and LunarVim find their configs while installing. Run interactively,
`install.sh` offers to run `install-tools.sh` at the end and then sets zsh as the default
shell. After the two `-y` commands above, rerun `./install/install.sh -y` from a terminal to
do that `chsh` step.

| Flag | `install.sh` / `install-tools.sh` |
| --- | --- |
| (none) | menu: toggle rows, review, confirm |
| `-y` | no menu, use the defaults |
| `-n` | dry run: print what would happen, change nothing |
| `-h` | help |

`install-lvim.sh` takes `-n` and `-h`, and never prompts. Without a TTY the other two use the
defaults (set `INSTALL_INTERACTIVE=1` to force the menu).

Menu keys: a number toggles a row, `a` all, `n` none, `c` continue, `q` quit. Off by default:
glow (tools), and bash, hyprland, xmodmap (links). `-y` leaves them out.

## What it does

**Links.** Anything real in the way is moved to `<target>.bak.<time>`; backups are never
deleted. With the zellij component, the zjstatus and MultiView plugin permissions are
pre-granted (zjstatus's one-row pane can't show the prompt); an existing custom entry is left
alone. With the zsh component, zsh becomes the default shell: its path is added to
`/etc/shells` if needed, then `chsh -s`. With no TTY it prints the command instead.

**Tools.** For each tool, the first applicable method is used:
already installed, custom function, brew, dnf (+ COPR), apt, then the GitHub release via eget
into `~/.local/bin` (on PATH via `zsh/zshenv`). A failed install does not fall through to the
next method. Exit codes are not trusted (bob prints errors but exits 0), so a verify pass checks
every attempted tool and exits 1 listing what is missing; rerun to retry.

eget never picks `.deb`/`.rpm`/`.AppImage` assets (it would copy the package file into bin).
Where `timeout` exists, each download is capped at two minutes and retried once.

Custom installers:

- `nvim`: bob installs and uses `NVIM_DEFAULT` (v0.12.7); its proxy is linked to
  `~/.local/bin/nvim`. Switch with `bob use <v>`. `BOB_CONFIG` must point at
  `~/.config/bob/config.json` (zshenv exports it), or bob on macOS ignores it.
- `lvim`: `install-lvim.sh`. bob installs Neovim 0.10.4 without making it active (the first
  release with linux-arm64 builds, and it passes LunarVim 1.4's Neovim 0.9 check); zshrc's
  `lvim` function puts it first on PATH. Needs `make` and `cargo`. Success means plugins are
  installed, CodeSnap's native module loads, `lvim-mason.lua` installed pyright,
  bash-language-server, lua-language-server, jdtls and kotlin-language-server, and headless
  startup works; only then is `~/.local/state/dotfiles/lvim-install.ok` written, which
  `install-tools.sh` requires to count lvim as installed.
- `java`: SDKMAN in CI mode (no profile edits) installs the pinned `JAVA_SDKMAN_VERSION`;
  links in `~/.local/bin` follow `candidates/java/current`, so `sdk default java` retargets them.
- `nvm`/`node`: nvm's installer with `PROFILE=/dev/null` (zshrc sources nvm itself), then
  `nvm install --lts`.
- `zap`: requires zsh.

Cargo builds CodeSnap's generator on Linux ARM64 using Clang, because Fedora 44's GCC 15
rejects its bundled Oniguruma.

## Adding a program

Linking a config (`install.sh`): put it in the repo, add a `REGISTRY` row
`key|default(on/off)|platform(all/darwin/linux)|label`, and a line in `do_links()`:

```sh
bat) link "$DOTFILES/bat" "$CONFIG/bat" ;;
```

Installing a binary: add a `TOOLS` row to `manifests/tools.sh`, leaving unused fields empty:

```
bin|brew|dnf|copr|apt|gh_repo|custom_fn|eget_filters|eget_file
bat|bat|bat||bat|sharkdp/bat|||
```

- `bin` is the command checked for presence.
- `copr` is enabled only when dnf is used.
- `apt` stays empty when the package installs a different command (`fd-find` gives `fdfind`).
- `custom_fn` names a function in `install-tools.sh`.
- `eget_filters` are extra `--asset` flags; `@bob` picks bob's archive for this OS/arch.
- `eget_file` selects one executable from a multi-file archive.

Then run `./install/test-manifest.sh` and `./install/install-tools.sh -n -y`.
`INSTALL_TOOLS_MANIFEST=/path/to/tools.sh` points the installer at another manifest.

## Not handled

- `ssh/config`: differs per machine.
- `~/.gitconfig`: not in the repo.
- Karabiner: the rule is only offered to Karabiner-Elements; enabling it and granting
  Accessibility are manual, see [karabiner/](../karabiner/README.md#setup-on-a-new-machine).
