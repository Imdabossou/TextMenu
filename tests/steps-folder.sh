shot 0-idle
context 125 24; shot 1-context; click 235 50; shot 2-config
click 562 226; shot 3-folder-dialog
xdotool key Return; shot 5-after
click 818 720; check "folder saved" 'grep -qF "$P" $HOME/.config/plasma-org.kde.plasma.desktop-appletsrc'
click 125 24; shot 6-menu
