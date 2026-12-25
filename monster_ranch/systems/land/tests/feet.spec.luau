-- What a kitten sees at her feet: small things that nobody larger has, round plants close to her, and a road whose sand ends at its line.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Ground, Palette = t.Shared("Land", "Ground"), t.Shared("Land", "Palette")

	describe("Around the feet of a kitten", function()
		it("has ten to sixty small things in every open place, and none for a horse", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Big, Land, Mount = h:System("Big"), h:System("Land"), h:System("Mount")
			local p = h:Join(11)
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				Big:Grant(p, land)
			end
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
			c:Advance(0.5)
			local client = c.kernel:Get("Land")
			local function put(x, z, seconds)
				Mount:Put(p, x, Land:Height(x, z), z, "spec")
				c:Advance(seconds)
			end
			expect((Big:SetSize(p, Mount:Lead(p), 0))).toBe(true)
			local wrong = {}
			for _, at in
				{ { -125, -383 }, { 387, 45 }, { 412, -96 }, { -262, 305 }, { -1300, -60 }, { 350, 1350 } }
			do
				put(at[1], at[2], 1)
				local many = client._litter:Count()
				if many < 10 or many > 60 then
					table.insert(wrong, string.format("%d,%d: %d", at[1], at[2], many))
				end
			end
			expect(wrong).toEqual({})

			-- the plants close to her are the round ones, once they are baked, and stay so few
			function client._grass._kit:Expect()
				return true
			end
			put(-125, -383, 6)
			local near, far = 0, 0
			for slot in client._grass._near do
				near += 1
				expect(string.find(slot.name, "toon/near_", 1, true)).toBe(1)
			end
			for _, slot in client._grass._slots do
				far += if slot.thing then 1 else 0
			end
			expect(near > 0 and near < 40 and far > near).toBe(true)

			expect((Big:SetSize(p, Mount:Lead(p), 1))).toBe(true)
			c:Advance(4)
			expect(client._litter:Count()).toBe(0)
			expect(next(client._grass._near)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it(
			"lays the green of the meadow under the line of a road, wider than the sand of the terrain runs",
			function()
				local bare, seen = 0, 0
				for x = 200, 460, 3.1 do
					for z = -60, 60, 3.3 do
						local h, _, edge = Ground.Fine(x, z)
						if edge > 0.8 and edge < 6.5 and h > 2 then
							seen += 1
							local verge
							Ground.Draw(x, z, h, Ground.Slope(x, z), edge, function(key, value, slot)
								if key == 10 and value > 0 then
									verge = slot
								end
							end)
							bare += if verge == Palette.Of.toon.top then 0 else 1
						end
					end
				end
				expect(seen > 100).toBe(true)
				expect(bare).toBe(0)
			end
		)
	end)
end
