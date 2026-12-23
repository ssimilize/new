-- content/Sky: the way of a flight is smooth, stays in its corridor, ends on the pad and breaks every floor once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sky, Laws = t.Content("Sky"), t.Content("Laws")
	local Vector3 = t.Roblox.Vector3

	local function flight(top, rocket)
		local plot = Sky.plot(3)
		local from, to = plot * Vector3.new(0, 6, -20), plot * Vector3.new(26, 1, 6)
		local way = Sky.way({ from = from, to = to, top = top })
		way:Rocket(rocket or top)
		return way, from, to
	end
	local function flat(v)
		return Vector3.new(v.X, 0, v.Z).Magnitude
	end

	describe("Sky", function()
		it("puts the ranches in a circle that leaves room between them", function()
			local a, b = Sky.plot(1), Sky.plot(2)
			expect((a.Position - b.Position).Magnitude > Sky.PLOT + 40).toBe(true)
			expect(math.abs(flat(a.Position) - Sky.RING) < 1e-3).toBe(true)
			expect((a.LookVector + a.Position.Unit).Magnitude < 1e-3).toBe(true)
			expect(math.abs(Sky.z(Laws.studs(4.25)) - 4.25) < 1e-6).toBe(true)
			expect(math.abs(Sky.z(Laws.studs(0.4)) - 0.4) < 1e-6).toBe(true)
		end)

		it("starts straight up at the plank, reaches its height and lands on the pad", function()
			for _, top in { 0.3, 0.66, 1, 3.2, 8.5, 12.4, 40 } do
				local way, from, to = flight(top, top + 0.2)
				expect((way:Up(0).Position - from).Magnitude < 0.01).toBe(true)
				expect(way:Up(0.05).LookVector.Y > 0.95).toBe(true)
				expect(math.abs(way:Up(way.Climb).Position.Y - Laws.studs(top)) < 0.5).toBe(true)
				expect(math.abs(way:Push(1).Position.Y - Laws.studs(top + 0.2)) < 0.5).toBe(true)
				expect((way:Down(0).Position - way:Push(1).Position).Magnitude < 0.5).toBe(true)
				expect((way:Down(way.Dive).Position - to).Magnitude < 0.01).toBe(true)
			end
		end)

		it("never jumps and never turns fast enough to make anyone sick", function()
			for _, top in { 0.3, 1, 5, 8.9, 14 } do
				local way = flight(top)
				local up, down = way:Up(0), way:Down(0)
				for frame = 1, math.floor(way.Climb * 60) do
					local nextUp = way:Up(frame / 60)
					local speed = (nextUp.Position - up.Position).Magnitude * 60
					expect(speed < 1500 or frame < Laws.WARP * 60).toBe(true)
					local a, b = Vector3.new(up.X, 0, up.Z).Unit, Vector3.new(nextUp.X, 0, nextUp.Z).Unit
					expect(math.acos(math.min(1, a:Dot(b))) * 60 < 0.35).toBe(true)
					expect(nextUp.LookVector:Dot(up.LookVector) > 0.99).toBe(true)
					up = nextUp
				end
				for frame = 1, math.floor(way.Dive * 60) do
					local nextDown = way:Down(frame / 60)
					expect(nextDown.Position.Y <= down.Position.Y + 0.01).toBe(true)
					local a, b =
						Vector3.new(down.X, 0, down.Z).Unit, Vector3.new(nextDown.X, 0, nextDown.Z).Unit
					expect(math.acos(math.min(1, a:Dot(b))) * 60 < 0.45).toBe(true)
					expect(nextDown.LookVector:Dot(down.LookVector) > 0.98).toBe(true)
					down = nextDown
				end
			end
		end)

		it("keeps the tower on the left and stays inside the free corridor", function()
			local way = flight(8.5)
			for second = 2, 22 do
				local frame = way:Up(second)
				local toTower = -Vector3.new(frame.X, 0, frame.Z).Unit
				expect(frame.RightVector:Dot(toTower) < -0.5).toBe(true)
				local r = flat(frame.Position)
				expect(r > Sky.WAY[1] and r < Sky.WAY[2]).toBe(true)
			end
		end)

		it("looks ahead along the curve, at an even distance", function()
			local way = flight(3)
			local before = way:Ahead(4, 0)
			expect((before.Position - way:Up(4).Position).Magnitude < 1).toBe(true)
			for studs = 10, 330, 10 do
				local now = way:Ahead(4, studs)
				local step = (now.Position - before.Position).Magnitude
				expect(step > 9 and step < 10.5).toBe(true)
				before = now
			end
			local past = way:Ahead(way.Climb, 50)
			expect(math.abs((past.Position - way:Up(way.Climb).Position).Magnitude - 50) < 0.5).toBe(true)
		end)

		it("brings somebody who was thrown from the plaza home to any ranch, around the tower", function()
			for slot = 1, Sky.PLOTS do
				local to = Sky.plot(slot) * Vector3.new(38, 1, 2)
				local way = Sky.way({ from = Vector3.new(20, 6, 98), to = to, top = 2.6 })
				way:Rocket(2.7)
				expect((way:Down(way.Dive).Position - to).Magnitude < 0.01).toBe(true)
				for share = 0, 1, 0.02 do
					expect(flat(way:Down(way.Dive * share).Position) > Sky.WAY[1] - 10).toBe(true)
				end
			end
		end)

		it("breaks every floor below its height once up and once down", function()
			local way = flight(6.4, 6.6)
			for place = 2, 7 do
				local up, down = way:Crossing(place), way:Falling(place)
				expect(math.abs(way:Up(up).Position.Y - Laws.floorStuds(place)) < 2).toBe(true)
				expect(math.abs(way:Down(down).Position.Y - Laws.floorStuds(place)) < 1).toBe(true)
				expect(math.abs(way:UpZ(up) - (place - 1)) < 1e-3).toBe(true)
				expect(math.abs(way:DownZ(down) - (place - 1)) < 1e-2).toBe(true)
			end
			expect(way:Crossing(1)).toBeNil()
			expect(way:Crossing(8)).toBeNil()
			expect(way:Falling(8)).toBeNil()
		end)

		it(
			"keeps the picture upright: the right side points away from the tower or to it, never up",
			function()
				for _, top in { 0.4, 2, 4.4, 8.5 } do
					local way = flight(top)
					for share = 0, 1, 0.05 do
						expect(math.abs(way:Up(way.Climb * share).RightVector.Y) < 0.35).toBe(true)
						expect(math.abs(way:Down(way.Dive * share).RightVector.Y) < 0.35).toBe(true)
					end
				end
			end
		)
	end)
end
