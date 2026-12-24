-- A bot makes all ten weathers with nothing but what a player can do; twenty players and nine clouds do as they like for ten minutes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sky, Config = t.Shared("Clouds", "Sky"), t.Shared("Clouds", "Config")
	local Skies, Lands = t.Content("Skies"), t.Content("Lands")
	local Hills = t.Shared("Hills", "Config")

	local function world(count: number)
		local at, size = {}, {}
		local w = {
			at = at,
			size = size,
			hour = 9,
			deep = 0,
			camp = nil :: any,
			dress = {},
			shines = {},
			free = {},
			coat = "clear",
		}
		local h = t.TestKernel.new({
			systems = { "bag", "clouds" },
			players = count,
			stubs = {
				Big = {
					Size = function(_, key)
						return size[key]
					end,
					Shine = function(_, player, n, why)
						expect(why).toBe("comet")
						w.shines[player] = n
					end,
					Free = function(_, player)
						return (w.free[player] or 0) + (w.shines[player] or 0)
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
						return w.hour
					end,
					Floor = function()
						return 0
					end,
					Water = function()
						return w.deep
					end,
					Weather = function(_, land)
						return if land == "toon" then w.coat else "clear"
					end,
					SetWeather = function(_, land, coat)
						table.insert(w.dress, { land, coat })
					end,
				},
				Hills = {
					Awake = function()
						return nil
					end,
				},
				Folk = {
					Camp = function()
						return w.camp
					end,
				},
			},
		})
		w.clouds = h:System("Clouds")
		function w.join(big: number): any
			local p = h:Join()
			size["x" .. p.UserId] = big
			at[p] = { x = 0, y = 0, z = 0, r = 0 }
			return p
		end
		function w.under(p, id)
			local x, _, z = Sky.at(w.clouds._row(id), w.clouds._now())
			at[p] = { x = x, y = 0, z = z + Config.HEAD, r = 0 }
		end
		return h, w
	end

	-- What the page says one has to do, and the same thing somewhere or sometime else.
	local function bot(h, w, p, coat: string, right: boolean)
		local sky, Clouds = Skies.ByCoat[coat], w.clouds
		local id, other = "toon_1", "toon_2"
		local function hour(): number
			local list = sky.hours
			if not list then
				return 9
			end
			return if right then (list[1][1] + list[1][2]) / 2 else (if coat == "comet" then 12 else 9)
		end
		w.hour, w.deep, w.camp = hour(), 0, nil
		local now = Clouds._now()
		for n, which in { id, other } do
			Clouds._row(which, {
				x = n * 170 - 300,
				z = -260,
				at = now,
				path = false,
				hop = 0,
				coat = false,
				full = 0,
				since = false,
				by = false,
			})
		end
		local function hit(which: string, x: number, z: number)
			w.under(p, which)
			h:Call(p, "Clouds.Bat", { id = which, x = x, z = z })
		end
		if sky.how == "taps" then
			for _ = 1, 3 do
				hit(id, 0, if right then 1 else -1)
				h:Advance(1.5)
			end
			return id
		elseif sky.how == "hit" or sky.how == "mix" then
			if sky.how == "mix" then
				Clouds._row(id, { coat = "frost", full = 1 })
				Clouds._row(other, { coat = if right then "candy" else "frost", full = 1 })
			end
			hit(id, if right or sky.how == "mix" then 1 else -1, 0)
			h:Advance(Config.FLIGHT + 1)
			return id
		end
		w.under(p, id)
		h:Call(p, "Clouds.Take", { id = id })
		local spot = { x = 0, z = 420 } -- nothing lies here
		if right and sky.how == "hill" then
			for _, row in Hills.Rows do
				if Lands.at(row.x, row.z) == "toon" then
					spot = { x = row.x, z = row.z }
				end
			end
		elseif right and sky.how == "bloom" then
			spot = { x = Skies.BLOOMS.toon.x, z = Skies.BLOOMS.toon.z }
		elseif sky.how == "smoke" then
			w.camp = { x = spot.x + (if right then 0 else 200), z = spot.z - Config.HEAD }
		elseif sky.how == "water" then
			w.deep = if right then 8 else 1
		end
		w.at[p] = { x = spot.x, y = 0, z = spot.z, r = 0 }
		for _ = 1, 24 do
			if sky.how == "light" and not right then
				w.at[p].x += if spot.x > 0 then -12 else 12 -- the hour is wrong and she walks
			end
			h:Advance(0.5)
		end
		return id
	end

	describe("Clouds and many hands", function()
		it("a bot makes each of the ten, and gets none of them in the wrong place or hour", function()
			local h, w = world(1)
			local p = w.join(3)
			for _, sky in Skies.List do
				for _, right in { false, true } do
					local id = bot(h, w, p, sky.coat, right)
					local row = w.clouds._row(id)
					local got = if Sky.full(row, w.clouds._now()) >= 1 then row.coat else false
					if right then
						expect({ sky.coat, got }).toEqual({ sky.coat, sky.coat })
					else
						expect({ sky.coat, got == sky.coat }).toEqual({ sky.coat, false })
					end
					if w.clouds:Held(p) == nil then
						w.under(p, id)
						h:Advance(1)
						h:Call(p, "Clouds.Take", { id = id })
					end
					h:Advance(1)
					if right then
						local rains = #w.dress
						h:Call(p, "Clouds.Wring")
						expect(w.dress[rains + 1][2]).toBe(sky.coat)
						h:Advance(Config.RAIN * 2 + Config.REST)
					end
					h:Advance(1)
					h:Call(p, "Clouds.Drop")
					h:Advance(1)
				end
			end
			local made = w.clouds:Made(p)
			for _, sky in Skies.List do
				expect({ sky.coat, made[sky.coat] }).toEqual({ sky.coat, 1 })
			end
		end)

		it(
			"the comet's law: two lights more for who is in the land, told the first time they are of use",
			function()
				local h, w = world(2)
				local p, q = w.join(0), w.join(0)
				w.at[q] = { x = Lands.SIDE, y = 0, z = 0, r = 0 }
				local told = {}
				h.kernel.Bus:Subscribe("Clouds.Used", function(player, what)
					table.insert(told, { player, what })
				end)
				h:Advance(2)
				expect(w.shines[p]).toBe(nil)
				expect((w.clouds:Rain("toon", "comet", { q }))).toBe(true)
				w.coat = "comet"
				h:Advance(1)
				expect({ w.shines[p], w.shines[q] or 0 }).toEqual({ Config.COMET, 0 })
				-- she makes herself large: with her own light first, then with the sky's
				w.free[p] = 1
				h.kernel.Bus:Publish("Big.Sized", p, {})
				expect(#told).toBe(0)
				w.free[p] = -1
				h.kernel.Bus:Publish("Big.Sized", p, {})
				h.kernel.Bus:Publish("Big.Sized", p, {})
				expect(told).toEqual({ { p, { coat = "comet", by = { q.UserId } } } })
				w.at[p].x = Lands.SIDE
				h:Advance(1)
				expect(w.shines[p]).toBe(0)
			end
		)

		it("twenty players, nine clouds, ten minutes: nobody holds two, no cloud is lost", function()
			local h, w = world(24)
			local seed = 7
			local function chance(): number
				seed = seed * 16807 % 2147483647
				return seed / 2147483647
			end
			local function pick(most: number): number
				return 1 + math.floor(chance() * most)
			end
			local ids, players = {}, {}
			for _, land in Lands.List do
				if Lands.open(land.id) then
					for n = 1, Config.EACH do
						table.insert(ids, land.id .. "_" .. n)
					end
				end
			end
			for n = 1, 20 do
				players[n] = w.join(3)
			end
			local FINE = {
				["Not now."] = true,
				["Somebody holds it."] = true,
				["It is too far away."] = true,
				["Only a hill reaches the clouds."] = true,
				["One in her paws is enough."] = true,
			}
			local did, rains = { Bat = 0, Take = 0, Wring = 0, Drop = 0 }, 0
			for second = 1, 600 do
				w.hour = second / 600 * 24
				w.deep = if second % 40 < 20 then 8 else 0
				for n, p in players do
					local what = chance()
					local mine = w.clouds:Held(p)
					if what < 0.25 and not mine then
						w.under(p, ids[pick(#ids)])
					elseif what < 0.3 then
						w.size["x" .. p.UserId] = pick(4) - 1
					elseif what < 0.4 then
						w.size["x" .. p.UserId] = 3
					elseif what < 0.402 then
						h:Leave(p)
						w.at[p] = nil
						players[n] = w.join(3)
					elseif what < 0.7 then
						local name = ({ "Bat", "Take", "Take", "Wring", "Drop" })[pick(5)]
						if name ~= "Drop" or chance() < 0.2 then
							local args = nil
							if name == "Bat" or name == "Take" then
								args = { id = ids[pick(#ids)] } :: any
								if name == "Bat" then
									args.x, args.z = chance() * 2 - 1, chance() * 2 - 1
								end
							end
							local answer = h:Invoke(p, "Clouds." .. name, args)
							local ok, why = answer.ok, answer.err
							if ok then
								did[name] += 1
							else
								expect({ name, why, FINE[why] or false }).toEqual({ name, why, true })
							end
						end
					end
				end
				h:Advance(1)
				local seen = {}
				for _, id in ids do
					local row = w.clouds._row(id)
					local x, y, z = Sky.at(row, w.clouds._now())
					expect(x == x and y == y and z == z).toBe(true)
					if not row.by then -- a held one is where its paws are
						expect(Lands.at(x, z)).toBe(row.land)
					end
					expect(Sky.full(row, w.clouds._now()) <= 1).toBe(true)
					expect(row.by == false or #row.by >= 1 and #row.by <= 2).toBe(true)
					for _, user in row.by or {} do
						expect(seen[user]).toBe(nil)
						seen[user] = id
					end
				end
				for _, p in players do
					expect(w.clouds:Held(p)).toBe(seen[p.UserId])
				end
			end
			rains = #w.dress
			expect(did.Bat > 40 and did.Take > 50 and did.Wring > 20).toBe(true)
			expect(rains >= 2 and rains <= 9).toBe(true)
		end)
	end)
end
