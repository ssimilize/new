-- How long does she wait, warm, until the giants leave her a free time? On the real clock, warm after so many minutes. (labs only)
return function(t)
	t.describe("Warm waits", function()
		t.it("measured", function()
			local Config = t.Shared("Warm", "Config")
			local out = {}
			for _, minutes in { 3, 8, 13, 18, 25, 35, 45 } do
				local due = math.ceil(1_800_000_720 / Config.EVERY) * Config.EVERY + (Config.FIRST or 0)
				local h = t.TestKernel.new({
					systems = {
						"big",
						"bag",
						"land",
						"friends",
						"mount",
						"wild",
						"hold",
						"story",
						"home",
						"nests",
						"hills",
						"warm",
					},
					startTime = due - 900,
				})
				local p = h:Join()
				h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
				local Warm = h:System("Warm")
				local waited = 0
				while not Warm:Now() and waited < 4000 do
					h:Advance(10)
					waited += 10
				end
				local came = waited - 900
				h:Advance(minutes * 60)
				local see = Warm:Now()
				local phase, warm = see and see.phase, see and see.warm
				local land = see and see.land or "jelly"
				if phase == "cold" then
					see = Warm:Come(land, 1)
					h:Advance(3)
				end
				local now = h.kernel.Clock.Unix()
				local g = h:Client(p).global.Hills
				local w = g.wonder
				table.insert(
					out,
					`{minutes} min (came {came}, {phase} {warm}): waits {see and see.call and math.floor(
						see.call - now
					)} s; gong in {math.floor((g.next or 0) - now)}, wonder {w and w.land} {w and math.floor(
						w.at - now
					)} to {w and math.floor(w.till - now)}, awake {g.awake and true}`
				)
			end
			error(table.concat(out, "\n"))
		end)
	end)
end
