-- The fashion show: a picture out of every cut.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Gallery = require(shared.Gallery)
	local play = Gallery(s, {
		page = "outfit",
		save = function(server, player, save)
			Gallery.wear(
				server,
				player,
				save,
				{ set = "laurel", first = 2, more = { dance = "starshuffle" } }
			)
		end,
	})
	play.wait(0.6)
	local c = play.c
	c:Click(c.playerGui:FindFirstChild("Show", true))
	local room = play.own.Room
	local film = room.director
	for i, beat in { 1.6, 3.8, 6, 9.8, 14, 18, 22, 26, 31 } do
		for _ = 1, 400 do
			if film.beat >= beat then
				break
			end
			s:Step(1 / 24)
		end
		s:Shot("cut" .. i)
	end
end
