-- The twin egg: found, the two sides, through two gates beside the child, and in its nest.
-- python tools/shot.py chords/twin --size 568x320 --scale 2 --strip 3
return function(s)
	local w = require("../tests/Set")(s, { lights = 3, hour = 10 })
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Chords.Twin)
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "twinEgg", land = "toon", x = 0, z = 0 })
	w.Until(12, function()
		return w.Row("twins") ~= nil
	end)
	local row = w.Row("twins")
	-- where the egg is, which way it goes, and what is right of it
	local function egg(): (Vector3, Vector3, Vector3)
		local x, z, dx, dz = Rules.at(row.path, row.s)
		return Vector3.new(x, 0, z), Vector3.new(dx, 0, dz), Vector3.new(-dz, 0, dx)
	end
	local function look(back, right, up, high)
		local at, ahead, side = egg()
		w.Stand(at.X, at.Z)
		w.Look(ahead * back + side * right + Vector3.new(0, up, 0), Vector3.new(0, high, 0), 58)
	end
	-- She walks beside it, a little ahead: so it goes.
	local function walk(lead)
		local at, ahead, side = egg()
		local far = Rules.HALF + 3 + ({ 4, 8, 16, 60 })[w.Big:Size(w.Mount:Lead(w.p)) + 1] / 4
		local to = at + side * far + ahead * lead
		w.Go(to.X, to.Z, math.atan2(-ahead.X, -ahead.Z))
	end
	local function on(seconds, fn)
		return w.Until(seconds, function()
			if w.Row("twins") == nil then
				return true
			end
			walk(4)
			return fn()
		end)
	end
	local at, ahead, side = egg()
	w.Go(at.X + side.X * 24 - ahead.X * 10, at.Z + side.Z * 24 - ahead.Z * 10, math.atan2(side.X, side.Z))
	w.Ready()
	look(-30, 12, 15, 8)
	w.Shot("two hearts, two sides")
	on(8, function()
		return row.b and row.phase == "carried"
	end)
	look(23, -27, 17, 7) -- the first gate stands 40 studs ahead; the child is on the left
	w.Shot("a child takes the other side")
	for n = 1, 2 do
		on(30, function()
			return row.gates[n].open or row.gates[n].s - row.s < 14
		end)
		if n == 1 then
			look(-36, 16, 20, 8)
			w.Shot("the gate shows how large")
		end
		w.Size(row.gates[n].size)
		on(12, function()
			return row.s > row.gates[n].s
		end)
		look(if n == 1 then -46 else -24, if n == 1 then -20 else 25, 17, 8) -- behind the second one stands the first
		w.Shot("through gate " .. n)
	end
	on(20, function()
		return row.gates[3].s - row.s < 14
	end)
	w.Size(row.gates[3].size)
	on(40, function()
		return row.phase == "nest"
	end)
	s:Step(1.2)
	look(-30, 14, 16, 6)
	w.Shot("home")
end
