-- What is worn on the back: seen whole, from the head to the knees. The widest wings, the longest tails, capes, packs.
local SHOWN = {
	["wings/cottonweather"] = true,
	["wings/firstfrost"] = true,
	["wings/thousandwishes"] = true,
	["wings/northernlights"] = true,
	["wings/seraph"] = true,
	["wings/starfeather"] = true,
	["wings/sleepyking"] = true,
	["tail/dragontail"] = true,
	["tail/comettail"] = true,
	["tail/koitail"] = true,
	["cape/laststand"] = true,
	["cape/nightlining"] = true,
	["pack/woodsword"] = true,
	["pack/softplates"] = true,
}

return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local play = require(shared.Gallery)(s, { page = "back", slow = true })
	local Rows = play.c:require(shared.Rows)
	s:Step(1.6)
	local hero = play.own.Room.Hero
	function hero:Look(look) -- made at once, not a slice in every frame
		getmetatable(self).__index.Look(self, look, true)
	end
	local function put(path)
		local before = hero._template
		play.c.world:Run(function()
			play.own.State:Put(path)
		end)
		for _ = 1, 60 do -- a new hero is made in the background
			s:Step(0.1)
			if hero._template ~= before then
				break
			end
		end
	end
	for _, slot in { "wings", "tail", "cape", "pack" } do
		play.click("Slot_" .. slot, 0.3)
		local last
		for _, row in Rows.Slot[slot] do
			if not SHOWN[row.path] then
				continue
			end
			put(row.path)
			s:Step(0.8)
			s:Shot(row.path)
			last = row.path
		end
		put(last)
	end
end
