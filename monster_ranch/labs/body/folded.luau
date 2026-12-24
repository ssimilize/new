-- Does anybody get stuck where a land is still folded?  lune run labs/body/folded
-- In every size from forty places of the hem: twelve seconds straight in (a jump now and then), twelve straight out. She must be back on
-- open land, and must never have stood still for two seconds with a thumb on the glass.
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Things, Ground, Fold =
	Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground"), Loader.get("Systems.Land.Fold")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local Lands, LandConfig = Loader.get("Content.Lands"), Loader.get("Systems.Land.Config")
local solids = Solids.new()
for _, land in Lands.List do
	for index, row in Things.of(land.id) do
		local shape = Solids.Shape(row.recipe)
		if shape and math.abs(row.pitch or 0) < 0.35 and math.abs(row.roll or 0) < 0.35 then
			local place = Things.place(row, 1)
			local _, yaw = place:ToOrientation()
			local scale = row.scale or 1
			solids:Set(
				row.key or land.id .. index,
				row.recipe,
				place.X,
				place.Y + shape.foot * scale,
				place.Z,
				yaw,
				scale,
				row
			)
		end
	end
end
local world = {
	ground = Ground.Height,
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
-- places a little inside the hem, and the way in
local starts = {}
for i = 0, 5000 do
	local x, z = -2000 + (i * 977) % 4000, -2000 + (i * 1553) % 4000
	local depth = Fold.depth(x, z)
	if depth < -30 and depth > -60 then
		local gx, gz = Fold.depth(x + 4, z) - depth, Fold.depth(x, z + 4) - depth
		-- only where a folded land lies behind and not the end of the world
		if
			math.max(math.abs(x + gx * 80), math.abs(z + gz * 80)) < 1900
			and Fold.back(x + gx * 60, z + gz * 60)
		then
			table.insert(starts, { x, z, gx / 4, gz / 4 })
		end
	end
	if #starts >= 40 then
		break
	end
end
print(#starts, "places")
for size = 0, 3 do
	local stuck, lost, flung, deepest, worst = 0, 0, 0, 0, ""
	for _, at in starts do
		local me = Motion.new(at[1], Ground.Height(at[1], at[2]), at[2], 0, size)
		local thrown, stood, before, was = 0, 0, false, false
		for frame = 1, 24 * 60 do
			local t = frame / 60
			local way = if t < 12 then 1 else -1
			local gx, gz = at[3] * way, at[4] * way
			local long = math.sqrt(gx * gx + gz * gz)
			local press = frame % 150 == 0
			local x, z = me.x, me.z
			Motion.step(
				me,
				{ x = gx / long, z = gz / long, press = press, hold = frame % 150 < 30 },
				1 / 60,
				world
			)
			local wx, wz = Fold.back(me.x, me.z)
			if wx and t > thrown and me.y < Ground.Floor(me.x, me.z) + 3 then
				thrown = t + 0.6
				flung += 1
				Motion.fling(me, LandConfig.CLOUD[1], wx * LandConfig.CLOUD[2], wz * LandConfig.CLOUD[2])
			end
			deepest = math.max(deepest, Fold.depth(me.x, me.z))
			stood = if (me.x - x) ^ 2 + (me.z - z) ^ 2 < 0.02 ^ 2 and not me.air then stood + 1 else 0
			if stood > 120 then
				was = true
				worst = string.format(
					"%.0f %.0f %.0f, %.0f deep, at %.0f s",
					me.x,
					me.y,
					me.z,
					Fold.depth(me.x, me.z),
					t
				)
			end
			before = was
		end
		stuck += if was then 1 else 0
		if Fold.depth(me.x, me.z) > 0 then
			lost += 1
			worst = string.format("ends %.0f %.0f %.0f, %.0f deep", me.x, me.y, me.z, Fold.depth(me.x, me.z))
		end
	end
	print(
		string.format(
			"size %d: %d of %d stood still, %d not back, flung %d times, %.0f studs deep at most  %s",
			size,
			stuck,
			#starts,
			lost,
			flung,
			deepest,
			worst
		)
	)
end
