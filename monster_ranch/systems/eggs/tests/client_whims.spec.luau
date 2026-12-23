-- Eggs, the phone: what a waiting shell comes up with, coats that run over a newborn, lights over other ranches.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Coats = t.Content("Coats")
	local nest = require("./Nest")(t)
	local start, draw, land, till = nest.start, nest.draw, nest.land, nest.till

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end
	local function until_(w, seconds: number, check: () -> any): boolean
		for _ = 1, seconds * 20 do
			if check() then
				return true
			end
			w.c:Advance(0.05)
		end
		return false
	end

	describe("Eggs client, whims", function()
		it("each whim begins, ends, and the egg sits in the straw again", function()
			local w = start({ lines = { "bubblin" } })
			local hatch = w.Eggs.Show()
			for _, which in { "sneeze", "roll", "hum", "dream" } do
				hatch.Whim = which
				land(w)(draw(w, { new = true }))
				expect({ which, until_(w, 6, function()
					return hatch.Now and hatch.Now.whim
				end) }).toEqual({ which, true })
				local show = hatch.Now
				expect(until_(w, 7, function()
					return not show.whim
				end)).toBe(true)
				if show.egg then
					expect((show.egg.Host.Position - show.seat.Position).Magnitude < 1.5).toBe(true)
				end
				hatch.Whim = nil
				show.whims = 0
				till(w, nil)
				fine(w)
			end
		end)

		it("a tap ends it at once, in the middle of the grass too", function()
			local w = start({ lines = { "bubblin" } })
			local hatch = w.Eggs.Show()
			hatch.Whim = "roll"
			land(w)(draw(w, { new = true }))
			until_(w, 6, function()
				return hatch.Now and hatch.Now.whim
			end)
			w.c:Advance(0.8)
			local show = hatch.Now
			expect((show.egg.Host.Position - show.seat.Position).Magnitude > 2).toBe(true)
			hatch:_tap(show)
			expect(show.whim).toBe(nil)
			expect(show.level).toBe(1)
			w.c:Advance(0.1)
			expect((show.egg.Host.Position - show.seat.Position).Magnitude < 1.5).toBe(true)
			hatch.Whim = "dream"
			till(w, nil)
			expect(w.c.playerGui:FindFirstChild("Dream_star", true)).toBe(nil)
			fine(w)
		end)

		it("a coat runs over her, and then she wears it, whoever hurries", function()
			local w = start({})
			for index, hurry in { false, true } do
				local coat = Coats.List[index].id
				land(w, true)(draw(w, { new = true, coat = coat }))
				till(w, "love")
				local show = w.Eggs.Show().Now
				local body = w.c.kernel:Get("Pets"):Body(show.shell.line)
				expect(body.coat).toBe(nil)
				if hurry then
					w.Eggs.Show():_finish(show)
				else
					w.c:Advance(4.2)
				end
				expect(body.coat.id).toBe(coat)
				till(w, nil)
				expect(w.c.world.workspace:FindFirstChild("CoatRun")).toBe(nil)
				fine(w)
			end
		end)

		it("somebody rare next door: one light, nothing for what was there before", function()
			local w = start({})
			local lights = w.Eggs.Lights()
			local function plot(user: number, pets: any)
				return { user = user, name = "Mia", pets = pets }
			end
			local function count(): number
				return #lights._list
			end
			lights:_read({ p2 = plot(2, { dawnling = { twins = 0 } }) })
			expect(count()).toBe(0)
			-- A common one is no news for the others.
			lights:_read({ p2 = plot(2, { dawnling = { twins = 0 }, bubblin = { twins = 0 } }) })
			expect(count()).toBe(0)
			lights:_read({ p2 = plot(2, { dawnling = { twins = 1 }, bubblin = { twins = 0 } }) })
			expect(count()).toBe(1)
			-- Another player on that plot, and the own plot.
			lights:_read({ p2 = plot(3, { brassling = { twins = 0 } }), p1 = plot(1, {}) })
			lights:_read({
				p2 = plot(3, { brassling = { twins = 0 } }),
				p1 = plot(1, { brassling = { twins = 0 } }),
			})
			expect(count()).toBe(1)
			w.c:Advance(6)
			expect(w.c.world.workspace:FindFirstChild("HatchLight") ~= nil).toBe(true)
			w.c:Advance(12)
			expect(w.c.world.workspace:FindFirstChild("HatchLight")).toBe(nil)
			expect(count()).toBe(0)
			fine(w)
		end)
	end)
end
