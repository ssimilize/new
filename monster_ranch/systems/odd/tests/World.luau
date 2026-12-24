--[[
	World: the server of this folder in a land of numbers: the ground is 8 studs high, water lies where z > 300, everybody may do everything.
		local w = require("./World")(t)       w.h, w.p; w:Join() -> another player
		w:Go(p, x, z)    w:Size(p, size)      w:Live(seconds) in quarters    w:Ask() -> the ways are asked, as every five seconds
		w.given = { { player, way, line, size } }      w.eggs, w.trusted, w.bag, w.caps[way] = fn, w.friends, w.known[line], w.hour, w.out[p] = { friends set down }, w.pieces = her ranch
]]
return function(t)
	local w: any = {
		at = {},
		size = {},
		given = {},
		eggs = {},
		trusted = {},
		bag = {},
		caps = {},
		asks = {},
		known = {},
		rests = {},
		busy = {},
		hidden = {},
		out = {},
		pieces = {},
		friends = 60,
		played = 0,
		land = "toon",
		hour = 12,
		up = nil,
	}

	local function key(player)
		return "m_" .. player.UserId .. "_1"
	end

	w.stubs = {
		Big = {
			Size = function(_, body)
				return w.size[body] or 0
			end,
			Pool = function()
				return 12
			end,
		},
		Land = {
			At = function()
				return w.land
			end,
			Floor = function(_, _, z)
				return if z > 300 then -6 else 8
			end,
			Height = function(_, _, z)
				return if z > 300 then -6 else 8
			end,
			Things = function()
				return {}
			end,
			Hour = function()
				return w.hour
			end,
			WeatherAt = function()
				return "snow"
			end,
		},
		Mount = {
			Where = function(_, player)
				return w.at[player]
			end,
			Lead = function(_, player)
				return key(player)
			end,
			Busy = function(_, player)
				return w.busy[player]
			end,
			Near = function(_, player, x, z, reach)
				local at = w.at[player]
				return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
			end,
			Behind = function()
				return nil
			end,
			Within = function(_, x, z, reach)
				local list = {}
				for player, at in w.at do
					if (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach then
						table.insert(list, player)
					end
				end
				return list
			end,
		},
		Friends = {
			List = function()
				return table.create(w.friends, "a")
			end,
			Full = function()
				return false
			end,
			Out = function(_, player)
				return w.out[player] or {}
			end,
			Wish = function(_, _, lines, land)
				for _, line in lines do
					if not w.known[line] then
						return { line = line, stuff = t.Content("Lands").ById[land].stuff }
					end
				end
				return nil
			end,
			Trust = function(_, player, line, hearts)
				table.insert(w.trusted, { player = player, line = line, hearts = hearts })
				return hearts, false
			end,
			Join = function(_, player, new)
				table.insert(w.given, { player = player, way = new.way, line = new.line, size = new.start })
				return "f1"
			end,
		},
		Nests = {
			Give = function(_, player, new)
				table.insert(w.eggs, { player = player, way = new.way, line = new.line, coat = new.coat })
				return "e1"
			end,
		},
		Bag = {
			Add = function(_, player, kind, id, n)
				table.insert(w.bag, { player = player, kind = kind, id = id, n = n })
			end,
		},
		Hud = {
			Hidden = function(_, a, b)
				return w.hidden[a] == b or w.hidden[b] == a
			end,
		},
		Home = {
			Site = function()
				return { id = "s1", x = 0, z = 0 }
			end,
			Spot = function(_, _, x, z)
				return x, z
			end,
			Owner = function(_, x, z)
				return if x * x + z * z < 62 * 62 then w.p else nil
			end,
			Pieces = function()
				return w.pieces
			end,
			Busy = function()
				return false
			end,
		},
		Caps = {
			Register = function(_, id, fn)
				w.caps[id] = fn
			end,
			Up = function()
				return w.up
			end,
		},
		Wild = {
			RegisterWay = function(_, id, fn)
				w.asks[id] = fn
			end,
			Played = function()
				return w.played
			end,
			Ready = function(_, player, way)
				return not (w.rests[player] and w.rests[player][way])
			end,
			Rest = function(_, player, way)
				w.rests[player] = w.rests[player] or {}
				w.rests[player][way] = true
			end,
			Give = function(_, player, way, who, size)
				table.insert(w.given, { player = player, way = way, line = who.line, size = size })
			end,
		},
	}
	for name, stub in w.more or {} do
		w.stubs[name] = stub
	end
	w.h = t.TestKernel.new({ systems = { "odd" }, stubs = w.stubs })

	function w:Join()
		local player = w.h:Join()
		w.at[player] = { x = 0, y = 8, z = 0, r = 0 }
		w.h:Advance(0.5)
		return player
	end

	function w:Leave(player)
		w.h:Leave(player)
		w.at[player] = nil
	end

	-- At the beat of a real server: its clock runs on between two looks.
	function w:Live(seconds)
		for _ = 1, math.ceil(seconds * 4) do
			w.h:Advance(0.25)
		end
	end

	function w:Go(player, x, z)
		w.at[player] = { x = x, y = 8, z = z, r = 0 }
	end

	function w:Size(player, size)
		local was = w.size[key(player)] or 0
		w.size[key(player)] = size
		w.h.kernel.Bus:Publish("Big.Sized", player, { key = key(player), size = size, was = was })
	end

	function w:Ask()
		for _, fn in w.asks do
			fn(w.h.adapters.Now and w.h.adapters.Now() or 0)
		end
	end

	-- What one player was told of a kind, the newest; nil if nothing.
	function w:Told(player, what)
		local events = w.h:Events(player, "Odd.Told")
		for n = #events, 1, -1 do
			if events[n].what == what or events[n].payload and events[n].payload.what == what then
				return events[n].payload or events[n]
			end
		end
		return nil
	end

	w.p = w:Join()
	return w
end
