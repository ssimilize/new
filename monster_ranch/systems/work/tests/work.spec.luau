-- Shown once, done for ever: speeds, chains, helpers, the full store, being away, and whoever cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Work", "Rules"), t.Shared("Work", "Config")

	local function boot()
		local monsters = {
			m1 = { line = "staticat", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "Bud" },
		}
		local team, at = { "m2", "m1" }, {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "work" },
			stubs = {
				Land = {
					Height = function()
						return 20
					end,
				},
				Mount = {
					Where = function()
						return at.x and at or nil
					end,
					Near = function(_, _, x, z, reach)
						return at.x ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 < reach * reach
					end,
					Lead = function(_, p)
						return "m_" .. p.UserId .. "_" .. string.sub(team[1], 2)
					end,
					Busy = function()
						return nil
					end,
				},
				Friends = {
					List = function()
						return { "m1", "m2" }
					end,
					Team = function()
						return table.clone(team)
					end,
					Get = function(_, _, id)
						return monsters[id]
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
					Of = function(_, key)
						local user, n = string.match(key, "^m_(%d+)_(%d+)$")
						return tonumber(user), n and "m" .. n
					end,
					Leave = function(_, _, id)
						table.remove(team, table.find(team, id))
						return true
					end,
				},
			},
		})
		return h, at, team
	end
	local function go(h, p, at, place)
		local Home = h:System("Home")
		local _, piece = Home:Find(p, "work_" .. place)
		at.x, at.z = Home:Spot(p, piece.x, piece.z)
	end

	describe("Work, server", function()
		it("goes on with what it was shown, also while she is away, until the store is full", function()
			local h, at, team = boot()
			local p, Work, Bag = h:Join(), h:System("Work"), h:System("Bag")
			expect(h:Reject(p, "Work.Show", { place = "mill", id = "m2" })).toBe("It is too far away.")
			go(h, p, at, "mill")
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Show", { place = "mill", id = "m1" })).toBe("Ride it there first.")
			h:Advance(1.1)
			-- A kitten makes one an hour, half as much again because the mill is made for a budling.
			expect(h:Call(p, "Work.Show", { place = "mill", id = "m2" }).rate).toBe(1.5)
			expect(team[1]).toBe("m1")
			expect(Work:Busy(p, "m2")).toBe("mill")
			h:Advance(1)
			expect(h:Client(p).global.Work.crews["u" .. p.UserId].mill.line).toBe("budling")
			p = h:Rejoin(p, 3600)
			expect(math.abs(Work:Store(p).flour - 1.5) < 0.05).toBe(true)
			p = h:Rejoin(p, 20 * 3600) -- two hours fit at step 1
			expect(math.abs(Work:Store(p).flour - 3) < 0.01).toBe(true)
			-- Flour alone is nothing for the bag.
			expect(h:Call(p, "Work.Fetch").goods).toEqual({})
			-- An oven costs stars.
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Build", { place = "oven", have = 1 })).toBe("Not enough for that yet.")
			Bag:Add(p, "star", "all", 500, "test")
			h:Advance(1.1)
			h:Call(p, "Work.Build", { place = "oven", have = 1 })
			h:Advance(1.1)
			h:Call(p, "Work.Build", { place = "oven", have = 1 }) -- the answer got lost
			expect(Bag:Count(p, "star", "all")).toBe(350)
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Build", { place = "garden", have = 2 })).toBe(
				"Your home has to grow first."
			)
			go(h, p, at, "oven")
			h:Advance(1.1)
			h:Call(p, "Work.Show", { place = "oven", id = "m1" })
			p = h:Rejoin(p, 3 * 3600)
			expect(Work:Store(p).treat).toBe(2)
			expect(h:Call(p, "Work.Fetch").goods.treat).toBe(2)
			expect(Bag:Count(p, "treat")).toBe(2)
			h:Advance(1.1)
			expect(h:Call(p, "Work.Fetch").goods).toEqual({})
			h:Call(p, "Work.Rest", { place = "oven" })
			expect(Work:Busy(p, "m1")).toBeNil()
		end)
	end)

	describe("Work, rules", function()
		it("counts by size, and helpers help who is beside them", function()
			local spots = {
				garden = { x = 0, z = 0 },
				mill = { x = 10, z = 0 },
				oven = { x = 0, z = 20 },
				rain = { x = 0, z = -10 },
				dynamo = { x = 6, z = 6 },
				copier = { x = 200, z = 0 },
			}
			local crew = { garden = { size = 0 }, mill = { size = 3 }, oven = { size = 1 } }
			expect(Rules.rates(crew, spots, 12)).toEqual({ garden = 1, mill = 12, oven = 2 })
			crew.rain, crew.copier = { size = 0 }, { size = 3 }
			expect(Rules.rates(crew, spots, 12)).toEqual({ garden = 2, mill = 12, oven = 2 })
			crew.dynamo = { size = 0 }
			local rates = Rules.rates(crew, spots, 12)
			expect(rates.garden).toBe(3)
			expect(rates.mill).toBe(18)
			expect(rates.oven).toBe(2)
			expect(Rules.rates(crew, spots, 1)).toEqual({ garden = 1 })
		end)

		it("runs a chain of three and loses nothing", function()
			local rates = { garden = 2, mill = 2, oven = 2 }
			local store = {}
			Rules.run(store, rates, 4, 4)
			-- Both together give two treats for one of each.
			expect(math.abs(store.treat + 2 * (store.crop or 0) - 16) < 0.5 or store.treat <= 8.001).toBe(
				true
			)
			expect(store.treat > 7).toBe(true)
			local before = table.clone(store)
			Rules.run(store, rates, 1000, 4)
			expect(store.treat <= 8 + 1e-6).toBe(true)
			expect(store.crop <= 8 + 1e-6 and store.flour <= 8 + 1e-6).toBe(true)
			expect(store.treat >= before.treat).toBe(true)
			-- A smaller worker comes: what lies there stays there.
			Rules.run(store, { garden = 1 }, 5, 2)
			expect(store.crop).toBe(8)
			-- In two parts it is the same as in one.
			local one, two = {}, {}
			Rules.run(one, { fetch = 5, press = 2 }, 3, 6)
			Rules.run(two, { fetch = 5, press = 2 }, 1.5, 6)
			Rules.run(two, { fetch = 5, press = 2 }, 1.5, 6)
			expect(math.abs(one.block - two.block) < 0.05).toBe(true)
			expect(math.abs(one.bale - two.bale) < 0.05).toBe(true)
			for _, row in Config.List do
				expect((row.makes ~= nil or row.takes == nil)).toBe(true)
			end
		end)
	end)
end
