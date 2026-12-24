-- Her hands from near: made once for both sides, bones that hold, fingers that lie on what they touch.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
	local Hands = t.Package("Wear.Hands")
	local FIRST = #t.Package("Wear.Figure").JOINTS

	describe("Her hands from near", function()
		it("are two mirror images with four bones a corner at most, and not too many triangles", function()
			local made = Hands.make({ skin = 0xFFD9BE, hand = 0xFFD9BE, sleeve = 0xFF6F91, trim = 0xFFF1D6 })
			for _, side in { 1, -1 } do
				expect(made[side].triangles < 11000).toBe(true)
				expect(#made[side].groups).toBe(2)
				for _, group in made[side].groups do
					local v, c = group.vertices, group.centre
					for i, ids in group.ids do
						local sum = 0
						for _, share in group.shares[i] do
							sum += share
						end
						if #ids > 4 or math.abs(sum - 1) > 1e-6 then
							error("weights of corner " .. i)
						end
					end
					-- The thumb of the right hand is on the right when one looks into the palm.
					local far = 0
					for i = 1, #v, 3 do
						if math.abs(v[i] + c.X) > math.abs(far) then
							far = v[i] + c.X
						end
					end
					expect(far * side > 1).toBe(true)
				end
			end
			-- A bare arm and a glove are made too.
			for _, look in
				{
					{ skin = 0xF2BE98, hand = 0xF2BE98, sleeve = 0xF2BE98 },
					{ skin = 0xF2BE98, hand = 0xFFFFFF, sleeve = 0xF2BE98 },
				}
			do
				expect(Hands.make(look)[1].triangles > 3000).toBe(true)
			end
		end)

		it("know every pose, and nothing of them jumps", function()
			for name in Hands.ROWS do
				local hand = Hands.new(1)
				hand:Step(0, true)
				hand:Pose(name, { pace = 1 })
				local before = hand:Tip(2)
				for _ = 1, 90 do
					hand:Step(1 / 60)
					local now = hand:Tip(2)
					local far = (now - before).Magnitude
					if far ~= far or far > 0.3 then
						error(name .. ": a finger jumps by " .. far)
					end
					before = now
				end
			end
		end)

		it("lie on what they touch: every pad on the skin, none in it", function()
			for _, side in { 1, -1 } do
				local hand = Hands.new(side)
				local place = CF.new(3, 5, 2) * CF.Angles(0.4, 1.1, -0.3)
				-- A belly under the fingers, as large as a palm.
				local ball = place * V3.new(0, 1, -1.05)
				local skin = Hands.egg(CF.new(ball), V3.new(0.95, 0.95, 0.95), place)
				hand:Pose("stroke", { skin = skin })
				hand:Step(0, true)
				local near = 0
				for finger = 1, 4 do
					local pad = hand:Tip(finger)
					local far = skin(pad.X, pad.Y, pad.Z)
					expect(far > -0.09).toBe(true)
					if far < 0.12 then
						near += 1
					end
				end
				expect(near >= 3).toBe(true)
			end
		end)

		it("the left hand does what the right hand does, mirrored", function()
			local right, left = Hands.new(1), Hands.new(-1)
			for _, hand in { right, left } do
				hand:Pose("scratch", { pace = 0.7 })
				for _ = 1, 25 do
					hand:Step(1 / 60)
				end
			end
			for finger = 1, 5 do
				local a, b = right:Tip(finger), left:Tip(finger)
				expect((V3.new(-a.X, a.Y, a.Z) - b).Magnitude < 1e-4).toBe(true)
			end
			expect(right.warps[FIRST + 3] ~= nil).toBe(true)
		end)

		it("clapping hands meet and never go through each other", function()
			local met = false
			for i = 0, 200 do
				local r, shut = Hands.clap(i / 60, 1, 1, 1)
				local l = Hands.clap(i / 60, -1, 1, 1)
				expect(r.Position.X > 0 and l.Position.X < 0).toBe(true)
				expect(r.UpVector.X < 0 and l.UpVector.X > 0).toBe(true)
				met = met or shut > 0.95
			end
			expect(met).toBe(true)
		end)
	end)
end
