// Frost Desktop — strip KDE's stock panel, use Aurora as wallpaper.
// The custom Dock / Status / NotificationCenter QML windows own the chrome;
// Plasma is reduced to window management + wallpaper.
for (var i = panels().length - 1; i >= 0; i--) {
    try { panels()[i].remove() } catch (e) {}
}
var views = desktops();
for (var i = 0; i < views.length; i++) {
    views[i].wallpaperPlugin = "org.kde.image";
    views[i].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    views[i].writeConfig("Image", "file:///usr/share/frost-desktop/Aurora.png");
    views[i].writeConfig("FillMode", "2"); // scaled, keep aspect, crop
}
