hl.bind("SUPER + g", hl.dsp.focus({ workspace = tostring(GAMING_WORKSPACE) }))

local function range(a, b)
	local t = {}
	for i = a, b do
		t[#t + 1] = i
	end
	return t
end

local function ws(output, list)
	for _, w in ipairs(list) do
		local rule = { workspace = tostring(w), monitor = output }
		if w == GAMING_WORKSPACE then
			rule.gaps_in, rule.gaps_out = 0, 0
		end
		hl.workspace_rule(rule)
	end
end

local function mon(output, mode, position)
	hl.monitor({ output = output, mode = mode, position = position, scale = 1 })
end

local function off(output)
	hl.monitor({ output = output, disabled = true })
end

local profiles = {
	dual = function()
		mon("DP-2", "2560x1440@120", "0x0")
		mon("HDMI-A-1", "2560x1440@120", "2560x0")
		ws("DP-2", { 1, 3, 5, 7, 9, 10 })
		ws("HDMI-A-1", { 2, 4, 6, 8 })
	end,
	left = function()
		mon("DP-2", "2560x1440@120", "0x0")
		off("HDMI-A-1")
		ws("DP-2", range(1, 10))
	end,
	right = function()
		mon("HDMI-A-1", "2560x1440@120", "0x0")
		off("DP-2")
		ws("HDMI-A-1", range(1, 10))
	end,
	ultrawide = function()
		mon("DP-2", "5120x1440@144", "0x0")
		off("HDMI-A-1")
		ws("DP-2", range(1, 10))
	end,
	single = function()
		mon("DP-2", "preferred", "0x0")
		mon("", "preferred", "auto-right")
		ws("DP-2", range(1, 10))
	end,
}

local state_dir = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
local name = "dual"
local f = io.open(state_dir .. "/hyprland-monitor-profile", "r")
if f then
	name = f:read("*line") or name
	f:close()
end

local apply = profiles[name] or profiles.dual
apply()
off("DP-3")

hl.on("hyprland.start", function()
	hl.exec_cmd("monitor-config")
end)
