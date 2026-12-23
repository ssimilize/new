-- Two phones: one rides her owl, the other climbs up to her, both walk, one gets off, the driver leaves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phones = require("./Phones")(t)
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = Phones.FRAME

	describe("Rides on two phones", function()
		it("takes two friends for a walk", function()
			local h, players, phones = Phones.world(2, 2)
			local a, b = phones[1], phones[2]
			local state = h.kernel.State:GlobalRoot("Rides")
			local key = "u" .. players[1].UserId
			local owl = Phones.body(a, "aurowl")
			Phones.stand(a, owl.place * CFrame.new(5, 3, -4))
			a:Advance(0.6, FRAME)
			Phones.press(a, "Ride")
			a:Advance(2, FRAME)
			expect(state.riders[key].line).toBe("aurowl")
			-- On top of her, not in her and not beside her.
			local up = a.character.PrimaryPart.Position - owl.place.Position
			expect(up.Y > owl.height * 0.9 and up.Y < owl.height * 1.5 + 2).toBe(true)

			local start = owl.place.Position
			local way = (Vector3.new(0, 0, 0) - start) * Vector3.new(1, 0, 1)
			Phones.wish(a, way.Unit:Cross(Vector3.yAxis))
			a:Advance(2, FRAME)
			expect((owl.place.Position - start).Magnitude > 15).toBe(true)

			-- The friend sees her where she is, and climbs on while she walks on.
			local function seen()
				return Phones.run(b, function(parts)
					return parts.others:Mount(players[1].UserId)
				end).Body
			end
			expect((seen().place.Position - owl.place.Position).Magnitude < 10).toBe(true)
			Phones.wish(a, Vector3.zero)
			a:Advance(1.5, FRAME)
			expect((seen().place.Position - owl.place.Position).Magnitude < 1.5).toBe(true)
			Phones.stand(b, seen().place * CFrame.new(6, 3, 0))
			a:Advance(0.6, FRAME)
			expect(b:HasText("Climb on")).toBe(true)
			Phones.press(b, "Ride")
			a:Advance(1.5, FRAME)
			expect(state.riders[key].with.user).toBe(players[2].UserId)
			local seats = Phones.run(b, function(parts)
				return parts.rider:Seat(2, 2, parts.rider.Mount)
			end)
			expect((b.character.PrimaryPart.Position - seats.Position).Magnitude < 1).toBe(true)

			-- She hops with both; a nap and out of it by walking.
			Phones.press(a, "Hop")
			a:Advance(0.7, FRAME)
			expect(owl.place.Position.Y > 1).toBe(true)
			a:Advance(2.5, FRAME)
			Phones.press(a, "Nap")
			a:Advance(1, FRAME)
			expect(owl:Doing()).toBe("sleep")
			expect(seen():Doing()).toBe("sleep")
			Phones.wish(a, way.Unit)
			a:Advance(1, FRAME)
			expect(owl:Doing() ~= "sleep").toBe(true)
			expect(state.riders[key].nap).toBe(false)
			Phones.wish(a, Vector3.zero)

			-- The driver gets off: both stand on the ground, free to walk, and the owl goes home.
			Phones.press(a, "GetOff")
			a:Advance(2, FRAME)
			expect(state.riders[key]).toBe(nil)
			for _, c in phones do
				local root = c.character.PrimaryPart
				expect(root.Position.Y < 3.5).toBe(true)
				expect(root.Anchored).toBe(false)
				expect(Phones.run(c, function(parts)
					return parts.rider.Mount == nil and #parts.others:Mounts() == 0
				end)).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		end)

		it("lets the friend down when a launch takes the driver away", function()
			local h, players, phones = Phones.world(2, 2)
			local a, b = phones[1], phones[2]
			local owl = Phones.body(a, "aurowl")
			Phones.stand(a, owl.place * CFrame.new(5, 3, -4))
			a:Advance(0.6, FRAME)
			Phones.press(a, "Ride")
			a:Advance(1.5, FRAME)
			Phones.stand(b, owl.place * CFrame.new(-5, 3, -4))
			a:Advance(0.6, FRAME)
			Phones.press(b, "Ride")
			a:Advance(1.5, FRAME)
			-- Her pet is called to the stage: the server ends the ride, and both phones follow. Then once more.
			h.kernel.Bus:Publish("Band.Seated", players[1], { line = "aurowl" })
			a:Advance(2, FRAME)
			for _, c in phones do
				expect(c.character.PrimaryPart.Anchored).toBe(false)
			end
			Phones.stand(a, owl.place * CFrame.new(5, 3, -4))
			a:Advance(0.6, FRAME)
			Phones.press(a, "Ride")
			a:Advance(1.5, FRAME)
			Phones.stand(b, owl.place * CFrame.new(-5, 3, -4))
			a:Advance(0.6, FRAME)
			Phones.press(b, "Ride")
			a:Advance(1.5, FRAME)
			a.world:Run(function()
				a.kernel.Core.UI.Hud:Mode("show") -- a launch takes the player away
			end)
			a:Advance(2, FRAME)
			expect(next(h.kernel.State:GlobalRoot("Rides").riders)).toBe(nil)
			expect(b.character.PrimaryPart.Anchored).toBe(false)
			expect(owl.place.Position.Y < 0.1).toBe(true)
			expect(b:Problems()).toEqual({})
			expect(players[2] ~= nil).toBe(true)
		end)
	end)
end
