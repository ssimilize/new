-- The photo studio: its table, and the frames.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Gallery = require(shared.Gallery)
	local play = Gallery(s, {
		page = "outfit",
		save = function(server, player, save)
			server:Section(player, "Worlds").open = 9
			Gallery.wear(server, player, save, {
				set = "moonwitch",
				first = 3,
				more = { hand = "camera", friend = "tome" },
			})
		end,
	})
	play.wait(0.6)
	local c = play.c
	local function press(name, seconds)
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(seconds or 0.5)
	end
	press("Shoot", 1.6)
	press("Pose_showoff", 1.4)
	s:Shot("table")
	press("Pose_buddy", 1.4)
	press("Tray_face")
	press("Face_wink", 0.4)
	press("Tray_sky")
	press("Sky_9", 5)
	press("Tray_frame")
	press("Frame_instant", 0.4)
	press("Tray_frame", 0.8)
	s:Shot("instant")
	press("Tray_frame")
	press("Near")
	press("Frame_cover", 0.4)
	press("Tray_frame", 1)
	s:Shot("cover")
	press("Tray_sky")
	press("Gulp")
	press("Sky_4", 5)
	press("Tray_frame")
	press("Frame_card", 0.4)
	press("Tray_frame", 1)
	s:Shot("card")
end
