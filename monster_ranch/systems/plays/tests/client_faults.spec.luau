-- Faults that a strict reader has found (previews/reports/bugs_new_plays.md); the numbers are those of the report.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PlaysPhone = require("./Phone")

	describe("plays on a phone", function()
		-- A whole match on a phone whose player never touches it. slow = seconds from picture to picture; the server runs as always.
		local function idle(slow: number)
			local g = PlaysPhone(t, {})
			local h, thrown, out = g.w.h, 0, nil
			local key = "u" .. g.p.UserId
			local function live(seconds)
				for _ = 1, math.ceil(seconds / slow) do
					for _ = 1, math.max(1, math.round(slow / 0.1)) do
						h.adapters.advance(slow / math.max(1, math.round(slow / 0.1)))
						h.adapters._step()
					end
					g.c.world:Frame(slow)
				end
			end
			local waited, flew = 0, false
			while g.w.Row().phase ~= "play" and waited < 40 do
				live(0.5)
				waited += 0.5
			end
			local stars = g.w.Bag:Count(g.p, "star")
			waited = 0
			while g.w.Row().phase ~= "feast" and waited < 300 do
				live(0.5)
				waited += 0.5
				local fly = g.w.Row().now and g.w.Row().now.fly
				local flies = fly and fly.key == key or false
				thrown += if flies and not flew then 1 else 0
				flew = flies
				if not out and not g.w.Plays:In(g.p) then
					out = waited
					break
				end
			end
			live(0.5)
			local ribbon = h.kernel.State and nil
			return {
				thrown = thrown,
				out = out,
				stars = g.w.Bag:Count(g.p, "star") - stars,
				ran = (g.w.Plays:_lawn("toon").bodies[key] or {}).ran,
				ribbon = ribbon,
			}
		end
		it("9. whoever never touches the thumb is paid nothing", function()
			local was = idle(1 / 20)
			print("never touched: thrown", was.thrown, "out", was.out, "ran", was.ran, "stars", was.stars)
			expect(was.stars).toBe(0)
		end)
		it("control 11: at twenty pictures a second she is still in after she has been thrown", function()
			local was = idle(1 / 20)
			expect(was.thrown > 0).toBe(true)
			expect(was.out).toBe(nil)
		end)
		it("11. at two pictures a second she is still in after she has been thrown", function()
			local was = idle(0.5)
			print("two pictures a second: thrown", was.thrown, "out", was.out)
			expect(was.thrown > 0).toBe(true)
			expect(was.out).toBe(nil)
		end)
	end)
end
