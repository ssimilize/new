-- What comes out of the collector: the lost button, stardust, the net with a hole, a moon of one's own.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Collector: the rules", function()
		local Rules = t.Shared("Work", "Collector")
		local Config = t.Shared("Work", "Config")

		it("leads to the nearest thing never done, else to the nearest, never to a resting one", function()
			local rows = {
				{ kind = "pond", x = 5, z = 0 },
				{ kind = "bell", x = 40, z = 0 },
				{ kind = "hole", x = 20, z = 0, till = 99 },
				{ kind = "kite", x = 90, z = 0 },
			}
			local done = { pond = true }
			local function ever(kind)
				return done[kind] == true
			end
			expect(Rules.thread(rows, 0, 0, ever).kind).toBe("bell")
			done.bell, done.kite = true, true
			expect(Rules.thread(rows, 0, 0, ever).kind).toBe("pond")
			expect(Rules.thread({}, 0, 0, ever)).toBe(nil)
		end)

		it(
			"throws her higher once when she leaves the ground, not on a walk uphill and not twice in the air",
			function()
				local state, y = {}, 0
				local function frame(x: number, dy: number): number?
					y += dy
					return Rules.takeoff(state, x, y, 0, 1 / 30, 3)
				end
				for _ = 1, 8 do
					expect(frame(0, 0)).toBe(nil)
				end
				local up = frame(0, 2) -- 60 studs a second
				expect(up and math.round(up)).toBe(104)
				expect(frame(0, 3.4)).toBe(nil)
				expect(frame(0, 1.5)).toBe(nil)
				for _ = 1, 8 do
					frame(0, 0)
				end
				-- galloping up a slope: fast along, slowly up
				expect(frame(4, 1.2)).toBe(nil)
			end
		)

		it("is open", function()
			expect(Config.OPEN.collector).toBe(true)
		end)
	end)

	describe("Collector: the server", function()
		local Config = t.Shared("Work", "Config")

		it("has a recipe for each of its four works", function()
			local byName = World.new(t):recipes()
			for _, work in { "button", "stardust", "net", "moon" } do
				expect(byName["toon/made_" .. work] ~= nil).toBe(true)
			end
		end)

		it("points the button at what she has never done; nothing hidden = not spent", function()
			local w = World.new(t)
			local p = w:join("collector")
			local line = w.h:Section(p, "Work").line
			line.button = 1
			w:atLine()
			expect(w:use("button").err).toBe("Nothing is hidden just now.")
			expect(line.button).toBe(1)
			w.open = {
				{ kind = "pond", x = w.at.x + 3, z = w.at.z },
				{ kind = "bell", x = w.at.x + 50, z = w.at.z },
			}
			w.ever = { pond = true }
			local news = w:use("button")
			expect(news.ok).toBe(true)
			expect(news.data.x).toBe(w.at.x + 50)
			expect(line.button).toBe(nil)
		end)

		it("keeps stardust on for a minute, one pinch at a time", function()
			local w = World.new(t)
			local p = w:join("collector")
			local h = w.h
			local line = h:Section(p, "Work").line
			line.stardust = 2
			w:away()
			expect(w:use("stardust").err).toBe("It is too far away.")
			w:atLine()
			expect(w:use("stardust").ok).toBe(true)
			expect(h:Client(p).session.Work.stars).toBe(true)
			expect(w:use("stardust").err).toBe("Your stars are still on.")
			expect(line.stardust).toBe(1)
			h:Advance(Config.COLLECTOR.stars.seconds + 2)
			expect(h:Client(p).session.Work.stars).toBe(nil)
		end)

		it(
			"brings in what lies on the tables with the net, once; with nothing there it is not spent",
			function()
				local w = World.new(t)
				local p = w:join("collector")
				local h = w.h
				w:made(2)
				local save = h:Section(p, "Work")
				local _, piece = h:System("Home"):Find(p, "made_net")
				w:away()
				expect(w:use("net").err).toBe("Nothing is lying about.")
				expect(save.net).toBe("fresh")
				-- the garden has finished a flower, and no one has walked past
				h:System("Home"):Add(p, "work_garden", 20, 20)
				save.places.garden = { id = "m1", size = 0, since = 1, work = 0, done = 0 }
				w.team = { "m2" }
				local news = w:use("net")
				expect(news.ok).toBe(true)
				expect(news.data.n).toBe(1)
				expect(save.places.garden.done).toBe(nil)
				expect(piece.size).toBe(0)
				expect(w:use("net").ok).toBe(false)
			end
		)
	end)

	describe("Collector: on her screen", function()
		it("offers stardust at the washing line, and then she jumps higher", function()
			local w = World.new(t)
			local p = w:join("collector")
			local h = w.h
			h:Section(p, "Work").line.stardust = 1
			h:System("Work"):_night(p, 1)
			local Config = t.Shared("Work", "Config")
			local c, state = w:client()
			local flung = {}
			c.kernel:Get("Mount").Fling = function(_, vy)
				table.insert(flung, vy)
			end
			w:walk(c, Config.LINE.x, Config.LINE.z)
			local offer = state.offers["work.collector"]
			expect(offer ~= nil and offer.icon).toBe("star")
			offer.fn()
			c:Advance(2, 1 / 30)
			local root = c.character.PrimaryPart
			root.CFrame = root.CFrame + t.Roblox.Vector3.new(0, 2, 0)
			c:Advance(1 / 30, 1 / 30)
			expect(#flung).toBe(1)
			expect(flung[1] > 90).toBe(true)
		end)
	end)
end
