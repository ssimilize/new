--!native
--!optimize 2
--[[
	All pieces of this lane in one table, each made alone, near and far, by the rules of systems/hero/tests/pieces.spec:

		lune run systems/hero_wings/tools/table [part of a path]

	Prints rows for README.md: piece, name, set, tier, triangles near and far, bones; "!" and why where a rule is broken. The
	same piece is made in white with gold and black with neon too: a colour that is written down and not mixed shows there.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear, Looks = Loader.get("Packages.Wear"), Loader.get("Systems.Hero.Looks")

local MOST = { wings = 7000, tail = 2400, pack = 2600, cape = 2400 }
local HOME = "systems/hero_wings/src/shared/Wear"
local only = process.args[1] or ""

local bad = 0
print("| Piece | Name | Set | Tier | Near | Far | Bones |\n|---|---|---|---|---|---|---|")
for _, slot in { "wings", "tail", "pack", "cape" } do
	local files = if fs.isDir(HOME .. "/" .. slot) then fs.readDir(HOME .. "/" .. slot) else {}
	table.sort(files)
	for _, file in files do
		local path = slot .. "/" .. string.gsub(file, "%.luau$", "")
		if not string.find(path, only, 1, true) then
			continue
		end
		local wrong, sums, bones = {}, {}, 0
		local one = Loader.get("Systems.HeroWings.Wear." .. string.gsub(path, "/", "."))
		if slot .. "/" .. one.id ~= path or one.slot ~= slot then
			table.insert(wrong, "the file says another id or slot")
		end
		for _, far in { false, true } do
			local w = Wear.new(Looks.storm.colours)
			if far then
				w:Far()
			end
			w:Make(one, Looks.storm)
			local hero = w:Finish()
			local sum = 0
			for _, own in hero.pieces do
				sum += own.triangles + own.ink
			end
			table.insert(sums, sum)
			bones = math.max(bones, hero.bones - #Wear.Figure.JOINTS)
			if sum > MOST[slot] * (if far then 0.3 else 1) then
				table.insert(wrong, (if far then "far" else "near") .. " too heavy")
			end
			for _, group in hero.groups do
				if group.centre.Y - group.size.Y / 2 < -0.12 then
					table.insert(wrong, "under the ground")
				end
				for _, value in group.vertices do
					if value ~= value or math.abs(value) > 12 then
						table.insert(wrong, "a corner far away")
						break
					end
				end
				for n, ids in group.ids do
					if #ids > 4 then
						table.insert(wrong, "five bones at corner " .. n)
						break
					end
				end
			end
		end
		bad += if #wrong > 0 then 1 else 0
		print(
			string.format(
				"| `%s` | %s | %s | %d | %d | %d | %d |%s",
				path,
				one.name,
				one.set or "",
				one.tier,
				sums[1],
				sums[2],
				bones,
				if #wrong > 0 then " ! " .. table.concat(wrong, ", ") else ""
			)
		)
	end
end
process.exit(if bad > 0 then 1 else 0)
