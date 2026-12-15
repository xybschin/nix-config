-- Our own focus dispatches fire compositor focus events (workspace switch, fullscreen takeover); they are not user input.

-- XKB keycodes (libinput + 8): Super_L 133, Super_R 134.
local KEY_SUPER_L = 133
local KEY_SUPER_R = 134

local gesture = nil
local in_flight = false
-- Set for a moment after a dispatch, to swallow focus events that arrive late.
local settling = false
local generation = 0
local target_address = nil

local function candidates()
	local windows = {}
	for _, w in ipairs(hl.get_windows()) do
		if w.mapped and not w.hidden and not (w.workspace and w.workspace.special) then
			table.insert(windows, w)
		end
	end
	table.sort(windows, function(a, b)
		-- -1 (not in history) sorts last.
		local ha, hb = a.focus_history_id, b.focus_history_id
		if ha < 0 then
			ha = math.huge
		end
		if hb < 0 then
			hb = math.huge
		end
		if ha == hb then
			return a.address < b.address
		end
		return ha < hb
	end)
	return windows
end

local function open_gesture()
	local order = {}
	for _, w in ipairs(candidates()) do
		table.insert(order, w.address)
	end
	local index = 0
	local active = hl.get_active_window()
	if active then
		for i, address in ipairs(order) do
			if address == active.address then
				index = i
				break
			end
		end
	end
	gesture = { order = order, index = index }
end

local function step(delta)
	if not gesture then
		open_gesture()
	end

	local order = gesture.order
	local count = #order
	if count == 0 then
		gesture = nil
		return
	end

	gesture.index = ((gesture.index + delta - 1) % count) + 1
	local target = hl.get_window("address:" .. order[gesture.index])
	if not target then
		gesture = nil
		return
	end

	in_flight = true
	target_address = target.address
	hl.dispatch(hl.dsp.focus({ window = target }))
	in_flight = false

	settling = true
	generation = generation + 1
	local mine = generation
	hl.timer(function()
		if mine == generation then
			settling = false
		end
	end, { timeout = 250, type = "oneshot" })

	-- The compositor may focus another window (e.g. fullscreen); follow it.
	local active = hl.get_active_window()
	if active and active.address ~= target.address then
		for i, address in ipairs(order) do
			if address == active.address then
				gesture.index = i
				break
			end
		end
	end
end

hl.on("input.keyboard.key", function(keycode, timestamp, state)
	if state == 0 and (keycode == KEY_SUPER_L or keycode == KEY_SUPER_R) then
		gesture = nil
	end
end)

hl.on("window.active", function(w)
	if in_flight or settling then
		return
	end
	if target_address and w and w.address == target_address then
		target_address = nil
		return
	end
	gesture = nil
end)

hl.on("window.close", function(w)
	if not gesture then
		return
	end
	for i, address in ipairs(gesture.order) do
		if address == w.address then
			table.remove(gesture.order, i)
			if gesture.index > i then
				gesture.index = gesture.index - 1
			end
			break
		end
	end
end)

hl.bind("SUPER + Tab", function()
	step(1)
end)

hl.bind("SUPER + SHIFT + Tab", function()
	step(-1)
end)
