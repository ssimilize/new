-- Finds places for games: lune run systems/land/tools/flat -- toon <radius> <how many> [road = at most so many studs from a road] [apart]
--   dry, level inside the radius, away from every spot; prints x z (from the middle of the land), rise, distance to the next road
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local id, r, many = args[1], tonumber(args[2]) :: number, tonumber(args[3]) :: number
local reach, apart = tonumber(args[4] or "60") :: number, tonumber(args[5] or "120") :: number
local Lands = Loader.get("Content.Lands")
Lands.choose() -- all nine, also those that are folded in this build
local Ground = Loader.get("Systems.Land.Ground")
local Spots = Loader.get("Systems.Land.Spots")
Loader.get("Systems.Land.Things")
local land = Lands.ById[id]
local found = {}
for x = -590, 590, 10 do
	for z = -590, 590, 10 do
		local wx, wz = land.x + x, land.z + z
		if not Spots.near(id, wx, wz, r) then
			local low, high, bad = math.huge, -math.huge, false
			for a = 0, 330, 30 do
				for _, k in { 0.5, 1 } do
					local px, pz = wx + math.cos(math.rad(a)) * r * k, wz + math.sin(math.rad(a)) * r * k
					local h, road = Ground.Fine(px, pz)
					bad = bad or h < 2 or road > 0 or Ground.Top(px, pz) ~= nil
					low, high = math.min(low, h), math.max(high, h)
				end
			end
			if not bad and high - low < 3 then
				local near = 999
				for a = 0, 345, 15 do
					for d = r, r + reach, 6 do
						if
							d < near
							and Ground.Road(
									wx + math.cos(math.rad(a)) * d,
									wz + math.sin(math.rad(a)) * d
								)
								> 0.5
						then
							near = d
						end
					end
				end
				if near < 999 then
					table.insert(found, { x, z, high - low, near })
				end
			end
		end
	end
end
table.sort(found, function(a, b)
	return a[3] * 10 + a[4] * 0.3 < b[3] * 10 + b[4] * 0.3
end)
local kept = {}
for _, f in found do
	local ok = #kept < many
	for _, k in kept do
		ok = ok and (k[1] - f[1]) ^ 2 + (k[2] - f[2]) ^ 2 > apart * apart
	end
	if ok then
		table.insert(kept, f)
		print(string.format("%d %d   rise %.1f   road %d", f[1], f[2], f[3], f[4]))
	end
end
print(#found .. " possible")
