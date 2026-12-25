-- Faults that a strict reader has found (previews/reports/bugs_new_plays.md); the numbers are those of the report.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PlaysWorld = require("./World")

	describe("plays", function()
		-- She stands on the lawn, the first round runs, somebody else fetches her and begins a round of his own with her.
		local function fetched(on: boolean)
			local w = PlaysWorld(t, {})
			local p = w.Join(0, if on then 20 else 300)
			if on then
				w.Until("play", 40)
				expect(w.Plays:In(p)).toBe("toon")
			end
			expect(w.Mount:Take(p, "night")).toBe(true)
			w.Big:Play(p, 5, "night")
			w.Big:SetSize(p, w.Mount:Lead(p), 1)
			return w, p
		end
		it("1. whoever is fetched from the lawn into another round keeps the lights of that one", function()
			local w, p = fetched(true)
			w.Live(3)
			expect(w.Plays:In(p)).toBe(nil)
			expect(w.Big:Givers(p)).toBe(nil) -- she is still in the other round
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)
		it("1. and the lawn does not make her small in there", function()
			local w, p = fetched(true)
			w.Live(0.5)
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)
		it("control 1: without the lawn both stay as they are", function()
			local w, p = fetched(false)
			w.Live(3)
			expect(w.Big:Givers(p)).toBe(nil)
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)

		it("4. whoever came for the last round is paid the rest of the day in the next match", function()
			local w = PlaysWorld(t, {})
			w.Join(0, 20)
			local late = w.Join(0, 300)
			local rounds, a = t.Shared("Plays", "Games.Hot").ROUNDS, 0
			local function runs() -- in circles, so that nobody can say she only stood there
				if w.Plays:In(late) then
					a += 0.12
					w.Run(late, math.sin(a) * 40, math.cos(a) * 40, 0.1, 20)
				end
			end
			local waited = 0
			while not (w.Row().round == rounds - 1 and w.Row().phase == "rest") and waited < 300 do
				w.Live(0.5)
				waited += 0.5
			end
			w.Go(late, 0, -20)
			w.Until("feast", 90, runs)
			local first = w.Bag:Count(late, "star")
			expect(first > 0 and first < w.Config.PAYS).toBe(true)
			w.Until("play", 60, runs)
			w.Until("feast", 300, runs)
			w.Live(0.2)
			print("last round only", first, "then a whole match", w.Bag:Count(late, "star") - first)
			expect(w.Bag:Count(late, "star") >= w.Config.PAYS - 60).toBe(true)
		end)
	end)
end
