--[[
	Where beside the face of each sleeping Hill the pan (or the tub) can stand: flat, dry, nothing of the land in the way, clear of stones and doors.
		lune run labs/care/place [radius] [key]
	Prints the best places in the Hill's own frame: x, z, how uneven (studs), how many things stand in it (and the widest), road share, angle off the nose.
]]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Config = Loader.get("Systems.Hills.Config")
local Form, Forms = Loader.get("Systems.Hills.Form"), Loader.get("Systems.Hills.Forms")
local Ground, Things = Loader.get("Systems.Land.Ground"), Loader.get("Systems.Land.Things")
local Spots = Loader.get("Systems.Land.Spots")
local R = tonumber(process.args[1]) or 40
for _, row in Config.Rows do
	if process.args[2] and process.args[2] ~= row.key then
		continue
	end
	local form, a = Forms[row.form], math.rad(row.turn)
	local c, s = math.cos(a), math.sin(a)
	local list, things = {}, Things.of(row.land)
	for x = -230, 230, 10 do
		for z = 40, 260, 10 do
			local wx, wz = row.x + x * c + z * s, row.z - x * s + z * c
			local low, high, near, road = math.huge, -math.huge, false, 0
			for n = 0, 24 do
				local q, r = n * 2.399, R * math.sqrt(n / 24)
				local px, pz = wx + math.cos(q) * r, wz + math.sin(q) * r
				local y = math.max(Ground.Floor(px, pz), 0)
				low, high = math.min(low, y), math.max(high, y)
				road += Ground.Road(px, pz) / 25
				local lx, lz =
					x + (math.cos(q) * c - math.sin(q) * s) * r, z + (math.cos(q) * s + math.sin(q) * c) * r
				near = near or Form.feet(form, lx, lz) > 0
			end
			for _, stone in Config.STONES do
				near = near or (stone[1] - x) ^ 2 + (stone[2] - z) ^ 2 < (R + 14) ^ 2
			end
			near = near or (row.door[1] - wx) ^ 2 + (row.door[2] - wz) ^ 2 < (R + 14) ^ 2
			if near then
				continue
			end
			local n, widest = 0, ""
			local most = 0
			for _, one in things do
				local wide = (one.wide or 0) * (one.scale or 1) / 2
				if not one.on and (one.x - wx) ^ 2 + (one.z - wz) ^ 2 < (R + wide) ^ 2 and wide > 1.2 then
					n += 1
					if wide > most then
						most, widest = wide, one.recipe .. (if one.key then "*" else "")
					end
				end
			end
			local bad = {}
			for _, kind in
				{
					"bath",
					"print",
					"champion",
					"hole",
					"bed",
					"gate",
					"seesaw",
					"task",
					"door",
					"home",
					"square",
				}
			do
				for _, spot in Spots.of(row.land, kind) do
					if (spot.x - wx) ^ 2 + (spot.z - wz) ^ 2 < (R + math.min(spot.r, 20)) ^ 2 then
						table.insert(bad, kind .. ":" .. spot.id)
					end
				end
			end
			local nz = form.head[3] + 44 -- about its nose
			local far = math.sqrt(x * x + (z - nz) ^ 2)
			local off = math.abs(math.deg(math.atan2(x, z - nz)))
			-- the handle, away from the nose, and room for whoever jumps on it
			local hx, hz = x / far, (z - nz) / far
			for d = R, R + 50, 10 do
				local lx, lz = x + hx * d, z + hz * d
				local px, pz = row.x + lx * c + lz * s, row.z - lx * s + lz * c
				local y = math.max(Ground.Floor(px, pz), 0)
				high = math.max(high, y)
				low = math.min(low, y)
				for _, one in things do
					local wide = (one.wide or 0) * (one.scale or 1) / 2
					if
						not one.on
						and wide > 1.2
						and (one.x - px) ^ 2 + (one.z - pz) ^ 2 < (14 + wide) ^ 2
					then
						n += 1
						if wide > most then
							most, widest = wide, one.recipe .. (if one.key then "*" else "")
						end
					end
				end
			end
			if off > 95 or far > 190 then
				continue
			end
			local cost = (high - low) * 2.5
				+ n * 4
				+ most * 2
				+ road * 25
				+ #bad * 60
				+ math.max(0, off - 25) * 0.45
				+ math.max(0, far - 85) * 0.3
			table.insert(list, {
				cost = cost,
				x = x,
				z = z,
				wx = wx,
				wz = wz,
				un = high - low,
				low = low,
				n = n,
				widest = widest,
				most = most,
				road = road,
				bad = table.concat(bad, " "),
			})
		end
	end
	table.sort(list, function(p, q)
		return p.cost < q.cost
	end)
	print(row.key, row.name, "ground", math.floor(Ground.Floor(row.x, row.z) * 10) / 10)
	local got = {}
	for _, p in list do
		local new = true
		for _, q in got do
			new = new and (q.x - p.x) ^ 2 + (q.z - p.z) ^ 2 > 45 ^ 2
		end
		if new then
			table.insert(got, p)
			print(
				string.format(
					"  x %4d z %4d  cost %3d  uneven %4.1f low %5.1f  things %d %s %.0f  road %.2f %s  world %d,%d",
					p.x,
					p.z,
					p.cost,
					p.un,
					p.low,
					p.n,
					p.widest,
					p.most,
					p.road,
					p.bad,
					p.wx,
					p.wz
				)
			)
			if #got == 5 then
				break
			end
		end
	end
end
