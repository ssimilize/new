-- Flight, the phone: six ways through a floor, all of them in one high flight, each once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)

	describe("Flight client, floors", function()
		it("no two floors alike, and the flyer flies on as before", function()
			local h, p, c, flight = phone.start()
			local Laws = t.Content("Laws")
			local plan = phone.launch(h, p, c, flight, {
				base = Laws.metres(7.3),
				egg = false,
				seconds = { climb = 16, dive = 4 },
			})
			phone.answer(c, flight, plan)
			local ways, order, last, wild = {}, {}, nil, 0
			local V = t.Roblox.Vector3
			phone.play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					local way = inside.phase == "climb" and inside.smash.Way
					if way and way ~= last then
						ways[way] = (ways[way] or 0) + 1
						table.insert(order, way)
					end
					last = way
					if inside.phase == "climb" and inside.body and inside.frame then
						-- Never far from where the thumb says: catching stays honest.
						local spot = inside.frame:PointToObjectSpace(inside.body.Position)
						local off = V.new(spot.X - inside.leg.X, spot.Y - inside.leg.Y, 0).Magnitude
						wild = math.max(wild, off)
					end
				end,
			})
			expect(#order >= 6).toBe(true)
			for index = 1, 6 do
				expect({ order[index], ways[order[index]] <= 2 }).toEqual({ order[index], true })
			end
			local count = 0
			for _ in ways do
				count += 1
			end
			expect(count).toBe(6)
			expect(wild < 4).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it(
			"a floor that was never broken: the run-up plays while the world holds its breath, the hit is its end",
			function()
				local h, p, c, flight = phone.start({ clients = { "flight", "worlds" } })
				local plan = phone.launch(h, p, c, flight, {
					base = 260,
					egg = false,
					seconds = { climb = 10, dive = 4 },
				})
				phone.answer(c, flight, plan)
				local held, ran, hit, before = 0, 0, nil, 0
				phone.play(c, flight, plan, {
					thumb = true,
					each = function(inside)
						if inside.phase ~= "climb" then
							return
						end
						if inside.hold > 0 then
							held += 1
							ran += if inside.smash.Way then 1 else 0
						elseif before > 0 then
							hit = inside.smash.Way and math.abs(inside.leg.Now - inside.smash._at) < 0.1
						end
						before = inside.hold
					end,
				})
				expect(held > 20).toBe(true)
				expect(ran >= held - 2).toBe(true)
				expect(hit).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
