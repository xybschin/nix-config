hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "1Password Quick Access",
	match = { class = "com.onepassword.OnePassword", float = true },
	center = true,
	stay_focused = true,
	pin = true,
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
	},
	no_focus = true,
})

hl.window_rule({
	name = "floating-pip",
	match = {
		class = "brave-browser",
		title = "Picture-in-picture",
	},
	float = true,
	pin = true,
})

hl.layer_rule({
	match = { namespace = "waybar" },
	blur = true,
	ignore_alpha = 0.5,
})

-- quickshell overlays draw full-screen surfaces with a mostly transparent
-- background. A high ignore_alpha makes Hyprland skip blurring those layers
-- entirely, so only ignore fully transparent pixels here.
--
-- swaync also matches: GTK4 advertises ext-background-effect-v1, so Hyprland
-- takes the blur region the client requests from CSS instead of the blur
-- flag. ignore_alpha still matters there because it drives the stencil that
-- clips the notification window's window-wide blur region down to the cards.
hl.layer_rule({
	match = { namespace = "^(koda-.*|swaync-.*)$" },
	blur = true,
	ignore_alpha = 0.05,
})
