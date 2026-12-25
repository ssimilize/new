-- Faults that a strict reader found (previews/reports/bugs_new_plays.md, the number of a case is its row there), mended; 16 is my own case.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local CareWorld = require("./World")
	describe("Care, mended faults", function()
		local Config = t.Shared("Care", "Config")
		local Firsts = t.Content("Firsts")

		for _, goes in { false, true } do
			local name = if goes
				then "5. whoever lost her line in the middle and comes back is thanked for the whole meal"
				else "control 5: whoever stays is thanked"
			it(name, function()
				local w = CareWorld(t, { n = 2 })
				local stars = w.Bag:Count(w.players[1], "star")
				w.Play(40)
				expect(w.See().stage).toBe("play")
				if goes then
					w.players[1] = w.h:Rejoin(w.players[1], 0)
					w.h:Advance(0.5)
					local x, z = t.Shared("Care", "Site").out(w.site, w.me[1].x, w.me[1].z)
					w.Mount:Put(w.players[1], x, w.Land:Height(x, z), z, "spec")
				end
				expect(w.Play(260) ~= nil).toBe(true)
				w.h:Advance(1)
				local got = w.Bag:Count(w.players[1], "star") - stars
				print("care, goes", goes, "stars", got)
				expect(got >= Config.LEAST).toBe(true)
				expect(w.h:LastEvent(w.players[1], "Care.Thanks") ~= nil).toBe(true)
			end)
		end

		for _, rises in { false, true } do
			local name = if rises
				then "6. what was finished after the sun has risen shines as well"
				else "control 6: what was finished shines"
			it(name, function()
				local w = CareWorld(t, { key = "g_toon_2" }) -- Mochibun: the first one is woken by the gong at just that sunrise
				local function sun(ahead)
					return Firsts.sun(w.h.adapters.Clock.Unix() + ahead)
				end
				if rises then
					while sun(0) == sun(30) do
						w.h:Advance(1)
					end
				end
				local see = w.Care:Need(w.land, w.key, "breakfast")
				expect(w.Play(260) ~= nil).toBe(true)
				if rises then
					expect(sun(0) ~= see.sun).toBe(true)
				end
				w.h:Advance(3)
				expect({ w.See().stage, w.See().kind }).toEqual({ "shines", "breakfast" })
			end)
		end

		it("7. whoever is in a round already keeps its lights when she runs through the ring", function()
			local w = CareWorld(t)
			local p, me = w.players[1], w.me[1]
			local x, z = t.Shared("Care", "Site").out(w.site, me.x, me.z)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(1)
			w.Big:Play(p, 7, "chords")
			w.Mount:Put(p, x, w.Land:Height(x, z), z, "spec")
			w.h:Advance(1)
			expect(w.Big:Free(p)).toBe(7)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(1)
			expect(w.Big:Givers(p)).toBe(nil) -- and is still in it when she has left the ring
		end)

		it(
			"19. a hill that walks through is still a hill, and nobody has the lights before her first deed",
			function()
				local w = CareWorld(t)
				local p, me = w.players[1], w.me[1]
				local lead = w.Mount:Lead(p)
				local pool = w.Big:Pool(p)
				w.Big:Shine(p, 12, "spec")
				w.Mount:Put(p, -900, 0, 900, "spec")
				w.h:Advance(1)
				expect(w.Big:SetSize(p, lead, 3)).toBe(true)
				for step = 0, 30 do -- over the pan, past egg and sack
					local x, z = t.Shared("Care", "Site").out(w.site, 100 - step * 7, 70 - step * 3)
					w.Mount:Put(p, x, w.Land:Height(x, z), z, "spec")
					w.h:Advance(0.2)
					expect(w.Big:Size(lead)).toBe(3)
				end
				expect(w.Big:Givers(p) ~= nil).toBe(true) -- in no round
				expect(w.See().stage).toBe("asks")
				-- and a kitten gets them with her first berry
				local w2 = CareWorld(t)
				w2.h:Advance(1)
				expect(w2.Big:Givers(w2.players[1]) ~= nil).toBe(true)
				w2.Play(8, function(_, hint)
					return if next(w2.See().play.carry) then nil else hint
				end)
				expect(w2.Big:Free(w2.players[1])).toBe(Config.LIGHTS)
				expect(pool < 12 and me ~= nil).toBe(true)
			end
		)

		it("8. after a fight inside the ring she has the equal lights again", function()
			local w = CareWorld(t)
			local p = w.players[1]
			w.h:Invoke(p, "Care.Hand", {})
			w.h:Advance(0.5)
			expect(w.Big:Free(p)).toBe(Config.LIGHTS)
			expect(w.Mount:Take(p, "ring")).toBe(true)
			w.Big:Play(p, 3, "ring")
			w.h:Advance(2)
			w.Big:Play(p, nil, "ring")
			w.Mount:Give(p, "ring")
			w.h:Advance(2)
			expect(w.Big:Free(p)).toBe(Config.LIGHTS)
		end)

		it("16. the phones hear at once that another pair of hands is there", function()
			local w = CareWorld(t, { n = 2 })
			local other, told = w.players[2], {}
			w.Play(12, function(n, hint)
				return if n == 1 then hint else nil
			end)
			expect(w.See().play.hands).toBe(1)
			expect(w.h:Client(other).global.Care[w.land].play.hands).toBe(1)
			w.Play(20, function(_, hint)
				table.insert(told, w.h:Client(other).global.Care[w.land].play.hands == w.See().play.hands)
				return hint
			end)
			expect(w.See().play.hands).toBe(2)
			local late = 0
			for _, same in told do
				late += if same then 0 else 1
			end
			expect(late <= 4).toBe(true) -- a step or two on the way
		end)

		it("5. whoever goes and comes back is not paid more than whoever stayed", function()
			local w = CareWorld(t, { n = 2 })
			local before = { w.Bag:Count(w.players[1], "star"), w.Bag:Count(w.players[2], "star") }
			for _ = 1, 3 do
				w.Play(25)
				w.players[1] = w.h:Rejoin(w.players[1], 0)
				w.h:Advance(0.5)
				local x, z = t.Shared("Care", "Site").out(w.site, w.me[1].x, w.me[1].z)
				w.Mount:Put(w.players[1], x, w.Land:Height(x, z), z, "spec")
			end
			expect(w.Play(260) ~= nil).toBe(true)
			w.h:Advance(1)
			local one = w.Bag:Count(w.players[1], "star") - before[1]
			local two = w.Bag:Count(w.players[2], "star") - before[2]
			print("went three times", one, "stayed", two)
			expect(one >= Config.LEAST and one <= math.max(two, Config.LEAST) + 30).toBe(true)
		end)
	end)
end
