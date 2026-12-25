-- Faults that a strict reader has found (previews/reports/bugs_new_plays.md); the numbers are those of the report.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PlaysPhone = require("./Phone")

	describe("plays on a phone", function()
		-- Told by the lane "start", checked here: from the meadow beside it straight towards its middle, as a child runs.
		for _, land in { "toon", "plush", "jelly" } do
			it("17. one can run onto the lawn of " .. land, function()
				local g = PlaysPhone(t, { land = land, x = 0, z = -88 })
				g.Live(1)
				local from = g.Mount:Place().Position
				g.Live(9, function()
					local at = g.Mount:Place().Position
					g.Thumb(g.w.at.x - at.X, g.w.at.z - at.Z)
				end)
				local at = g.Mount:Place().Position
				local r = math.sqrt((at.X - g.w.at.x) ^ 2 + (at.Z - g.w.at.z) ^ 2)
				print(land, "grass at", g.w.at.y, "she began at", from.Y, "is at", at.Y, "from the middle", r)
				expect(r < 40).toBe(true)
				expect(g.w.Plays:_lawn(land):_on(g.p)).toBe(true)
			end)
		end
	end)
end
