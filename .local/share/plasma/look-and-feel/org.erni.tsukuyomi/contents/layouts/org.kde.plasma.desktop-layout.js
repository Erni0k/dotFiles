// tsukuyomi — górny pasek + pływający dock
// /home/erni/.local/share/wallpapers/Tsukuyomi i applications:kitty.desktop,applications:org.mozilla.firefox.desktop,applications:org.kde.dolphin.desktop,applications:md.obsidian.Obsidian.desktop,applications:systemsettings.desktop podmienia install.sh

panels().forEach(function (p) { p.remove() })

// górny pasek
var top = new Panel
top.location = "top"
top.height = Math.round(gridUnit * 1.6)
top.floating = false
top.lengthMode = "fill"
top.hiding = "none"

var kickoff = top.addWidget("org.kde.plasma.kickoff")
kickoff.currentConfigGroup = ["General"]
kickoff.writeConfig("icon", "/home/erni/.local/share/tsukuyomi-rice/tsukuyomi-start.svg")

top.addWidget("org.kde.plasma.pager")
top.addWidget("org.kde.plasma.panelspacer")

var clock = top.addWidget("org.kde.plasma.digitalclock")
clock.currentConfigGroup = ["Appearance"]
clock.writeConfig("showSeconds", 2)
clock.writeConfig("showDate", true)
clock.writeConfig("dateFormat", "custom")
clock.writeConfig("customDateFormat", "ddd dd.MM")
clock.writeConfig("dateDisplayFormat", 1)
clock.writeConfig("autoFontAndSize", false)
clock.writeConfig("fontFamily", "JetBrains Mono")
clock.writeConfig("fontSize", 10)
clock.writeConfig("fontWeight", 400)

top.addWidget("org.kde.plasma.panelspacer")
top.addWidget("org.kde.plasma.systemtray")

// dock
var dock = new Panel
dock.location = "bottom"
dock.height = Math.round(gridUnit * 3)
dock.floating = true
dock.lengthMode = "fit"
dock.alignment = "center"
dock.hiding = "dodgewindows"

var tasks = dock.addWidget("org.kde.plasma.icontasks")
tasks.currentConfigGroup = ["General"]
tasks.writeConfig("launchers", "applications:kitty.desktop,applications:org.mozilla.firefox.desktop,applications:org.kde.dolphin.desktop,applications:md.obsidian.Obsidian.desktop,applications:systemsettings.desktop")
tasks.writeConfig("showOnlyCurrentDesktop", false)

// tapeta
desktops().forEach(function (d) {
    d.wallpaperPlugin = "org.kde.image"
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]
    d.writeConfig("Image", "file:///home/erni/.local/share/wallpapers/Tsukuyomi")
    d.writeConfig("FillMode", 2)
})
