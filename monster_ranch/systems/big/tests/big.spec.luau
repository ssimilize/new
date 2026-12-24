-- The ledger of lights: nothing is made, nothing is lost, and nobody gets a size by asking for it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Rng = t.Content("Big"), t.Package("Rng")

	-- Things t_1.., a wild one w_1, and three monsters a player: m_<user>_1..3.
	local function world()
		local h = t.TestKernel.new({ systems = { "big" } })
		local Big = h:System("Big")
		local natural = { t_1 = 0, t_2 = 1, t_3 = 2, t_4 = 3, t_5 = 2, t_6 = 2, w_1 = 2 }
		local function look(key)
			return natural[key]
				and { natural = natural[key], cap = 3, owner = false, may = key ~= "w_1", x = 0, z = 0 }
		end
		Big:RegisterKind("t", { Look = look })
		Big:RegisterKind("w", { Look = look })
		Big:RegisterKind("m", {
			Look = function(key, player)
				local user = tonumber(string.match(key, "^m_(%d+)_"))
				return {
					natural = 0,
					cap = 3,
					owner = user,
					purse = "hand",
					may = player == nil or player.UserId == user,
				}
			end,
		})
		return h, Big, natural
	end

	describe("Big", function()
		it("pulls lights out of a thing, and they fly home after 90 seconds", function()
			local h, Big = world()
			local p = h:Join()
			local mama = "m_" .. p.UserId .. "_1"
			expect(Big:Free(p)).toBe(1)
			expect(h:Call(p, "Big.Size", { key = "t_3", size = 0 }).free).toBe(4)
			h:Call(p, "Big.Size", { key = "t_5", size = 0 })
			expect(Big:Free(p)).toBe(7)
			h:Advance(1)
			expect(h:Reject(p, "Big.Size", { key = "t_6", size = 0 })).toBe("Your hands are full of light.")
			h:Call(p, "Big.Size", { key = "t_2", size = 0 })
			h:Call(p, "Big.Size", { key = mama, size = 3 }) -- a hill in the first hour
			expect(h:Client(p).global.Big.sizes[mama]).toBe(3)
			expect(h:Client(p).session.Big.free).toBe(0)
			h:Advance(91)
			expect(Big:Size(mama)).toBe(1) -- one light of her own
			expect(Big:Size("t_3")).toBe(2)
			expect(h:Client(p).global.Big.sizes).toEqual({ [mama] = 1 })
			expect(#h:Client(p).session.Big.loans).toBe(0)
		end)

		it("refuses what is not hers, too big, or in somebody else's hands", function()
			local h, Big = world()
			local a, b = h:Join(), h:Join()
			expect(h:Reject(a, "Big.Size", { key = "m_" .. b.UserId .. "_1", size = 1 })).toBe(
				"This one says no."
			)
			expect(h:Reject(a, "Big.Size", { key = "w_1", size = 0 })).toBe("This one says no.")
			expect(h:Reject(a, "Big.Size", { key = "x_9", size = 0 })).toBe("This one says no.")
			expect(h:Reject(a, "Big.Size", { key = "t_1", size = 2 })).toBe("You need more Big for that.")
			expect(h:Reject(a, "Big.Size", { key = "t_1", size = 4 })).toBe("BadRequest")
			h:Call(a, "Big.Size", { key = "t_1", size = 1 })
			expect(Big:Free(a)).toBe(0)
			expect(h:Reject(b, "Big.Size", { key = "t_1", size = 0 })).toBe("Somebody else is busy with it.")
			h:Advance(91)
			h:Call(b, "Big.Size", { key = "t_1", size = 1 })
		end)

		it("grows the pool once for each reason, and saves it", function()
			local h, Big = world()
			local p = h:Join()
			expect(Big:Grant(p, "friend")).toBe(3)
			expect(Big:Grant(p, "friend")).toBe(3)
			expect(Big:Grant(p, "toon")).toBe(4)
			p = h:Rejoin(p, 60)
			expect(Big:Pool(p)).toBe(4)
			local stop = Big:RegisterLimit("Cup", function()
				return 3
			end)
			expect(Big:Free(p)).toBe(3)
			stop()
			expect(Big:Free(p)).toBe(4)
		end)

		it("shakes a wild one smaller for everybody who helped, and takes it back", function()
			local h, Big = world()
			local a, b = h:Join(), h:Join()
			expect(Big:Shake({ a, b }, "w_1")).toBe(2)
			expect(Big:Size("w_1")).toBe(1)
			expect(Big:Free(a) + Big:Free(b)).toBe(4)
			expect(Big:GiveBack(a, "w_1")).toBe(1)
			expect(Big:Size("w_1")).toBe(1) -- two of three lights are not yet a house
			Big:GiveBack(b, "w_1")
			expect(Big:Size("w_1")).toBe(2)
			h:Call(a, "Big.Lend", { user = b.UserId, n = 1 })
			expect(Big:Free(b)).toBe(2)
			h:Leave(a)
			expect(Big:Free(b)).toBe(1)
		end)

		it("keeps the sum of all lights through a thousand random wishes", function()
			local h, Big, natural = world()
			local players = { h:Join(), h:Join(), h:Join() }
			local rng = Rng.new(7)
			local keys = { "t_1", "t_2", "t_3", "t_4", "t_5", "t_6" }
			local function lights(): number
				local sum = 0
				for _, p in players do
					sum += Big:Free(p)
					for n = 1, 3 do
						sum += Rules.cost(Big:Size("m_" .. p.UserId .. "_" .. n))
					end
				end
				return sum
			end
			for round = 1, 1000 do
				local p = players[rng:Int(1, 3)]
				local key = if rng:Chance(0.4)
					then "m_" .. p.UserId .. "_" .. rng:Int(1, 3)
					else keys[rng:Int(1, 6)]
				local size = rng:Int(0, 3)
				Big:SetSize(p, key, size)
				if rng:Chance(0.1) then
					Big:Shake({ p, players[rng:Int(1, 3)] }, "w_1")
				elseif rng:Chance(0.1) then
					Big:Lend(p, players[rng:Int(1, 3)], 1)
				end
				if rng:Chance(0.1) then
					h:Advance(rng:Int(1, 40))
				end
				for _, q in players do
					if Big:Free(q) < 0 then
						error("less than nothing in round " .. round)
					end
				end
			end
			h:Advance(200)
			expect(lights()).toBe(3)
			for key, size in natural do
				expect(Big:Size(key)).toBe(size)
			end
			expect(t.warnings).toEqual({})
		end)
	end)

	it("the ladder shows a wish at once and takes a refused one back", function()
		local h = world()
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		local Big = c.kernel:Get("Big")
		local seen = {}
		c.kernel:_cue("Big.Sized"):Connect(function(key, size)
			table.insert(seen, key .. " " .. tostring(size))
		end)
		c.world:Run(function()
			Big:Wish("t_2", 0)
			Big:Wish("t_1", 3)
		end)
		c:Advance(0.5)
		expect(seen).toEqual({ "t_2 0", "t_1 3", "t_1 nil" })
		expect(Big:Free()).toBe(2)
		expect(c:Problems()).toEqual({})
	end)
end
