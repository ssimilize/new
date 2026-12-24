-- Bedtime: only while it breathes in, only with a calm back, and always possible.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Bedtime")
	local ID = "snore"

	describe("Bedtime", function()
		it("brings somebody home, whoever sleeps there, with three lights", function()
			for _ = 1, 3 do
				local w = World.new()
				local p, place = w:Join(3), w.Tasks:Place(ID)
				w:Go(p, place.x + 20, place.z)
				w:Size(p, 0)
				w:Play(p, ID, 60)
				expect(w:State(ID).now.at).toBe("home")
				expect(w.paid.star).toBe(100)
			end
		end)

		it("does not let itself be slid while it breathes out", function()
			local w = World.new()
			local p = w:Join(3)
			local now, place = w:State(ID).now, w.Tasks:Place(ID)
			local plan = Plan.make(now.seed, place)
			local yes, no = 0, 0
			for _ = 1, 60 do
				if Plan.may(plan, w.h.adapters.Clock.Unix()) then
					yes += 1
				else
					no += 1
					expect((w.Big:May(p, now.key, 0))).toBe(false)
				end
				w.h:Advance(0.17)
			end
			expect(yes > 10 and no > 10).toBe(true)
		end)

		it("falls off a back that pops, and may be taken up again", function()
			local w = World.new()
			local p, place = w:Join(8), w.Tasks:Place(ID)
			w:Go(p, place.x + 20, place.z)
			for _ = 1, 200 do
				local hint = w.Tasks:Hint(p, ID)
				if hint.key then
					w.Big:SetSize(p, hint.key, 0)
				elseif w.Big:Size(w:State(ID).now.key) == 0 then
					w:Go(p, place.x, place.z)
				end
				w.h:Advance(0.2)
				if w:State(ID).now.at == "back" then
					break
				end
			end
			expect(w:State(ID).now.at).toBe("back")
			w:Size(p, 1)
			w.h:Advance(0.4)
			expect(w:State(ID).now.at).toBe("road")
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("stir")
			w.h:Advance(2)
			expect(w:State(ID).now.at).toBe("back")
		end)
	end)
end
