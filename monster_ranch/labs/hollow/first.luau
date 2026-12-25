--[[
	Where the roads of a land first show the whole of a Hill, on the true ground; no picture, no slot. For the scenes and for whoever lays roads.

		lune run labs/hollow/first [key]        without a key all Hills of the open lands

	Walks every road within 700 studs, eye 11 over the ground: how much of her the ground leaves free (points up her body, left and right).
	Only the ground hides here; trees do not count.
]]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Config = Loader.get("Systems.Hills.Config")
local Ground = Loader.get("Systems.Land.Ground")

local function free(ex, ey, ez, x, y, z)
	local far = math.sqrt((x - ex) ^ 2 + (z - ez) ^ 2)
	for d = 12, far - 70, 12 do
		local u = d / far
		if Ground.Floor(ex + (x - ex) * u, ez + (z - ez) * u) > ey + (y - ey) * u then
			return false
		end
	end
	return true
end

for _, row in Config.Rows do
	if process.args[1] == nil or process.args[1] == row.key then
		local base, turn = Ground.Floor(row.x, row.z), math.rad(row.turn)
		local list = {}
		for x = row.x - 700, row.x + 700, 14 do
			for z = row.z - 700, row.z + 700, 14 do
				local far = math.sqrt((x - row.x) ^ 2 + (z - row.z) ^ 2)
				if far > 150 and far < 700 and Ground.Road(x, z) > 0.6 then
					local eye = Ground.Floor(x, z) + 11
					local seen, all = 0, 0
					local ax, az = -(z - row.z) / far, (x - row.x) / far
					for up = 10, 90, 20 do
						for side = -60, 60, 40 do
							all += 1
							if free(x, eye, z, row.x + ax * side, base + up, row.z + az * side) then
								seen += 1
							end
						end
					end
					-- Her own frame: x to her side, z before her face.
					local dx, dz = x - row.x, z - row.z
					local lx = dx * math.cos(turn) - dz * math.sin(turn)
					local lz = dx * math.sin(turn) + dz * math.cos(turn)
					table.insert(list, { far = far, seen = seen / all, x = lx, z = lz, wx = x, wz = z })
				end
			end
		end
		table.sort(list, function(a, b)
			return a.far > b.far
		end)
		print(string.format("%s %s: %d points of road", row.key, row.name, #list))
		local said = 0
		for _, p in list do
			-- One each 60 studs of distance, the best of them.
			local bucket = math.floor(p.far / 60)
			if bucket ~= said then
				local best = p
				for _, q in list do
					if math.floor(q.far / 60) == bucket and q.seen > best.seen then
						best = q
					end
				end
				said = bucket
				print(
					string.format(
						"  %3d studs away  %3d%% of her free  from her (%4d, %4d)  %3d degrees off her nose  world %d, %d",
						best.far,
						best.seen * 100,
						best.x,
						best.z,
						math.deg(math.atan2(best.x, best.z)),
						best.wx,
						best.wz
					)
				)
			end
		end
	end
end
