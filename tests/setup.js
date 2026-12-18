panels().forEach(function(p){p.remove()}); var p=new Panel; p.location="@EDGE@"; p.height=32;
function m(l,i){var w=p.addWidget("org.textmenu.plasma"); w.currentConfigGroup=["General"]; w.writeConfig("label",l); w.writeConfig("items",JSON.stringify(i))}
m("Programs",[{name:"Konsole",icon:"utilities-terminal",type:"app",target:"org.kde.konsole.desktop"},{name:"File Explorer",icon:"system-file-manager",type:"app",target:"org.kde.dolphin.desktop"},{name:"It's a command",icon:"system-run",type:"command",target:"echo \"it's ok\" > $HOME/ran"}]);
m("Places",[{name:"Downloads",icon:"folder-download",type:"folder",target:"~/Downloads"}]);
m("System",[]); p.widgets()[2].writeConfig("icon","system-shutdown");
p.addWidget("org.kde.plasma.panelspacer"); print("widgets "+p.widgets().length);
