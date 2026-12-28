// Orangena Plasma 6 Desktop Layout Script
// Top: 3 floating Orangena pills (left clock, center Island, right tray).
// Bottom: Windows-style taskbar — white orbital O Start button (opens the
// Ubuntu-style Orangena Launcher) + Task Manager that stretches as apps open.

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

// Left: White Orangena logo Start button — opens the Ubuntu-style launcher
bottomPanel.addWidget("org.orangena.start");

// Center-left: Task Manager — shows running apps (Firefox, Konsole, etc.)
// and stretches along the taskbar as more apps open
bottomPanel.addWidget("org.kde.plasma.taskmanager");

var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/Orangena-Orange-Ember/contents/images/1920x1080.png");
}
