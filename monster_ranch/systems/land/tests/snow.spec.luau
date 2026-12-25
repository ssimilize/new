-- When it snows on Plush: the land turns white and its ways stay free, a kitten looks out of it, and whoever walks treads a path that stays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Snow, Ground = t.Shared("Land", "Snow"), t.Shared("Land", "Ground")
	local PLUSH = -1300

	describe("Snow", function()
		it(
			"covers most of the cushions, no road, no water, no other land, and never a kitten's head",
			function()
				local on, all, wrong = 0, 0, {}
				for x = -600, 600, 23 do
					for z = -600, 600, 23 do
						local deep = Snow.deep(PLUSH + x, z)
						local h, road = Ground.Fine(PLUSH + x, z)
						if road > 0 or h < 0.5 then
							if deep > 0 then
								table.insert(
									wrong,
									string.format("%d,%d: %.2f on a road or in water", x, z, deep)
								)
							end
						else
							all += 1
							on += if deep > 0 then 1 else 0
						end
						if deep + 0.3 > 1.3 then
							table.insert(wrong, string.format("%d,%d is %.2f deep", x, z, deep))
						end
					end
				end
				expect(wrong).toEqual({})
				expect(on / all > 0.6).toBe(true)
				expect(Snow.deep(0, -300)).toBe(0)
				expect(Snow.tile(0, 0, 4, function() end)).toBe(nil)
			end
		)

		it("lies in a square under the ground where a road is, and close over it elsewhere", function()
			local tile = Snow.tile(-11, 2, 8, function() end)
			expect(tile ~= nil and #tile.faces > 60 and #tile.faces <= 512).toBe(true)
			local wrong, size = {}, Snow.SIZE
			for _, p in tile.places do
				local x, z = -10.5 * size + p.X, 2.5 * size + p.Z
				local over = p.Y - Ground.Floor(x, z)
				local _, road = Ground.Fine(x, z)
				if over > 1.6 or road > 0 and over > 0.05 then
					table.insert(wrong, string.format("%d,%d: %.2f", x, z, over))
				end
			end
			expect(wrong).toEqual({})
		end)

		it("comes with the weather, is trodden down, and goes again without a trace", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Big, Land, Mount = h:System("Big"), h:System("Land"), h:System("Mount")
			local p = h:Join(21)
			Big:Grant(p, "plush")
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
			c:Advance(0.5)
			expect((Big:SetSize(p, Mount:Lead(p), 0))).toBe(true)
			local x, z = PLUSH + 10, -238
			Mount:Put(p, x, Land:Height(x, z), z, "spec")
			c:Advance(2)
			local client = c.kernel:Get("Land")
			local snow = client._snow
			expect(snow:Deep()).toBe(0)
			client:Ask(12, "frost")
			c:Advance(8)
			local squares, heaps = snow:Count()
			expect(snow:Deep()).toBe(1)
			expect(squares >= 1).toBe(true)
			expect(heaps > 15).toBe(true)
			-- straight through it: what was in her way lies, also when she is gone
			for step = 1, 12 do
				Mount:Put(p, x + 2.5 * step, Land:Height(x + 2.5 * step, z), z, "spec")
				c:Advance(0.25)
			end
			c:Advance(1)
			local down, wrong = 0, 0
			for _, slot in snow._slots do
				if slot.thing and slot.x > x + 3 and slot.x < x + 24 and math.abs(slot.z - z) < 1 then
					down += 1
					wrong += if slot.low < 1 then 1 else 0
				end
			end
			expect(down > 0).toBe(true)
			expect(wrong).toBe(0)
			client:Ask(12, "clear")
			c:Advance(16)
			squares, heaps = snow:Count()
			expect(squares + heaps).toBe(0)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
