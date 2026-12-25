--[[
	A small open world for the specs of folk: the neighbours answer by their contracts, folk is real.

		local w = World.new(t, { extra stubs, start = unix, real = { friends = "Friends" }, adapters })     w.h   w:Join(id?) -> player     w:To(player, who) stands beside somebody
		w.at[player] = { x, z }   w.pool[player]   w.size[player]   w.hearts[player]   w.full = true
		w.fights = { { players, foe, id } }         w:Win(n?)  w:Lose(n?)     the ring n (the last one) ends
		w.joined   w.stars[player]   w.sewn[player] = { ["toon champion1"] = true }   w.jars = { { player, coat } }   w.prizes   w.grants = { { player, reason } }
]]

local World = {}
World.__index = World

function World.new(t, more)
	local w = setmetatable({
		t = t,
		at = {},
		pool = {},
		size = {},
		hearts = {},
		full = false,
		fights = {},
		habit = {}, -- [player] = 68 numbers
		team = {}, -- [player] = her three
		joined = {},
		stars = {},
		sewn = {},
		jars = {},
		remembered = {},
		prizes = {},
		bagged = {},
		away = {}, -- [player] = "ring" ...: what Mount:Busy says
		grants = {},
		winners = {}, -- [player] = how many of her friends have won a ring (3)
		pairs = {},
		near = nil,
	}, World)
	local lands = t.Shared("Land", "Spots")
	local stubs = {
		Ring = {
			Start = function(_, players, foe)
				if not players then
					return nil
				elseif w.busy then
					return nil, "Not just now."
				end
				table.insert(w.fights, { players = players, foe = foe, id = "f" .. (#w.fights + 1) })
				return w.fights[#w.fights].id
			end,
			Duel = function(_, a, b, cup, law)
				table.insert(w.fights, {
					players = { a, b },
					foe = { kind = "friend", cup = cup, law = law, line = "budling", stuff = "ink", size = 1 },
					id = "f" .. (#w.fights + 1),
				})
				return w.fights[#w.fights].id
			end,
			Habit = function(_, player)
				return w.habit[player] or table.create(68, 0)
			end,
			Of = function(_, player)
				for _, fight in w.fights do
					if not fight.over and table.find(fight.players, player) then
						return { id = fight.id }
					end
				end
				return nil
			end,
			Stop = function(_, id)
				for _, fight in w.fights do
					if fight.id == id then
						fight.over = true
					end
				end
			end,
		},
		Big = {
			Pool = function(_, player)
				return w.pool[player] or 4
			end,
			Size = function(_, key)
				return w.size[key] or 0
			end,
			Grant = function(_, player, reason)
				table.insert(w.grants, { player = player, reason = reason })
			end,
		},
		Friends = {
			Team = function(_, player)
				return if w.team[player] then { "m1", "m2", "m3" } else { "m1" }
			end,
			Get = function(_, player, id)
				local team = w.team[player] or { { line = "budling", stuff = "ink", name = "Moppet" } }
				local one = team[tonumber(string.sub(id, 2))] or {}
				local row = table.clone(one)
				row.memories = if (w.winners[player] or 3) >= tonumber(string.sub(id, 2))
					then { fight = "toon 1 1" }
					else {}
				return row
			end,
			Join = function(_, player, new)
				if w.full then
					return nil
				end
				table.insert(w.joined, { player = player, new = new })
				return "m" .. (#w.joined + 1)
			end,
			List = function()
				return { "m1", "m2", "m3" }
			end,
			Remember = function(_, player, kind)
				table.insert(w.remembered, { player = player, kind = kind })
			end,
		},
		Land = {
			Spots = function(_, land, kind)
				return lands.of(land, kind)
			end,
			Height = function(_, x, z)
				return if w.height then w.height(x, z) else 8
			end,
			Things = function()
				return {}
			end,
		},
		Mount = {
			Where = function(_, player)
				return w.at[player]
			end,
			Near = function(_, player, x, z, reach)
				local at = w.at[player]
				return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= (reach + 4) ^ 2
			end,
			Within = function(_, x, z, reach)
				local list = {}
				for player, at in w.at do
					if (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach ^ 2 and w.h:Session(player, "Folk") then
						table.insert(list, player)
					end
				end
				return list
			end,
			Lead = function(_, player)
				return "m_" .. player.UserId .. "_1"
			end,
			Busy = function(_, player)
				return w.away[player]
			end,
			RegisterNoses = function(_, _, fn)
				w.noses = fn
			end,
		},
		Bag = {
			Add = function(_, player, kind, id, n)
				if kind == "thing" then
					if w.bagFull then
						return 0
					end
					table.insert(w.bagged, { player = player, recipe = id })
				end
				if kind == "star" then
					w.stars[player] = (w.stars[player] or 0) + n
				end
				return n
			end,
		},
		Story = {
			Hearts = function(_, player)
				return w.hearts[player] or 0
			end,
			Sew = function(_, player, land, piece)
				w.sewn[player] = w.sewn[player] or {}
				w.sewn[player][land .. " " .. piece] = true
				return 0
			end,
		},
		Nests = {
			Jar = function(_, player, coat)
				table.insert(w.jars, { player = player, coat = coat })
				return 1
			end,
		},
		Home = {
			Spot = function(_, _player, x, z)
				local at = w.walks or { x = -407, z = -552 }
				return at.x + x, at.z + z
			end,
			Add = function(_, player, recipe)
				if w.ranchFull then
					return nil
				end
				table.insert(w.prizes, { player = player, recipe = recipe })
				return "p1"
			end,
		},
	}
	for name, stub in more or {} do
		if name ~= "start" and name ~= "network" and name ~= "adapters" and name ~= "real" then
			stubs[name] = stub or nil -- false: nobody is there
		end
	end
	local systems = { "folk" }
	for id, name in more and more.real or {} do -- { friends = "Friends" }: the real one instead of its stub
		stubs[name] = nil
		table.insert(systems, 1, id)
	end
	w.h = t.TestKernel.new({
		systems = systems,
		adapters = more and more.adapters,
		stubs = stubs,
		startTime = more and more.start or 1800000000,
		network = more and more.network,
	})
	return w
end

function World:Join(id)
	local player = self.h:Join(id)
	self.first = self.first or player
	self.at[player] = { x = 0, z = 0 }
	self.h:Section(player, "Folk").since -= 30 -- she has been here for a while: the cups are open
	self.h:Section(player, "Folk").cup.small = 3
	return player
end

function World:Grow(player, size)
	self.size["m_" .. player.UserId .. "_1"] = size
end

function World:To(player, who)
	local x, z = self.h:System("Folk"):Where(who)
	self.at[player] = { x = x + 6, z = z }
end

function World:End(won, n, only, beats)
	local fight = self.fights[n or #self.fights]
	fight.over = true
	-- As ring says it: the first real one of the day of these two.
	local real, first = (beats or 9) >= 3, false
	if fight.foe.kind == "friend" and won ~= "draw" and real then
		local a, b = fight.players[1].UserId, fight.players[2].UserId
		local pair = math.min(a, b) .. " " .. math.max(a, b)
		first = not self.pairs[pair]
		self.pairs[pair] = true
	end
	for index, player in only or fight.players do
		self.h.kernel.Bus:Publish("Ring.Over", player, {
			fight = fight.id,
			kind = fight.foe.kind,
			draw = won == "draw",
			won = if won == "draw"
				then false
				elseif fight.foe.kind == "friend" and index == 2 then won == false
				else won == true,
			foe = {
				key = fight.foe.key,
				line = fight.foe.line,
				stuff = fight.foe.stuff,
				size = fight.foe.size,
			},
			beats = beats or 9,
			real = real,
			first = first,
		})
	end
end

-- Waits for the sack to wriggle (true) or to lie still (false).
function World:Until(wriggles)
	local Rules = self.t.Shared("Folk", "Rules")
	for _ = 1, 200 do
		local now = self.h.adapters.Clock.Unix()
		if wriggles and Rules.wriggles(now - 0.2) and Rules.wriggles(now + 0.2) then
			return
		elseif not wriggles and not Rules.wriggles(now, 0.3) then
			return
		end
		self.h:Advance(0.05, 0.05)
	end
	error("the sack never does that")
end

return World
