local vars = require("vars")
local lib = require("lib")

-- Tags an array of window matches. If `field` is given, matches should be an
-- array of strings. Otherwise, it should be an array of tables.
local function tagged_rule(tag, matches, field)
	for _, match in ipairs(matches) do
		if field then
			match = { [field] = match }
		end
		hl.window_rule({ match = match, tag = "+" .. tag })
	end
end

local function create_tag(tag, rules)
	local rule = { match = { tag = tag } }
	for k, v in pairs(rules) do
		rule[k] = v
	end
	hl.window_rule(rule)
end

----------------------
---- Window rules ----
----------------------

-- Noctalia Settings
hl.window_rule({
	match = { class = "dev.noctalia.Noctalia" },
	float = true,
	size = "monitor_w*0.5625 monitor_h*0.85",
})

-- Apply default opacity to all windows except fullscreen
hl.window_rule({ match = { fullscreen = false }, opacity = vars.windowOpacity .. " override" })

-- Center all floating windows except xwayland windows (xwayland popups count as windows)
hl.window_rule({ match = { float = true, xwayland = false }, center = true })

-- Picture in picture (final move and resize done by the listeners at the bottom)
hl.window_rule({
	match = { title = "Picture(-| )in(-| )[Pp]icture" },
	move = "(monitor_w*0.98-window_w) (monitor_h*0.97-window_h)",
	pin = true,
	float = true,
	keep_aspect_ratio = true,
})

-- AnimaTux desktop pet
hl.window_rule({
	match = { title = "^(AnimaTux)$" },
	size = "465 465",
	float = true,
	no_blur = true,
	border_size = 0,
	no_shadow = true,
	pin = true,
	keep_aspect_ratio = true,
	no_follow_mouse = 1,
	move = { "monitor_w-window_w-20", "monitor_h-window_h-190" },
})

-- Ueberzugpp
hl.window_rule({ match = { class = "ueberzugpp_.*" }, float = true, no_initial_focus = true })

-- Autodesk Fusion 360
hl.window_rule({ match = { class = "fusion360.exe", title = "Fusion360|(Marking Menu)" }, no_blur = true })

----------------------
---- Tagged rules ----
----------------------

-- Opaque apps
tagged_rule("opaque", {
	"foot", -- Terminal
	"equibop", -- Discord client
	"feh|imv|swappy", -- Image viewers
	"krita|gimp|inkscape|darktable", -- Image editors
	"resolve|kdenlive|shotcut", -- Video editors
	"blender|godot", -- 3D editors
}, "class")

-- Floating apps
tagged_rule("float", {
	"guifetch", -- System info
	"yad|zenity", -- Dialogs
	"wev", -- Input detector
	"org.gnome.FileRoller|file-roller", -- Archive manager
	"com.github.GradienceTeam.Gradience", -- GTK themer
	"feh|imv|swappy", -- Image viewers
}, "class")
tagged_rule("float", {
	"File (Operation|Upload)( Progress)?", -- File manager operation progress
	".* Properties", -- File properties
	'Rename ".*"', -- File renaming
}, "title")
tagged_rule("float", {
	{ class = "steam", title = "Friends List" },
	{ class = "com-atlauncher-App", title = "ATLauncher Console" },
	{ class = "PandoraLauncher", title = "Minecraft Game Output" },
})

-- Floating apps that keep the size they were last given
hl.window_rule({
	match = {
		class = "^(Bitwarden|fdm|blueman-manager|Friends List|localsend|com/korcankaraokcu/PINCE.github.python3|xdg-desktop-portal-gtk)$",
	},
	persistent_size = true,
	tag = "+float",
})

-- Sized floaters
-- 60% x 70%
tagged_rule("float_60_70", {
	"(Select|Open)( a)? (File|Folder)(s)?", -- File dialogs
	"Save As", -- Save dialogs
	"Library",
}, "title")
tagged_rule("float_60_70", {
	{ title = "(Save|Export) Image", class = "gimp" }, -- GIMP export/save
	{ title = "Blender File View", class = "blender" }, -- Blender file dialogs
})
tagged_rule("float_60_70", {
	"org.pulseaudio.pavucontrol|com.saivert.pwvucontrol", -- Audio control
	"yad-icon-browser", -- GTK icon browser
	"dev.noctalia.luciole-chooser", -- Luciole file picker (Open/Save dialogs)
}, "class")

-- 70% x 80%
tagged_rule("float_70_80", { "org.gnome.Settings" }, "class")

-- 50% x 60%
tagged_rule("float_50_60", {
	"nwg-look", -- GTK theme manager
	"system-config-printer", -- Printer config
}, "class")

-- Games
tagged_rule("game", {
	"steam_app_[0-9]+", -- Steam games
	"steam_app_default", -- Lutris games
	"gamescope", -- Gamescope
}, "class")

-- Xwayland popups
tagged_rule("xwl_popup", {
	{ xwayland = true, title = "win[0-9]+" },
	{ xwayland = true, title = "", class = "", initial_title = "", initial_class = "" },
	{ class = "steam", title = "" },
})

-- Apps with a home workspace
tagged_rule("system_monitor", { "btop" }, "class")
tagged_rule("music_player", {
	"feishin|Supersonic|Plexamp", -- Self hosted
	"Spotify", -- Spotify
	"^(spotifast)$",
	"Cider", -- Apple music
	"com.github.th-ch.youtube-music|com-maxrave-simpmusic-MainKt", -- YouTube music
}, "class")
tagged_rule("music_player", {
	"Spotify|Spotify Free", -- Spotify wayland has no class
}, "initial_title")
tagged_rule("communication_app", {
	"discord|equibop|vesktop", -- Discord clients
	"whatsapp", -- Whatsapp
}, "class")

-------------------------
---- Tag definitions ----
-------------------------
-- These have to come after all uses of window tagging.

create_tag("opaque", { opaque = true })
create_tag("float", { float = true })
create_tag("float_50_60", { float = true, size = "(monitor_w*0.5) (monitor_h*0.6)", center = true })
create_tag("float_60_70", { float = true, size = "(monitor_w*0.6) (monitor_h*0.7)", center = true })
create_tag("float_70_80", { float = true, size = "(monitor_w*0.7) (monitor_h*0.8)", center = true })
create_tag("game", { opaque = true, immediate = true, idle_inhibit = "always" })
create_tag("xwl_popup", {
	no_dim = true,
	no_shadow = true,
	no_blur = true,
	opaque = true,
	rounding = math.min(10, vars.windowRounding),
})
create_tag("system_monitor", { workspace = "special:sysmon" })
create_tag("music_player", { workspace = "10" })
create_tag("communication_app", { workspace = "7" })

-------------------------
---- Workspace rules ----
-------------------------

hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = vars.singleWindowGapsOut })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = vars.singleWindowGapsOut })

---------------------
---- Layer rules ----
---------------------

hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" }) -- Colour picker
hl.layer_rule({ match = { namespace = "logout_dialog" }, animation = "fade" }) -- wlogout
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" }) -- slurp
hl.layer_rule({ match = { namespace = "launcher" }, animation = "popin 80%", blur = true }) -- Fuzzel

--------------------------
---- Resize listeners ----
--------------------------
-- Sizes and places windows from Lua when they open or change title/class/tags,
-- because size rules alone don't apply reliably.

local function apply_resizer_rules(win)
	local match_str = function(pattern, field, exact)
		return function(w)
			return w[field] and string.find(w[field], pattern, 1, exact)
		end
	end
	local match_title = function(pattern, exact)
		return match_str(pattern, "title", exact)
	end
	local match_class = function(pattern, exact)
		return match_str(pattern, "class", exact)
	end
	local match_tag = function(tag)
		return function(w)
			for _, t in ipairs(w.tags) do
				if t == tag or t == tag .. "*" then
					return true
				end
			end
			return false
		end
	end

	local float_center = {
		hl.dsp.window.float({ action = "on", window = win }),
		hl.dsp.window.center({ window = win }),
	}

	-- Bitwarden
	lib.resizer(win, match_class("Bitwarden", true), 20, 54, float_center) -- Native app
	lib.resizer(
		win,
		match_title("^Extension: %(Bitwarden Password Manager%) %- Bitwarden", false),
		20,
		54,
		float_center
	) -- Firefox
	lib.resizer(win, match_class("nngceckbapebfimnlniiiahkandclblb", true), 20, 54, float_center) -- Chromium

	-- Picture in picture
	lib.resizer(win, match_title("^Picture[- ]in[- ][Pp]icture$", false), 0, 0, lib.pip_actions(win) or {})

	-- Sized floaters
	lib.resizer(win, match_tag("float_60_70"), 60, 70, float_center)
	lib.resizer(win, match_tag("float_70_80"), 70, 80, float_center)
	lib.resizer(win, match_tag("float_50_60"), 50, 60, float_center)
end

hl.on("window.class", apply_resizer_rules)
hl.on("window.title", apply_resizer_rules)
hl.on("window.open", apply_resizer_rules)

-- There is no event for tag changes alone, so remember each window's tags and compare
local lastTags = {}

local function tag_key(tags)
	local copy = {}
	for _, tag in ipairs(tags) do
		copy[#copy + 1] = tag:gsub("%*$", "")
	end
	table.sort(copy)
	return table.concat(copy, "\0")
end

hl.on("window.update_rules", function(win)
	local id = win.stable_id
	local key = tag_key(win.tags)
	if lastTags[id] == key then
		return
	end
	lastTags[id] = key
	apply_resizer_rules(win)
end)

hl.on("window.close", function(win)
	lastTags[win.stable_id] = nil
end)
