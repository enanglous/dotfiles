local vars = require("vars")

hl.on("hyprland.start", function()
	-- Auto delete trash 30 days old
	hl.exec_cmd("trash-empty 30")

	-- Cursors
	hl.exec_cmd("hyprctl setcursor " .. vars.cursorTheme .. " " .. vars.cursorSize)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. vars.cursorTheme)
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. vars.cursorSize)

	-- Touchpad gestures
	hl.exec_cmd("fusuma -d")

	-- Shell: bar, launcher, notifications, wallpaper, lock screen, clipboard history
	hl.exec_cmd("noctalia")
end)
