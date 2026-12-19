hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.env("TERMINAL", "kitty")
hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia")
end)

hl.config({
	input = {
		kb_layout = "us,mm",
		kb_options = "grp:win_space_toggle",
		follow_mouse = 1,
		touchpad = { natural_scroll = false },
		sensitivity = 0,
	},
	binds = { scroll_event_delay = 150 },
	general = {
		gaps_in = 4,
		gaps_out = 4,
		border_size = 3,
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		layout = "master",
		allow_tearing = false,
	},
	decoration = {
		rounding = 6,
		blur = { enabled = true, size = 3, passes = 1 },
		shadow = { enabled = false, range = 4, render_power = 3, color = "rgba(1a1a1acc)" },
	},
	animations = { enabled = true },
	dwindle = { preserve_split = true },
	master = { special_scale_factor = 0.9, mfact = 0.625 },
	misc = { force_default_wallpaper = 0 },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.8 }, { 0.1, 1.0 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "default" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.window_rule({
	name = "google-meet-sharing",
	match = { title = [[^meet\.google\.com is sharing your screen\.$]] },
	opacity = "0.0 override 0.0 override",
	no_focus = true,
	border_size = 3,
})

hl.workspace_rule({ workspace = "special:note", gaps_in = 0, gaps_out = 0 })
hl.on("workspace.created", function(workspace)
	if workspace.addressable_name == "special:note" and workspace.is_empty then
		hl.exec_cmd(
			[[mkdir -p "$HOME/Notes" && exec kitty --directory "$HOME/Notes" -e "${EDITOR:-nvim}" .]],
			{ workspace = "special:note" }
		)
	end
end)

-- Applications and session
local dsp = hl.dsp
local window = dsp.window
hl.bind("SUPER + Return", dsp.exec_cmd("kitty"))
hl.bind("SUPER + T", dsp.exec_cmd("kitty"))
hl.bind("SUPER + E", dsp.exec_cmd("kitty -e yazi"))
hl.bind("SUPER + SHIFT + Q", window.close())
hl.bind("SUPER + SHIFT + X", dsp.exit())
hl.bind("SUPER + P", dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind("SUPER + M", window.fullscreen({ mode = "maximized" }))
hl.bind("SUPER + F", window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + SHIFT + Delete", dsp.exec_cmd("noctalia msg session lock"))
hl.bind("Print", dsp.exec_cmd("noctalia msg screenshot-fullscreen"))
hl.bind("SUPER + Print", dsp.exec_cmd("noctalia msg screenshot-region"))

-- Windows and monitors
hl.bind("SUPER + H", window.cycle_next({ next = false }))
hl.bind("SUPER + L", window.cycle_next())
hl.bind("SUPER + Tab", window.cycle_next())
hl.bind("SUPER + SHIFT + Tab", dsp.focus({ workspace = "previous_per_monitor" }))
for key, direction in pairs({ H = "left", L = "right" }) do
	hl.bind("SUPER + SHIFT + " .. key, window.move({ direction = direction }))
	hl.bind("SUPER + CTRL + " .. key, dsp.focus({ monitor = direction }))
	hl.bind("SUPER + ALT + " .. key, window.move({ monitor = direction }))
	hl.bind("SUPER + CTRL + SHIFT + " .. key, dsp.workspace.move({ monitor = direction }))
end

-- Workspaces and scratchpads
for key, workspace in pairs({ U = "r+1", I = "r-1", mouse_down = "r+1", mouse_up = "r-1" }) do
	hl.bind("SUPER + " .. key, dsp.focus({ workspace = workspace }))
	hl.bind("SUPER + CTRL + " .. key, window.move({ workspace = workspace }))
end
for i = 1, 9 do
	hl.bind("SUPER + " .. i, dsp.focus({ workspace = i }))
	hl.bind("SUPER + SHIFT + " .. i, window.move({ workspace = i }))
end
for key, name in pairs({ S = "magic", A = "terminal", N = "note" }) do
	hl.bind("SUPER + " .. key, dsp.workspace.toggle_special(name))
	hl.bind("SUPER + SHIFT + " .. key, window.move({ workspace = "special:" .. name }))
end

-- Mouse
for _, direction in ipairs({ "left", "right" }) do
	local scroll = direction == "left" and "mouse_up" or "mouse_down"
	hl.bind("SUPER + mouse_" .. direction, dsp.focus({ direction = direction }))
	hl.bind("SUPER + CTRL + mouse_" .. direction, window.move({ direction = direction }))
	hl.bind("SUPER + SHIFT + " .. scroll, dsp.focus({ direction = direction }))
	hl.bind("SUPER + CTRL + SHIFT + " .. scroll, window.move({ direction = direction }))
end
hl.bind("SUPER + mouse:272", window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", window.resize(), { mouse = true })

-- Hardware keys
local repeatable = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", dsp.exec_cmd("noctalia msg volume-up"), repeatable)
hl.bind("XF86AudioLowerVolume", dsp.exec_cmd("noctalia msg volume-down"), repeatable)
hl.bind("XF86MonBrightnessUp", dsp.exec_cmd("noctalia msg brightness-up"), repeatable)
hl.bind("XF86MonBrightnessDown", dsp.exec_cmd("noctalia msg brightness-down"), repeatable)
hl.bind("XF86AudioMute", dsp.exec_cmd("noctalia msg volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute", dsp.exec_cmd("noctalia msg mic-mute"), { locked = true })
