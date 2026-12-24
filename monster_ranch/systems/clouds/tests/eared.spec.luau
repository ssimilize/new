-- The cloud with two ears (WAYS 30): one a land, pushed it drifts and at last waits, wrung out it says who stands under it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sky, Config = t.Shared("Clouds", "Sky"), t.Shared("Clouds", "Config")
	local Lands = t.Content("Lands")

	local function world()
		local at, size = {}, {}
		local h = t.TestKernel.new({
			systems = { "bag", "clouds" },
			stubs = {
				Big = {
					Size = function(_, key)
						return size[key]
					end,
				},
				Mount = {
					Lead = function(_, player)
						return "x" .. player.UserId
					end,
					Busy = function()
						return nil
					end,
					Where = function(_, player)
						return at[player]
					end,
				},
				Land = {
					Hour = function()
						return 9
					end,
					Floor = function(_, x, z) -- one round hill
						return 60 - math.sqrt((x - 200) ^ 2 + (z - 120) ^ 2) / 4
					end,
					Water = function()
						return -100
					end,
					SetWeather = function() end,
				},
			},
		})
		local Clouds, heard = h:System("Clouds"), { Pushed = {}, Soaked = {} }
		for name, list in heard do
			h.kernel.Bus:Subscribe("Clouds." .. name, function(player, what)
				what.player = player
				table.insert(list, what)
			end)
		end
		local function join(big: number, x: number?, z: number?): any
			local p = h:Join()
			size["x" .. p.UserId] = big
			at[p] = { x = x or 0, y = 0, z = z or 0, r = 0 }
			return p
		end
		local function under(p, id)
			local x, _, z = Sky.at(Clouds._row(id), Clouds._now())
			at[p] = { x = x, y = 0, z = z + Config.HEAD, r = 0 }
		end
		return h, Clouds, heard, join, under, at
	end

	describe("The cloud with two ears", function()
		it("one a land, for everybody, and off again", function()
			local h, Clouds = world()
			expect(Clouds:Eared("toon")).toBe(nil)
			local id = Clouds:Ear("toon")
			expect(id ~= nil).toBe(true)
			expect(Clouds:Ear("toon")).toBe(id)
			local seen = Clouds:Eared("toon")
			expect(seen.id).toBe(id)
			expect(seen.pushed).toBe(0)
			expect(seen.waits).toBe(false)
			expect(Clouds:Eared("plush")).toBe(nil)
			expect(Clouds:Ear("toon", false)).toBe(nil)
			expect(Clouds:Eared("toon")).toBe(nil)
			expect(Clouds:Ear("nowhere")).toBe(nil)
			h:Advance(1)
		end)

		it("pushed it drifts forty studs, the third time it lies on the hilltop and stays there", function()
			local h, Clouds, heard, join, under = world()
			local p = join(3)
			local id = Clouds:Ear("toon")
			for n = 1, 3 do
				under(p, id)
				local x, _, z = Sky.at(Clouds._row(id), Clouds._now())
				expect(h:Call(p, "Clouds.Bat", { id = id, x = 1, z = 0 }).ears).toBe(n)
				h:Advance(8)
				local told = heard.Pushed[n]
				expect(told.n).toBe(n)
				expect(told.waits).toBe(n == 3)
				expect(told.player).toBe(p)
				if n < 3 then
					local far = math.sqrt((told.x - x) ^ 2 + (told.z - z) ^ 2)
					expect(math.abs(far - Config.EARS.push) < 1).toBe(true)
				end
			end
			local one = Clouds:Eared("toon")
			expect(one.waits).toBe(true)
			expect(math.abs(one.x - 200) <= Config.EARS.grid and math.abs(one.z - 120) <= Config.EARS.grid).toBe(
				true
			)
			expect(one.y < 90).toBe(true)
			h:Advance(60)
			local later = Clouds:Eared("toon")
			expect(math.abs(later.x - one.x) + math.abs(later.z - one.z) < 0.01).toBe(true)
			-- it can be caught there, and it is nowhere else when she takes it
			under(p, id)
			h:Call(p, "Clouds.Take", { id = id })
			expect(Clouds:Eared("toon").by).toBe(p)
			expect(Clouds._row(id).low).toBe(false)
		end)

		it("it never jumps on its way down", function()
			local row = { land = "toon", x = 0, z = 0, at = 0, path = { { 200, 120 } }, hop = 0, low = 80 }
			local x, y, z = Sky.at(row, 0)
			for n = 1, 60 * 12 do
				local nx, ny, nz = Sky.at(row, n / 60)
				expect(math.abs(nx - x) + math.abs(ny - y) + math.abs(nz - z) < 3.5).toBe(true)
				x, y, z = nx, ny, nz
			end
			expect(math.abs(y - 80) < 1).toBe(true)
		end)

		it(
			"wrung out under a weather it is there for the whole land, under a shower for who stands there",
			function()
				local h, Clouds, heard, join, under, at = world()
				local p, q, far = join(3), join(0), join(0, 900, 0)
				local id = Clouds:Ear("toon")
				under(p, id)
				h:Call(p, "Clouds.Take", { id = id })
				at[q] = { x = at[p].x + 300, y = 0, z = at[p].z - 200, r = 0 }
				expect(Lands.at(at[q].x, at[q].z)).toBe("toon")
				expect(Lands.at(at[far].x, at[far].z) == "toon").toBe(false)
				Clouds._row(id, { coat = "frost", full = 1 })
				h:Call(p, "Clouds.Wring")
				expect(#heard.Soaked).toBe(1)
				local told = heard.Soaked[1]
				expect(told.coat).toBe("frost")
				expect(told.land).toBe("toon")
				expect(told.by).toEqual({ p.UserId })
				table.sort(told.under)
				expect(told.under).toEqual({ p.UserId, q.UserId })
				expect(Clouds:Eared("toon")).toBe(nil)
				-- the next one, while the land still rests: a shower, and she comes out all the same
				h:Advance(2)
				h:Call(p, "Clouds.Drop")
				h:Advance(1)
				id = Clouds:Ear("toon")
				under(p, id)
				h:Call(p, "Clouds.Take", { id = id })
				Clouds._row(id, { coat = "candy", full = 1 })
				expect(h:Call(p, "Clouds.Wring").later).toBe(true)
				expect(heard.Soaked[2].coat).toBe("candy")
				expect(heard.Soaked[2].under).toEqual({ p.UserId })
				-- a white one
				h:Advance(2)
				h:Call(p, "Clouds.Drop")
				h:Advance(1)
				id = Clouds:Ear("toon")
				under(p, id)
				h:Call(p, "Clouds.Take", { id = id })
				Clouds._row(id, { coat = false, full = 0 })
				h:Advance(1.2)
				h:Call(p, "Clouds.Wring")
				expect(heard.Soaked[3].coat).toBe(false)
			end
		)
	end)
end
