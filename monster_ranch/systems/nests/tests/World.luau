--[[
	A small open world for the specs of nests: the neighbours as they answer by their contracts, and the real nests in the middle.
	So these specs hold whatever the other lanes are building just now.

		local w = World.new(t, { p-options })       w.h (TestKernel)   w:Join() -> player
		w.at[player] = { x, z, r }   w.size[player] = 0..3   w.busy[player] = why   w.pool[player]   w.step[player]
		w.friends[player] = { m1 = row }   w.bag[player] = { ink = 40 }   w.out[player] = { { size, x, z } }
		w.joined = { { player, new } }   w.remembered = { { player, kind, id } }
]]

local World = {}
World.__index = World

local SITE = { id = "s1", x = -407, z = -552 }

local function memories(...)
	local set = {}
	for _, kind in { ... } do
		set[kind] = true
	end
	return set
end
World.memories = memories

function World.new(t, options)
	options = options or {}
	local w = setmetatable({
		at = {},
		size = {},
		busy = {},
		pool = {},
		step = {},
		friends = {},
		bag = {},
		out = {},
		joined = {},
		remembered = {},
		full = false, -- friends says no
		SITE = SITE,
		NEST = { x = SITE.x - 36, z = SITE.z - 36 },
	}, World)
	local function near(player, x, z, reach)
		local at = w.at[player]
		return at ~= nil and math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2) <= reach
	end
	local stubs = {
		Big = {
			Size = function(_, key)
				return w.size[key] or 1
			end,
			Pool = function(_, player)
				return w.pool[player] or 4
			end,
			May = function(_, player, _key, size)
				return size == 0 or ({ 1, 3, 8 })[size] <= (w.pool[player] or 4)
			end,
		},
		Friends = {
			Get = function(_, player, id)
				return (w.friends[player] or {})[id]
			end,
			Join = function(_, player, new)
				if w.full then
					return nil
				end
				table.insert(w.joined, { player = player, new = new })
				return "m" .. (90 + #w.joined)
			end,
			Remember = function(_, player, kind, id)
				table.insert(w.remembered, { player = player, kind = kind, id = id })
				return 1
			end,
			Out = function(_, player)
				return w.out[player] or {}
			end,
		},
		Home = {
			Site = function(_, player)
				return if w.homeless == player then nil else SITE
			end,
			Step = function(_, player)
				return w.step[player] or 1
			end,
		},
		Land = {
			Spots = function(_, land, kind)
				return if land == "jelly" and kind == "bath"
					then { { x = 100, z = 1300 }, { x = -100, z = 1300 }, { x = 0, z = 1500 } }
					else {}
			end,
		},
		Mount = {
			Where = function(_, player)
				return w.at[player]
			end,
			Near = function(_, ...)
				return near(...)
			end,
			Within = function(_, x, z, reach)
				local list = {}
				for player in w.at do
					if near(player, x, z, reach) then
						table.insert(list, player)
					end
				end
				return list
			end,
			Lead = function(_, player)
				return player
			end,
			Busy = function(_, player)
				return w.busy[player]
			end,
		},
		Bag = {
			Add = function(_, player, _kind, id, n)
				w.bag[player][id] = (w.bag[player][id] or 0) + n
				return n
			end,
			Take = function(_, player, _kind, id, n)
				local has = w.bag[player][id] or 0
				if has < n then
					return false
				end
				w.bag[player][id] = has - n
				return true
			end,
		},
	}
	w.h = t.TestKernel.new({
		systems = { "nests" },
		stubs = stubs,
		startTime = options.startTime,
	})
	return w
end

-- Somebody at her own nest, with two friends who share three memories and one who does not.
function World:Join(userId)
	local p = self.h:Join(userId)
	self.bag[p] = {}
	self.friends[p] = {
		m1 = {
			line = "staticat",
			stuff = "ink",
			coat = "golden",
			memories = memories("jump", "swim", "fight", "race"),
		},
		m2 = {
			line = "budling",
			stuff = "ink",
			coat = false,
			memories = memories("jump", "swim", "fight", "nap"),
		},
		m3 = { line = "inklet", stuff = "ink", coat = "frost", memories = memories("jump", "swim") },
	}
	self:Home(p)
	return p
end

function World:Home(player)
	self.at[player] = { x = self.NEST.x + 5, z = self.NEST.z, r = 0 }
end

-- Rides about around a place for so many seconds, as somebody does who plays.
function World:Ride(player, x, z, seconds)
	for second = 1, seconds do
		self.at[player] = { x = x + (second % 2) * 12, z = z, r = 0 }
		self.h:Advance(1)
	end
end

function World:Egg(player, id)
	return self.h:Section(player, "Nests").eggs[id]
end

return World
