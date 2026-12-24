--!native
--!optimize 2
--[[
	The rules of systems/hero/tests/pieces.spec for a few pieces, in seconds, while one works on them:

		lune run systems/hero_hair/tools/weigh hair/candle mask/windscarf ...      no names: everything in systems/hero_hair

	Triangles with ink near and far, how much of the eyes it hides, and for hair whether skin shows anywhere, also with the
	front and the back of others (hair/spark, hair/starfall and its neighbour). --weight: the triangles only.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local V3 = roblox.Vector3
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Looks = Loader.get("Systems.Hero.Looks")

local MOST = { hair = 10000, halo = 1600, hat = 4000, ears = 1800, horns = 2400, glasses = 1200, mask = 1600 }
local FRONT = { hair = 0.2, glasses = 1, mask = 1, hat = 0.1 }

local function piece(path: string): any
	for _, folder in fs.readDir("systems") do
		if string.sub(folder, 1, 4) == "hero" and fs.isFile("systems/" .. folder .. "/src/shared/Wear/" .. path .. ".luau") then
			local name = string.gsub("_" .. folder, "_(%l)", string.upper)
			return Loader.get("Systems." .. name .. ".Wear." .. string.gsub(path, "/", "."))
		end
	end
	error("no piece " .. path, 0)
end

local paths, quick = {}, false
for _, a in process.args do
	if a == "--weight" then
		quick = true
	else
		table.insert(paths, a)
	end
end
if #paths == 0 then
	local home = "systems/hero_hair/src/shared/Wear"
	for _, slot in fs.readDir(home) do
		for _, file in fs.readDir(home .. "/" .. slot) do
			table.insert(paths, slot .. "/" .. string.match(file, "^%w+"))
		end
	end
end

local function covers(group: any): number
	local v, f, c = group.vertices, group.face, group.centre
	local hidden, all = 0, 0
	for side = -1, 1, 2 do
		for i = -2, 2 do
			for j = -2, 2 do
				all += 1
				local px, py = side * 0.42 + i * 0.08, 4.0 + j * 0.09
				for k = 1, #f, 3 do
					local a, b, d = f[k] * 3, f[k + 1] * 3, f[k + 2] * 3
					if v[a] + c.Z > -0.6 then
						continue
					end
					local ax, ay = v[a - 2] + c.X - px, v[a - 1] + c.Y - py
					local bx, by = v[b - 2] + c.X - px, v[b - 1] + c.Y - py
					local dx, dy = v[d - 2] + c.X - px, v[d - 1] + c.Y - py
					local one, two, three = ax * by - ay * bx, bx * dy - by * dx, dx * ay - dy * ax
					if (one > 0 and two > 0 and three > 0) or (one < 0 and two < 0 and three < 0) then
						hidden += 1
						break
					end
				end
			end
		end
	end
	return hidden / all
end

local function first(rows: any, way: any): string?
	local M = Wear.Figure.M.head
	local up = if math.abs(way.Y) > 0.9 then V3.xAxis else V3.yAxis
	local a = way:Cross(up).Unit
	local b = way:Cross(a)
	local ax, ay, az, bx, by, bz, wx, wy, wz = a.X, a.Y, a.Z, b.X, b.Y, b.Z, way.X, way.Y, way.Z
	local mx, my, mz = M.X, M.Y, M.Z
	local best, name = -math.huge, nil
	for _, row in rows do
		local group, tri = row[1], row[2]
		for k = 1, #tri, 9 do
			local px, py, pz = tri[k] - mx, tri[k + 1] - my, tri[k + 2] - mz
			local qx, qy, qz = tri[k + 3] - mx, tri[k + 4] - my, tri[k + 5] - mz
			local rx, ry, rz = tri[k + 6] - mx, tri[k + 7] - my, tri[k + 8] - mz
			local au, av = px * ax + py * ay + pz * az, px * bx + py * by + pz * bz
			local bu, bv = qx * ax + qy * ay + qz * az, qx * bx + qy * by + qz * bz
			local cu, cv = rx * ax + ry * ay + rz * az, rx * bx + ry * by + rz * bz
			local one, two, three = au * bv - av * bu, bu * cv - bv * cu, cu * av - cv * au
			if (one >= 0 and two >= 0 and three >= 0) or (one <= 0 and two <= 0 and three <= 0) then
				local sum = one + two + three
				if math.abs(sum) > 1e-9 then
					local depth = (three * (qx * wx + qy * wy + qz * wz) + two * (px * wx + py * wy + pz * wz) + one * (rx * wx + ry * wy + rz * wz))
						/ sum
					if depth > best then
						best, name = depth, group
					end
				end
			end
		end
	end
	return name
end

local bad = 0
local function fault(text: string)
	bad += 1
	print("  FAULT " .. text)
end

for _, path in paths do
	local slot = string.match(path, "^%w+")
	local sums = {}
	for _, far in { false, true } do
		local w = Wear.new(Looks.storm.colours)
		if far then
			w:Far()
		end
		w:Make(piece(path), Looks.storm)
		local hero = w:Finish()
		local sum = 0
		for _, own in hero.pieces do
			sum += own.triangles + own.ink
		end
		table.insert(sums, sum)
		for _, group in hero.groups do
			if not group.core and not group.ink and (group.transparency or 0) < 0.7 then
				local much = covers(group)
				if much > (FRONT[slot] or 0) then
					fault(string.format("hides %d %% of the eyes (%s, %s)", much * 100, tostring(group.name), if far then "far" else "near"))
				end
			end
			for _, ids in group.ids do
				if #ids > 4 then
					fault("more than 4 bones")
					break
				end
			end
		end
	end
	local most = MOST[slot] or 0
	print(string.format("%-20s %5d of %5d near  %5d of %5d far", path, sums[1], most, sums[2], most * 0.3))
	if sums[1] > most or sums[2] > most * 0.3 then
		fault("too many triangles")
	end
	if slot == "hair" and not quick then
		local others = { "hair/spark", "hair/starfall" }
		if path ~= paths[1] and string.match(paths[1], "^hair") then
			table.insert(others, paths[1])
		end
		local pairs_ = { { path, path } }
		for _, other in others do
			table.insert(pairs_, { path, other })
			table.insert(pairs_, { other, path })
		end
		for _, two in pairs_ do
			local w = Wear.new(Looks.storm.colours)
			w:Make(piece(two[1]), Looks.storm, piece(two[2]))
			Wear.Head.make(w, { ears = false }) -- an ear that is seen is no bald spot; the skin behind it is looked at
			local rows = {}
			for _, group in w:Finish().groups do
				if group.ink then
					continue
				end
				local v, c, out = group.vertices, group.centre, table.create(#group.face * 3)
				for _, n in group.face do
					table.insert(out, v[n * 3 - 2] + c.X)
					table.insert(out, v[n * 3 - 1] + c.Y)
					table.insert(out, v[n * 3] + c.Z)
				end
				table.insert(rows, { group.name, out })
			end
			for turn = 0, 345, 15 do
				local low = if turn <= 45 or turn >= 315 then 55 elseif turn <= 75 or turn >= 285 then 40 else 0
				for height = low, 85, 17 do
					local t, e = math.rad(turn), math.rad(height)
					local met = first(rows, V3.new(math.sin(t) * math.cos(e), math.sin(e), -math.cos(t) * math.cos(e)))
					if met == nil or met == "face" or met == "skin" then
						fault(string.format("%s before %s: bald at %d around, %d up", two[1], two[2], turn, height))
					end
				end
			end
		end
	end
end
print(if bad == 0 then "all good" else bad .. " faults")
process.exit(if bad == 0 then 0 else 1)
