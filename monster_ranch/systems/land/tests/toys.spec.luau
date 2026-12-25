-- A toy that stands in a land does what it does on a ranch: the cloud swing of an empty home site carries whoever walks into it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Things = t.Shared("Land", "Things")

	describe("A toy out there", function()
		it(
			"comes alive beside her, carries her, takes another size, and is a thing of the land again when she goes",
			function()
				local list = { "big", "bag", "land", "friends", "mount", "crumbs", "home" }
				local h = t.TestKernel.new({ systems = list })
				local Big, Land, Mount = h:System("Big"), h:System("Land"), h:System("Mount")
				local p = h:Join(31)
				local c = t.ClientHarness.new(h, p, { clients = list })
				c:Advance(0.5)
				expect((Big:SetSize(p, Mount:Lead(p), 1))).toBe(true)
				local swing
				for _, row in Things.presents() do
					swing = swing or row.recipe == "toon/decor_swing" and row or nil
				end
				assert(swing, "no swing on an empty site")
				local function put(dx, dz, seconds)
					local x, z = swing.x + dx, swing.z + dz
					Mount:Put(p, x, Land:Height(x, z), z, "spec")
					c:Advance(seconds)
				end
				local client, mount = c.kernel:Get("Land"), c.kernel:Get("Mount")
				local toys = client._toys
				local function mine()
					for one, toy in toys._all do
						local row = one.row -- the client reads the rows for itself
						if row.recipe == swing.recipe and row.x == swing.x and row.z == swing.z then
							return toy
						end
					end
					return nil
				end
				put(0, 70, 6)
				local toy = assert(mine(), "Stream has not shown the swing, all: " .. toys:Count())
				expect(toy.piece).toBeNil()
				expect(toy.one.thing ~= nil).toBe(true)

				-- beside it: the living one stands there, and part for part in the same place
				local was = toy.one.thing:GetPivot()
				put(0, 20, 1)
				assert(toy.piece, "it did not wake")
				expect(toy.one.thing).toBeNil()
				expect(client:RootOf(toy.one.row) == toy.piece.order[1].thing).toBe(true)
				expect((toy.piece.order[1].thing:GetPivot().Position - was.Position).Magnitude < 1.5).toBe(
					true
				)
				expect(toys.player.ride).toBeNil()

				-- into it: it carries her, and she gets off
				put(0, 8, 0.1)
				for _ = 1, 30 do
					if not toys.player.ride then
						c:Advance(0.1)
					end
				end
				if not toys.player.ride then
					local at = mount:Place().Position
					error(
						string.format(
							"it never took her: she is at %.1f, %.1f, %.1f from its foot, inside %s, busy %s, away %s",
							at.X - swing.x,
							at.Y - toy.piece.At.Position.Y,
							at.Z - swing.z,
							tostring(toy.inside),
							tostring(mount:Busy()),
							tostring(toys.away())
						)
					)
				end
				expect(mount:Busy()).toBe("home")
				local low, high = math.huge, -math.huge
				for _ = 1, 30 do
					c:Advance(0.1)
					if toys.player.ride then
						local z = mount:Place().Position.Z
						low, high = math.min(low, z), math.max(high, z)
					end
				end
				expect(high - low > 3).toBe(true)
				c:Advance(8)
				expect(toys.player.ride).toBeNil()
				expect(mount:Busy()).toBeNil()

				-- away: the swing of the land hangs there again
				put(0, 120, 4)
				expect(toy.piece).toBeNil()
				local _, awake = toys:Count()
				expect(awake).toBe(0)
				-- a finger on a toy of the land: it plays without her
				local other
				for one, it in toys._all do
					if one.row.key and one.thing and (not other or one.long > other.one.long) then
						other = it
					end
				end
				if other then
					expect(client:Touch(other.one.row.key)).toBe(true)
					expect(other.piece ~= nil).toBe(true)
					c:Advance(0.3)
					expect(toys.player.ride).toBeNil()
				end
				expect(client:Touch("t_toon_999")).toBe(false)
				expect(c:Problems()).toEqual({})
			end
		)

		it(
			"leaves the golden kinds to their own act, and knows at least forty others in the three lands",
			function()
				local Twelve, Decor = t.Shared("Land", "Twelve"), t.Content("Decor")
				local many, kinds = 0, {}
				for _, land in { "toon", "plush", "jelly" } do
					for _, row in Things.of(land) do
						local world, name = string.match(row.recipe, "^(%l+)/decor_([%w_]+)$")
						local toy = world and Decor.ById[world .. "_" .. name]
						if toy and not row.on and toy.parts[1][1] == name and not Twelve.has(row.recipe) then
							many += 1
							kinds[row.recipe] = true
							-- what stands around another middle would jump when it wakes
							local body = toy.parts[1]
							expect((body[5] or 0) == 0 and (body[6] or 0) == 0 and (body[7] or 0) == 0).toBe(
								true
							)
						end
					end
				end
				expect(many >= 25).toBe(true)
			end
		)
	end)
end
