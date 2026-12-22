cp $P/../docs/icon.png "$HOME/my icon.png"
js 'var a=panels()[0].widgets(); function s(i,k,v){a[i].currentConfigGroup=["General"]; a[i].writeConfig(k,v)}
var I="'"$HOME"'/my icon.png"; s(0,"items",JSON.stringify([{name:"R&D <b>Tools</b>",icon:"kate",type:"command",target:"true"},{name:"File icon",icon:I,type:"command",target:"true"},{name:"A very long entry name that will certainly not fit in the menu",icon:"kate",type:"command",target:"true"},{name:"No icon",type:"command",target:"touch $HOME/fourth"},null,{name:"No target",icon:"kate",type:"app"}]));
s(1,"label",""); s(2,"icon",I);' >/dev/null
shot 0-idle; context 55 24; click 165 50; shot 1-config; xdotool key Escape; shot 2-closed
click 55 24; shot 3-menu; click 100 161; check "entry after the odd names runs" '[ -e $HOME/fourth ]'
click 125 24; shot 4-unnamed
check "damaged entries cause no errors" '! grep -q "textmenu.*TypeError" $O/shell.log'
