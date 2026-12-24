--[[
	A small open world for the specs of nests: the neighbours as they answer by their contracts, and the real nests in the middle.
	So these specs hold whatever the other lanes are building just now.

		local w = World.new(t, { p-options })       w.h (TestKernel)   w:Join() -> player
		w.at[player] = { x, z, r }   w.size[player] = 0..3   w.busy[player] = why   w.pool[player]   w.step[player]
		w.friends[player] = { m1 = row }   w.bag[player] = { ink = 40 }   w.out[player] = { { size, x, z } }
		w.sky[land] = coat      w:Learn(player, id, kind)      something new has happened to a friend
		w.sewn = { { player, land, piece } }     options.clouds: the weather can be made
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
		t = t,
		at = {},
		size = {},
		busy = {},
		pool = {},
		step = {},
		friends = {},
		bag = {},
		out = {},
		owned = {},
		joined = {},
		remembered = {},
		sky = {},
		sewn = {},
		full = false, -- friends says no
		mornings = {}, -- [name] = what home asks when she wakes there
		ways = {}, -- [id] = what wild calls every five seconds
		rested = {},
		played = 0,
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
			Lead = function()
				return "m1"
			end,
			Own = function(_, player, what, id)
				table.insert(w.owned, { player = player, what = what, id = id })
			end,
			Out = function(_, player)
				return w.out[player] or {}
			end,
			List = function(_, player)
				local list = {}
				for id in w.friends[player] or {} do
					table.insert(list, id)
				end
				return list
			end,
			Wish = function(_, _, lines)
				return { line = lines[2], stuff = "ink" } -- she has the first family
			end,
		},
		Home = {
			Site = function(_, player)
				return if w.homeless == player then nil else SITE
			end,
			Spot = function(_, player, x, z)
				if w.homeless == player then
					return nil, nil
				end
				local at = w.walks or SITE
				return at.x + x, at.z + z
			end,
			Morning = function(_, name, fn)
				w.mornings[name] = fn
			end,
			Step = function(_, player)
				return w.step[player] or 1
			end,
		},
		Wild = {
			RegisterWay = function(_, id, fn)
				w.ways[id] = fn
			end,
			Ready = function(_, player)
				return not w.rested[player]
			end,
			Rest = function(_, player)
				w.rested[player] = true
			end,
			Played = function()
				return w.played
			end,
		},
		Ring = {},
		Tasks = {},
		Dew = {},
		Clouds = if options.clouds then {} else nil,
		Story = {
			Sew = function(_, player, land, piece)
				table.insert(w.sewn, { player = player, land = land, piece = piece })
				return 10
			end,
		},
		Land = {
			Weather = function(_, land)
				return w.sky[land] or "clear"
			end,
			Spots = function(_, land, kind)
				if w.spots then
					return w.spots(land, kind)
				end
				return if land == "jelly" and kind == "print"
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

-- Her screen: only the client of nests, so that it has to live without its neighbours.
function World:Screen(player)
	local c = self.t.ClientHarness.new(self.h, player, { clients = { "nests" } })
	self:Stand(c, player)
	return c
end

-- The body on the screen stands where the server says she is.
function World:Stand(c, player)
	local at = self.at[player]
	c.character:PivotTo(c.globals.CFrame.new(at.x, 3, at.z) * c.globals.CFrame.Angles(0, -(at.r or 0), 0))
	-- ... and she is looked at from behind: what is far from the camera is not drawn
	c.world.workspace.CurrentCamera.CFrame = c.globals.CFrame.new(at.x, 8, at.z + 16)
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

function World:Learn(player, id, kind)
	self.friends[player][id].memories[kind] = true
end

-- As if the egg had thought of this just now.
function World:Wish(player, id, kind, land, at)
	self:Egg(player, id).wish = { kind = kind, land = land, at = at or false }
end

-- A spec has changed the save by hand: her screen hears of it as of everything else.
function World:Told(player)
	self.h.kernel.State:Dirty(player, { "profile", "Nests" })
	self.h.kernel.State:FlushAll()
end

function World:Tell(player, topic, detail)
	self.h.kernel.Bus:Publish(topic, player, detail)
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
