-- The yawn that arrives, in an open meadow: one yawns and the next catches it, always two faces; then the one that never sleeps.
-- python tools/shot.py chords/yawn --size 568x320 --scale 2 --strip 3 --limit 1200
return function(s)
	local w = require("../tests/Set")(s, { lights = 1, hour = 21 })
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Chords.Yawn)
	local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
	local Land = w.h:System("Land")
	local steps = Rules.steps(1)
	local long = steps[1] + steps[2] + steps[3]

	-- The flattest place where nothing large stands near the row of sleepers, nor where the camera is (beside it, towards +side).
	local function worth(x, z, dx, dz): number
		local low, high = math.huge, -math.huge
		for ahead = -20, long + 20, 15 do
			for out = -20, 60, 20 do
				local px, pz = x + dx * ahead - dz * out, z + dz * ahead + dx * out
				local y = Land:Height(px, pz)
				if y < 2 or math.abs(Land:Floor(px, pz) - y) > 1 or Lands.at(px, pz) ~= "toon" then
					return math.huge
				end
				low, high = math.min(low, y), math.max(high, y)
			end
		end
		for ahead = 0, long, 40 do
			for _, thing in Land:Things(x + dx * ahead, z + dz * ahead, 90) do
				local far = math.sqrt((thing.x - x - dx * ahead) ^ 2 + (thing.z - z - dz * ahead) ^ 2)
				if (thing.r or 0) > 1 and far < thing.r + 45 or (thing.r or 0) > 12 then
					high += 3
				end
			end
		end
		return high - low
	end
	local best, x, z, dx, dz = math.huge, 0, 0, 1, 0
	for gx = -480, 480, 60 do
		for gz = -480, 480, 60 do
			for n = 0, 3 do
				local a = n * math.pi / 2
				local found = worth(gx, gz, math.sin(a), math.cos(a))
				if found < best then
					best, x, z, dx, dz = found, gx, gz, math.sin(a), math.cos(a)
				end
			end
		end
	end
	print(`meadow at {x}, {z}, towards {math.round(dx)}, {math.round(dz)}: {math.round(best * 10) / 10}`)
	local line, ahead = {}, 0
	for i = 1, 4 do
		line[i] = { x = x + dx * ahead, z = z + dz * ahead }
		ahead += steps[i] or 0
	end
	local on, side, up = Vector3.new(dx, 0, dz), Vector3.new(-dz, 0, dx), Vector3.new(0, 1, 0)
	local forth, back = math.atan2(-dx, -dz), math.atan2(dx, dz) -- which way a body looks
	local function between(a, b)
		w.Stand((a.x + b.x) / 2, (a.z + b.z) / 2)
	end
	local her = { x = (line[2].x + line[3].x) / 2, z = (line[2].z + line[3].z) / 2 }
	local function row()
		return w.Row("yawns")
	end
	local function phase(name, mine)
		return function()
			local now = row()
			return now == nil
				or now.phase == name and (not mine or now.from.user ~= nil and now.from.user ~= false)
		end
	end

	w.Go(her.x, her.z, back) -- she looks at the one she gets it from
	w.Size(1)
	w.Chords:Begin(w.p, "yawn", line)
	w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "yawn", land = "toon", x = 0, z = 0 })
	w.Ready()
	w.Until(20, phase("yawn"))
	s:Step(1.4)
	between(line[1], line[2])
	w.Look(on * 24 + side * 17 + up * 10, up * 4, 52) -- both sleepers look this way
	w.Shot("the first one yawns")
	w.Until(12, phase("drift"))
	s:Step(0.5)
	w.Shot("the next one catches it")
	w.Until(25, phase("yawn", true))
	s:Step(1.4)
	between(line[2], her)
	w.Look(side * 30 + up * 9, up * 4, 52)
	w.Shot("she has it")
	w.Go(her.x, her.z, forth)
	w.Until(12, phase("drift"))
	s:Step(0.6)
	between(her, line[3])
	w.Look(on * 25 + side * 18 + up * 10, up * 4, 52)
	w.Shot("and hands it on")

	local goal = line[4]
	w.Go((line[3].x + goal.x) / 2, (line[3].z + goal.z) / 2, forth)
	w.Until(60, function()
		local now = row()
		return now == nil or now.phase == "drift" and now.to and now.to.key == now.goal.key
	end)
	s:Step(0.8)
	w.Stand(goal.x, goal.z)
	w.Look(on * -19 + side * 7 + up * 7, up * 4, 56)
	w.Shot("the one that never sleeps")
	w.Until(12, function()
		local now = row()
		return now == nil or now.phase == "done"
	end)
	s:Step(1)
	w.Shot("does")
end
