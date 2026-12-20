// Adapt the first panel only. Preserve user-created panels and unrelated widgets.
var dock = panels()[0] || new Panel();
dock.location = "bottom";
dock.height = 58;
dock.floating = true;
dock.alignment = "center";
var tasks = dock.widgets("org.kde.plasma.icontasks")[0];
if (!tasks) {
    dock.addWidget("org.kde.plasma.kickoff");
    tasks = dock.addWidget("org.kde.plasma.icontasks");
    dock.addWidget("org.kde.plasma.systemtray");
    dock.addWidget("org.kde.plasma.digitalclock");
}
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", ["applications:frost-files.desktop","applications:frost-music.desktop","applications:frost-weather.desktop","applications:frost-notes.desktop","applications:frost-calc.desktop","applications:org.kde.konsole.desktop","applications:systemsettings.desktop"].join(","));
tasks.reloadConfig();
var views = desktops();
for (var i = 0; i < views.length; i++) {
    views[i].wallpaperPlugin = "org.kde.image";
    views[i].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    views[i].writeConfig("Image", "file:///usr/share/frost-desktop/Aurora.png");
}
