-------------------
---- AUTOSTART ----
-------------------

local startup_helium_count = 0

hl.on("window.open", function(w)
	if not w or not w.class then return end
	local cls = string.lower(tostring(w.class))

	-- Only route the first 2 Helium windows opened at startup
	if startup_helium_count < 2 and string.find(cls, "helium") then
		startup_helium_count = startup_helium_count + 1

		if startup_helium_count == 1 then
			-- 1st Helium window -> Workspace 2 (grouped with Ghostty), then focus Ghostty (tab 1)
			hl.dispatch(hl.dsp.window.move({ window = w, workspace = 2, follow = false }))
			hl.dispatch(hl.dsp.group.active({ index = 1 }))
		elseif startup_helium_count == 2 then
			-- 2nd Helium window -> Workspace 1
			hl.dispatch(hl.dsp.window.move({ window = w, workspace = 1, follow = false }))
		end
	end
end)

hl.on("hyprland.start", function()
	-- Launch Ghostty on Workspace 2 & two Helium windows in parallel (zero sleep delay!)
	hl.exec_cmd('ghostty -e sh -c "tmux attach || tmux"', { workspace = "2 silent" })
	hl.exec_cmd("helium-browser --new-window & sleep 0.3 && helium-browser --new-window")

	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("waybar")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("hyprlock")
	hl.exec_cmd("xrdb -merge ~/.Xresources")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("aw-server & aw-awatcher")
	-- Import environment variables into systemd and D-Bus
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

	-- Trigger the custom target to trick systemd into launching the graphical session
	hl.exec_cmd("systemctl --user start hyprland-session.target")
end)

hl.window_rule({
	match = { class = "^(discord)$" },
	workspace = "8",
})

hl.window_rule({
	match = { class = "^(tauonmb)$" },
	workspace = "4",
})

-- Ghostty + Helium on Workspace 2 automatically in Tab Mode
hl.window_rule({
	name = "workspace2_group",
	match = {
		class = ".*",
		workspace = "2",
	},
	group = "set always",
})
