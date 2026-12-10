local C = require("colors")

hl.config({
	general = {
		gaps_in = 1,
		gaps_out = 2,
		border_size = 1,
		col = {
			active_border = C.base04,
			inactive_border = C.base01,
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},
	decoration = {
		rounding = 0,
		rounding_power = 1.0,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		dim_special = 0.6,
		blur = {
			enabled = true,
			size = 8,
			passes = 3,
			vibrancy = 0.25,
			contrast = 1.0,
			noise = 0.005,
			special = true,
		},
		shadow = { enabled = false },
	},
	animations = { enabled = false },
	input = {
		kb_layout = "eu",
		follow_mouse = 2,
	},
	cursor = { no_warps = true },
	dwindle = {
		preserve_split = true,
		force_split = 2,
		split_width_multiplier = 1.5,
	},
	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
})
