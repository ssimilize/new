-- The walk of a friend Hill at sunset, from the time alone. Pure: lune run labs/body/quick systems/hills/tests/round.spec.luau
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Round, Config = t.Shared("Hills", "Round"), t.Shared("Hills", "Config")
	local Lands = t.Content("Lands")
	local function flat()
		return 10
	end

	describe("The round", function()
		it("begins and ends in its bed, looks in between as it lies, and goes on without a jump", function()
			for _, row in Round.List do
				local hill = Config.ByKey[row.key]
				expect(hill.friend).toBe(true)
				local x, _, z, turn = Round.body(row, 1000, 1000, flat)
				expect(math.abs(x - hill.x) + math.abs(z - hill.z) < 0.01).toBe(true)
				expect(math.abs(turn - math.rad(hill.turn)) < 0.01).toBe(true)
				local was, turned, far, spun = nil, turn, 0, 0
				for s = 0, row.long, 0.1 do
					local bx, _, bz, bt = Round.body(row, 1000, 1000 + s, flat)
					if was then
						far = math.max(far, math.sqrt((bx - was[1]) ^ 2 + (bz - was[2]) ^ 2))
						spun = math.max(spun, math.abs((bt - turned + math.pi) % (2 * math.pi) - math.pi))
					end
					was, turned = { bx, bz }, bt
				end
				print(
					string.format(
						"%s: %.0f studs, %.0f s, at most %.1f studs/s, %.0f degrees/s",
						row.land,
						row.length,
						row.long,
						far * 10,
						math.deg(spun) * 10
					)
				)
				expect(far * 10 < 20).toBe(true)
				expect(math.deg(spun) * 10 < 75).toBe(true)
				expect(math.abs(was[1] - hill.x) + math.abs(was[2] - hill.z) < 0.5).toBe(true)
				expect(Round.when(row, 1000, 1000 + row.long + 1).act).toBe("done")
				expect(row.long < Lands.DAY / 4).toBe(true) -- it is in bed long before midnight
			end
		end)

		it(
			"stops three times, the last time at a border to an open land, and never walks over a home or another Hill",
			function()
				for _, row in Round.List do
					local land, stops, last = Lands.ById[row.land], {}, nil
					for s = 0, row.long do
						local x, _, z, turn, when = Round.body(row, 0, s, flat)
						if when.stop then
							stops[when.stop] = true
							last = { x + math.sin(turn) * 200, z + math.cos(turn) * 200 }
						end
						for _, site in Lands.SITES do
							expect((site.x - x) ^ 2 + (site.z - z) ^ 2 > 105 ^ 2).toBe(true)
						end
						for _, other in Config.Rows do
							if other.key ~= row.key then
								expect((other.x - x) ^ 2 + (other.z - z) ^ 2 > 125 ^ 2).toBe(true)
							end
						end
					end
					expect(#stops).toBe(3)
					local next = Lands.at(last[1], last[2])
					expect(next ~= land.id and table.find(Lands.FIRST, next) ~= nil).toBe(true)
				end
			end
		)

		it(
			"lets the basket down to the ground and up to the cushion, so that one steps from one onto the other",
			function()
				for _, row in Round.List do
					local low, top = math.huge, 0
					for s = 0, row.long, 0.25 do
						local when = Round.when(row, 0, s)
						local head, basket = Round.head(row, 0, s, flat), Round.basket(row, 0, s, flat)
						if not head then
							continue
						end
						local at = head:PointToObjectSpace(basket.Position)
						if when.act == "stop" then
							low, top = math.min(low, basket.Position.Y), math.max(top, at.Y)
						else
							expect(math.abs(at.Y) < 0.01).toBe(true)
							expect(at.Z < Round.RIM + Round.WIDE).toBe(true) -- no gap
						end
					end
					expect(math.abs(low - 10.5) < 0.01).toBe(true)
					expect(math.abs(top) < 0.01).toBe(true)
				end
			end
		)

		it("knows when the sun goes down", function()
			for _, now in { 5e8, 5e8 + 700, 5e8 + 1439 } do
				local due = Round.due(now)
				expect(due <= now and now - due < Lands.DAY).toBe(true)
				expect(math.abs(due % Lands.DAY / Lands.DAY * 24 - Round.HOUR) < 1e-6).toBe(true)
			end
		end)
	end)
end
