-- What comes out of the rain cloud: the dew drop, the watering cans, the bath cloud, weather on a string.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Rain: the rules", function()
		local Rules = t.Shared("Work", "Rain")
		local Config = t.Shared("Work", "Config")

		it("lets the hidden ways within reach wobble, the nearest first, and not a resting one", function()
			local open = {
				far = { x = 100, z = 0, kind = "pond" },
				near = { x = 10, z = 0 },
				rests = { x = 1, z = 0, till = 99 },
				away = { x = 900, z = 0 },
			}
			local list = Rules.ways(open, 0, 0, Config.RAIN.dew.reach)
			expect(#list).toBe(2)
			expect(list[1].id).toBe("near")
			expect(list[2].kind).toBe("pond")
		end)

		it("showers those who lie at home, not those who walk with her", function()
			local home = Rules.home({ "m1", "m2", "m3" }, { "m2" })
			expect(table.concat(home, " ")).toBe("m1 m3")
		end)
	end)

	describe("Rain: the server", function()
		local Config = t.Shared("Work", "Config")

		it("is open, with a recipe for each of its four works", function()
			expect(Config.OPEN.rain).toBe(true)
			local byName = World.new(t):recipes()
			for _, work in { "dew", "cans", "bathcloud", "weather" } do
				expect(byName["toon/made_" .. work] ~= nil).toBe(true)
			end
		end)

		it("shows the ways for a game day, from the washing line only, one drop at a time", function()
			local w = World.new(t)
			local p = w:join("rain")
			local h = w.h
			w:made(0)
			local had = h:Section(p, "Work").line.dew
			expect(had).toBe(1)
			w:away()
			expect(w:use("dew").err).toBe("It is too far away.")
			expect(h:Section(p, "Work").line.dew).toBe(had)
			w:atLine()
			expect(w:use("dew").ok).toBe(true)
			expect(h:Client(p).session.Work.dew).toBe(true)
			h:Section(p, "Work").line.dew = 1
			expect(w:use("dew").err).toBe("You see it already.")
			expect(h:Section(p, "Work").line.dew).toBe(1)
			h:Advance(Config.RAIN.dew.seconds + 2)
			expect(h:Client(p).session.Work.dew).toBe(nil)
		end)

		it(
			"waters the garden for a game day when somebody is in it, and fills a pond when tasks can",
			function()
				local w = World.new(t)
				local p = w:join("garden")
				local h = w.h
				local line = h:Section(p, "Work").line
				line.cans = 3
				w:atLine()
				h:Advance(21)
				local before = h:Client(p).session.Work.speed.garden
				expect(w:use("cans").ok).toBe(true)
				expect(line.cans).toBe(2)
				expect(h:Client(p).session.Work.speed.garden).toBe(before * Config.RAIN.cans.times)
				expect(w:use("cans").err).toBe("It is watered already.")
				h:Advance(Config.RAIN.cans.seconds + 2)
				expect(h:Client(p).session.Work.speed.garden).toBe(before)
				w.team = { "m3" } -- the gardener walks with her
				expect(w:use("cans").err).toBe("Nobody is in the garden.")
				expect(line.cans).toBe(2)
			end
		)

		it(
			"showers everybody at home from the great cloud, then it is small again; nobody at home = not spent",
			function()
				local w = World.new(t)
				local p = w:join("rain")
				local h = w.h
				w:made(2)
				local piece = w:beside("made_bathcloud", 6)
				w.team = { "m1", "m2", "m3" }
				expect(w:use("bathcloud").err).toBe("Nobody is at home.")
				expect(h:Section(p, "Work").bathcloud).toBe("fresh")
				w.team = { "m2" }
				expect(w:use("bathcloud").data.n).toBe(2)
				expect(#w.remembered).toBe(2)
				expect(w.remembered[1][1]).toBe("bath")
				expect(piece.size).toBe(0)
				expect(w:use("bathcloud").ok).toBe(false)
			end
		)

		it("lets weather go over the land she stands in, once, and not under another cloud", function()
			local w = World.new(t)
			local p = w:join("rain")
			local h = w.h
			w:made(3)
			local _, piece = h:System("Home"):Find(p, "made_weather")
			w:away()
			w.sky = "there is one"
			expect(w:use("weather").err).toBe("There is a cloud up there already.")
			expect(h:Section(p, "Work").weather).toBe("fresh")
			w.sky = nil
			expect(w:use("weather").ok).toBe(true)
			expect(w.rained[1][2]).toBe("rainbow")
			expect(w.rained[1][3]).toBe(Config.RAIN.weather.seconds)
			expect(piece.size).toBe(0)
			expect(w:use("weather").ok).toBe(false)
		end)
	end)

	describe("Rain: on her screen", function()
		it("offers the drop at the washing line, and one tap uses it", function()
			local w = World.new(t)
			local p = w:join("rain")
			local h = w.h
			h:Section(p, "Work").line.dew = 1
			h:System("Work"):_night(p, 1)
			local Config = t.Shared("Work", "Config")
			local c, state = w:client()
			w:walk(c, Config.LINE.x, Config.LINE.z)
			local offer = state.offers["work.rain"]
			expect(offer ~= nil and offer.icon).toBe("drop")
			offer.fn()
			c:Advance(2, 1 / 30)
			expect(c:Store("session.Work.dew")).toBe(true)
			expect(state.offers["work.rain"]).toBe(nil)
		end)
	end)
end
