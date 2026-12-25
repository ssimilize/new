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

		it("mows the lawn of every home in stripes, in the terrain and in what is drawn over it", function()
			local Lands = t.Content("Lands")
			local top, light = Palette.Of.toon.top, Palette.Of.toon.clover
			local wrong, seen = {}, { [top] = 0, [light] = 0 }
			for _, site in Lands.SITES do
				for dx = -29, 29, 2 do
					for dz = -30, 30, 15 do
						local x, z = site.x + dx, site.z + dz
						local h, road, edge = Ground.Fine(x, z)
						local slope = Ground.Slope(x, z)
						local look = Ground.Look(x, z, h, slope, road)
						if look == top or look == light then
							seen[look] += 1
							local best, most = nil, -1
							Ground.Draw(x, z, h, slope, edge, function(key, value, slot)
								if slot ~= 0 and value > 0 and key > most then
									best, most = slot, key
								end
							end)
							if best and best ~= look then
								table.insert(wrong, string.format("%s %d,%d", site.id, dx, dz))
							end
						end
					end
				end
			end
			expect(wrong).toEqual({})
			expect(seen[top] > 800 and seen[light] > 800).toBe(true)
		end)

		it("lets nothing stand up within four studs of the lens", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local c = t.ClientHarness.new(h, h:Join(12), { clients = { "big", "land", "friends", "mount" } })
			local Grass, Vector3 = c.kernel:Get("Land")._grass, c.globals.Vector3
			local eye, her = Vector3.new(0, 4, 0), Vector3.new(0, 1, -12)
			-- a jungle blade beside the lens, at the edge of the picture; the same one six studs further out; one she can look over
			expect(Grass.down(eye, her, Vector3.new(3.6, 0, -1), 1.4, 7) > 0.8).toBe(true)
			expect(Grass.down(eye, her, Vector3.new(12, 0, -1), 1.4, 7)).toBe(0)
			expect(Grass.down(eye, her, Vector3.new(3.6, 0, -1), 1.4, 2)).toBe(0)
		end)

		it("has no duck before the lens: the large one of the lake swims round it, and home again", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Land, Mount = h:System("Land"), h:System("Mount")
			local p = h:Join(14)
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
			c:Advance(0.5)
			Mount:Put(p, 40, Land:Height(40, -60), -60, "spec")
			c:Advance(5)
			local stream, Vector3 = c.kernel:Get("Land")._stream, c.globals.Vector3
			local duck
			for one in stream._floats do
				if one.row.recipe == "toon/duck" and one.row.scale > 2 then
					duck = one
				end
			end
			expect(duck ~= nil).toBe(true)
			local at, near, spring = nil, math.huge, 0
			for step = 0, 400 do -- 24 studs a second straight through it, at the height of its middle
				local eye = Vector3.new(duck.x - 50 + 0.4 * step, duck.y + 8, duck.z)
				c.world:Run(function()
					stream:Aside(eye, 1 / 60)
				end)
				local aside = duck.aside or { x = 0, z = 0 }
				local now = Vector3.new(duck.x + aside.x, eye.Y, duck.z + aside.z)
				near = math.min(near, (now - eye).Magnitude)
				spring = math.max(spring, if at then (now - at).Magnitude else 0)
				at = now
			end
			expect(near > duck.row.wide / 2 + 2).toBe(true)
			expect(spring < 1).toBe(true) -- it swims, it does not jump
			expect(duck.aside).toBe(nil)
		end)

		it("lays a thing down while it takes its size, and stands it up again where it was", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Land, Mount = h:System("Land"), h:System("Mount")
			local p = h:Join(15)
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
			c:Advance(0.5)
			Mount:Put(p, 40, Land:Height(40, -60), -60, "spec")
			c:Advance(5)
			local stream, CFrame = c.kernel:Get("Land")._stream, c.globals.CFrame
			local function pieces(thing: any): { any }
				local list = {}
				for _, part in thing:GetDescendants() do
					if part:IsA("BasePart") then
						table.insert(list, { at = part.CFrame.Position, size = part.Size, part = part })
					end
				end
				return list
			end
			local one, was
			for _, it in stream._all do
				if not one and it.thing and not it.life and not it.row.on and it.thing:IsA("Model") then
					was = pieces(it.thing)
					one = if #was > 1 then it else nil
				end
			end
			expect(one ~= nil).toBe(true)
			c.world:Run(function()
				stream:_again(one.row, one.factor * 0.5)
			end)
			c:Advance(0.1)
			expect(one.swing ~= nil).toBe(true)
			local down = CFrame.new(0, -300, 0)
			c.world:Run(function()
				stream:Lay(one.row, down)
			end)
			c:Advance(1.5)
			expect(one.swing).toBeNil()
			local function off(
				by: number
			): number -- the piece that is farthest from where it was, `by` studs lower
				local most = 0
				for i, now in pieces(one.thing) do
					local up = now.at - was[i].at
					most = math.max(most, math.abs(up.X), math.abs(up.Y + by), math.abs(up.Z))
					most = math.max(most, (now.size - was[i].size).Magnitude)
				end
				return most
			end
			expect(off(300) < 0.02).toBe(true)
			c.world:Run(function()
				stream:Lay(one.row, nil)
			end)
			c:Advance(0.2)
			expect(off(0) < 0.02).toBe(true)
		end)

		it(
			"leaves no plate of a mushroom in a round of grass that lies: what is no plant is under the ground",
			function()
				local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
				local Big, Land, Mount = h:System("Big"), h:System("Land"), h:System("Mount")
				local p = h:Join(13)
				local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
				c:Advance(0.5)
				expect((Big:SetSize(p, Mount:Lead(p), 0))).toBe(true)
				local x, z = -125, -383
				Mount:Put(p, x, Land:Height(x, z), z, "spec")
				c:Advance(5)
				local grass = c.kernel:Get("Land")._grass
				c.world:Run(function()
					grass:Round("spec", { x = x, z = z, r = 40 })
				end)
				c:Advance(2)
				local hard, soft, stick = 0, 0, {}
				for _, slot in grass._slots do
					if slot.thing and slot.lies then
						local up = slot.thing:GetPivot().Position.Y + slot.tall - slot.at.Position.Y
						if slot.hard then
							hard += 1
							if up > -0.1 then
								table.insert(stick, slot.plain)
							end
						else
							soft += 1
						end
					end
				end
				expect(hard > 2 and soft > 20).toBe(true)
				expect(stick).toEqual({})
				c.world:Run(function()
					grass:Round("spec", nil)
				end)
				c:Advance(3)
				for _, slot in grass._slots do
					if slot.thing and slot.hard then
						expect((slot.thing:GetPivot().Position - slot.at.Position).Magnitude < 0.05).toBe(
							true
						)
					end
				end
			end
		)
	end)
end
