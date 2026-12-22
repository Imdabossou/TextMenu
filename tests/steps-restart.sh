js 'var w=panels()[0].widgets()[0]; w.currentConfigGroup=["General"]; w.writeConfig("label","Büro"); w.writeConfig("items",JSON.stringify([{name:"Tricky",icon:"kate",type:"command",target:"printf \"%s|\" \"a\\\\b\" '"'x  y'"' é > $HOME/out"}]))' >/dev/null
shot 0-idle; kquitapp6 plasmashell; wait $PS
plasmashell --no-respawn >>$O/shell.log 2>&1 & PS=$!
for _ in $(seq 100); do js 'print(panels().length)' | grep -qE '^ *[1-9]' && break; sleep 0.1; done
context 45 24; xdotool key Escape; shot 1-restarted; click 45 24; shot 2-menu; click 100 68
check "tricky command survives a restart" '[ "$(cat $HOME/out 2>/dev/null)" = "a\\b|x  y|é|" ]'
