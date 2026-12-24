--!nocheck
-- The sounds of Film.luau at the same seconds: lune run audio/studio/score heard (loaded by audio/studio/score.luau).
return function(JOBS: any, studio: any)
	local POWERS = {
		"bolt",
		"updraft",
		"copy",
		"comet",
		"bubble",
		"float",
		"blackhole",
		"slam",
		"lasso",
		"cloud",
		"bloom",
		"echo",
	}
	function JOBS.heard()
		local room = studio()
		local sound = room.Sound()
		for _, power in POWERS do
			room.Mark(power)
			sound:Play("ring.ready", { power = power })
			room.Run(0.5)
			sound:Play("clash", { body = 1, other = 2, line = "staticat", loser = "budling" })
			sound:Play("ring.power", { power = power, body = 1 })
			room.Run(1.3)
		end
		for _, many in { 1, 3, 8 } do
			room.Mark("light " .. many)
			sound:Play("light.pour", { count = many, over = 0.75 })
			room.Run(math.floor(math.round((1.5 + 0.11 * many) * 30) / 3) / 10) -- as many pictures as Film.luau takes
		end
		room.Write("heard")
	end
end
