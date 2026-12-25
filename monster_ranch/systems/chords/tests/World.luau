--[[
	World: the real lands, herds and friends on the server; only where everybody is and how large comes from the spec.
		local w = require("./World")(t, { stubs?, systems?, lands? })
		w.h, w.Wild, w.Friends, w.Chords       w.Join(x, z, size) -> player      w.at[player] = { x, z, r, size, land }
		w.Go(player, x, z, size?)              w.Live(seconds)                   w.Hour(hour)
		w.Cap(player, way)                     its cap flies: from now on it is open for her
		w.met = { { player, way, line } }      w.Mine(player) -> { line = way } of everybody who came to her by a way
]]
return function(t, options)
	local o = options or {}
	local Lands = t.Content("Lands")
	local at = {}
	local w = { at = at, met = {}, leads = {} }
	local Mount = {
		Where = function(_, player)
			return at[player]
		end,
		Near = function(_, player, x, z, reach)
			local here = at[player]
			return here ~= nil and (here.x - x) ^ 2 + (here.z - z) ^ 2 <= reach * reach
		end,
		Lead = function(_, player)
			return at[player] and (w.leads[player] or "x_" .. player.UserId)
		end,
		Noticed = function()
			return 1
		end,
		Busy = function()
			return nil
		end,
		Within = function(_, x, z, reach)
			local list = {}
			for player, place in at do
				if (place.x - x) ^ 2 + (place.z - z) ^ 2 <= reach * reach then
					table.insert(list, player)
				end
			end
			return list
		end,
	}
	for name, fn in o.mount or {} do
		Mount[name] = fn
	end
	local stubs = { Mount = Mount }
	for name, stub in o.stubs or {} do
		stubs[name] = stub
	end
	local systems = { "big", "land", "friends", "wild" }
	for _, id in o.systems or {} do
		table.insert(systems, id)
	end
	table.insert(systems, "chords")
	local h = t.TestKernel.new({ systems = systems, stubs = stubs, startTime = 1_800_000_720 })
	w.h, w.Wild, w.Friends, w.Chords = h, h:System("Wild"), h:System("Friends"), h:System("Chords")
	w.Land, w.Big = h:System("Land"), h:System("Big")
	w.Big:RegisterKind("x", {
		Look = function(key)
			for player, place in at do
				if key == "x_" .. player.UserId then
					return { natural = place.size or 0, cap = 3, owner = false, may = false }
				end
			end
			return nil
		end,
	})
	h.kernel.Bus:Subscribe("Chords.Met", function(player, news)
		table.insert(w.met, { player = player, way = news.way, line = news.line })
	end)
	function w.Go(player, x, z, size)
		at[player] = {
			x = x,
			y = w.Land:Height(x, z),
			z = z,
			r = 0,
			land = Lands.at(x, z),
			size = size or at[player] and at[player].size or 0,
		}
	end
	function w.Lead(player, id)
		w.leads[player] = w.Friends:Key(player, id)
	end
	function w.Join(x, z, size)
		local player = h:Join()
		w.Go(player, x, z, size or 1)
		return player
	end
	function w.Live(seconds)
		for _ = 1, math.ceil(seconds * 10) do
			h:Advance(0.1)
		end
	end
	function w.Hour(want)
		h:Advance(((want - w.Land:Hour()) % 24) * Lands.DAY / 24)
	end
	function w.Cap(player, way)
		h.kernel.Bus:Publish("Caps.Rose", player, { id = way, land = "toon", x = 0, z = 0 })
	end
	function w.Mine(player)
		local mine = {}
		for _, id in w.Friends:List(player) do
			local one = w.Friends:Get(player, id)
			mine[one.line] = one.way or "?"
		end
		return mine
	end
	return w
end
