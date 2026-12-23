-- What together shows on the glass: the call, the four ears of the screen, a neighbour's ranch with its box of stickers.
return function(s)
	local QUARTER = 1798891200
	local c, h, players = require(game:GetService("ReplicatedStorage").Systems.Together.Cast)(s, QUARTER + 60)
	local names = { "Mia", "Ben", "Noor", "Yuki", "Tom" }
	local state = h.kernel.State
	local function press(name)
		for _, button in c:Buttons() do
			if button.Name == name then
				c:Click(button)
				return
			end
		end
		error("no button " .. name)
	end
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Together.Rules)
	local week = Rules.week(QUARTER)
	local mine = h:Section(players[1], "Together")
	mine.week = { n = week, points = 148, share = 0.78, medal = 2, tries = 3, way = "" }
	mine.hearts = 3
	state:Dirty(players[1], { "profile", "Together", "week" })
	state:Dirty(players[1], { "profile", "Together", "hearts" })
	local friends = h:Session(players[1], "Together").friends
	for index, name in names do
		friends["u" .. index] = {
			user = index,
			name = name,
			best = 300 * index,
			week = week,
			points = 100 + 23 * index,
			way = "",
		}
	end
	state:Dirty(players[1], { "session", "Together", "friends" })
	local lines, global =
		{ "budling", "pebblet", "bubblin", "mochibun", "drizzlet" }, state:GlobalRoot("Together")
	local riders, wall = {}, {}
	for index, name in names do
		riders[index] =
			{ user = index, name = name, line = lines[index], kg = 700 * index, metres = 400, run = 9 }
		wall[index] = { user = index, name = name, value = 88 - 9 * index }
	end
	global.photo, global.wall = { at = QUARTER, riders = riders }, wall
	state:DirtyGlobal({ "Together", "photo" })
	state:DirtyGlobal({ "Together", "wall" })
	s:Step(1)
	press("Together")
	s:Step(1.2)
	s:Shot("course")
	press("Tab_great")
	s:Step(0.6)
	s:Shot("great launch")
	press("Tab_ranches")
	s:Step(0.6)
	s:Shot("neighbours")
	press("Tab_hearts")
	s:Step(0.6)
	s:Shot("hearts")
end
