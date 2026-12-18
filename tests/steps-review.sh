D=$HOME/.local/share/applications/wine/Programs; mkdir -p $D
printf '[Desktop Entry]\nType=Application\nName=Zebra Tool\nExec=touch %s/zebra-ran\n' $HOME >"$D/Zebra Tool.desktop"
kbuildsycoca6 >/dev/null 2>&1
C=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc
shot 0-idle
context 178 24; click 290 50; shot 1-config
click 432 226; shot 2-picker; xdotool type --delay 40 zebra; shot 3-filter; click 492 284; shot 4-added
click 690 226; shot 5-empty-editor; click 680 426; xdotool type --delay 30 'true'; click 646 520; shot 6-no-name
click 680 390; xdotool type --delay 30 "Named"; click 646 520; shot 7-named
click 818 720; shot 8-closed
check "incomplete entry is kept until it has a name" 'grep -q "Named" $C'
click 178 24; shot 9-menu; click 180 68; check "program in a subfolder starts" '[ -e $HOME/zebra-ran ]'
rm -f $HOME/ran; click 55 24; shot a-menu; xdotool key Down Down Down; shot b-keys; xdotool key KP_Enter; check "keyboard and keypad Enter work" '[ -e $HOME/ran ]'
js 'var w=panels()[0].widgets()[0]; w.currentConfigGroup=["General"]; w.writeConfig("items","null")' >/dev/null
click 55 24; shot c-broken
check "broken settings show an empty menu" '! grep -q "TypeError.*" $O/shell.log'
