# =============================================================================
#  hosts/asahim1.zsh — config specific to the Asahi Linux box (Apple Silicon).
#  Sourced from ~/.zshrc when device_name() resolves to "asahim1".
#
#  NOT ACTIVE YET. To enable on that machine:
#    1. run `get_device_id` there and copy the hash
#    2. add it to device_name() in ../zshenv:   <hash>) printf asahim1 ;;
#    3. run `bob use 0.12.7` (Neovim lands in $RELEASES/nvim/nvim-bin, see zshenv)
# =============================================================================

# --- device-specific PATHs (typeset -U keeps PATH deduped) -------------------
# LunarVim (`lvim`) runs on the Neovim it was built for, 0.10.4.
[[ -d "$RELEASES/nvim/nvim-linux-arm64-10.4/bin" ]] && lvim() { PATH="$RELEASES/nvim/nvim-linux-arm64-10.4/bin:$PATH" command lvim "$@"; }
[[ -d "$RELEASES/opam" ]]                           && path=("$RELEASES/opam" $path)

# --- personal (uncomment / copy from hosts/macm1.zsh if you want them here) --
# alias docfr="mkdir -p \$HOME/Documents/France/ && cd \$HOME/Documents/France/ && rclone sync GoogleDrive:France . --progress && yazi"
# alias rjenkins="cd ~/Music/Ambient\ Techno\ -\ Rob\ Jenkins && yt-dlp -S abr -f ba"
