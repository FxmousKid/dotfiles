# install

| File | Purpose |
| --- | --- |
| `install.sh` | The entry point: pick a preset, link the configs, install the tools they need. |
| `install-lvim.sh` | Install LunarVim on its own Neovim. Run by `install.sh` (lvim component) or alone. |
| `manifests/tools.sh` | Tool table and version pins. |
| `lib/ui.sh` | Output, key reading, the preset menu and the toggle list. |
| `lib/probe.sh` | Platform probe (OS, arch, libc, package manager, sudo, display, compiler). |
| `lib/tools.sh` | Install planning, package-manager adapters, GitHub/cargo fallbacks, custom installers. |
| `lib/bootstrap.sh` | eget and bob helpers, shared with `install-lvim.sh`. |
| `test-manifest.sh` | Network-free check of the manifest. |
| `test-install.sh` | Smoke test of a full (`everything`) install, including [`zsh/test-startup.sh`](../zsh/README.md#startup-errors). |
| `test-lvim-lsps.sh` | Checks that every configured LunarVim LSP client attaches. |

Everything is POSIX sh (bash, dash, busybox ash) and safe to re-run: correct links and present
tools are skipped.

## Run it

A fresh machine needs `git`, `curl` and, on Linux, `sudo` (or root). Everything else, zsh
included, is installed by the script. Containers and minimal images also need
`ca-certificates` for HTTPS.

```sh
git clone <repo> ~/.dotfiles
~/.dotfiles/install/install.sh                       # menus
~/.dotfiles/install/install.sh --preset cli -y        # scripted
```

| Preset | Components |
| --- | --- |
| `zsh-nvim` | `zsh` (+ zap, default shell), `atuin`, `nvim` (Neovim 0.12 via bob, git, curl, a C compiler, make, unzip, ripgrep, fd, fzf, tree-sitter CLI) |
| `cli` | `zsh-nvim` + `fastfetch`, `zellij`, `tmux`, `yazi`, `lazygit`, `extras` (eza delta glow tree gh ag cscope), `dev` (cargo clang clangd java node) |
| `everything` | `cli` + `lvim`, and the GUI components: `alacritty`, `karabiner` (macOS), `hyprland` (Linux) |
| `custom` | a toggle list over the components, starting from `zsh-nvim` |

`xmodmap` and `bash` are in no preset; add them with `--with` or in `custom`. `install.sh -h`
lists every component.

| Flag | |
| --- | --- |
| (none) | preset menu (↑/↓ or j/k, 1-4, enter), then one summary and one confirmation |
| `-p`, `--preset NAME` | skip the menu |
| `--with K,..` / `--without K,..` | add or drop components, or single manifest tools (`--with glow --without tmux`) |
| `--gui` | offer GUI components even when headless |
| `-y` | no menus, no confirmation; without `--preset`, uses `zsh-nvim` |
| `-n` | dry run: print the plan, change nothing |
| `-h` | help |

Without a TTY the script behaves as with `-y` (`INSTALL_INTERACTIVE=1` forces the menus).

## What it does

**Probe.** OS, arch, libc (glibc/musl), package manager (brew, apt, dnf, pacman, zypper,
apk), sudo, display, C compiler and cargo are shown before anything changes. Without
`DISPLAY`/`WAYLAND_DISPLAY` on Linux, or in an SSH session, GUI components are hidden from
every preset and the custom list (`--gui` brings them back). Without a TTY, sudo must be
passwordless or the package manager counts as unusable.

**Plan.** Each tool gets the first method that can work here: already installed → custom
installer → package manager → GitHub release binary (eget) → `cargo install` (only when cargo is
present or being installed). A tool with none is listed as `skip` with the reason, e.g.
`yazi: no apt package, no riscv64 binary, needs cargo`, and the run goes on without it.
GitHub binaries are used only on x86_64/aarch64 Linux and macOS (eget's own platforms);
`gnu`-tagged binaries are not used on musl.

**Links.** Anything real in the way is moved to `<target>.bak.<time>`; backups are never
deleted. With zellij, the zjstatus and MultiView plugin permissions are pre-granted (zjstatus's
one-row pane can't show the prompt); an existing custom entry is left alone. Links come before
tools so bob and LunarVim find their configs.

**Tools.** All package-manager tools go in one transaction (one by one if it fails), after an
index refresh: `apt-get update`, `apk update`, or `pacman -Syu` (a full upgrade: Arch doesn't
support partial ones). Then every tool still missing walks the method list until it is present.
Exit codes are not trusted (bob prints errors but exits 0): each tool counts as installed only
when its command runs. Command output goes to `~/.local/state/dotfiles/install.log`; a failure
shows its tail. The run exits 1 if a planned tool is still missing; skipped tools don't fail it.

**Default shell.** With the zsh component: zsh's path is added to `/etc/shells`, then `chsh`
(through sudo when there is no TTY), else `usermod`; Alpine gets `shadow` for them first.
Without sudo it prints the command instead.

Custom installers:

- `nvim`: on macOS and glibc x86_64/aarch64 Linux, bob installs and uses `NVIM_DEFAULT`; its
  proxy is linked to `~/.local/bin/nvim`. Elsewhere (musl, riscv64, …) or if bob fails, the
  package manager's `neovim` is installed if its candidate is `>= NVIM_MIN`, else nvim is
  skipped with the version found. `BOB_CONFIG` must point at `~/.config/bob/config.json`
  (zshenv exports it), or bob on macOS ignores it.
- `lvim`: `install-lvim.sh`. bob installs Neovim 0.10.4 without making it active (the first
  release with linux-arm64 builds, and it passes LunarVim 1.4's Neovim 0.9 check); zshrc's
  `lvim` function puts it first on PATH. Needs `make` and `cargo`. Success means plugins are
  installed, CodeSnap's native module loads, `lvim-mason.lua` installed pyright,
  bash-language-server, lua-language-server, jdtls and kotlin-language-server, and headless
  startup works; only then is `~/.local/state/dotfiles/lvim-install.ok` written, which
  `install.sh` requires to count lvim as installed.
- `java`: SDKMAN in CI mode (no profile edits) installs the pinned `JAVA_SDKMAN_VERSION`;
  links in `~/.local/bin` follow `candidates/java/current`, so `sdk default java` retargets them.
  glibc only.
- `node`: nvm's installer with `PROFILE=/dev/null` (zshrc sources nvm itself), then
  `nvm install --lts`. glibc only; Alpine gets `nodejs npm` from apk.
- `zap`: requires zsh.

eget never picks `.deb`/`.rpm`/`.AppImage`/`.snap` assets (it would copy the package file into
bin). Where `timeout` exists, each download is capped at two minutes and retried once. eget
uses GitHub's API (60 requests/hour without a token); set `GITHUB_TOKEN` when testing many
fresh machines from one address.

## Platform notes

Neovim publishes builds for glibc x86_64/aarch64 and macOS only. On musl (Alpine) nvim comes
from apk when it is new enough; on riscv64 and other architectures only the distro package
can work, and distros often lag behind `NVIM_MIN`. GitHub binaries for musl exist only for
the tools tagged `musl`/`static`; Alpine's apk has the others.

## Adding a program

Linking a config: put it in the repo, add a `REGISTRY` row to `install.sh`
(`key|tier|kind|os|tools|label`; tier `core`/`cli`/`all`/`-`, kind `cli`/`gui`, os
`all`/`darwin`/`linux`), and a line in `do_links()` unless it's a plain `$DOTFILES/key` ->
`~/.config/key` link already covered there.

Installing a binary: add a `TOOLS` row to `manifests/tools.sh`, then name it in a component's
tools field. Fields, empty when unused:

```
bin|packages|gh_repo|gh_libc|eget_filters|eget_file|cargo|custom_fn
fd|fd apt:- dnf:fd-find|sharkdp/fd|musl|||fd-find|
```

- `bin` is the command checked for presence.
- `packages`: a bare word is the package name everywhere; `pm:name` overrides it for one
  package manager (`brew apt dnf pacman zypper apk`), `pm:a,b` installs several, `pm:-` or a
  bare `-` means none. Use `-` when the package installs a different command (`fd-find` gives
  `fdfind` on Debian) or is too old.
- `gh_libc`: `musl` (has musl builds, picked on musl and skipped on glibc), `static` (one build
  runs anywhere), `gnu` (glibc only).
- `eget_filters` are extra `--asset` flags; `@bob` picks bob's archive for this OS/arch.
- `eget_file` selects one executable from a multi-file archive.
- `cargo`: crate(s) for `cargo install --locked --root ~/.local`.
- `custom_fn` names a function in `lib/tools.sh`.

Then run `./install/test-manifest.sh` and `./install/install.sh -n --preset everything`.
`INSTALL_TOOLS_MANIFEST=/path/to/tools.sh` points the installer at another manifest.

## Not handled

- `ssh/config`: differs per machine.
- `~/.gitconfig`: not in the repo.
- Karabiner: the rule is only offered to Karabiner-Elements; enabling it and granting
  Accessibility are manual, see [karabiner/](../karabiner/README.md#setup-on-a-new-machine).
