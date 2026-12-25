-- Nothing that calls ends or moves while she is on her way to it (the first long play in Studio, previews/reports/studio_night_1.md, row "all").
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function boot()
		local w: any = { at = {}, spot = { x = 200, z = 200 } }
		w.h = t.TestKernel.new({
			systems = { "caps" },
			startTime = 1_800_000_100,
			stubs = {
				Mount = {
					Where = function(_, player)
						return w.at[player]
					end,
					Near = function(_, player, x, z, reach)
						local at = w.at[player]
						return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
					end,
				},
				Story = {
					Did = function()
						return true
					end,
					Hearts = function()
						return 0
					end,
				},
			},
		})
		w.Caps = w.h:System("Caps")
		w.Caps:Register("stalk", function()
			return w.spot
		end)
		-- She has done the first two rows; the cap of the third hangs over a stalk at 200, 200.
		function w.Join(user, x, z)
			local p = w.h:Join(user)
			w.at[p] = { x = x, y = 0, z = z }
			for _, kind in { "race", "herd" } do
				w.h.kernel.Bus:Publish("Tasks.Done", p, { kind = kind })
			end
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("stalk")
			return p
		end
		-- So many seconds toward x, z, `speed` studs in each.
		function w.Walk(p, x, z, seconds, speed)
			for _ = 1, seconds do
				local at = w.at[p]
				local dx, dz = x - at.x, z - at.z
				local far = math.sqrt(dx * dx + dz * dz)
				local go = math.min(speed, far)
				if far > 0.01 then
					w.at[p] = { x = at.x + dx / far * go, y = 0, z = at.z + dz / far * go }
				end
				w.h:Advance(1)
			end
		end
		return w
	end

	describe("Caps, on her way to it", function()
		it(
			"she walks 600 studs, what it hangs over ends half way: it still stands and counts when she is there",
			function()
				local w = boot()
				local p = w.Join(1, 200, -400)
				w.Walk(p, 200, 200, 25, 12)
				expect(w.at[p].z).toBe(-100)
				w.spot = nil
				for _ = 1, 21 do
					w.Walk(p, 200, 200, 1, 12)
					local up = w.Caps:Up(p)
					expect(up == nil or up.id ~= "stalk" or up.x == 200 and up.z == 200).toBe(true)
				end
				w.Walk(p, 200, 200, 3, 12)
				expect(w.h:Section(p, "Caps").been.stalk).toBe(true)
			end
		)

		it("slowly: 40 seconds after it has ended she comes, and it counts", function()
			local w = boot()
			local p = w.Join(1, 200, -400)
			w.Walk(p, 200, 200, 37, 8)
			w.spot = nil
			w.Walk(p, 200, 200, 32, 8)
			expect(w.Caps:Up(p).id).toBe("stalk")
			w.Walk(p, 200, 200, 8, 8)
			expect(w.h:Section(p, "Caps").been.stalk).toBe(true)
		end)

		it(
			"another one of its kind far away does not take the cap along while she runs to this one",
			function()
				local w = boot()
				local p = w.Join(1, 200, -400)
				w.Walk(p, 200, 200, 25, 12)
				w.spot = { x = -300, z = 250 }
				w.Walk(p, 200, 200, 12, 12)
				expect(w.Caps:Up(p).x).toBe(200)
				w.Walk(p, 200, 200, 12, 12)
				expect(w.h:Section(p, "Caps").been.stalk).toBe(true)
			end
		)

		it("whoever stands, or walks somewhere else, holds nothing", function()
			local w = boot()
			local p = w.Join(1, 200, -400)
			w.spot = nil
			w.Walk(p, 700, -400, 40, 12)
			expect(w.Caps:Up(p) == nil or w.Caps:Up(p).id ~= "stalk").toBe(true)
			expect(w.h:Section(p, "Caps").been.stalk).toBe(nil)
		end)
	end)

	describe("Caps:Coming, for everybody whose sign ends", function()
		it("is true for ninety seconds once, however long she needs; another one needs another id", function()
			local w = boot()
			local p = w.Join(1, 0, -900)
			local held = 0
			w.Walk(p, 0, 300, 10, 6)
			for _ = 1, 120 do
				held += if w.Caps:Coming("lawn 1", 0, 300) then 1 else 0
				w.Walk(p, 0, 300, 1, 6)
			end
			expect(held).toBe(90)
			expect(w.Caps:Coming("lawn 2", 0, 300)).toBe(true)
		end)

		it(
			"within 45 degrees and nearer than ten seconds ago; or there; not when she was put there",
			function()
				local w = boot()
				local p = w.Join(1, 0, 0)
				w.Walk(p, 0, 1000, 12, 12)
				local function ask(x, z)
					return w.Caps:Coming(x .. " " .. z, x, z)
				end
				expect(ask(0, 600)).toBe(true)
				expect(ask(300, 600)).toBe(true) -- 33 degrees
				expect(ask(500, 300)).toBe(false) -- beside her way
				expect(ask(0, -300)).toBe(false) -- behind her
				expect(ask(0, 2000)).toBe(false) -- nobody walks so far to a sign
				w.Walk(p, w.at[p].x, w.at[p].z, 12, 0)
				expect(ask(0, 601)).toBe(false) -- she stands and looks
				expect(ask(0, 180)).toBe(true) -- she is there
				w.at[p] = { x = 0, y = 0, z = 400 }
				w.h:Advance(1)
				expect(ask(0, 602)).toBe(false) -- somebody has put her there
				w.h:Leave(p)
				expect(ask(0, 401)).toBe(false)
			end
		)
	end)
end
