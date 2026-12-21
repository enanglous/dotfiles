-- Helper functions shared by binds.lua and rules.lua
local M = {}

-- Workspace actions that respect groups of 10 (1-10, 11-20, ...).
-- range == "group" jumps between groups keeping the slot, otherwise stays in the current group.
function M.wsaction(action, range, i)
	return function()
		local activews = hl.get_active_workspace()
		if not activews then
			return
		end

		local id = activews.id
		if type(id) ~= "number" or id < 1 then
			id = 1 -- named workspaces have no numbered group
		end

		local slot = (id - 1) % 10 + 1
		local z = range == "group" and ((i - 1) * 10 + slot) or (math.floor((id - 1) / 10) * 10 + i)

		if action == "move" then
			return hl.dispatch(hl.dsp.window.move({ workspace = z }))
		elseif action == "move_silent" then
			return hl.dispatch(hl.dsp.window.move({ workspace = z, follow = false }))
		else
			return hl.dispatch(hl.dsp.focus({ workspace = z }))
		end
	end
end

-- Size as a percentage of the active monitor
function M.resize_by_screen(x, y)
	local screen = hl.get_active_monitor()
	if screen and type(screen.width) == "number" and type(screen.height) == "number" then
		if not (x == 0 and y == 0) then
			local w = (x and x > 0) and math.floor(screen.width * x / 100) or screen.width
			local h = (y and y > 0) and math.floor(screen.height * y / 100) or screen.height
			return { x = w, y = h, relative = false }
		end
	end
end

-- Grow/shrink the active window by a percentage of its own size
function M.resize_active_window(x, y)
	return function()
		local win = hl.get_active_window()
		if win and win.size then
			local w = win.size.x * (x / 100)
			local h = win.size.y * (y / 100)
			hl.dispatch(hl.dsp.window.resize({ x = w, y = h, relative = true }))
		end
	end
end

-- If val_fn(window) matches: run actions, then size the window to a % of the screen
function M.resizer(window, val_fn, x_percent, y_percent, actions)
	if window and val_fn(window) then
		local disp = (type(actions) == "table") and actions or { actions }
		for _, x in ipairs(disp) do
			hl.dispatch(x)
		end

		local sz = M.resize_by_screen(x_percent, y_percent)
		if sz then
			sz.window = window
			hl.dispatch(hl.dsp.window.resize(sz))
		end
	end
end

-- Dispatchers that shrink a window into the bottom-right corner (picture-in-picture)
function M.pip_actions(win)
	local screen = hl.get_active_monitor()

	if screen and screen.width and screen.height and win and win.size then
		local monitor_height = screen.height / screen.scale
		local monitor_width = screen.width / screen.scale

		local scale_factor = (monitor_height / 4) / win.size.y
		local x_resize = math.floor(math.max(200, win.size.x * scale_factor))
		local y_resize = math.floor(math.max(150, win.size.y * scale_factor))

		local offset = math.min(monitor_width, monitor_height) * 0.03
		local move_x = math.floor(screen.x + monitor_width - x_resize - offset)
		local move_y = math.floor(screen.y + monitor_height - y_resize - offset)

		return {
			hl.dsp.window.resize({ x = x_resize, y = y_resize, window = win }),
			hl.dsp.window.move({ x = move_x, y = move_y, relative = false, window = win }),
			hl.dsp.window.set_prop({ prop = "keep_aspect_ratio", value = "true", window = win }),
		}
	end
end

-- Toggle the special workspace; if another special workspace is open, close that one instead
function M.toggle_special()
	local active = hl.get_active_special_workspace()
	local target = active and active.name:gsub("^special:", "") or "special"
	hl.dispatch(hl.dsp.workspace.toggle_special(target))
end

-- Toggle a named special workspace, starting `command` in it if no window of `class` exists
function M.toggle_app_ws(name, class, command)
	return function()
		local running = false
		for _, win in ipairs(hl.get_windows() or {}) do
			if win.class == class then
				running = true
				break
			end
		end
		if not running then
			hl.dispatch(hl.dsp.exec_cmd(command, { workspace = "special:" .. name }))
		end
		hl.dispatch(hl.dsp.workspace.toggle_special(name))
	end
end

return M
