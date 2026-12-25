-- What comes out of the copier: paper you, three of a kind, the mirror, a home in a glass ball.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Copier: the rules", function()
		local Rules = t.Shared("Work", "Copier")
		local Config = t.Shared("Work", "Config")

		it("stands those who look in a ring about the paper one", function()
			for _, spot in Rules.round(10, 20, 4, 5) do
				expect(math.sqrt((spot.x - 10) ^ 2 + (spot.z - 20) ^ 2)).toBeCloseTo(5)
			end
		end)

		it("makes her own team the other side, a rival that fights as she does, three at most", function()
			local team = {
				{ line = "budling", stuff = "ink" },
				{ line = "cometkit", stuff = "ink", coat = "frost" },
				{ line = "mudpuff", stuff = "ink" },
				{ line = "budling", stuff = "ink" },
			}
			local foe = Rules.foe(team, 2, { 1 })
			expect(foe.kind).toBe("rival")
			expect(foe.line).toBe("budling")
			expect(foe.size).toBe(2)
			expect(#foe.team).toBe(3)
			expect(foe.team[2].coat).toBe("frost")
			expect(foe.habit[1]).toBe(1)
			expect(Rules.foe({}, 0)).toBe(nil)
		end)

		it("is open: all twelve places can be built", function()
			local n = 0
			for _, row in Config.List do
				n += if Config.OPEN[row.id] then 1 else 0
			end
			expect(n).toBe(12)
		end)
	end)

	describe("Copier: the server", function()
		local Config = t.Shared("Work", "Config")

		it("has a recipe for each of its four works", function()
			local byName = World.new(t):recipes()
			for _, work in { "paper", "triple", "mirror", "globe" } do
				expect(byName["toon/made_" .. work] ~= nil).toBe(true)
			end
		end)

		it(
			"calls the wild ones near to the paper one, one at a time, and keeps it when nobody is there",
			function()
				local w = World.new(t)
				local p = w:join("copier")
				local h = w.h
				local line = h:Section(p, "Work").line
				line.paper = 2
				w:away()
				expect(w:use("paper").err).toBe("Nobody is here to look.")
				expect(line.paper).toBe(2)
				w.wild = { { key = "w_1" }, { key = "w_2" }, { key = "w_3", held = "ring" } }
				expect(w:use("paper").data.n).toBe(2)
				expect(#w.told).toBe(2)
				expect(w.told[1][2]).toBe("wow")
				expect(w:seen("papers") ~= nil).toBe(true)
				expect(w:use("paper").err).toBe("It stands already.")
				h:Advance(Config.COPIER.paper.seconds + 2)
				expect(w:seen("papers")).toBe(nil)
				expect(line.paper).toBe(1)
			end
		)

		it(
			"gives a brick for each of three of a kind, from the washing line, and none into a full bag",
			function()
				local w = World.new(t)
				local p = w:join("copier")
				local h = w.h
				local Bag = h:System("Bag")
				local line = h:Section(p, "Work").line
				line.triple = 3
				w:away()
				expect(w:use("triple").err).toBe("It is too far away.")
				w:atLine()
				for _ = 1, 3 do
					expect(w:use("triple").ok).toBe(true)
				end
				expect(Bag:Count(p, "thing", "home_brick")).toBe(3)
				expect(w:use("triple").ok).toBe(false)
				line.triple = 1
				Bag:Add(p, "thing", "home_brick", Bag:Room(p, "thing"), "test")
				expect(w:use("triple").err).toBe("Your bag is full.")
				expect(line.triple).toBe(1)
			end
		)

		it("lets her own team out of the mirror for one fight a game day", function()
			local w = World.new(t)
			w:join("copier")
			local h = w.h
			w:made(2)
			w:away()
			expect(w:use("mirror").err).toBe("It is too far away.")
			w:beside("made_mirror", 6)
			expect(w:use("mirror").ok).toBe(true)
			local foe = w.fights[1].foe
			expect(foe.kind).toBe("rival")
			expect(#foe.team).toBe(2)
			expect(foe.line).toBe("budling")
			expect(foe.habit[2]).toBe(2)
			expect(w:use("mirror").err).toBe("It is tired of looking. Come back tomorrow.")
			h:Advance(Config.COPIER.mirror.seconds + 2)
			expect(w:use("mirror").ok).toBe(true)
		end)

		it("snows and shows a friend the way when the globe is shaken, not when nobody is there", function()
			local w = World.new(t)
			local p = w:join("copier")
			local h = w.h
			w:made(3)
			w:beside("made_globe", 8)
			expect(w:use("globe").err).toBe("No friend is here to see it.")
			local other = h:Join()
			h:Advance(1.1)
			w.friendly = true
			expect(w:use("globe").data.n).toBe(1)
			expect(h:LastEvent(other, "Work.Shaken").payload.user).toBe(p.UserId)
			expect(w:seen("snows") ~= nil).toBe(true)
			expect(w:use("globe").err).toBe("The snow has to settle first.")
			h:Advance(Config.COPIER.globe.snow + 2)
			expect(w:seen("snows")).toBe(nil)
		end)
	end)

	describe("Copier: on her screen", function()
		it("offers three of a kind at the washing line, and a brick is in her bag", function()
			local w = World.new(t)
			local p = w:join("copier")
			local h = w.h
			h:Section(p, "Work").line.triple = 1
			h:System("Work"):_night(p, 1)
			local Config = t.Shared("Work", "Config")
			local c, state = w:client()
			w:walk(c, Config.LINE.x, Config.LINE.z)
			local offer = state.offers["work.copier"]
			expect(offer ~= nil and offer.icon).toBe("home")
			offer.fn()
			c:Advance(2, 1 / 30)
			expect(h:System("Bag"):Count(p, "thing", "home_brick")).toBe(1)
			expect(state.offers["work.copier"]).toBe(nil)
		end)
	end)
end
