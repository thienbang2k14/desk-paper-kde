// Desk Paper panel layout — run by `install.sh --layout` through Plasma's scripting interface.
// It adds a top bar and a dock. A Desk Paper bar and dock from an earlier run are replaced, so
// running it again does not stack a second pair; the dock keeps the launchers you pinned.
// Other panels are left alone (remove them yourself: right-click the panel ->
// Show Panel Configuration -> Remove Panel).
var LED = "local.deskpaper.led";
var DOCK_LAUNCHERS = ["preferred://filemanager", "preferred://browser", "applications:systemsettings.desktop"];

function role(panel) {
    panel.currentConfigGroup = ["DeskPaper"];
    var r = panel.readConfig("role", "");
    if (r) { return r; }
    // Panels made before they were tagged: the bar is the top panel holding Desk Paper widgets,
    // the dock is a bottom, fit-to-content panel with nothing but a task manager.
    var types = panel.widgets().map(function (w) { return w.type; });
    if (panel.location === "top" && types.indexOf(LED) >= 0) { return "bar"; }
    if (panel.location === "bottom" && panel.lengthMode === "fit" &&
        types.length === 1 && types[0] === "org.kde.plasma.icontasks") { return "dock"; }
    return "";
}
function tag(panel, r) {
    panel.currentConfigGroup = ["DeskPaper"];
    panel.writeConfig("role", r);
}

// ---- replace an earlier Desk Paper bar and dock
var launchers = DOCK_LAUNCHERS;
panels().forEach(function (p) {
    var r = role(p);
    if (r === "dock") {
        p.widgets().forEach(function (w) {
            w.currentConfigGroup = ["General"];
            var l = w.readConfig("launchers", "");
            if (l && l.length) { launchers = (typeof l === "string") ? l.split(",") : l; }
        });
    }
    if (r) { p.remove(); }
});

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
tag(bar, "bar");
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
tag(dock, "dock");
add(dock, "org.kde.plasma.icontasks", { iconSpacing: 0, launchers: launchers });

print(bar.id + " " + dock.id);
