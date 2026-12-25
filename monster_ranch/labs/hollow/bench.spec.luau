--[[
	What the Hills cost in a frame while all of them sleep and nobody is near, with the true client: once with a look into the store in every
	frame (as it was until 24 Dec), once as it is. Says numbers and asserts nothing about them: the PC is busy.

		python tools/line.py hills + test labs/hollow/bench.spec.luau --jobs 1 --limit 600
]]
return function(t)
	local Config = t.Shared("Hills", "Config")
	local start = require("../../systems/hills/tests/Whole")(t).start

	t.describe("Hills at rest", function()
		t.it("costs so much a frame", function()
			local w = start(Config.ByKey.g_toon_1, 1)
			local c = w.c
			w.Mount:Put(w.players[1].p, 0, w.h:System("Land"):Height(0, 0), 0, "test")
			c:Advance(5)
			t.expect(w.Hills:Awake()).toBe(nil)
			local Hills, best = c.kernel:Get("Hills"), {}
			local names: { [string]: boolean } = {}
			for _ = 1, 4 do
				for _, asks in { 0, 0.25 } do
					Hills.Asks = asks
					c:Advance(0.5)
					c.kernel.Steps:Reset()
					c:Advance(5, 1 / 60)
					for _, row in c.kernel.Steps:Costs() do
						names[row.name] = true
						if string.find(row.name, "Hills") and row.calls > 0 then
							best[asks] = math.min(best[asks] or math.huge, row.averageMs)
						end
					end
				end
			end
			if not best[0.25] then
				local list = {}
				for name in names do
					table.insert(list, name)
				end
				error("no step of the Hills among " .. table.concat(list, ", "))
			end
			require("@lune/fs").writeFile(
				"build/bench_hills.txt",
				string.format(
					"Hills at rest: %.3f ms a frame asking every frame, %.3f ms asking four times a second",
					best[0],
					best[0.25]
				)
			)
			t.expect(best[0.25] > 0).toBe(true)
		end)
	end)
end
