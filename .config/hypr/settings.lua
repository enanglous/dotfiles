local vars = require("vars")
local c = vars.colours

local activeBorder = "rgba(" .. c.primary .. "e6)"
local inactiveBorder = "rgba(" .. c.onSurfaceVariant .. "11)"

-------------
---- Env ----
-------------

-- Themes
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("XCURSOR_THEME", vars.cursorTheme)
hl.env("XCURSOR_SIZE", vars.cursorSize)

-- Toolkit backends
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland,x11,windows")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Make GTK, Chromium and Electron apps ask the desktop portal for file dialogs
-- (the portal is set to Luciole in ~/.config/xdg-desktop-portal/hyprland-portals.conf)
hl.env("GTK_USE_PORTAL", "1")
hl.env("GDK_DEBUG", "portals")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Others
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

------------------
---- Hardware ----
------------------

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.device({
	name = "semico-usb-keyboard",
	kb_layout = "uk",
})

----------------
---- Config ----
----------------

hl.config({
	general = {
		layout = "dwindle",
		allow_tearing = false,

		gaps_workspaces = vars.workspaceGaps,
		gaps_in = vars.windowGapsIn,
		gaps_out = vars.windowGapsOut,
		border_size = vars.windowBorderSize,

		col = {
			active_border = activeBorder,
			inactive_border = inactiveBorder,
		},

		snap = {
			enabled = true,
		},
	},

	dwindle = {
		preserve_split = true,
		smart_split = false,
		smart_resizing = true,
	},

	scrolling = {
		fullscreen_on_one_column = true,
		focus_fit_method = 1,
		direction = "right",
		column_width = 0.75,
		follow_focus = true,
		follow_min_visible = 0.25,
		explicit_column_widths = "0.35, 0.5, 0.65, 1.0",
	},

	input = {
		kb_layout = "us",
		kb_options = "caps:escape_shifted_capslock",
		numlock_by_default = false,
		repeat_delay = 250,
		repeat_rate = 60,
		sensitivity = 0.7,
		follow_mouse = 1,
		focus_on_close = 1,

		touchpad = {
			natural_scroll = true,
			disable_while_typing = vars.touchpadDisableTyping,
			scroll_factor = vars.touchpadScrollFactor,
		},
	},

	binds = {
		scroll_event_delay = 0,
	},

	cursor = {
		hotspot_padding = 1,
	},

	decoration = {
		rounding = vars.windowRounding,
		rounding_power = vars.windowRoundingPower,

		blur = {
			enabled = vars.blurEnabled,
			xray = vars.blurXray,
			special = vars.blurSpecialWs,
			ignore_opacity = true,
			new_optimizations = true,
			popups = vars.blurPopups,
			input_methods = vars.blurInputMethods,
			size = vars.blurSize,
			passes = vars.blurPasses,
		},

		shadow = {
			enabled = vars.shadowEnabled,
			range = vars.shadowRange,
			render_power = vars.shadowRenderPower,
			color = "rgba(" .. c.inversePrimary .. "10)",
		},
	},

	group = {
		col = {
			border_active = activeBorder,
			border_inactive = inactiveBorder,
			border_locked_active = activeBorder,
			border_locked_inactive = inactiveBorder,
		},
		groupbar = {
			font_family = "JetBrains Mono NF",
			font_size = 15,
			gradients = true,
			gradient_round_only_edges = false,
			gradient_rounding = 5,
			height = 25,
			indicator_height = 0,
			gaps_in = 3,
			gaps_out = 3,
			text_color = "rgb(" .. c.onPrimary .. ")",
			col = {
				active = "rgba(" .. c.primary .. "d4)",
				inactive = "rgba(" .. c.outline .. "d4)",
				locked_active = "rgba(" .. c.primary .. "d4)",
				locked_inactive = "rgba(" .. c.secondary .. "d4)",
			},
		},
	},

	misc = {
		animate_manual_resizes = false,
		animate_mouse_windowdragging = false,

		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		force_default_wallpaper = 0,

		on_focus_under_fullscreen = 2,
		allow_session_lock_restore = true,
		middle_click_paste = false,
		focus_on_activate = true,
		session_lock_xray = true,

		mouse_move_enables_dpms = true,
		key_press_enables_dpms = true,

		background_color = "rgb(" .. c.surfaceContainer .. ")",
	},

	debug = {
		error_position = 1,
	},

	gestures = {
		workspace_swipe_distance = 700,
		workspace_swipe_cancel_ratio = 0.15,
		workspace_swipe_min_speed_to_force = 5,
		workspace_swipe_direction_lock = true,
		workspace_swipe_direction_lock_threshold = 10,
		workspace_swipe_create_new = true,
	},

	animations = {
		enabled = true,
	},
})

------------------
---- Gestures ----
------------------
-- Three-finger gestures are left to fusuma (see autostart.lua)

hl.gesture({ fingers = vars.workspaceSwipeFingers, direction = "horizontal", action = "workspace" })
hl.gesture({
	fingers = vars.gestureFingersMore,
	direction = "down",
	action = function()
		hl.exec_cmd(vars.sleepCmd)
	end,
})

--------------------
---- Animations ----
--------------------

hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })

hl.animation({ leaf = "layersIn", enabled = true, speed = 5, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 4, bezier = "emphasizedAccel", style = "slide" })

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })

hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeDpms", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadePopups", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadePopupsIn", enabled = true, speed = 2.5, bezier = "md3_decel" })
hl.animation({ leaf = "fadePopupsOut", enabled = true, speed = 2.5, bezier = "md3_decel" })

hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.5, bezier = "easeOutExpo", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })

hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
