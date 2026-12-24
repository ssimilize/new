-- Which things of the three open lands does plush get over, from four sides, as a kitten and as a horse?  lune run labs/body/climbs
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Solids, Motion, Shapes =
	Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion"), Loader.get("Systems.Mount.Shapes")
local Stuffs = Loader.get("Content.Stuffs")
local bad, all = {}, 0
for recipe in Shapes do
	if
		not (
			string.find(recipe, "^toon/")
			or string.find(recipe, "^plush/")
			or string.find(recipe, "^jelly/")
		)
	then
		continue
	end
	for size = 0, 1 do
		local solids = Solids.new()
		solids:Set("a", recipe, 0, 0, 0, 0, 1, {})
		local thing = solids:Get("a")
		if not thing or thing.tall < 8 or thing.tall > 60 or thing.deck or thing.soft then
			continue
		end
		local world = {
			ground = function()
				return 0
			end,
		}
		for _, name in { "Floor", "Push", "Roof" } do
			world[string.lower(name)] = function(...)
				return solids[name](solids, ...)
			end
		end
		local over, line = 0, ""
		for side = 0, 3 do
			local a = side * math.pi / 2
			local dx, dz = math.sin(a), math.cos(a)
			local far = thing.wide * 1.4 + 6
			local me = Motion.new(-dx * far, 0, -dz * far, 0, size)
			me.law = Stuffs.ById.plush.move
			local top, climbed = 0, false
			for _ = 1, 60 * 12 do
				for _, what in Motion.step(me, { x = dx, z = dz, hold = false }, 1 / 60, world) do
					if what[1] == "climbs" then
						climbed = true
					end
				end
				top = math.max(top, me.y)
				if me.x * dx + me.z * dz > far then
					break
				end
			end
			local past = me.x * dx + me.z * dz > far or top > thing.tall * 0.85
			if past or not climbed then
				over += 1
			else
				line ..= string.format("  %d:%.0f", side, top)
			end
			all += 1
		end
		if over < 4 then
			table.insert(
				bad,
				string.format("%-28s size %d tall %3.0f stuck at%s", recipe, size, thing.tall, line)
			)
		end
	end
end
table.sort(bad)
print(#bad .. " things with a side where she hangs, of " .. all / 4)
for i = 1, math.min(#bad, 45) do
	print(bad[i])
end
