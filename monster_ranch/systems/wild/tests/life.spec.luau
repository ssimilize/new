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

		it("does not lose one that is led far away, nor moves it from its place", function()
			local w = world(3)
			local herd = w.herd("mossbun", { 1 }, { alone = true, own = true, from = 0, till = 24, r = 14 })
			local m = herd.list[1]
			m.way = "lostBaby"
			local p = w.player(3, 60, 0)
			local x, z = m.x, m.z
			w.live(1)
			expect((m.x - x) ^ 2 + (m.z - z) ^ 2 < 3 ^ 2).toBe(true) -- it is not put somewhere else
			t.Server("Wild", "Notice").Begin(m, "follow", p, w.now, 200)
			p.vx = 8
			w.live(60)
			expect(p.x > 500).toBe(true)
			expect((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2 < 110 ^ 2).toBe(true)
		end)

		it(
			"has a gesture for each family that points at somebody big, a small one or another land",
			function()
				local Lands, Lines = t.Content("Lands"), t.Content("Lines")
				for line, habit in Habits do
					expect(Herd.CODE[habit.sign.act] ~= nil).toBe(true)
					local w = world(3)
					local herd = w.herd(line, { 1, 1 }, { guest = 1, land = "toon" })
					w.live(0.2)
					local kitten, m = herd.list[1], herd.list[2]
					local to = habit.sign.to
					if to ~= "land" then
						expect(w.life:Sign(m, w.now)).toBe(false) -- nobody big is here
					end
					local p = w.player(3, 0, -150)
					w.live(0.1) -- somebody is here: only now the herd is put where it lives
					kitten.x, kitten.z, m.x, m.z = 0, 10, 12, 10
					expect(w.life:Sign(m, w.now)).toBe(true)
					local home = Lands.ById[Lines.ById[line].world]
					local at = if to == "land" then home else p
					local dx, dz = at.x - m.x, at.z - m.z
					if to == "kitten" then
						expect(m.tz > 10).toBe(true) -- behind it
					elseif dx ~= 0 or dz ~= 0 then
						local d = math.sqrt(dx * dx + dz * dz)
						expect((-math.sin(m.face) * dx - math.cos(m.face) * dz) / d > 0.99).toBe(true)
					end
				end
			end
		)

		it("lets only kittens ask whoever has not got three lights yet", function()
			local function bows(size, pool)
				local w = world(3)
				local herd = w.herd("staticat", { size == 0 and 6 or 0, size == 1 and 6 or 0 })
				local p, seen = w.player(size, 0, 0), false
				p.pool = pool
				w.live(120, function()
					for _, m in herd.list do
						seen = seen or m.notice ~= nil and m.notice.kind == "bow"
					end
				end)
				return seen
			end
			expect(bows(0, 1)).toBe(true)
			expect(bows(1, 1)).toBe(false)
			expect(bows(1, 3)).toBe(true)
		end)

		it(
			"keeps her company who came to her by itself: forty seconds and seen for three, glad when she comes close",
			function()
				for _, line in { "inklet", "boolet" } do
					local w = world(3)
					local herd = w.herd(line, { 0, 1, 0, 0 }, { from = 0, till = 24 })
					local m = herd.list[1]
					m.x, m.z = 0, -60
					local p = w.player(1, 0, 0)
					p.pool = 0 -- too new for a horse to ask: that one used to be gone at once
					w.live(1)
					t.Server("Wild", "Notice")
						.Begin(m, if line == "inklet" then "sniff" else "creep", p, w.now, 90)
					local met, gone, glad, near
					w.live(150, function()
						local n = m.notice
						if n and n.kind == "stay" and not met then
							met = w.now
							p.x, p.z = m.x + 40, m.z -- she steps back ...
						elseif met and not near and w.now > met + 6 then
							near, p.x, p.z = w.now, m.x + 5, m.z -- ... and comes again
							p.r = math.pi / 2 -- it stands before her
						end
						glad = glad or near and name(m) == "happy"
						if met and not gone and not (n and n.p == p) then
							gone = w.now
						end
					end)
					expect({ line, met ~= nil, glad == true, gone ~= nil }).toEqual({ line, true, true, true })
					expect(gone - met > 38 and gone - met < 92).toBe(true)
				end
			end
		)

		it("does not hear a kitten behind its back, but sees one before its face", function()
			for _, before in { false, true } do
				local w = world(3)
				local herd = w.herd("staticat", { 0, 1, 0, 0 })
				local m = herd.list[1]
				local p = w.player(0, 0, 0)
				local noticed = false
				w.live(40, function()
					local side = if before then -1 else 1
					p.x, p.z = m.x + math.sin(m.r) * 9 * side, m.z + math.cos(m.r) * 9 * side
					noticed = noticed or m.notice ~= nil
				end)
				expect(noticed).toBe(before)
			end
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
		it("lives in a clearing that one sees from the road, not among the reeds", function()
			local Glade = t.Server("Wild", "Glade")
			-- Reeds all over the west, a wall of them in the south, a road from west to east in the north.
			local rows = {}
			for x = -80, 0, 8 do
				for z = -80, 80, 8 do
					table.insert(rows, { x = x, z = z, tall = 9, wide = 3 })
				end
			end
			for x = 0, 80, 6 do
				table.insert(rows, { x = x, z = 40, tall = 9, wide = 3 })
			end
			local find = Glade.new({
				Rows = function()
					return rows
				end,
				Height = function()
					return 5
				end,
				Road = function(_, _, z)
					return if math.abs(z + 45) < 7 then 1 else 0
				end,
			}, function()
				return true
			end)
			local list = find(0, 0, 60, "toon")
			expect(#list > 0).toBe(true)
			local best = list[1]
			expect(best.x > 15 and best.z < 25).toBe(true)
			expect(best.fromZ ~= nil and math.abs(best.fromZ + 45) < 7).toBe(true)
			expect(find(0, 0, 60, "toon")[1].x).toBe(best.x)
		end)

		it("knows how each family would love to be beaten, and each land has all four", function()
			local Loves, Lines = t.Content("Loves"), t.Content("Lines")
			for _, lines in Lines.ByWorld do
				local seen = {}
				for _, line in lines do
					local size = Loves[line.id]
					expect(size ~= nil and size >= 0 and size <= 3).toBe(true)
					expect(seen[size]).toBe(nil)
					seen[size] = true
				end
			end
		end)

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

	describe("a large one somebody leans on", function()
		local function front(m, p)
			local dx, dz = p.x - m.x, p.z - m.z
			return (-math.sin(m.r) * dx - math.cos(m.r) * dz) / math.sqrt(dx * dx + dz * dz)
		end

		-- hour 2: it sleeps; hour 12: it grazes. A kitten behind its back, where nobody hears her.
		local function lean(hour, x)
			local w = world()
			w.hour = hour
			local m = w.herd("budling", { 0, 0, 1 }).list[1]
			local p = w.player(0, 300, 300)
			w.live(2)
			m.r, m.v, m.tx, m.face = 0, 0, nil, nil
			p.x, p.z = m.x, m.z + x -- it looks to -z
			return w, m, p
		end

		it("looks round after a second, asleep or awake, and shows its face", function()
			for _, hour in { 2, 12 } do
				local w, m, p = lean(hour, 11)
				local slept = name(m) == "sleep"
				expect(slept).toBe(hour == 2)
				w.live(0.6)
				expect(m.notice).toBe(nil)
				w.live(4)
				expect(m.notice ~= nil and m.notice.kind == "nudge").toBe(true)
				expect(front(m, p) > 0.9).toBe(true)
				expect(name(m)).toBe("lie")
				if slept then -- and sleeps on, without asking anybody for a fight
					p.z += 80
					w.live(14)
					expect(m.notice).toBe(nil)
					expect(name(m) == "sleep" or name(m) == "lie" or name(m) == "stand").toBe(true)
				end
			end
		end)

		it("but not for who only passes by, nor for one as large as itself", function()
			local w, m, p = lean(2, 30)
			w.live(3)
			expect(m.notice).toBe(nil)
			for _ = 1, 6 do -- half a second at its flank, half a second away
				p.z = m.z + 11
				w.live(0.5)
				p.z = m.z + 40
				w.live(0.5)
			end
			expect(m.notice).toBe(nil)
			p.z, p.size, p.studs = m.z + 11, 2, 26
			w.live(3)
			expect(m.notice).toBe(nil)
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
