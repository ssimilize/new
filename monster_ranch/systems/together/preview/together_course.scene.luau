-- The course of the week: the flower goes down, throws, friends fly beside as ghosts, a name in the sky, the card at home.
return function(s)
	local QUARTER = 1798891200
	local Cast = require(game:GetService("ReplicatedStorage").Systems.Together.Cast)
	local c, h, players, parts = Cast(s, QUARTER + 60, { count = 1 })
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Together.Rules)
	local week = Rules.week(QUARTER)
	local friends = h:Session(players[1], "Together").friends
	for index, name in { "Mia", "Ben", "Noor" } do
		local places = {}
		for at = 0, 50 do
			places[at + 1] = { x = 8 * math.sin(at * 0.35 + index * 2), y = 4 * math.cos(at * 0.3 + index) }
		end
		friends["u" .. index] = {
			user = index,
			name = name,
			best = 130 + 20 * index,
			week = week,
			points = 100 + 23 * index,
			way = Rules.pack(places),
		}
	end
	h.kernel.State:Dirty(players[1], { "session", "Together", "friends" })
	s:Step(1)
	c.world:Run(function()
		c.kernel:Get("Together"):Fly()
	end)
	s:Step(0.6)
	for _ = 1, 40 do
		if parts.weekly.wait and parts.weekly.wait.state == "crouch" then
			break
		end
		s:Step(0.1)
	end
	s:Step(0.5)
	s:Shot("down she goes")
	s:Step(0.6)
	s:Shot("up")
	for index = 1, 7 do
		s:Step(if index < 3 then 0.8 else 2.4)
		s:Shot("climb " .. index)
	end
	for _ = 1, 60 do
		s:Step(0.5, 1 / 30)
		if parts.weekly.card and parts.weekly.cardSeen then
			break
		end
	end
	s:Step(1)
	s:Shot("the card")
end
