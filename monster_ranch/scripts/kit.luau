--[[
	Prints what the recipes of all systems come to: triangles, plain parts, compute time, in the order they are baked.

		lune run scripts/kit                      every system
		lune run scripts/kit -- toon              only names that contain this
		lune run scripts/kit -- --of WorldToon    only this system: two seconds, the others are not even loaded
		lune run scripts/kit -- --fixtures        with the still life of core/tests/fixtures/fixture_kit

	Exits with 1 when something is over a limit or wrong. How to write a recipe: core/client/World/README.md.
]]

local process = require("@lune/process")

local Loader = require("./runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)

local only: string? = nil
local of: string? = nil
for i, arg in process.args do
	if arg == "--fixtures" then
		Loader.mount("core/tests/fixtures")
	elseif arg == "--of" then
		of = process.args[i + 1]
	elseif process.args[i - 1] == "--of" then
		continue
	elseif arg ~= "--" then
		only = arg
	end
end

local Recipes = Loader.get("Packages.Craft.Recipes")
local systems: any = Loader.game:GetService("ReplicatedStorage").Systems
if of then
	local one = systems[of]
	systems = {
		GetChildren = function()
			return { one }
		end,
	}
end
local list, problems = Recipes.collect(systems)

print(string.format("%-26s %9s %6s %6s %7s", "recipe", "triangles", "pieces", "plain", "ms"))
local shares, most, order = {}, {}, {} -- the limit is for what ONE system makes for one world, as core/tests/Kit.spec counts it
for _, entry in list do
	if only and not string.find(entry.name, only, 1, true) then
		continue
	end
	local start = os.clock()
	local ok, result = pcall(Recipes.compute, entry)
	local spent = (os.clock() - start) * 1000
	if not ok then
		table.insert(problems, entry.name .. ": " .. tostring(result))
		continue
	end
	for _, problem in Recipes.judge(result) do
		table.insert(problems, entry.name .. ": " .. problem)
	end
	local share = entry.world .. " of " .. entry.system
	if not shares[share] then
		shares[share] = 0
		most[share] = Recipes.most(entry.world, entry.system)
		table.insert(order, share)
	end
	shares[share] += result.triangles
	print(
		string.format(
			"%-26s %9d %6d %6d %7.1f%s",
			entry.name,
			result.triangles,
			#result.pieces,
			#result.plain,
			spent,
			if entry.landmark then "  landmark" else ""
		)
	)
end
for _, share in order do
	print(string.format("%-26s %9d of %d", share, shares[share], most[share]))
	if shares[share] > most[share] then
		table.insert(problems, share .. ": too many triangles")
	end
end
if #list == 0 then
	print("no recipes yet: systems/<id>/src/shared/Kit.luau")
end
for _, problem in problems do
	print("WRONG " .. problem)
end
process.exit(if #problems > 0 then 1 else 0)
