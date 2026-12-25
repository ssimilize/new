-- The evening her twelfth light comes: her three grow once by themselves, a hill, a house and a horse side by side (server/Abreast).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Big = t.Content("Big")

	local function world(lights: number?)
		local at, busy = {}, {}
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends" },
			stubs = {
				Mount = {
					Where = function(_, player)
						return at[player]
					end,
					Busy = function(_, player)
						return busy[player]
					end,
				},
			},
		})
		local p = h:Join()
		local Ledger, Friends = h:System("Big"), h:System("Friends")
		local grants = {}
		for id in Big.GRANTS do
			table.insert(grants, id)
		end
		table.sort(grants)
		local next = 1
		local function lights_(n)
			while Ledger:Pool(p) < n do
				Ledger:Grant(p, grants[next])
				next += 1
			end
		end
		at[p] = { x = 335, y = h:System("Land"):Height(335, 330), z = 330, r = 0, land = "toon" }
		lights_(lights or 11)
		return h, p, Ledger, Friends, at, busy, lights_
	end
	local function join(Friends, p, line, start)
		return Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = start })
	end
	local function sizes(Ledger, Friends, p)
		local list = {}
		for i, id in Friends:Team(p) do
			list[i] = Ledger:Size(Friends:Key(p, id))
		end
		return list
	end

	describe("The twelfth light", function()
		it(
			"makes a hill, a house and a horse of her three, one after the other, side by side, once for ever",
			function()
				local h, p, Ledger, Friends, at, _, lights = world()
				join(Friends, p, "budling", 1)
				join(Friends, p, "mochibun", 2)
				h:Advance(20)
				expect(sizes(Ledger, Friends, p)).toEqual({ 0, 0, 0 }) -- eleven are not twelve
				lights(12)
				h:Advance(3)
				expect(sizes(Ledger, Friends, p)).toEqual({ 0, 0, 0 })
				local seen = {}
				for _ = 1, 100 do
					h:Advance(0.1)
					local now = table.concat(sizes(Ledger, Friends, p), " ")
					if seen[#seen] ~= now then
						table.insert(seen, now)
					end
				end
				expect(seen).toEqual({ "0 0 0", "3 0 0", "3 0 2", "3 1 2" }) -- Big Mama has lived the most, then the one that holds a house
				expect(Ledger:Free(p)).toBe(0)
				-- Nobody stands in the other.
				local out = Friends:Out(p)
				expect(#out).toBe(2)
				for i, one in out do
					local far = math.sqrt((one.x - at[p].x) ^ 2 + (one.z - at[p].z) ^ 2)
					expect(far > 0.5 * (96 + Big.SIZES[one.size + 1].studs)).toBe(true)
					expect(h:System("Land"):Height(one.x, one.z) > 0).toBe(true)
					for j = i + 1, #out do
						expect((one.x - out[j].x) ^ 2 + (one.z - out[j].z) ^ 2 > 60 ^ 2).toBe(true)
					end
				end
				-- She changes it, and it does not come again, not tomorrow either.
				Friends:Whistle(p)
				Ledger:SetSize(p, Friends:Key(p, "m1"), 1)
				h:Advance(30)
				expect(sizes(Ledger, Friends, p)).toEqual({ 1, 0, 0 })
				p = h:Rejoin(p, 100) or p
				at[p] = { x = 335, y = 5, z = 330, r = 0, land = "toon" }
				h:Advance(30)
				expect(sizes(Ledger, Friends, p)).toEqual({ 0, 0, 0 })
			end
		)

		it("waits until nobody has her, and until she stands where there is room", function()
			local h, p, Ledger, Friends, at, busy = world(12)
			join(Friends, p, "budling", 1)
			join(Friends, p, "mochibun", 2)
			busy[p] = "ring"
			h:Advance(15)
			expect(#Friends:Out(p)).toBe(0)
			busy[p] = nil
			for i = 1, 100 do -- she gallops
				at[p].x = 335 + (i % 20) * 6
				h:Advance(0.1)
			end
			expect(#Friends:Out(p)).toBe(0)
			local Land = h:System("Land")
			local wet
			for x = -600, 600, 20 do
				for z = -600, 600, 20 do
					if not wet and Land:Height(x, z) < -3 then
						wet = { x = x, y = 0, z = z, r = 0, land = "toon" }
					end
				end
			end
			at[p] = wet
			h:Advance(15)
			expect(#Friends:Out(p)).toBe(0)
			at[p] = { x = 335, y = 5, z = 330, r = 0, land = "toon" }
			h:Advance(15)
			expect(sizes(Ledger, Friends, p)).toEqual({ 3, 1, 2 })
		end)

		it("takes what there is when a light of hers is somewhere else", function()
			local h, p, Ledger, Friends = world(12)
			join(Friends, p, "budling", 1)
			join(Friends, p, "mochibun", 2)
			Ledger:Leave(p, 1, "lamp")
			h:Advance(15)
			expect(sizes(Ledger, Friends, p)).toEqual({ 3, 0, 2 })
		end)
	end)
end
