local vars = require("vars")
local lib = require("lib")

local ipc = "noctalia msg "
local mainMod = vars.mainMod

-- Flags
local locked = { locked = true }
local mouse = { mouse = true }
local repeating = { repeating = true }
local locked_repeating = { locked = true, repeating = true }

-- Bind one key or a list of keys to the same action
local function bind(keys, action, flags)
	if type(keys) ~= "table" then
		keys = { keys }
	end
	for _, key in ipairs(keys) do
		hl.bind(key, action, flags)
	end
end

local function exec(cmd)
	return hl.dsp.exec_cmd(cmd)
end

----------------------
---- Session/misc ----
----------------------

bind("CTRL + ALT + Delete", exec(ipc .. "panel-toggle session"))
bind(mainMod .. " + L", exec(ipc .. "session lock"))
bind(mainMod .. " + SHIFT + G", exec(ipc .. "panel-toggle alexander/game-launcher:original"))
bind(mainMod .. " + SHIFT + L", exec(vars.sleepCmd), locked)

--------------------
---- Workspaces ----
--------------------

for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	bind(mainMod .. " + " .. key, lib.wsaction("focus", "", i))
	bind("CTRL + " .. mainMod .. " + " .. key, lib.wsaction("focus", "group", i))
	bind("CTRL + " .. mainMod .. " + ALT + " .. key, lib.wsaction("move", "group", i))
	bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ window = "activewindow", workspace = i }))
end

-- Go to workspace -1/+1
bind(
	{ mainMod .. " + mouse_up", "CTRL + " .. mainMod .. " + Left", mainMod .. " + Page_Up" },
	hl.dsp.focus({ workspace = "-1" })
)
bind(
	{ mainMod .. " + mouse_down", "CTRL + " .. mainMod .. " + Right", mainMod .. " + Page_Down" },
	hl.dsp.focus({ workspace = "+1" })
)

-- Go to workspace group -1/+1
bind("CTRL + " .. mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "-10" }))
bind("CTRL + " .. mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "+10" }))

-- Move window to workspace -1/+1
bind(
	{ mainMod .. " + ALT + mouse_up", mainMod .. " + ALT + Page_Up", "CTRL + " .. mainMod .. " + SHIFT + Left" },
	hl.dsp.window.move({ workspace = "-1" })
)
bind(
	{ mainMod .. " + ALT + mouse_down", mainMod .. " + ALT + Page_Down", "CTRL + " .. mainMod .. " + SHIFT + Right" },
	hl.dsp.window.move({ workspace = "+1" })
)

-- Special workspaces
bind(mainMod .. " + S", lib.toggle_special)
bind(
	{ mainMod .. " + ALT + S", "CTRL + " .. mainMod .. " + SHIFT + Up" },
	hl.dsp.window.move({ workspace = "special:special" })
)
bind("CTRL + " .. mainMod .. " + SHIFT + Down", hl.dsp.window.move({ workspace = "e+0" }))
bind("CTRL + SHIFT + Escape", lib.toggle_app_ws("sysmon", "btop", vars.terminal .. " -a btop -T btop btop"))

-----------------
---- Windows ----
-----------------

for _, dir in ipairs({ "left", "right", "up", "down" }) do
	bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
	bind(mainMod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

bind(mainMod .. " + Q", hl.dsp.window.close())
bind({ mainMod .. " + W", mainMod .. " + ALT + Space" }, function()
	hl.dispatch(hl.dsp.window.float("toggle"))
end)
bind(mainMod .. " + P", function()
	hl.dispatch(hl.dsp.window.float("enable"))
	hl.dispatch(hl.dsp.window.pin())
end)
bind("ALT + RETURN", function()
	hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
end)
bind({ mainMod .. " + F", mainMod .. " + ALT + F" }, function()
	hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
end)
bind(mainMod .. " + O", function()
	hl.dispatch(hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
end)

-- Focus the window to the right/left
bind(mainMod .. " + M", hl.dsp.focus({ direction = "right" }))
bind(mainMod .. " + SHIFT + M", hl.dsp.focus({ direction = "left" }))

-- Cycling and groups
bind("CTRL + ALT + TAB", hl.dsp.group.next(), repeating)
bind("CTRL + SHIFT + ALT + TAB", hl.dsp.group.prev(), repeating)
bind(mainMod .. " + G", hl.dsp.group.toggle())
bind(mainMod .. " + U", hl.dsp.window.move({ out_of_group = true }))
bind(mainMod .. " + SHIFT + Comma", hl.dsp.group.lock())

-- Resize
bind({ mainMod .. " + Minus", mainMod .. " + ALT + Left" }, lib.resize_active_window(-10, 0), repeating)
bind({ mainMod .. " + Equal", mainMod .. " + ALT + Right" }, lib.resize_active_window(10, 0), repeating)
bind({ mainMod .. " + SHIFT + Minus", mainMod .. " + ALT + Up" }, lib.resize_active_window(0, -10), repeating)
bind({ mainMod .. " + SHIFT + Equal", mainMod .. " + ALT + Down" }, lib.resize_active_window(0, 10), repeating)

-- Move/resize with the mouse
bind({ mainMod .. " + Z", mainMod .. " + mouse:272" }, hl.dsp.window.drag(), mouse)
bind({ mainMod .. " + X", mainMod .. " + mouse:273" }, hl.dsp.window.resize(), mouse)

-- Placement
bind("CTRL + " .. mainMod .. " + Backslash", hl.dsp.window.center())
bind("CTRL + " .. mainMod .. " + ALT + Backslash", function()
	hl.dispatch(hl.dsp.window.resize(lib.resize_by_screen(55, 70)))
	hl.dispatch(hl.dsp.window.center())
end)
bind(mainMod .. " + ALT + Backslash", function() -- picture-in-picture
	local win = hl.get_active_window()
	if win then
		local pip = lib.pip_actions(win) or {}
		if not win.floating then
			table.insert(pip, 1, hl.dsp.window.float())
		end
		table.insert(pip, hl.dsp.window.pin({ action = "on", window = "address:" .. win.address }))

		for _, action in ipairs(pip) do
			hl.dispatch(action)
		end
	end
end)

--------------
---- Apps ----
--------------

bind(mainMod .. " + T", exec(vars.terminal))
bind(mainMod .. " + B", exec(vars.browser))
bind(mainMod .. " + C", exec(vars.terminal .. " " .. vars.editor))
bind(mainMod .. " + E", exec(vars.fileManager))
bind(mainMod .. " + D", exec(vars.discord), { description = "Open Discord" })
bind("CTRL + ALT + V", exec(vars.audioSettings))
bind(mainMod .. " + SHIFT + H", exec("unset WAYLAND_DISPLAY; hydrus-client"))
bind("CTRL + ALT + H", exec("~/scripts/hfetch.sh &"))

bind(mainMod .. " + SHIFT + N", function()
	for _, win in ipairs(hl.get_windows() or {}) do
		if win.class == "Spotify" then
			hl.dispatch(hl.dsp.focus({ window = "class:Spotify" }))
			return
		end
	end
	hl.dispatch(hl.dsp.exec_cmd(vars.musicPlayer))
end, { description = "Switch to Spotify or open it" })

-------------------
---- Utilities ----
-------------------

-- Screenshots (Noctalia): saved to the Pictures folder and copied to the clipboard
bind("Print", exec(ipc .. "screenshot-fullscreen"), locked)
bind(mainMod .. " + SHIFT + S", exec(ipc .. "screenshot-region")) -- frozen screen
bind(mainMod .. " + SHIFT + ALT + S", exec(ipc .. "screenshot-region --no-freeze-screen"))

-- Screen recording: the same key starts and stops it
local rec = "pkill -INT -f '^gpu-screen-recorder' || gpu-screen-recorder -f 60 -q high -c mp4 "
local rec_out = ' -o "' .. vars.recordingDir .. '/$(date +%Y-%m-%d_%H-%M-%S).mp4"'
bind("CTRL + ALT + R", exec(rec .. "-w screen" .. rec_out))
bind(mainMod .. " + ALT + R", exec(rec .. "-w screen -a default_output" .. rec_out))
bind(mainMod .. " + SHIFT + ALT + R", exec(rec .. '-w region -region "$(slurp -f "%wx%h+%x+%y")"' .. rec_out))

bind(mainMod .. " + SHIFT + C", exec(ipc .. "plugin fel/ocr:ocr all ocr-region"))

-- Clipboard history (Noctalia)
bind(mainMod .. " + V", exec(ipc .. "panel-toggle clipboard"))
bind("CTRL + SHIFT + ALT + V", exec('sleep 0.5s && ydotool type -d 1 "$(' .. ipc .. 'clipboard-text)"'), locked)

---------------------------
---- Media and hardware ----
---------------------------

local player = "playerctl --player=playerctld "
bind("F10", exec(player .. "play-pause"))
bind("F11", exec(player .. "volume 0.05-"))
bind("F12", exec(player .. "volume 0.05+"))

bind({ "CTRL + " .. mainMod .. " + Space", "XF86AudioPlay", "XF86AudioPause" }, exec(player .. "play-pause"), locked)
bind({ "CTRL + " .. mainMod .. " + Equal", "XF86AudioNext" }, exec(player .. "next"), locked)
bind({ "CTRL + " .. mainMod .. " + Minus", "XF86AudioPrev" }, exec(player .. "previous"), locked)
bind({ "CTRL + " .. mainMod .. " + Backspace", "XF86AudioStop" }, exec(player .. "stop"), locked)

-- Volume and brightness (Noctalia, with its on-screen display)
bind("XF86AudioRaiseVolume", exec(ipc .. "volume-up"), locked_repeating)
bind("XF86AudioLowerVolume", exec(ipc .. "volume-down"), locked_repeating)
bind("XF86AudioMute", exec(ipc .. "volume-mute"), locked)
bind("XF86AudioMicMute", exec(ipc .. "mic-mute"), locked)
bind("XF86MonBrightnessUp", exec(ipc .. "brightness-up"), locked_repeating)
bind("XF86MonBrightnessDown", exec(ipc .. "brightness-down"), locked_repeating)

------------------
---- Noctalia ----
------------------

bind(mainMod .. " + A", exec(ipc .. "panel-toggle launcher"))
bind(mainMod .. " + Period", exec(ipc .. "panel-toggle launcher /emo")) -- emoji picker
bind(mainMod .. " + SHIFT + A", exec(ipc .. "panel-toggle control-center"))
bind(mainMod .. " + N", exec(ipc .. "panel-toggle control-center notifications"))
bind("CTRL + ALT + C", exec(ipc .. "notification-clear-active"), locked)
bind(mainMod .. " + SHIFT + W", exec(ipc .. "panel-toggle wallpaper"))
bind(mainMod .. " + Comma", exec(ipc .. "settings-toggle"))
bind("ALT + Tab", exec(ipc .. "window-switcher hold"))
bind("ALT + SHIFT + Tab", exec(ipc .. "window-switcher hold reverse"))
