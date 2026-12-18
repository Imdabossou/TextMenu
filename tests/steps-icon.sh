shot 0-idle
context 178 24; shot 1-context; click 290 50; shot 2-config
click 910 183; shot 3-cleared; click 850 183; shot 4-chooser
click 378 290; click 820 613; shot 5-chosen; click 818 720; shot 6-panel
check "icon saved" 'grep -A8 "label=System" $HOME/.config/plasma-org.kde.plasma.desktop-appletsrc | grep -q . && grep -q "icon=accessories-calculator" $HOME/.config/plasma-org.kde.plasma.desktop-appletsrc'
