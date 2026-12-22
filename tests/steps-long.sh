js 'var a=[]; for (var i=1;i<=40;i++) a.push({name:"Entry "+i,icon:"kate",type:"command",target:"echo "+i+" >> $HOME/ran"}); var w=panels()[0].widgets()[0]; w.currentConfigGroup=["General"]; w.writeConfig("items",JSON.stringify(a))' >/dev/null
C=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc
shot 0-idle; context 55 24; click 165 50; shot 1-config
xdotool mousemove 600 500; for _ in $(seq 10); do xdotool click 5; done; shot 2-scrolled
# Moves entry 18 down twice, following it one row lower.
click 918 493; shot 3-moved; click 918 541; shot 4-moved-again
click 850 226; click 836 265; shot 5-added; click 818 720; shot 6-closed
check "settings list keeps its place" 'grep -q "Entry 17\\\\*\".*Entry 19\\\\*\".*Entry 20\\\\*\".*Entry 18\\\\*\".*Entry 21\\\\*\"" $C'
js 'var w=panels()[0].widgets()[0]; w.currentConfigGroup=["General"]; var a=JSON.parse(w.readConfig("items")); w.writeConfig("items",JSON.stringify(a.slice(0,40)))' >/dev/null
click 55 24; shot 7-menu; xdotool key End; shot 8-end; xdotool key Return; check "End reaches the last entry" 'grep -qsx 40 $HOME/ran'
