-- A cord in the mouth: how far it comes is a question of size.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Pull = t.Shared("Plush", "Config"), t.Shared("Plush", "Pull")
	local Print = t.Shared("Plush", "Print")
	local DT = 0.1

	-- Whoever walks away from the hook as far as the leash lets her.
	local function walk(state, who, force, seconds)
		local seen = {}
		for _ = 1, math.ceil(seconds / DT) do
			local x, z, far = Pull.leash(state)
			local dir = state.row.dir or { 0, 1 }
			if state.holders[who] then
				Pull.put(state, who, force, x + dir[1] * far, z + dir[2] * far)
			end
			for _, news in Pull.step(state, DT) do
				table.insert(seen, news.what)
			end
		end
		return seen
	end
	local function full(id, size)
		local state = Pull.new(Config.ById[id])
		local force = Config.FORCE[size + 1]
		if not Pull.grab(state, "me", force, state.row.x, state.row.z) then
			return 0, state
		end
		walk(state, "me", force, 4)
		return state.out, state
	end

	describe("Pull", function()
		it("has something to pull for every size in at least three places", function()
			for size = 0, 3 do
				local n = 0
				for _, row in Config.Cords do
					n += if full(row.id, size) >= 0.99 then 1 else 0
				end
				expect(n >= 3).toBe(true)
			end
		end)

		it(
			"opens the zip one yard for a house, all the way for a hill, and for a horse it only twitches",
			function()
				expect(full("zip", 1) < 0.08).toBe(true)
				expect(math.abs(full("zip", 2) - 0.08) < 0.001).toBe(true)
				expect(full("zip", 3) >= 0.99).toBe(true)
			end
		)

		it("goes no further for whoever stands beside the hook, or walks the wrong way", function()
			local state = Pull.new(Config.ById.zip)
			Pull.grab(state, "me", 8, state.row.x, state.row.z)
			for _, dx in { 0, 8, 60 } do
				Pull.put(state, "me", 8, state.row.x + dx, state.row.z) -- the zip runs west
				Pull.step(state, 1)
			end
			expect(state.out).toBe(0)
		end)

		it(
			"counts from the mouth: a hill pulls at the end of a leash that is as much longer as it is wide",
			function()
				local state, wide = Pull.new(Config.ById.lace), Config.WIDE[4]
				local x, z, far = Pull.leash(state, wide)
				Pull.grab(state, "me", 8, x, z + far - wide, wide)
				Pull.step(state, DT)
				expect(state.out < 0.02).toBe(true) -- it stands on the slack
				for _ = 1, 40 do
					x, z, far = Pull.leash(state, wide)
					Pull.put(state, "me", 8, x, z + far, wide)
					Pull.step(state, DT)
				end
				expect(state.out >= 0.99).toBe(true)
			end
		)

		it("adds up friends: ten bodies' worth for the sock, which no single one has", function()
			for size = 0, 3 do
				expect(full("sock", size) < 0.1).toBe(true)
			end
			local state = Pull.new(Config.ById.sock)
			for i, force in { 8, 1, 1 } do
				Pull.grab(state, i, force, 0, 0)
			end
			for _ = 1, 40 do
				local x, z, far = Pull.leash(state)
				for i, force in { 8, 1, 1 } do
					local a = (i - 2) * 0.4
					Pull.put(state, i, force, x + far * math.sin(a), z + far * math.cos(a))
				end
				Pull.step(state, DT)
			end
			expect(state.out >= 0.99).toBe(true)
		end)

		it("slips out of a mouth that is too strong for it, also of two together", function()
			local state = Pull.new(Config.ById.print_1)
			expect(Pull.grab(state, "me", 1, 0, 0)).toBe(false)
			for i = 1, 5 do
				expect(Pull.grab(state, i, 0.2, state.row.x, state.row.z + 40)).toBe(true)
			end
			local slips = 0
			for _, news in Pull.step(state, DT) do
				slips += if news.what == "slip" then 1 else 0
			end
			expect(slips).toBe(5)
			expect(next(state.holders)).toBe(nil)
		end)

		it("says once that it is all the way out, and snaps home when let go", function()
			local state = Pull.new(Config.ById.line_spools)
			Pull.grab(state, "me", 1, 0, 0)
			local seen = walk(state, "me", 1, 5)
			expect(#seen).toBe(1)
			expect(seen[1]).toBe("full")
			Pull.let(state, "me")
			expect(walk(state, "me", 0, 1)[1]).toBe("home")
			expect(state.out).toBe(0)
		end)

		it("lets the zip creep back as slowly as the mouse can", function()
			local _, state = full("zip", 3)
			Pull.let(state, "me")
			walk(state, "me", 0, 30)
			expect(state.out > 0.45 and state.out < 0.55).toBe(true)
		end)

		it("never lets anybody further than the leash, whatever she weighs", function()
			for _, row in Config.Cords do
				local state = Pull.new(row)
				for _ = 1, 100 do
					Pull.step(state, DT)
					local _, _, far = Pull.leash(state)
					expect(far <= Config.REST + row.give + Config.TAUT + Config.SLACK).toBe(true)
				end
			end
		end)

		it(
			"shoots off whoever turns small, further the more he had stretched and the smaller he is",
			function()
				local row = Config.ById.lace
				local up0, along0 = Pull.fling(row, 1, 8, 0.2, 0)
				local up1 = Pull.fling(row, 1, 8, 1, 1)
				local half = Pull.fling(row, 0.5, 8, 0.2, 0)
				expect(up0 > up1 and up0 > half and along0 > 60).toBe(true)
				expect(Pull.fling(row, 1, 0.2, 8, 3)).toBe(nil) -- growing
				expect(Pull.fling(row, 0.1, 8, 0.2, 0)).toBe(nil) -- it was not taut
				expect(Pull.fling(Config.ById.zip, 1, 8, 0.2, 0)).toBe(nil) -- a zip does not spring
				for _, one in Config.Cords do
					for from = 1, 3 do
						local up = Pull.fling(one, 1, Config.FORCE[from + 1], 0.2, 0)
						expect(up == nil or up <= Config.FLING.most).toBe(true)
					end
				end
			end
		)
	end)

	describe("Print", function()
		local P = {}
		for i, id in Print.CORDS do
			P[i] = Config.ById[id]
		end
		it("asks for kitten, horse and house, one each, and no other size will do", function()
			for i, row in P do
				for size = 0, 3 do
					expect(full(row.id, size) >= 0.99).toBe(size == i - 1)
				end
			end
		end)

		it("closes when friends of the right size stand beside the other two", function()
			local bodies = {
				{ key = "a", size = 1, x = P[2].x + 6, z = P[2].z },
				{ key = "b", size = 2, x = P[3].x, z = P[3].z - 9 },
				{ key = "c", size = 1, x = P[3].x, z = P[3].z },
			}
			local found = Print.helpers(bodies, { print_1 = true })
			expect(found.print_1).toBe(nil)
			expect(found.print_2.key).toBe("a")
			expect(found.print_3.key).toBe("b")
			local states = {}
			for i, id in Print.CORDS do
				states[id] = Pull.new(P[i])
				Pull.grab(states[id], "x", Config.FORCE[i], 0, 0)
				expect(Print.shut(states)).toBe(false)
				walk(states[id], "x", Config.FORCE[i], 3)
			end
			expect(Print.shut(states)).toBe(true)
		end)

		it("does not take one body for two cords, nor one from far away", function()
			local found = Print.helpers({ { key = "a", size = 1, x = P[2].x + 40, z = P[2].z } }, {})
			expect(next(found)).toBe(nil)
		end)
	end)
end
