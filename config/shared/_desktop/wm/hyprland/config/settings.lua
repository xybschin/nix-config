local C = require("colors")
local A = require("appearance")

hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 2,
		border_size = 1,
		col = {
			active_border = "#404040",
			inactive_border = "#1e1e1e",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},
	decoration = {
		rounding = A.border_radius,
		rounding_power = 4.0,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		dim_inactive = true,
		dim_strength = 0.2,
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
		shadow = { enabled = true },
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
