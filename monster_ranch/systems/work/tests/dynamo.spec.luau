-- What comes out of the dynamo: the glow-worm, the string of lamps, the thunder ball, the big wheel.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Dynamo: the rules", function()
		local Rules = t.Shared("Work", "Dynamo")
		local Config = t.Shared("Work", "Config")

		it("strings twelve lamps round the yard, three a side, inside the fence", function()
			local list = Rules.string(Config.DYNAMO.lamps.half)
			local Home = t.Shared("Home", "Config")
			expect(#list).toBe(12)
			for _, at in list do
				expect(math.max(math.abs(at.x), math.abs(at.z))).toBeCloseTo(Config.DYNAMO.lamps.half)
				expect(math.abs(at.x) <= Home.FENCE and math.abs(at.z) <= Home.FENCE).toBe(true)
			end
		end)

		it("takes a cabin once round: out, to the top, back and down", function()
			local x, y = Rules.cabin(0.25, 10)
			expect(x).toBeCloseTo(10)
			expect(y).toBeCloseTo(10)
			x, y = Rules.cabin(0.5, 10)
			expect(x).toBeCloseTo(0)
			expect(y).toBeCloseTo(20)
			x, y = Rules.cabin(1, 10)
			expect(x).toBeCloseTo(0)
			expect(y).toBeCloseTo(0)
		end)

		it("is open", function()
			expect(Config.OPEN.dynamo).toBe(true)
		end)
	end)

	describe("Dynamo: the server", function()
		local Config = t.Shared("Work", "Config")

		it("has a recipe for each of its four works", function()
			local byName = World.new(t):recipes()
			for _, work in { "glowworm", "lamps", "thunder", "wheel" } do
				expect(byName["toon/made_" .. work] ~= nil).toBe(true)
			end
		end)

		it("lights the glow-worm and hangs the lamps from the line, one of each at a time", function()
			local w = World.new(t)
			local p = w:join("dynamo")
			local h = w.h
			local line = h:Section(p, "Work").line
			line.glowworm, line.lamps = 2, 2
			w:away()
			expect(w:use("lamps").err).toBe("It is too far away.")
			w:atLine()
			expect(w:use("glowworm").ok).toBe(true)
			expect(h:Client(p).session.Work.worm).toBe(true)
			expect(w:use("glowworm").err).toBe("It is glowing already.")
			expect(w:use("lamps").ok).toBe(true)
			expect(w:seen("lamps") ~= nil).toBe(true)
			expect(w:use("lamps").err).toBe("The lamps are up already.")
			expect(line.glowworm + line.lamps).toBe(2)
			h:Advance(Config.DYNAMO.lamps.seconds + 2)
			expect(w:seen("lamps")).toBe(nil)
			expect(h:Client(p).session.Work.worm).toBe(nil)
		end)

		it(
			"hurries every workplace for ten minutes with the thunder ball; nobody at work = not spent",
			function()
				local w = World.new(t)
				local p = w:join("dynamo")
				local h = w.h
				w:made(2)
				local piece = w:beside("made_thunder", 6)
				local save = h:Section(p, "Work")
				w.team = { "m2", "m1", "m3" }
				expect(w:use("thunder").err).toBe("Nobody is at work.")
				expect(save.thunder).toBe("fresh")
				w.team = { "m2", "m1" }
				h:Advance(21)
				local before = h:Client(p).session.Work.speed.dynamo
				expect(w:use("thunder").ok).toBe(true)
				expect(piece.size).toBe(0)
				expect(h:Client(p).session.Work.speed.dynamo).toBe(before * Config.DYNAMO.thunder.times)
				h:Advance(Config.DYNAMO.thunder.seconds + 2)
				expect(h:Client(p).session.Work.speed.dynamo).toBe(before)
				expect(w:use("thunder").ok).toBe(false)
			end
		)
	end)

	describe("Dynamo: on her screen", function()
		it("offers the lamps at the washing line, and they hang round the yard", function()
			local w = World.new(t)
			local p = w:join("dynamo")
			local h = w.h
			h:Section(p, "Work").line.lamps = 1
			h:System("Work"):_night(p, 1)
			local Config = t.Shared("Work", "Config")
			local c, state = w:client()
			w:walk(c, Config.LINE.x, Config.LINE.z)
			local offer = state.offers["work.dynamo"]
			expect(offer ~= nil and offer.icon).toBe("flame")
			offer.fn()
			c:Advance(2, 1 / 30)
			expect(c:Store("global.Work.lamps.u" .. p.UserId) ~= nil).toBe(true)
			expect(state.offers["work.dynamo"]).toBe(nil)
		end)
	end)
end
