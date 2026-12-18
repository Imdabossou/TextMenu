names() { dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.ListNames; }
shot 0-idle
context 55 24; shot 1-context; click 165 50; shot 2-config
click 432 226; shot 3-picker; xdotool type --delay 40 kate; shot 4-filter; click 492 284; shot 5-added
click 690 226; shot 6-command; click 680 390; xdotool type --delay 30 "Touch it"; click 680 426; xdotool type --delay 30 'touch $HOME/touched'; shot 7-filled; click 646 520; shot 8-two-added
click 742 182; xdotool key ctrl+a; xdotool type --delay 30 "My Apps"; shot 9-renamed; click 818 720; shot a-panel
check "settings saved" 'grep -q "label=My Apps" $HOME/.config/plasma-org.kde.plasma.desktop-appletsrc && grep -q "org.kde.kate" $HOME/.config/plasma-org.kde.plasma.desktop-appletsrc'
click 55 24; shot b-menu; click 100 193; check "added command runs" '[ -e $HOME/touched ]'
click 55 24; shot c-menu; click 100 129; check "original command runs, quotes intact" 'grep -qx "it'"'"'s ok" $HOME/ran 2>/dev/null'
click 130 24; shot d-places; click 100 68; check "folder opens in file manager" 'names | grep -q org.kde.dolphin'; shot e-folder
click 55 24; shot f-menu; click 100 161; check "added program starts" 'names | grep -q org.kde.kate'; shot g-kate
