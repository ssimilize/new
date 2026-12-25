-- Faults that a strict reader has found (previews/reports/bugs_new_plays.md); the numbers are those of the report.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PlaysPhone = require("./Phone")

	describe("plays on a phone", function()
		-- slow = seconds from picture to picture; the server runs as always.
		local function phone(slow: number)
			local g = PlaysPhone(t, {})
			local h = g.w.h
			local function live(seconds)
				for _ = 1, math.ceil(seconds / slow) do
					local parts = math.max(1, math.round(slow / 0.1))
					for _ = 1, parts do
						h.adapters.advance(slow / parts)
						h.adapters._step()
					end
					h.kernel.State:FlushAll()
					g.c.world:Frame(slow)
					g.c:Settle()
				end
			end
			local waited = 0
			while g.w.Row().phase ~= "play" and waited < 40 do
				live(0.5)
				waited += 0.5
			end
			return g, live
		end
		it("9. whoever never touches the thumb is paid nothing", function()
			local g, live = phone(1 / 10)
			local stars, waited = g.w.Bag:Count(g.p, "star"), 0
			while g.w.Row().phase ~= "feast" and waited < 300 do
				live(0.5)
				waited += 0.5
			end
			live(0.5)
			expect(g.w.Row().phase).toBe("feast")
			expect(g.w.Bag:Count(g.p, "star") - stars).toBe(0)
			local ribbons = g.w.h:Section(g.p, "Plays").ribbons
			expect(next(ribbons)).toBe(nil)
		end)
		for _, slow in { 1 / 20, 0.5 } do
			it(
				string.format(
					"11. at %d pictures a second she is still in after she has been thrown",
					1 / slow
				),
				function()
					local g, live = phone(slow)
					live(4)
					local play = g.w.Plays:_lawn("toon").play
					local now = g.w.h.kernel.Clock.Unix()
					play:_hold("u" .. g.p.UserId, now) -- at this moment: a second later somebody else may have taken it from her
					play:_sneeze(now)
					local function away() -- where she is on her own phone; w.At only knows where the spec has put her
						local at = g.Mount:Place().Position
						return math.sqrt((at.X - g.w.at.x) ^ 2 + (at.Z - g.w.at.z) ^ 2)
					end
					local far, out = 0, false
					for _ = 1, 24 do
						live(0.5)
						far = math.max(far, away())
						out = out or not g.w.Plays:In(g.p)
					end
					print("  thrown as far as", far, "and now at", away())
					expect(far > g.w.Config.EDGE).toBe(true)
					expect(out).toBe(false)
					expect(away() < g.w.Config.EDGE).toBe(true)
				end
			)
		end
	end)
end
