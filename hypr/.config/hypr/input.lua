-- ~/.config/hypr/input.lua
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
	input = {
		kb_layout = "us",
		kb_options = "caps:escape",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = true,
			tap_to_click = true,
			disable_while_typing = true,
			scroll_factor = 0.5,
		},
	},
	cursor = {
		hide_on_key_press = false,
	},
})

-- Per-device override, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/
hl.device({
	name = "bt4.0-mouse",
	sensitivity = -0.3,
	scroll_factor = 1,
})
