-- What the big moments cost: particles, debris, emitters, script time. Writes the table for README.md to
-- build/effects/costs_moments.md and fails when a moment costs more than a weak phone can pay.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")
	local roblox = require("@lune/roblox")
	local Vector3 = roblox.Vector3
	local Worlds = t.Content("Worlds")

	local LIST: { { any } } = {
		{ "bang, 20 kg", "bang", { kg = 20 } },
		{ "bang, 4 t", "bang", { kg = 4000 } },
		{ "bang, 100 t", "bang", { kg = 100000 } },
		{ "fullbeat", "fullbeat" },
		{ "record", "record" },
		{ "bullseye", "bullseye" },
		{ "together", "together" },
		{ "birth", "birth", { size = 6 } },
		{ "first", "first" },
		{ "page", "page" },
		{ "land.light", "land.light" },
		{ "land.heavy", "land.heavy" },
		{ "land.giant", "land.giant" },
		{ "hazard", "hazard" },
	}
	for _, rarity in { "common", "uncommon", "rare", "legendary" } do
		table.insert(LIST, { "hatch, " .. rarity, "hatch", { rarity = rarity } })
	end
	for _, name in { "floor", "evolve", "fever" } do
		for _, world in Worlds.List do
			table.insert(LIST, { name .. ", " .. world.id, name, { craft = world.id }, name })
		end
	end

	-- One moment on a stage of its own at this quality.
	local function measure(level: number): { any }
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(3)
		local fx = c.kernel.Core.Stage.Fx
		local spent, worst, deep = 0, 0, 0
		for _, name in { "_step", "_play" } do
			local inner = fx[name]
			fx[name] = function(...)
				local from = os.clock()
				deep += 1
				inner(...)
				deep -= 1
				if deep == 0 then
					spent += (os.clock() - from) * 1000
				end
			end
		end
		local rows = {}
		for _, one in LIST do
			local row = { name = one[1], group = one[4], emitters = 0, chunks = 0, worst = math.huge }
			for _ = 1, 3 do -- the quietest of three: other programs run on this computer
				c:Advance(10, 1 / 10) -- the pools are empty again
				fx:Quality(level)
				local sent = fx.Sent
				spent, worst = 0, 0
				c.kernel.Core.Stage.Moment(one[2], Vector3.new(0, 3, 0), one[3])
				for _ = 1, 90 do
					c:Advance(1 / 30, 1 / 30)
					worst = math.max(worst, spent)
					spent = 0
					local busy, flying = 0, 0
					for _, entry in fx._emitters do
						busy += if entry.ends > fx._time then 1 else 0
					end
					for _, chunk in fx._chunks do
						flying += if chunk.ends > fx._time then 1 else 0
					end
					row.emitters, row.chunks = math.max(row.emitters, busy), math.max(row.chunks, flying)
				end
				row.sent, row.worst = fx.Sent - sent, math.min(row.worst, worst)
			end
			table.insert(rows, row)
		end
		return rows
	end

	describe("Stage, what moments cost", function()
		it("every moment stays within the budget on the weakest and the best phone", function()
			local weak, best = measure(1), measure(3)
			local lines = {
				"| Moment | Particles, weak / best | Debris | Emitters | Worst frame of script, ms |",
				"|---|---|---|---|---|",
			}
			local over, groups = {}, {}
			for index, a in weak do
				local b = best[index]
				if
					a.sent > 160
					or b.sent > 420
					or a.chunks > 10
					or b.chunks > 48
					or a.emitters > 14
					or b.emitters > 40
				then
					table.insert(over, string.format("%s: %d and %d particles", a.name, a.sent, b.sent))
				end
				local group = a.group and groups[a.group]
				if a.group and not group then
					group = {
						name = a.group .. " (the dearest of nine crafts)",
						at = #lines + 1,
						a = table.clone(a),
						b = table.clone(b),
					}
					groups[a.group] = group
					table.insert(lines, "")
				end
				if group then
					for key, value in a do
						if type(value) == "number" then
							group.a[key] = math.max(group.a[key], value)
							group.b[key] = math.max(group.b[key], b[key])
						end
					end
					a, b = group.a, group.b
				end
				local line = string.format(
					"| %s | %d / %d | %d / %d | %d / %d | %.1f / %.1f |",
					if group then group.name else a.name,
					a.sent,
					b.sent,
					a.chunks,
					b.chunks,
					a.emitters,
					b.emitters,
					a.worst,
					b.worst
				)
				if group then
					lines[group.at] = line
				else
					table.insert(lines, line)
				end
			end
			fs.writeDir(t.Root .. "/build/effects")
			fs.writeFile(t.Root .. "/build/effects/costs_moments.md", table.concat(lines, "\n") .. "\n")
			expect(over).toEqual({})
		end)
	end)
end
