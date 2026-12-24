--[[
	Springs that two parts share by mistake: lune run systems/hero_wear/tools/springs [ids]      (no ids: every piece of hero_*)
	Move.spring(own, key, ...) keeps its state under `key`, and `own` belongs to the whole chain, not to one bone. Two bones that both
	say "x" pull one spring to two goals: it stands between them and neither goes where it was told. Nothing fails, it only looks
	limp, or lies in the wrong place. So the key of a chain with many bones carries its number: "x" .. i
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
local roblox = require("@lune/roblox")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local Poses, Figure, Sway, Move = Wear.Poses, Wear.Figure, Wear.Sway, Loader.get("Packages.Wear.Move")

-- (Pieces read Move.spring when they are called or when they are loaded: so the wrapper stands there before any of them is.)
local seen: { [any]: { [any]: { number } } } = {}
local spring = Move.spring
Move.spring = function(own: any, key: any, goal: number, ...): number
	local mine = seen[own]
	if not mine then
		mine = {}
		seen[own] = mine
	end
	local list = mine[key]
	if not list then
		list = {}
		mine[key] = list
	end
	table.insert(list, goal)
	return spring(own, key, goal, ...)
end

local NOT = {
	aura = true,
	entrance = true,
	awakening = true,
	steps = true,
	trail = true,
	strike = true,
	frame = true,
}
local want = {}
for _, id in process.args do
	want[id] = true
end
local bad, all = 0, 0
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) ~= "hero" or not fs.isDir(root) then
		continue
	end
	local system = string.gsub("_" .. folder, "_(%l)", string.upper)
	for _, slot in fs.readDir(root) do
		if NOT[slot] or not fs.isDir(root .. "/" .. slot) then
			continue
		end
		for _, file in fs.readDir(root .. "/" .. slot) do
			local id = string.match(file, "^(%w+)%.luau$")
			if not id or (next(want) and not want[id]) then
				continue
			end
			local piece = Loader.get("Systems." .. system .. ".Wear." .. slot .. "." .. id)
			local look = PALETTES[piece.set or "stillwet"] or PALETTES.stillwet
			local ok, hero = pcall(function()
				return Wear.dress(
					{ colours = look.colours, face = look.face, pieces = { slot .. "/" .. id } },
					function()
						return piece
					end
				)
			end)
			if not ok or #hero.failed > 0 then
				print(
					"  not dressed: "
						.. slot
						.. "/"
						.. id
						.. " "
						.. tostring(if ok then hero.failed[1] else hero)
				)
				continue
			end
			all += 1
			local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
			mover.Hold = true
			local out, found = Figure.rest(), {}
			for step = 1, 40 do
				if step == 20 then
					mover:Set("fly")
				end
				mover:Step(1 / 30)
				Figure.solve(mover:Root(CFrame.new(step * 0.2, 0, -step * 0.3)), mover.angles, out)
				table.clear(seen)
				sway:Step(1 / 30, out, {
					wings = mover.wings,
					hands = mover.hands,
					wind = Vector3.new(4, 2, 3),
					event = if step > 10 then "star" else nil,
					since = step / 30,
				})
				for _, mine in seen do
					for key, list in mine do
						if #list > 1 then
							local low, high = math.huge, -math.huge
							for _, v in list do
								low, high = math.min(low, v), math.max(high, v)
							end
							local one = found[key] or { 0, 0 }
							one[1], one[2] = math.max(one[1], #list), math.max(one[2], high - low)
							found[key] = one
						end
					end
				end
			end
			local words = {}
			for key, one in found do
				table.insert(
					words,
					string.format("%s by %d (goals up to %.2f apart)", tostring(key), one[1], one[2])
				)
			end
			if #words > 0 then
				table.sort(words)
				bad += 1
				print(slot .. "/" .. id .. ": " .. table.concat(words, ", "))
			end
		end
	end
end
print(string.format("%d pieces, %d share springs", all, bad))
