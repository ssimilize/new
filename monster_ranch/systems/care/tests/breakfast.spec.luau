-- Breakfast from the first berry to the last bite, by rules alone: how long, how many, and what a missed beat costs.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local B, Rng = t.Shared("Care", "Breakfast"), t.Rng or t.Package("Rng")
	local Bots = require("./Bots")

	local function run(n, more)
		local o = more or {}
		o.n, o.rng = n, Rng.new(7)
		return Bots.play(B, o)
	end

	describe("Breakfast", function()
		it("ends, alone or with twenty, in the time one gives it", function()
			for _, row in { { 1, 60, 420 }, { 2, 50, 300 }, { 6, 40, 240 }, { 20, 40, 240 } } do
				local out = run(row[1])
				expect({ row[1], out.seconds ~= nil }).toEqual({ row[1], true })
				expect(out.seconds > row[2] and out.seconds < row[3]).toBe(true)
				expect(out.facts.fly).toBe(2)
			end
		end)

		it("a hill in the berries squashes them, a kitten cannot move the egg", function()
			local rng = Rng.new(1)
			local play = B.new(rng)
			play.carry.u1 = true
			local me = { user = 1, x = 60, z = 60, up = 0, size = 2, was = 0, moved = 0 }
			expect(B.step(play, 5, 0.1, { me }, rng)[1].what).toBe("squash")
			expect(play.carry.u1).toBeNil()
			me.size, me.was, me.x, me.z, me.moved = 0, 0, B.EGG.x + 4, B.EGG.z, 1
			expect(B.step(play, 6, 0.1, { me }, rng)[1].what).toBe("heavy")
			expect(play.egg.vx).toBe(0)
		end)

		it("a beat missed lets it fly too soon; after two of them one house is enough", function()
			local flops = 0
			local out = run(1, {
				does = function(_, hint, me, now)
					if hint and hint.beat and flops < 2 and me.play and now % 5 < 2.4 then
						return nil
					end
					return hint
				end,
				tell = function(fact)
					flops += if fact.what == "flop" then 1 else 0
				end,
			})
			expect(out.seconds ~= nil).toBe(true)
			local play = B.new(Rng.new(1))
			play.hands, play.flops = 8, 2
			expect(B.need(play)).toBe(1)
			play.flops = 0
			expect(B.need(play)).toBe(4)
		end)

		it("nobody does it by standing there", function()
			local out = run(3, {
				most = 60,
				does = function()
					return nil
				end,
			})
			expect(out.seconds).toBeNil()
			expect(next(out.facts)).toBeNil()
		end)

		it("counts every landing of somebody who jumps without a pause", function()
			local Hops = t.Shared("Care", "Hops")
			for size, speed in { [0] = 40, [1] = 62, [2] = 80, [3] = 140 } do
				local air = 2 * speed / 140
				for phase = 0, 9 do
					local mem, came, up, jumps = {}, 0, 0, 20
					for step = 0, math.ceil((jumps * air + 1) / 0.1) do
						local at = step * 0.1 + phase * 0.02
						if step % 2 == 0 then -- a phone says it five times a second
							local jump = at % air
							up = if at < jumps * air then speed * jump - 70 * jump * jump else 0
						end
						came += if Hops.landed(mem, "u1", up) then 1 else 0
					end
					expect({ size, phase, math.abs(came - jumps) <= 1 }).toEqual({ size, phase, true })
				end
			end
		end)
	end)
end
