-- How the herds live, on flat ground and without a kernel: a minute of theirs is a blink here.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Herd, Config = t.Shared("Wild", "Herd"), t.Shared("Wild", "Config")
	local Habits, Herds = t.Shared("Wild", "Habits"), t.Shared("Wild", "Herds")
	local Life, Scenes = t.Server("Wild", "Life"), t.Server("Wild", "Scenes")
	local Rng = t.Package("Rng")
	local Big = t.Content("Big")
	local ACTS = Herd.ACTS

	local function world(seed)
		local life = Life.new({
			rng = Rng.new(seed or 5),
			Height = function()
				return 0
			end,
			Good = function(x, z)
				return math.abs(x) < 600 and math.abs(z) < 600
			end,
			Blocks = function()
				return {}
			end,
		})
		local w = { life = life, now = 1000, hour = 12, players = {} }
		function w.herd(line, counts, more)
			local row =
				{ line = line, stuff = "ink", land = "toon", x = 0, z = 0, r = 40, from = 5, till = 20 }
			for k, v in more or {} do
				row[k] = v
			end
			local herd = life:Herd(row)
			for size, n in counts do
				for _ = 1, n do
					life:Add(herd, size - 1)
				end
			end
			return herd
		end
		function w.player(size, x, z)
			local p = {
				user = #w.players + 1,
				size = size,
				studs = Big.SIZES[size + 1].studs,
				x = x,
				z = z,
				r = 0,
				vx = 0,
				vz = 0,
				speed = 0,
				unseen = 1,
				busy = false,
			}
			table.insert(w.players, p)
			return p
		end
		function w.live(seconds, each)
			for _ = 1, math.floor(seconds * 10 + 0.5) do
				w.now += 0.1
				for _, p in w.players do
					p.x += p.vx * 0.1
					p.z += p.vz * 0.1
				end
				life:Step(w.now, w.hour, w.players, 1, 1)
				if each then
					each()
				end
			end
		end
		return w
	end

	local function name(m)
		return ACTS[m.act].name
	end

	describe("Life", function()
		it("gives every family a life: none stands still, none jumps", function()
			local dull = {}
			for line in Habits do
				local w = world()
				local herd = w.herd(line, { 5, 3 })
				w.player(1, 0, 230) -- somebody is near enough, and too far to matter
				local seen, count, went, last = {}, 0, 0, {}
				w.live(90, function()
					for _, m in herd.list do
						local before = last[m]
						if before then
							local step = math.sqrt((m.x - before[1]) ^ 2 + (m.z - before[2]) ^ 2)
							went += step
							if step > Config.RUN[m.size + 1] * 1.5 * 0.1 + 0.15 then
								error(string.format("%s jumped %.1f studs: %s", line, step, name(m)))
							end
						end
						last[m] = { m.x, m.z }
						if not seen[m.act] then
							seen[m.act] = true
							count += 1
						end
					end
				end)
				if count < 6 or went < 60 then
					table.insert(dull, string.format("%s %d acts %d studs", line, count, went))
				end
			end
			expect(dull).toEqual({})
		end)

		it("knows every scene, and no two of a scene stand in one place", function()
			for line, habit in Habits do
				local id, def = line .. " " .. habit.scene, Scenes.list[habit.scene]
				for n = def.least, 9 do
					for at = 0, def.seconds, 1.7 do
						local places = {}
						for i = 0, n - 1 do
							local x, z, act = def.slot(i, n, at, 8, habit.with or {}, { seed = 3, speed = 5 })
							if x ~= x or z ~= z or not Herd.CODE[act] then
								error(
									string.format(
										"%s: slot %d of %d at %.1f: %s",
										id,
										i,
										n,
										at,
										tostring(act)
									)
								)
							end
							table.insert(places, { x, z })
						end
						if habit.scene ~= "pile" and habit.scene ~= "huddle" then
							for a = 1, n do
								for b = a + 1, n do
									local d = math.sqrt(
										(places[a][1] - places[b][1]) ^ 2 + (places[a][2] - places[b][2]) ^ 2
									)
									if d < 1.5 then
										error(
											string.format(
												"%s: %d and %d of %d at %.1f are %.1f apart",
												id,
												a,
												b,
												n,
												at,
												d
											)
										)
									end
								end
							end
						end
					end
				end
			end
		end)

		it("does something together every now and then", function()
			local w = world()
			local herd = w.herd("staticat", { 6, 2 })
			w.player(1, 0, 230)
			local began = 0
			local was = false
			w.live(240, function()
				local on = herd.scene ~= nil and herd.scene.began ~= nil
				began += if on and not was then 1 else 0
				was = on
			end)
			expect(began >= 2).toBe(true)
		end)

		it("goes to sleep in the evening and gets up in the morning", function()
			local w = world()
			local herd = w.herd("budling", { 6, 2 })
			w.player(1, 0, 230)
			w.live(20)
			w.hour = 21
			w.live(45)
			for _, m in herd.list do
				expect(name(m) == "sleep" or name(m) == "sit").toBe(true)
			end
			w.hour = 7
			w.live(25)
			for _, m in herd.list do
				expect(name(m) ~= "sleep").toBe(true)
			end
		end)

		it("comes to whoever stands still, and asks for a game", function()
			local near, bowed = 0, 0
			for seed = 1, 12 do
				local w = world(seed)
				local herd = w.herd("staticat", { 0, 1 }, { alone = true, r = 5 })
				local p = w.player(1, 0, 22)
				local m = herd.list[1]
				local n, b = false, false
				w.live(60, function()
					n = n or (m.x - p.x) ^ 2 + (m.z - p.z) ^ 2 < 14 ^ 2
					b = b or name(m) == "bow"
				end)
				near += if n then 1 else 0
				bowed += if b then 1 else 0
			end
			expect(near >= 6).toBe(true)
			expect(bowed >= 6).toBe(true)
		end)

		it("races beside whoever gallops", function()
			local raced, fastest = 0, 0
			for seed = 1, 10 do
				local w = world(seed)
				local herd = w.herd("staticat", { 0, 4 })
				local p = w.player(1, -100, 30)
				p.vx, p.speed, p.r = 55, 55, -math.pi / 2
				local yes = false
				w.live(8, function()
					for _, m in herd.list do
						if m.notice and m.notice.kind == "race" then
							yes = true
							fastest = math.max(fastest, m.v)
						end
					end
				end)
				raced += if yes then 1 else 0
			end
			expect(raced >= 6).toBe(true)
			expect(fastest > 45).toBe(true)
		end)

		it("makes way for a hill, but the bold little ones trot after it", function()
			local fled, followed = 0, 0
			for seed = 1, 8 do
				local w = world(seed)
				local herd = w.herd("staticat", { 5, 2 })
				local p = w.player(3, 0, 60)
				w.live(12, function()
					for _, m in herd.list do
						fled += if name(m) == "flee" then 1 else 0
						if m.notice and m.notice.kind == "baby" then
							followed += 1
						end
					end
				end)
				for _, m in herd.list do
					expect((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2 > 25 ^ 2).toBe(true)
				end
			end
			expect(fled > 50 and followed > 50).toBe(true)
		end)

		it("leans on whoever is as large as a house", function()
			local met = 0
			for seed = 1, 8 do
				local w = world(seed)
				local herd = w.herd("staticat", { 0, 0, 1 }, { alone = true, r = 5 })
				w.player(2, 0, 45)
				local yes = false
				w.live(16, function()
					yes = yes or name(herd.list[1]) == "giggle"
				end)
				met += if yes then 1 else 0
			end
			expect(met >= 5).toBe(true)
		end)
	end)

	describe("Herds", function()
		it("puts only families there are, inside their land", function()
			for land, list in Herds do
				for _, set in list do
					expect(Habits[set.line] ~= nil).toBe(true)
					if math.abs(set.x) > 630 or math.abs(set.z) > 630 then
						error(land .. ": " .. set.line .. " lives in the seam")
					end
				end
			end
			for line, habit in Habits do
				if not Scenes.list[habit.scene] then
					error(line .. ": no such scene: " .. habit.scene)
				end
			end
		end)
	end)

	describe("cost", function()
		-- The budget says under 1 ms a frame of 1/60 s for 600. Here on Lune, without native code, all of them awake.
		it("moves six hundred in well under its budget", function()
			local w = world()
			for i = 0, 74 do
				w.herd(
					({ "staticat", "budling", "mochibun" })[i % 3 + 1],
					{ 5, 3 },
					{ x = (i % 9 - 4) * 30, z = (i // 9 - 4) * 30 }
				)
			end
			for i = 1, 12 do
				w.player(i % 4, i * 20 - 130, i * 15 - 90)
			end
			w.live(3)
			local best = math.huge
			for _ = 1, 30 do
				local began = os.clock()
				w.live(0.1)
				best = math.min(best, os.clock() - began)
			end
			expect(w.life.count).toBe(600)
			if best * 1000 / 6 > 1 then -- ten times a second, spread over six frames
				error(string.format("%.2f ms for all, %.2f a frame", best * 1000, best * 1000 / 6))
			end
		end)
	end)
end
