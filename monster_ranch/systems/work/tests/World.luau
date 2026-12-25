-- What the specs of the last places share: a server with what is not here stubbed, a player whose workplace stands, and a client on it.
-- local World = require("./World"); local w = World.new(t)     w.h, w.p after w:join(place)
local World = {}
World.__index = World

local function key(user, id)
	return "m_" .. user .. "_" .. string.sub(id, 2)
end
World.key = key

local function stubs(w)
	local Friends = {
		List = function()
			return { "m1", "m2", "m3" }
		end,
		Families = function()
			return 20
		end,
		Team = function()
			return table.clone(w.team)
		end,
		Get = function(_, _, id)
			return w.monsters[id]
		end,
		Remember = function(_, _, kind, id)
			table.insert(w.remembered, { kind, id })
			return 1
		end,
		Key = function(_, p, id)
			return key(p.UserId, id)
		end,
		Of = function(_, body)
			local user, n = string.match(body, "^m_(%d+)_(%d+)$")
			return tonumber(user), n and "m" .. n
		end,
		RegisterPost = function(_, _, fn)
			table.insert(w.posts, fn)
		end,
		Whistle = function()
			w.whistled += 1
		end,
		Out = function()
			return w.loose
		end,
	}
	function Friends:Order(_, ids)
		table.clear(w.team)
		for _, id in ids do
			table.insert(w.team, id)
		end
		return true
	end
	function Friends:Leave(p, id)
		w.h:System("Big"):SetSize(p, key(p.UserId, id), 0)
		table.remove(w.team, table.find(w.team, id))
		return true
	end
	return {
		Land = {
			Height = function()
				return 0
			end,
			WeatherAt = function()
				return "clear"
			end,
		},
		Mount = {
			Where = function()
				return w.at.x and w.at or nil
			end,
			Near = function(_, _, x, z, reach)
				return w.at.x ~= nil and (w.at.x - x) ^ 2 + (w.at.z - z) ^ 2 < reach * reach
			end,
			Lead = function(_, p)
				return w.lead or key(p.UserId, w.team[1])
			end,
			Afoot = function()
				return false
			end,
			Busy = function()
				return w.busy
			end,
			Friendly = function()
				return w.friendly
			end,
			Lend = function(_, _, move, seconds)
				table.insert(w.lent, { move.act, seconds })
			end,
			Within = function()
				return {}
			end,
		},
		Wild = {
			Near = function()
				return w.wild
			end,
			Tell = function(_, name, act)
				table.insert(w.told, { name, act })
			end,
		},
		Tasks = {
			Open = function()
				return w.open
			end,
			Ever = function(_, _, kind)
				return w.ever[kind] == true
			end,
		},
		Clouds = {
			Rain = function(_, land, coat, _, seconds)
				if w.sky then
					return false, w.sky
				end
				table.insert(w.rained, { land, coat, seconds })
				return true
			end,
		},
		Ring = {
			Of = function()
				return w.fighting
			end,
			Habit = function()
				return { 1, 2 }
			end,
			Start = function(_, players, foe)
				table.insert(w.fights, { player = players[1], foe = foe })
				return "f1"
			end,
		},
		Friends = Friends,
	}
end

function World.new(t: any): any
	local w = setmetatable({
		t = t,
		at = {},
		team = { "m2", "m1" },
		friendly = false,
		wild = {},
		told = {},
		open = {},
		ever = {},
		rained = {},
		fights = {},
		lent = {},
		remembered = {},
		posts = {},
		loose = {},
		whistled = 0,
		monsters = {
			m1 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
			m3 = { line = "mudpuff", stuff = "ink", coat = false, hat = false, name = "" },
		},
	}, World)
	local others = stubs(w)
	local h = t.TestKernel.new({ systems = { "big", "bag", "home", "work" }, stubs = others })
	w.h = h
	h:System("Big"):RegisterKind("m", {
		Look = function(body)
			local user, id = others.Friends:Of(body)
			local p = user and h.kernel:PlayerByUserId(user)
			if not p or not w.monsters[id] then
				return nil
			end
			local home = false
			for _, fn in w.posts do
				home = home or not table.find(w.team, id) and fn(p, id)
			end
			return { natural = 0, cap = 3, owner = user, purse = if home then "home" else "hand", may = true }
		end,
	})
	return w
end

-- A player whose workplace stands, with a mudpuff at it.
function World:join(place: string): any
	local h = self.h
	local p = h:Join()
	self.p, self.place = p, place
	h:System("Bag"):Add(p, "star", "all", 1000, "test")
	h:Section(p, "Home").step = 8 -- room for a great one
	h:Advance(1.1)
	h:Call(p, "Work.Build", { place = place, have = 1 })
	h:Section(p, "Work").places[place] = { id = "m3", size = 0, since = 1, work = 0 }
	h:Section(p, "Work").soon = false
	return p
end

-- So large is the worker now; a night passes, and what was made is there.
function World:made(size: number): any
	local h, p = self.h, self.p
	local row = h:Section(p, "Work").places[self.place]
	row.size, row.done, row.work, row.on = size, nil, 0.9, nil
	h:System("Work"):_night(p, 9 * 3600)
	h:Advance(1.1)
	return h:Call(p, "Work.Fetch").works
end

function World:use(what: string, arg: string?, who: any?): any
	self.h:Advance(1.1)
	return self.h:Invoke(who or self.p, "Work.Use", { what = what, key = arg })
end

function World:stand(x: number, z: number, owner: any?)
	local wx, wz = self.h:System("Home"):Spot(owner or self.p, x, z)
	self.at = { x = wx, y = 3, z = wz, r = 0 }
end

function World:atLine()
	local Config = self.t.Shared("Work", "Config")
	self:stand(Config.LINE.x, Config.LINE.z)
end

-- Far out, where no ranch lies.
function World:away()
	self.at = { x = 500, y = 3, z = 500, r = 0 }
end

-- At a piece of hers, or so many studs from it toward the middle: so she is still on that ranch.
function World:beside(recipe: string, off: number?): any
	local _, piece = self.h:System("Home"):Find(self.p, recipe)
	self:stand(piece.x + (if piece.x > 0 then -1 else 1) * (off or 0), piece.z)
	return piece
end

function World:seen(kind: string, who: any?): any
	local p = who or self.p
	return (self.h:Client(p).global.Work[kind] or {})["u" .. p.UserId]
end

-- Every toon recipe by its name.
function World:recipes(): { [string]: any }
	local Recipes = self.t.Package("Craft.Recipes")
	local byName = {}
	for _, entry in Recipes.collect(self.t.Loader.game:GetService("ReplicatedStorage").Systems) do
		byName[entry.name] = entry
	end
	return byName
end

-- The client on it: what the hud is told is kept in state. -> c, state
function World:client(): (any, any)
	local t, h, p = self.t, self.h, self.p
	local c = t.ClientHarness.new(h, p, { viewport = t.Roblox.Vector2.new(568, 320) })
	local state = { offers = {}, puts = {}, buttons = {}, marks = {} }
	local none = function()
		return nil
	end
	local client = {
		Mount = {
			Lead = function()
				return key(p.UserId, self.team[1])
			end,
			Body = none,
			Place = function()
				return c.character.PrimaryPart.CFrame
			end,
			Eye = none,
			Solids = function()
				return { Set = function() end, Drop = function() end }
			end,
			Seen = none,
			Size = function()
				return 1
			end,
			Busy = none,
			Take = function()
				return true
			end,
			Give = function() end,
			Carry = function() end,
			Fling = function() end,
			Lender = function(_, name, fn)
				state[name] = fn
			end,
		},
		Friends = {
			Team = function()
				return table.clone(self.team)
			end,
			Key = function(_, id)
				return key(p.UserId, id)
			end,
			Holds = function()
				return 3
			end,
			List = function()
				return { "m1", "m2" }
			end,
			Get = function(_, id)
				return self.monsters[id]
			end,
			Body = none,
		},
		Wild = {
			Near = function()
				return self.wild
			end,
			Row = none,
			Body = none,
		},
		Hud = {
			Put = function(_, id, build)
				state.puts[id] = build
				return function()
					state.puts[id] = nil
				end
			end,
			Door = function()
				return function() end
			end,
			Mark = function(_, id, mark)
				state.marks[id] = mark
				return function()
					state.marks[id] = nil
				end
			end,
			Pals = function()
				return {}
			end,
			Offer = function(_, id, offer)
				state.offers[id] = offer
				return function()
					if state.offers[id] == offer then
						state.offers[id] = nil
					end
				end
			end,
		},
	}
	local get = c.kernel.Get
	c.kernel.Get = function(kernel, name)
		return client[name] or get(kernel, name)
	end
	c:Advance(1.2, 1 / 30)
	return c, state
end

-- Her body and the word to the server, at a spot of her ranch.
function World:walk(c: any, x: number, z: number)
	local Rules = self.t.Shared("Home", "Rules")
	local site = c.kernel:Get("Home"):Mine()
	local place = Rules.frame(site) * self.t.Roblox.CFrame.new(x, 3, z)
	self.at = { x = place.X, y = place.Y, z = place.Z, r = 0 }
	c.character.PrimaryPart.CFrame = place
	c:Advance(1.5, 1 / 30)
end

return World
