local mainMod = "SUPER"

-- Power controls
hl.bind(mainMod .. " + CTRL + p", hl.dsp.exec_cmd("qs ipc call powermenu toggle"))

-- Window/Session actions
hl.bind(mainMod .. " + q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mainMod .. " + f", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + t", hl.dsp.window.float({ action = "toggle" }))

-- Dwindle layout
hl.bind(mainMod .. " + o", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + p", hl.dsp.window.pseudo())

-- Screenshots
hl.bind(mainMod .. " + SHIFT + w", hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind(mainMod .. " + SHIFT + r", hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind(mainMod .. " + SHIFT + p", hl.dsp.exec_cmd("hyprpicker --autocopy"))

-- Application shortcuts
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("herdr-app"))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + r", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + e", hl.dsp.exec_cmd("nautilus"))
hl.bind("CTRL + SHIFT + Space", hl.dsp.exec_cmd("1password --quick-access"))

-- Move window focus with vim keys
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Swap windows with vim keys
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + SHIFT + c", hl.dsp.window.center())

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Mouse drags conflict with fullscreen games on the gaming workspace, so the
-- binds no-op while a window there is active (GAMING_WORKSPACE is nil off fenris).
local function on_gaming_workspace()
	local gaming = _G.GAMING_WORKSPACE
	if gaming == nil then
		return false
	end
	local w = hl.get_active_window()
	return w ~= nil and w.workspace ~= nil and w.workspace.id == gaming
end

hl.bind(mainMod .. " + mouse:272", function()
	if on_gaming_workspace() then
		return { ok = false }
	end
	hl.dispatch(hl.dsp.window.drag())
end, { mouse = true })
hl.bind(mainMod .. " + mouse:273", function()
	if on_gaming_workspace() then
		return { ok = false }
	end
	hl.dispatch(hl.dsp.window.resize())
end, { mouse = true })

-- Media controls
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+"),
	{ locked = true, repeating = true }
)

hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
	{ locked = true, repeating = true }
)

hl.bind("SHIFT + XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

hl.bind(
	"SHIFT + XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 2%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"SHIFT + XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 2%-"),
	{ locked = true, repeating = true }
)

-- Notifications
hl.bind(mainMod .. " + n", hl.dsp.exec_cmd("swaync-client -t -sw"), { locked = true })
hl.bind(mainMod .. " + SHIFT + n", hl.dsp.exec_cmd("swaync-client -d -sw"), { locked = true })
hl.bind(mainMod .. " + CTRL + n", hl.dsp.exec_cmd("swaync-client -C"), { locked = true })
