-- Hyprland config. Edit vars.lua for apps, sizes and colours;
-- the other files are loaded from here in order.

require("settings") -- env, monitor, input, look, gestures, animations
require("autostart") -- programs started with the session
require("rules") -- window, workspace and layer rules
require("binds") -- keybinds

-- For Noctalia Color templates
require("noctalia").apply_theme()
