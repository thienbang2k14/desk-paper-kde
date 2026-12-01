// Desk Paper panel layout — run by `install.sh --layout` through Plasma's scripting interface.
// It ADDS a top bar and a dock; panels you already have are left alone (remove them yourself:
// right-click the panel -> Show Panel Configuration -> Remove Panel).
var LED = "local.deskpaper.led";

function add(panel, plugin, cfg) {
    var w = panel.addWidget(plugin);
    if (cfg) {
        w.currentConfigGroup = ["General"];
        for (var k in cfg) { w.writeConfig(k, cfg[k]); }
        w.reloadConfig();
    }
    return w;
}
function island(panel) { return add(panel, LED, { mode: "island", glass: true, span: 1 }); }

// ---- top bar: [launcher] [app menu] ........ [clock] ........ [stats] [tray] [day/night]
var bar = new Panel;
bar.location = "top";
bar.height = 56;
// Not floating: a floating panel keeps its 16px floating gap as part of its click area, which
// overlaps the title bar of maximized windows (they start right under the panel), so clicks on
// the window buttons there went to the launcher instead. The islands give the floating look.
bar.floating = false;
island(bar); add(bar, "org.kde.plasma.kickoff", { icon: "@KICKOFF_ICON@" });
island(bar); add(bar, "org.kde.plasma.appmenu", { compactView: false });
add(bar, LED, { mode: "gap" });
add(bar, "org.kde.plasma.panelspacer");
add(bar, LED, { mode: "clock" });
add(bar, "org.kde.plasma.panelspacer");
add(bar, LED, { mode: "stats" });
add(bar, "org.kde.plasma.marginsseparator");
island(bar); add(bar, "org.kde.plasma.systemtray");
add(bar, "org.kde.plasma.marginsseparator");
add(bar, LED, { mode: "night" });

// ---- dock: an oak tray that is only as wide as its icons
var dock = new Panel;
dock.location = "bottom";
dock.height = 65;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "none";
dock.floating = false;
add(dock, "org.kde.plasma.icontasks", {
    iconSpacing: 0,
    launchers: ["preferred://filemanager", "preferred://browser", "applications:systemsettings.desktop"]
});

print(bar.id + " " + dock.id);
