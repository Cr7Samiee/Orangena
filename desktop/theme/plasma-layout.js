// Orangena Plasma 6 Desktop Layout Script
// Matches desktop-overview.png: 3 floating top pills (left clock, center Island, right tray)
// + bottom floating Orangena Dock + Orangena Glow wallpaper.

var topLeftPanel = new Panel("org.kde.panel");
topLeftPanel.location = "top";
topLeftPanel.alignment = "left";
topLeftPanel.lengthMode = "fit";
topLeftPanel.height = 44;
topLeftPanel.floating = true;
topLeftPanel.hiding = "none";
topLeftPanel.addWidget("org.orangena.clock");

var topCenterPanel = new Panel("org.kde.panel");
topCenterPanel.location = "top";
topCenterPanel.alignment = "center";
topCenterPanel.lengthMode = "fit";
topCenterPanel.height = 44;
topCenterPanel.floating = true;
topCenterPanel.hiding = "none";
topCenterPanel.addWidget("org.orangena.island");

var topRightPanel = new Panel("org.kde.panel");
topRightPanel.location = "top";
topRightPanel.alignment = "right";
topRightPanel.lengthMode = "fit";
topRightPanel.height = 44;
topRightPanel.floating = true;
topRightPanel.hiding = "none";
topRightPanel.addWidget("org.kde.plasma.systemtray");

var bottomPanel = new Panel("org.kde.panel");
bottomPanel.location = "bottom";
bottomPanel.alignment = "center";
bottomPanel.lengthMode = "MaximumLength";
bottomPanel.height = 48;
bottomPanel.floating = false;

// Left: Start / application launcher button (Windows-style Start menu)
bottomPanel.addWidget("org.kde.plasma.kickoff");

// Center-left: Task Manager — shows running apps (Firefox, Konsole, etc.)
bottomPanel.addWidget("org.kde.plasma.taskmanager");

// Right: System Tray
bottomPanel.addWidget("org.kde.plasma.systemtray");

// Far Right: Orangena clock
bottomPanel.addWidget("org.orangena.clock");

var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/Orangena-Orange-Ember/contents/images/1920x1080.png");
}
