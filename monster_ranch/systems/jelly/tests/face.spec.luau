-- Medusa's face: what stands where, whom she looks at, which mouth she has.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Face, Place = t.Shared("Jelly", "Face"), t.Shared("Jelly", "Place")
	local V = t.Roblox.Vector3.new

	describe("Her face", function()
		it("is walked on where one sees it, and goes down to the water at the rim", function()
			for _, at in { { 0, 20 }, { 60, 30 }, { -70, -20 }, { 20, -80 } } do
				local y = Place.face(Place.X + at[1], Place.Z + at[2])
				expect(math.abs(y - Face.skin(at[1], at[2])) < 1.2).toBe(true)
			end
			expect(Place.face(Place.X + 129, Place.Z) < 3).toBe(true)
			expect(Place.face(Place.X + 131, Place.Z)).toBe(nil)
			local last = nil
			for r = 0, 129, 0.5 do
				local y = Place.face(Place.X + r, Place.Z)
				expect(last == nil or math.abs(y - last) < 0.8).toBe(true) -- no wall on her
				last = y
			end
		end)

		it("squints at her own nose, each eye for itself, and looks up at whoever flies", function()
			local nose = Face.NOSE + V(0, 6, 0)
			local left, right = Face.gaze(Face.EYES[1], nose), Face.gaze(Face.EYES[2], nose)
			expect(left > 0 and right < 0).toBe(true) -- towards each other
			local _, up = Face.gaze(Face.EYES[1], V(0, 200, -40))
			expect(up > 1).toBe(true)
			local _, low = Face.gaze(Face.EYES[1], V(0, -80, -40))
			expect(low > -0.3).toBe(true)
			expect(Face.part(0, Face.NOSE.Y + 4, Face.NOSE.Z)).toBe("nose")
			expect(Face.part(Face.EYES[1].X, Face.EYES[1].Y + 30, Face.EYES[1].Z)).toBe("left")
			expect(Face.part(Face.EYES[2].X, Face.EYES[2].Y + 30, Face.EYES[2].Z)).toBe("right")
			expect(Face.part(0, 50, 60)).toBe(nil)
		end)

		it("looks at whoever is in the air, and does not change her mind for a step", function()
			local a, b = { user = 1, x = 100, z = 0 }, { user = 2, x = 120, z = 0 }
			expect(Face.pick({ a, b }, nil)).toBe(1)
			expect(Face.pick({ a, b }, 2)).toBe(2)
			b.up, a.x = true, 10
			expect(Face.pick({ a, b }, 1)).toBe(2)
			expect(Face.pick({ { user = 3, x = 900, z = 0, up = true } }, nil)).toBe(nil)
		end)

		it(
			"blinks one eye after the other, is dreamy at night, laughs only when her mouth is free",
			function()
				local first, second = nil, nil
				for beat = 0, 7, 0.05 do
					first = first or (Face.blink(beat, 1) > 0.5 and beat or nil)
					second = second or (Face.blink(beat, 2) > 0.5 and beat or nil)
				end
				expect(second - first > 0.2 and second - first < 0.4).toBe(true)
				expect(Face.awake(12) > Face.awake(23)).toBe(true)
				expect(Face.awake(2) == Face.awake(23)).toBe(true)
				local _, laughs = Face.mouth(0, 1)
				expect(laughs).toBe(1)
				local o, none = Face.mouth(0.8, 1)
				expect(o == 1 and none == 0).toBe(true)
				expect(Face.lid(1) > Face.lid(0)).toBe(true)
			end
		)

		it("giggles through the whole hem, from her chin round to the back of her head", function()
			local still, wild = 0, 0
			for n = 1, Face.HEM.count do
				local calm, loud = Face.hem(n, 3.1, 0), Face.hem(n, 3.1, 1)
				still = math.max(still, math.abs(calm.Y - Face.HEM.y))
				wild = math.max(wild, math.abs(loud.Y - Face.HEM.y))
			end
			expect(still < 1 and wild > 2.5).toBe(true)
			local chin = Face.hem(1, 0, 0)
			expect(chin.Z < -100 and math.abs(chin.X) < 40).toBe(true)
		end)
	end)
end
