# hosts/macm1.zsh: MacBook (Apple Silicon).

[[ -d "$HOME/.antigravity/antigravity/bin" ]] && path=("$HOME/.antigravity/antigravity/bin" $path)

alias sidf="source \"\$HOME/.espressif/tools/activate_idf_v5.5.2.sh\""   # ESP-IDF; match the installed version
alias visualiser="\$HOME/Desktop/Ecole42/42Cursus/Tools/push_swap_visualizer/build/bin/visualizer && rm imgui.ini"
alias trsh="alias prev=\"cd \$PWD\" && cd \"\$HOME/.local/share/Trash/files\""
alias rjenkins="cd ~/Music/Ambient\ Techno\ -\ Rob\ Jenkins && yt-dlp -S abr -f ba"
alias docfr="mkdir -p \$HOME/Documents/France/ && cd \$HOME/Documents/France/ && rclone sync GoogleDrive:France . --progress && yazi"
