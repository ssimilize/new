-- Can one jump up the beanstalk from leaf to leaf, and in which size?  lune run labs/body/climb [size 0..3]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local V3 = require("@lune/roblox").Vector3
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local solids = Solids.new()
local leaves = {}
for index, row in Things.of("toon") do
	local shape = Solids.Shape(row.recipe)
	if shape then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set(
			row.key or "toon" .. index,
			row.recipe,
			place.X,
			place.Y + shape.foot * scale,
			place.Z,
			yaw,
			scale,
			row
		)
		if
			string.find(row.recipe, "toon/leaf", 1, true)
			and (V3.new(row.x + 380, 0, row.z + 85)).Magnitude < 40
		then
			table.insert(leaves, place.Position)
		end
	end
end
table.sort(leaves, function(a, b)
	return a.Y < b.Y
end)
local world = {
	ground = function(x, z)
		return math.max(Ground.Height(x, z), 0)
	end,
	floor = function(...)
		return solids:Floor(...)
	end,
	push = function(...)
		return solids:Push(...)
	end,
	roof = function(...)
		return solids:Roof(...)
	end,
}
-- The trick: whoever stands on a leaf as a house and is suddenly a kitten is flung up by it, and comes down on one that is higher.
-- From the ground: a hill jumps, and is a kitten at the top.
local me = Motion.new(-398, 20, -18, 0, 3)
local t = 0
local function run(seconds: number, go: any, till: (() -> boolean)?): number
	local n = 0
	while n < seconds do
		Motion.step(me, go(), 1 / 60, world)
		n += 1 / 60
		t += 1 / 60
		if till and till() then
			break
		end
	end
	return n
end
local STAND = { x = 0, z = 0 }
local function still()
	return STAND
end
local function landed()
	return not me.air
end
-- Where one lands on a leaf: its middle lies further out from the stem than where it is fastened.
local spots = {}
for i, leaf in leaves do
	local out = V3.new(leaf.X + 380, 0, leaf.Z + 85).Unit
	local x, z = leaf.X + out.X * 27, leaf.Z + out.Z * 27
	spots[i] = { i = i, x = x, z = z, y = solids:Floor(x, z, leaf.Y + 34, 2) or leaf.Y }
end
run(3, still, landed)
local press = true
run(2, function()
	local go = { x = 0, z = 0, press = press, hold = true }
	press = false
	return go
end, function()
	return me.air and me.vy > 0 and me.vy < 8
end)
Motion.resize(me, 0)
local last, n = 0, 0
-- top = how high she will be; rise = seconds until then. A kitten goes 20 studs a second and falls 46.
local function choose(top: number, rise: number): any
	local best = nil
	for _, spot in spots do
		local far = math.sqrt((spot.x - me.x) ^ 2 + (spot.z - me.z) ^ 2)
		if
			spot.i > last
			and spot.y < top - 3
			and far < 8 + 19 * (rise + (top - spot.y) / 46)
			and (not best or spot.y > best.y)
		then
			best = spot
		end
	end
	return best
end
local top, rise = me.y + 70, 0.4
for round = 1, 14 do
	local best = choose(top, rise)
	if not best then
		print("no leaf from here", me.x, me.y, me.z)
		break
	end
	local most = 0
	run(6, function()
		most = math.max(most, me.y)
		if process.args[1] == "trace" and round == 2 then
			n += 1
			if n % 6 == 0 then
				print(
					string.format(
						"   %5.1f %5.1f %5.1f  v %4.0f %4.0f %4.0f  goal %.0f %.0f %.0f",
						me.x,
						me.y,
						me.z,
						me.vx,
						me.vy,
						me.vz,
						best.x,
						best.y,
						best.z
					)
				)
			end
		end
		local dx, dz = best.x - me.x, best.z - me.z
		local far = math.sqrt(dx * dx + dz * dz)
		return if far > 1.5
			then { x = dx / far, z = dz / far, hold = true }
			else { x = 0, z = 0, hold = true }
	end, function()
		return landed() and me.aloft < 0.05
	end)
	print(
		string.format(
			"round %2d  top %5.1f (thought %.1f)  to leaf %2d (y %.0f)  now %5.1f on %s  %.1f s",
			round,
			most,
			top,
			best.i,
			best.y,
			me.y,
			tostring(me.on and me.on.recipe),
			t
		)
	)
	last = best.i
	if best.i == #leaves then
		break
	end
	run(1, function() -- to the middle of the leaf, as everybody would
		local dx, dz = best.x - me.x, best.z - me.z
		local far = math.sqrt(dx * dx + dz * dz)
		return if far > 1 then { x = dx / far, z = dz / far } else { x = 0, z = 0 }
	end, function()
		return math.abs(best.x - me.x) + math.abs(best.z - me.z) < 1.5
	end)
	Motion.resize(me, 2)
	-- a house takes a run at the next leaf, and is a kitten at the rim: the speed stays, the leaf throws
	top, rise = me.y + 50, 0.9
	local to = choose(top, rise + 0.7)
	if not to then
		print("no leaf from here", me.x, me.y, me.z)
		for _, spot in spots do
			print(spot.i, spot.y, math.sqrt((spot.x - me.x) ^ 2 + (spot.z - me.z) ^ 2))
		end
		break
	end
	run(0.25, still)
	run(tonumber(process.args[2] or "0.35"), function()
		local dx, dz = to.x - me.x, to.z - me.z
		local far = math.sqrt(dx * dx + dz * dz)
		return { x = dx / far, z = dz / far }
	end, function()
		return me.air
	end)
	if not Motion.resize(me, 0) then
		print("   not flung from " .. tostring(me.on and me.on.recipe), me.y)
	end
	last = to.i - 1
end
