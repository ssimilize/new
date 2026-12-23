-- content/Ranch: nothing stands in the way of a jump, everything fits on the plot.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Ranch, Sky, Laws = t.Content("Ranch"), t.Content("Sky"), t.Content("Laws")

	describe("Ranch", function()
		it("keeps every spot on the plot, the giants behind it", function()
			for _, name in
				{ "SEESAW", "RUNUP", "PAD", "CRADLE", "JAR", "PILE", "RULER", "HILL", "GATE", "MEADOW" }
			do
				local spot = Ranch[name]
				expect(math.abs(spot.X) <= Sky.PLOT / 2 and math.abs(spot.Z) <= Sky.PLOT / 2).toBe(true)
			end
			expect(Ranch.BACK.Z - Ranch.BACK_RADIUS >= Sky.PLOT / 2).toBe(true)
			expect(Sky.RING + Ranch.BACK.Z + Ranch.BACK_RADIUS < Sky.FAR[2]).toBe(true)
		end)

		it("grows the seesaw with the jumper and keeps it off the pad", function()
			local before = 0
			for _, kg in { 20, 100, 1000, 10000, 100000, 1e9 } do
				local studs = Laws.bodyStuds(kg)
				local half, middle = Ranch.plank(studs)
				local stand, land = Ranch.ends(studs)
				expect(half >= before).toBe(true)
				before = half
				expect(stand.X > Ranch.SEESAW.X and land.X < Ranch.SEESAW.X and middle > 1).toBe(true)
				expect((Ranch.PAD - stand).Magnitude > Ranch.PAD_RADIUS + 10).toBe(true)
				expect(land.X > Ranch.RUNUP.X + 10).toBe(true)
			end
		end)
	end)
end
