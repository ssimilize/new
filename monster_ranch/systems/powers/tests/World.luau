-- A flat land with things where a spec wants them, and players who stand where it puts them. Used by the specs here and by leap.
--   local w = World.new(t, { things = { { "t_toon_1", "toon/lantern", x, z, natural } } })
--   local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0, stuff = "ink" })   stuff left out = none, so that a spec sees one cast for one tap
local World = {}
World.__index = World

function World.new(t, options)
	local self = setmetatable(
		{ things = {}, riders = {}, casts = {}, met = {}, coat = "clear", remembered = {}, t = t },
		World
	)
	for _, row in options.things or {} do
		local thing =
			{ key = row[1], recipe = row[2], x = row[3], z = row[4], natural = row[5] or 0, land = "toon" }
		table.insert(self.things, thing)
	end
	local Lands = t.Content("Lands")
	local Land = {}
	function Land.Things(_, x, z, reach)
		local list = {}
		for _, row in self.things do
			if (row.x - x) ^ 2 + (row.z - z) ^ 2 <= reach * reach then
				table.insert(list, row)
			end
		end
		return list
	end
	function Land.Weather()
		return self.coat
	end
	function Land.WeatherAt()
		return self.coat
	end
	function Land.SetWeather(_, _, coat, seconds)
		self.coat, self.coatSeconds = coat, seconds
	end
	function Land.At(_, x, z)
		return Lands.at(x, z)
	end
	function Land.Height()
		return 0
	end
	function Land.Floor()
		return 5
	end
	function Land.Slope()
		return 0
	end
	function Land.Spots(_, land, kind)
		if kind ~= "seesaw" then
			return {}
		elseif land == "toon" then
			return { { seam = "fluff_toon", to = "fluff", x = 28, z = -600, r = 25 } }
		end
		return {}
	end
	local Mount = { given = {}, puts = {} }
	function Mount.Where(_, player)
		return self.riders[player]
	end
	function Mount.Lead(_, player)
		return self.riders[player] and "m_" .. player.UserId .. "_1"
	end
	function Mount.Stuff(_, player)
		return self.riders[player].stuff or "none"
	end
	function Mount.Busy(_, player)
		return self.riders[player] and self.riders[player].busy
	end
	function Mount.Near(_, player, x, z, reach)
		local at = self.riders[player]
		return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
	end
	function Mount.Behind(_, player)
		return self.riders[player].behind
	end
	function Mount.Take(_, player, why)
		if self.riders[player].busy then
			return false
		end
		self.riders[player].busy = why
		return true
	end
	function Mount.Give(_, player, why)
		assert(self.riders[player].busy == why, "given back by somebody else")
		self.riders[player].busy = nil
	end
	function Mount.Put(_, player, x, y, z, why)
		local at = self.riders[player]
		at.x, at.y, at.z = x, y, z
		table.insert(Mount.puts, { x = x, y = y, z = z, why = why })
	end
	local Friends = {}
	function Friends.Of(_, key)
		local user, id = string.match(key, "^m_(%d+)_(%d+)$")
		return tonumber(user), "m" .. id
	end
	function Friends.Get(_, player)
		return { line = self.riders[player].line }
	end
	function Friends.Remember(_, player, kind)
		self.remembered[kind] = player
		return 1
	end
	self.h = t.TestKernel.new({
		systems = options.systems or { "big", "powers" },
		startTime = options.startTime,
		stubs = { Land = Land, Mount = Mount, Friends = Friends, Bag = options.Bag, Clouds = options.Clouds },
	})
	self.Big, self.Mount = self.h:System("Big"), Mount
	self.Big:RegisterKind("t", {
		Look = function(key)
			for _, row in self.things do
				if row.key == key then
					return { natural = row.natural, cap = 3, owner = false, may = true, x = row.x, z = row.z }
				end
			end
			return nil
		end,
	})
	self.Big:RegisterKind("m", {
		Look = function(key)
			for player, rider in self.riders do
				if key == "m_" .. player.UserId .. "_1" then
					return { natural = rider.size, cap = 3, owner = false, may = true }
				end
			end
			return nil
		end,
	})
	local bus = self.h.kernel.Bus
	if self.h.kernel:SystemState("Powers") == "ready" then
		bus:Subscribe("Powers.Cast", function(_, cast)
			table.insert(self.casts, cast)
		end)
		bus:Subscribe("Powers.Met", function(_, met)
			table.insert(self.met, met)
		end)
	end
	return self
end

function World:Join(rider)
	local player = self.h:Join()
	self.riders[player] = rider
	return player
end

function World:Cast(player, x, z, key)
	return self.h:Call(player, "Powers.Cast", { x = x, z = z, key = key })
end

-- What the casts so far were: "bolt0 updraft3 ..."
function World:Said(): string
	local list = {}
	for i, cast in self.casts do
		list[i] = cast.power .. cast.size
	end
	return table.concat(list, " ")
end

return World
