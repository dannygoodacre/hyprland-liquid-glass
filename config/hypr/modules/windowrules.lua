--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})
suppressMaximizeRule:set_enabled(true)

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Quickshell glass: blur whatever sits behind the shell's translucent panels.
-- ignore_alpha keeps fully transparent areas (gaps around the floating bar,
-- the shade's margins) from being blurred too.
hl.layer_rule({
	name = "quickshell-glass",
	match = { namespace = "^quickshell-(bar|dock|shade|launcher|notification-popup|osd)$" },
	blur = true,
	ignore_alpha = 0.2,
})
