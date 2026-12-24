-- The fashion show: a picture out of every cut.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Look = require(shared.Look)
	local play = require(shared.Gallery)(s, {
		page = "outfit",
		save = function(server, player, save)
			local look = Look.first(2)
			look.wear.wings, look.wear.dance = "starfeather", "starshuffle"
			for slot, id in look.wear do
				server:System("HeroStudio"):Give(player, slot .. "/" .. id, "test")
			end
			save.looks[1] = Look.code(look)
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
