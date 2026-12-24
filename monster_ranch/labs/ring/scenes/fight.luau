-- A whole fight, played by somebody who reads the body right four times out of five. For the film: --gif / --video.
return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	local Rules = s.kernel:Get("RingLab").Rules
	local game = Ring.Open({ mine = "staticat", wild = "gravitoad", seed = 11 })
	repeat
		s:Step(0.2)
	until Ring.Ready()
	local n = 0
	Ring.Fight({
		seed = 11,
		brain = function(fight)
			n += 1
			local best, tie, any
			for _, size in Rules.choices(fight.rules, "me") do
				local won = Rules.winner(size, fight.wild)
				best = if won == 1 then size else best
				tie = if won == 0 then size else tie
				any = any or size
			end
			return if n % 5 == 3 then any else best or tie or any, 0.55 + 0.12 * (n % 3)
		end,
	})
	local t = 0
	while t < 34 do
		s:Step(1 / 15)
		t += 1 / 15
		s:Shot(string.format("%.1f", t))
		if game.phase == "over" and game.t > 2.4 then
			break
		end
	end
end
