-- Way 7: creep up behind it, be a house between two hics, and it stays with you.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hic = t.Shared("Jelly", "Hic")

	describe("The hiccups: the rule", function()
		it("comes every three to five seconds, on a beat", function()
			local seen = {}
			for seed = 1, 9 do
				for n = 0, 30 do
					local gap = Hic.gap(seed, n)
					expect(gap % 1 == 0 and gap >= 6 and gap <= 10).toBe(true)
					seen[gap] = true
				end
			end
			for gap = 6, 10 do
				expect(seen[gap]).toBe(true) -- one has to listen
			end
		end)
		it("looks to one side only: behind it is where its eyes are not", function()
			-- r = 0 looks to -z
			expect(Hic.behind(0, 8, 0)).toBe(true)
			expect(Hic.behind(8, 0, 0)).toBe(true)
			expect(Hic.behind(0, -8, 0)).toBe(false)
			expect(Hic.sneaks(0, 8, 0, 0, 5)).toBe(true)
			expect(Hic.sneaks(0, 8, 0, 1, 5)).toBe(false)
			expect(Hic.sneaks(0, 8, 0, 0, 20)).toBe(false)
			expect(Hic.sneaks(0, 30, 0, 0, 5)).toBe(false)
			expect(Hic.caught(0, -6, 0, 0)).toBe(true)
			expect(Hic.caught(0, 6, 0, 0)).toBe(false)
		end)
		it("a fright works late enough and between two hics; the third one always", function()
			expect(Hic.fright(6.2, 3, 3, 0)).toBe("cured")
			expect(Hic.fright(3, 3, 3, 0)).toBe("early")
			expect(Hic.fright(6.2, 0.4, 7, 0)).toBe("hic")
			expect(Hic.fright(6.2, 7, 0.4, 0)).toBe("hic")
			expect(Hic.fright(0, 0, 0, 2)).toBe("cured")
		end)
	end)

	describe("The hiccups on the server", function()
		local function world()
			local at = {}
			local Mount = {
				Where = function(_, player)
					return at[player]
				end,
				Lead = function(_, player)
					return at[player] and "x_" .. player.UserId
				end,
				Noticed = function()
					return 1
				end,
				Busy = function()
					return nil
				end,
				Near = function()
					return true
				end,
				Within = function(_, x, z, reach)
					local list = {}
					for player, place in at do
						if (place.x - x) ^ 2 + (place.z - z) ^ 2 < reach * reach then
							table.insert(list, player)
						end
					end
					return list
				end,
			}
			local h = t.TestKernel.new({
				systems = { "bag", "big", "land", "friends", "wild", "jelly" },
				stubs = { Mount = Mount },
				startTime = 1_800_000_720,
			})
			h:System("Big"):RegisterKind("x", {
				Look = function(key)
					for player, place in at do
						if key == "x_" .. player.UserId then
							return { natural = place.size or 0, cap = 3, owner = false, may = false }
						end
					end
					return nil
				end,
			})
			local way = h:System("Jelly")._hiccups
			local p = h:Join()
			at[p] = { x = 0, z = 1300 - 345, r = 0, size = 0, land = "jelly" }
			h:Advance(1)
			return h, p, at, way
		end
		-- She stands behind it, wherever it turns.
		local function creep(h, p, at, key, seconds)
			for _ = 1, seconds / 0.1 do
				local one = h:System("Wild"):Get(key)
				at[p].x, at[p].z = one.x + math.sin(one.r) * 10, one.z + math.cos(one.r) * 10
				h:Advance(0.1)
			end
		end
		local function grow(p, at, way)
			local was = at[p].size
			at[p].size = 2
			way:Grew(p, "x_" .. p.UserId, was, 2)
		end

		it("waits until one has played a quarter of an hour, then sits on the shore by the tubs", function()
			local h, p, at, way = world()
			h:Advance(10)
			expect(next(way.runs)).toBe(nil)
			at[p].x, at[p].z = 195, 1300 - 330
			h:Advance(Hic.OPENS + 10)
			local key, run = next(way.runs)
			expect(key ~= nil).toBe(true)
			expect(run.line).toBe("bubblin")
			local one = h:System("Wild"):Get(key)
			expect({ one.way, one.size, one.stuff }).toEqual({ "hiccups", 1, "jelly" })
		end)
		it("crept up long enough, a house between two hics: it comes along", function()
			local h, p, at, way = world()
			local Friends, Wild = h:System("Friends"), h:System("Wild")
			local key = way:Begin(p, { x = 40, z = 1300 - 360 })
			local run = way.runs[key]
			creep(h, p, at, key, 4)
			expect((run.crept[p] or 0) < Hic.CREEP).toBe(true)
			-- As long as it takes, also when it turns round once.
			local guard = 0
			while guard < 600 do
				guard += 1
				creep(h, p, at, key, 0.1)
				local beat = way.env.ctx:Exact() * 2
				if (run.crept[p] or 0) >= Hic.CREEP and beat - run.beat > 1.2 and run.till - beat > 1.2 then
					break
				end
			end
			expect(guard < 600).toBe(true)
			grow(p, at, way)
			expect(way.runs[key]).toBe(nil)
			expect(Wild:Get(key)).toBe(nil)
			expect(Friends:Get(p, "m2").line).toBe("bubblin")
			expect(Friends:Get(p, "m2").way).toBe("hiccups")
			expect(Wild:Ready(p, "hiccups")).toBe(false)
		end)
		it("too early it only gets a fright and turns round; the third time always works", function()
			local h, p, at, way = world()
			local key = way:Begin(p, { x = 40, z = 1300 - 360 })
			for n = 1, 2 do
				at[p].size = 0
				creep(h, p, at, key, 3 + Hic.AGAIN)
				way.runs[key].crept[p] = 1
				grow(p, at, way)
				expect(way.runs[key].tries[p.UserId]).toBe(n)
				grow(p, at, way) -- at once again: nothing
				expect(way.runs[key].tries[p.UserId]).toBe(n)
			end
			at[p].size = 0
			creep(h, p, at, key, 3 + Hic.AGAIN)
			way.runs[key].crept[p] = 1
			grow(p, at, way)
			expect(way.runs[key]).toBe(nil)
			expect(#h:System("Friends"):List(p)).toBe(2)
		end)
		it("pays nobody whose own way still rests, also not who cures it", function()
			local h, p, at, way = world()
			local q = h:Join()
			at[q] = { x = 40, z = 1300 - 330, r = 0, size = 1, land = "jelly" }
			h:Advance(1)
			local Friends, Wild = h:System("Friends"), h:System("Wild")
			local key = way:Begin(q, { x = 40, z = 1300 - 360 }) -- it came for the friend
			Wild:Rest(p, Hic.WAY)
			local rests = h:System("Wild"):Ready(p, Hic.WAY)
			expect(rests).toBe(false)
			creep(h, p, at, key, Hic.LISTENS + 2)
			way.runs[key].tries[p.UserId] = 2
			creep(h, p, at, key, 1)
			local before = Friends:Get(p, "m1")
			local trust = before.trust
			grow(p, at, way)
			expect(way.runs[key]).toBe(nil)
			expect(#Friends:List(p)).toBe(1)
			expect(Friends:Get(p, "m1").trust).toBe(trust)
			expect(#Friends:List(q)).toBe(2) -- the friend is ready: she gets hers
		end)
		it("rests before it gives: an answer that is asked twice gives one", function()
			local h, p, at, way = world()
			local Wild = h:System("Wild")
			local give, ready = Wild.Give, {}
			Wild.Give = function(...)
				table.insert(ready, Wild:Ready(p, Hic.WAY))
				return give(...)
			end
			local key = way:Begin(p, { x = 40, z = 1300 - 360 })
			creep(h, p, at, key, Hic.LISTENS + 2)
			way.runs[key].tries[p.UserId] = 2
			creep(h, p, at, key, 1)
			grow(p, at, way)
			Wild.Give = give
			expect(ready).toEqual({ false })
			expect(#h:System("Friends"):List(p)).toBe(2)
		end)
		it("looks at whoever makes faces in front of it, and she gets one too", function()
			local h, p, at, way = world()
			local q = h:Join()
			at[q] = { x = 40, z = 1300 - 330, r = 0, size = 1, land = "jelly" }
			h:Advance(1)
			local key = way:Begin(p, { x = 40, z = 1300 - 360 })
			creep(h, p, at, key, Hic.LISTENS + 6)
			local one = h:System("Wild"):Get(key)
			expect(Hic.behind(at[q].x - one.x, at[q].z - one.z, one.r)).toBe(false)
			way.runs[key].tries[p.UserId] = 2
			creep(h, p, at, key, 1)
			grow(p, at, way)
			expect(#h:System("Friends"):List(p)).toBe(2)
			expect(#h:System("Friends"):List(q)).toBe(2)
		end)
	end)
end
