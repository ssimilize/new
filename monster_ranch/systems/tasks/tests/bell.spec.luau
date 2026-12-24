-- The bell and the snorer: something in the wrong size that wants the right moment, the third of Plush Hills and of Jelly Lagoon.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Bell, Bubble = t.Shared("Tasks", "Kinds.Bell"), t.Shared("Tasks", "Kinds.Bubble")

	local function start(id: string, off: number, lights: number)
		local w = World.new()
		local p, place = w:Join(lights), w.Tasks:Place(id)
		local turn = place.turn or 0
		w:Go(p, place.x + math.sin(turn) * off, place.z + math.cos(turn) * off)
		w:Size(p, 0)
		w.h:Advance(1)
		return w, p, place
	end

	describe("Each of the first lands", function()
		it(
			"has at least three things in the wrong size that are open: its patch can be made whole",
			function()
				for _, land in { "toon", "plush", "jelly" } do
					local n = 0
					for _, row in Config.PLACES[land] do
						if not row.later and Config.KINDS[row.kind].sew == "wrong" then
							n += 1
						end
					end
					expect({ land, n >= 3 }).toEqual({ land, true })
				end
			end
		)
	end)

	describe("The bell that hangs too high", function()
		it(
			"goes higher when it is pushed as it goes away, and stops when it is pushed as it comes",
			function()
				local swing = { high = 0.3, turn = 0, since = 0, beat = 3 }
				expect(Bell.push(swing, 0, 0.2).high > 0.45).toBe(true)
				expect(Bell.push(swing, 1.5, 0.2).high < 0.15).toBe(true)
				local after = Bell.push(swing, 0.4, 0.2)
				expect(math.abs(Bell.at(after, 0.4) - Bell.at(swing, 0.4)) < 0.001).toBe(true) -- it does not jump
				expect(Bell.turns(swing, 0, 3.1)).toBe(2)
				expect(Bell.kick(0, 1)).toBe(0)
			end
		)

		it("wakes them all with one light", function()
			local w, p = start("high_bell", Bell.PILLOW, 1)
			w:Play(p, "high_bell", 120)
			expect({ w.paid.star, w.paid.sewn }).toEqual({ 100, { "plush wrong1" } })
		end)

		it("does not care for whoever stands there large, or beside the mat", function()
			local w, p, place = start("high_bell", Bell.PILLOW, 3)
			w:Size(p, 2)
			w.h:Advance(60)
			expect(w:State("high_bell").now.woke).toBe(0)
			w:Go(p, place.x, place.z)
			for _ = 1, 20 do
				w:Size(p, 0)
				w.h:Advance(1)
				w:Size(p, 2)
				w.h:Advance(1)
			end
			expect({ w:State("high_bell").now.woke, w.paid.star }).toEqual({ 0, 0 })
		end)
	end)

	describe("The snorer", function()
		it("breathes another way each time, and every bubble is once as wide as it gets", function()
			local seen, n = {}, 0
			for seed = 1, 60 do
				local plan = Bubble.make(seed)
				local words = plan.line
				for k, breath in plan.breaths do
					words ..= (if breath.falter then "f" else "-") .. breath.top
					local from, to = Bubble.full(plan, k, 0)
					expect(to - from > 1).toBe(true)
					expect({ Bubble.at(plan, k, 0, from + 0.1) }).toEqual({ 1, "full" })
					local last = 0
					for step = 0, 40 do
						local wide = Bubble.at(plan, k, 0, from * step / 40.5)
						expect(wide < 0.95 and math.abs(wide - last) < 0.2).toBe(true)
						last = wide
					end
				end
				n += if seen[words] then 0 else 1
				seen[words] = true
			end
			expect(n > 50).toBe(true)
		end)

		it("wakes from the noise with one light", function()
			local w, p = start("snore_path", Bubble.NOSE, 1)
			w:Play(p, "snore_path", 120)
			expect({ w.paid.star, w.paid.sewn }).toEqual({ 100, { "jelly wrong1" } })
		end)

		it("only says pff when it bursts too soon, and sneezes at whoever waits too long", function()
			local w, p = start("snore_path", Bubble.NOSE, 3)
			local function wait(share: number)
				for _ = 1, 80 do
					local now = w:State("snore_path").now
					local from, to = Bubble.full(Bubble.make(now.seed), now.n, now.loud)
					local age = w.h.adapters.Clock.Unix() - now.since
					if age >= from * share and age < to then
						return
					end
					w.h:Advance(0.2)
				end
			end
			wait(0.6)
			w:Size(p, 2)
			w.h:Advance(0.4)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("pff")
			expect(w:State("snore_path").now.loud).toBe(0)
			w:Size(p, 0)
			w.h:Advance(9)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("sneeze")
			expect({ w:State("snore_path").now.loud, w.paid.star }).toEqual({ 0, 0 })
		end)
	end)
end
