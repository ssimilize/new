--[[
	Is anything of an outfit drawn out like chewing gum when she moves? lune run systems/hero_wear/tools/stretch dontletgo taketwo
	Dresses the whole set, lets her stand, run, fall and fly, and names every place where an edge gets much longer than it was sewn:
	one end hangs on the head, the other on a tail that swings (the two sides of the | in a line). In a picture it is a flat plank without an outline, and one sees it
	only in the one pose that swings far enough. No name = every set. Prints piece by piece the place in the bind pose (x: her right, y: up, z: behind).
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway

local home: { [string]: string } = {}
local sets: { [string]: { string } } = {}
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) == "hero" and fs.isDir(root) then
		local system = string.gsub("_" .. folder, "_(%l)", string.upper)
		for _, slot in fs.readDir(root) do
			if table.find({ "aura", "awakening", "entrance", "trail", "steps" }, slot) then
				continue
			end
			for _, file in if fs.isDir(root .. "/" .. slot) then fs.readDir(root .. "/" .. slot) else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					local place = "Systems." .. system .. ".Wear." .. slot .. "." .. id
					local set = Loader.get(place).set
					home[slot .. "/" .. id] = place
					if set then
						sets[set] = sets[set] or {}
						table.insert(sets[set], slot .. "/" .. id)
					end
				end
			end
		end
	end
end

local ACTS = {
	{ "stand", Vector3.zero },
	{ "run", Vector3.new(0, 0, 14) },
	{ "fall", Vector3.new(0, 24, 4) },
	{ "fly", Vector3.new(0, 0, 30) },
	{ "tuck", Vector3.new(0, -20, 10) },
}
local names = {}
for set in sets do
	if #process.args == 0 or table.find(process.args, set) then
		table.insert(names, set)
	end
end
table.sort(names)
local faults = 0
-- What her own shirt does under the arms is no fault of an outfit (and hardly one at all): body = the places of a hero without one.
local body: { [string]: boolean }?
local function measure(set: string, pieces: { string }): { any }
	local look = table.clone(PALETTES[set] or PALETTES.stillwet)
	look.pieces = pieces
	local hero = Wear.dress(look, function(path: string)
		return Loader.get(home[path])
	end, false)
	local found: { [string]: any } = {}
	-- Whose bone is it? A joint of her body, or a chain with its name.
	local whose: { [number]: string } = {}
	for joint, index in Figure.INDEX do
		whose[index] = joint
	end
	for _, chain in hero.chains do
		for i, bone in chain.bones do
			whose[bone] = tostring(chain.name) .. " " .. i
		end
	end
	for _, act in ACTS do
		local mover, sway = Poses.new(act[1]), Sway.new(hero.chains)
		mover.Hold = true
		mover:Set(act[1])
		local out = Figure.rest()
		for step = 1, 60 do
			mover:Step(1 / 30)
			Figure.solve(mover:Root(roblox.CFrame.new()), mover.angles, out)
			sway:Step(1 / 30, out, { wings = mover.wings, hands = mover.hands, wind = act[2] })
			if step % 20 ~= 0 then
				continue
			end
			-- (The joints of her body come first in the numbering, then what sways.)
			local known = {}
			local function moved(bone: number): any
				local warp = sway.warps[bone] or known[bone]
				if not warp then
					warp = Figure.warp(out, roblox.CFrame.identity, bone)
					known[bone] = warp
				end
				return warp
			end
			for _, group in hero.groups do
				if group.ink then
					continue
				end
				local v, c, spots = group.vertices, group.centre, {}
				local function spot(n: number): any
					local p = spots[n]
					if not p then
						local x = Vector3.new(v[n * 3 - 2] + c.X, v[n * 3 - 1] + c.Y, v[n * 3] + c.Z)
						local sum = Vector3.zero
						for k, bone in group.ids[n] do
							sum += moved(bone) * x * group.shares[n][k]
						end
						p = { x, sum }
						spots[n] = p
					end
					return p
				end
				local f = group.face
				for i = 1, #f, 3 do
					for e = 0, 2 do
						local one, two = f[i + e], f[i + (e + 1) % 3]
						if one > two then
							continue
						end
						local a, b = spot(one), spot(two)
						local before, after = (a[1] - b[1]).Magnitude, (a[2] - b[2]).Magnitude
						-- (Between her legs cloth is drawn out in every deep crouch; nobody sees that.)
						local crotch = a[1].Y < 1.75 and math.abs(a[1].X) < 0.3 and math.abs(a[1].Z) < 0.5
						if after > before * 2.6 and after > before + 0.4 and not crotch then
							local m = (a[1] + b[1]) / 2
							local key = string.format("%.0f %.0f %.0f", m.X * 2, m.Y * 2, m.Z * 2)
							if not found[key] or found[key].by < after - before then
								local function hangs(n: number): string
									local all = {}
									for k, bone in group.ids[n] do
										if group.shares[n][k] > 0.15 then
											table.insert(all, whose[bone] or tostring(bone))
										end
									end
									return table.concat(all, " + ")
								end
								found[key] = {
									by = after - before,
									pose = act[1],
									at = m,
									before = before,
									after = after,
									what = hangs(one) .. "  |  " .. hangs(two),
								}
							end
						end
					end
				end
			end
		end
	end
	local list = {}
	for key, one in found do
		if not (body and body[key]) then
			one.key = key
			table.insert(list, one)
		end
	end
	table.sort(list, function(a, b)
		return a.by > b.by
	end)
	return list
end

local bare = {}
for _, one in measure("stillwet", {}) do
	bare[one.key] = true
end
body = bare
for _, set in names do
	local list = measure(set, sets[set])
	print(string.format("%-14s %s", set, if #list == 0 then "good" else #list .. " places are drawn out"))
	faults += math.min(#list, 1)
	if #list == 0 then
		continue
	end
	-- Whose fault is it? Each piece alone.
	for _, piece in sets[set] do
		local own = measure(set, { piece })
		for i = 1, math.min(#own, 3) do
			local one = own[i]
			print(
				string.format(
					"    %-22s %-5s from %.2f to %.2f studs at %5.2f %5.2f %5.2f   %s",
					if i == 1 then piece .. (if #own > 3 then " (" .. #own .. ")" else "") else "",
					one.pose,
					one.before,
					one.after,
					one.at.X,
					one.at.Y,
					one.at.Z,
					one.what
				)
			)
		end
	end
end
print(if faults == 0 then "all good" else faults .. " of " .. #names .. " outfits")
