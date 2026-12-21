-- User variables. Everything the rest of the config reads lives here.
return {
	mainMod = "SUPER",

	-- Apps
	terminal = "kitty",
	browser = "zen-browser",
	editor = "nvim", -- terminal editor, opened inside `terminal`
	fileManager = "luciole",
	discord = "equibop",
	musicPlayer = "spicetify watch -s",
	audioSettings = "pwvucontrol",
	sleepCmd = "systemctl suspend",

	-- Folders
	recordingDir = "$HOME/Videos",

	-- Touchpad
	touchpadDisableTyping = true,
	touchpadScrollFactor = 0.3,
	workspaceSwipeFingers = 4,
	gestureFingersMore = 4,

	-- Blur
	blurEnabled = true,
	blurSpecialWs = false,
	blurPopups = true,
	blurInputMethods = true,
	blurSize = 8,
	blurPasses = 2,
	blurXray = false,

	-- Shadow
	shadowEnabled = true,
	shadowRange = 15,
	shadowRenderPower = 4,

	-- Gaps
	workspaceGaps = 10,
	windowGapsIn = 2,
	windowGapsOut = 5,
	singleWindowGapsOut = 5,

	-- Window styling
	windowOpacity = 0.95,
	windowRounding = 0,
	windowRoundingPower = 2,
	windowBorderSize = 1,

	-- Misc
	cursorTheme = "sweet-cursors",
	cursorSize = 24,

	-- Colours (hex, no #). Previously generated per wallpaper; now fixed.
	colours = {
		primary = "bdcca0",
		onPrimary = "283414",
		inversePrimary = "55633f",
		secondary = "c3c9b4",
		outline = "909286",
		onSurfaceVariant = "c6c8bb",
		surfaceContainer = "000000",
	},
}
