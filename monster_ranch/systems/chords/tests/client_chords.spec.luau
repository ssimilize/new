-- The ways on a small phone, from the sign to the friend: only places, taps on the ladder and on the prompt.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Braggart = t.Shared("Chords", "Braggart")
	local ALLOWED = { "^%[Kit%]" }

	local function lines(w)
		local mine = {}
		local Friends = w.c.kernel:Get("Friends")
		for _, id in Friends:List() do
			local one = Friends:Get(id)
			mine[one.way or "?"] = one.line
		end
		return mine
	end

	describe("On the phone", function()
		it("she stands in both gaps of the yawn, and the one that never sleeps comes along", function()
			local w = require("./Play")(t, { lights = 1, hour = 22 })
			w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "yawn", land = "toon", x = 0, z = 0 })
			local row
			expect(w.Until(12, function()
				local _, one = next(w.Rows("yawns"))
				row = one
				return one ~= nil
			end)).toBe(true)
			local function between(a, b)
				w.Go(a.x + (b.x - a.x) * 0.5, a.z + (b.z - a.z) * 0.5)
			end
			local function now()
				local _, one = next(w.Rows("yawns"))
				return one
			end
			between(row.links[2], row.links[3])
			w.Size(1)
			local seen = 0
			expect(w.Until(40, function()
				seen = math.max(seen, w.Things("chords/yawn"))
				local one = now()
				return one ~= nil and one.links[3].slept
			end)).toBe(true)
			expect(seen > 0).toBe(true)
			between(row.links[3], row.goal)
			expect(w.Until(60, function()
				return lines(w).yawn ~= nil
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/yawn")).toBe(0)
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)

		it("she loses to the braggart by reading it, and it has never been prouder", function()
			local w = require("./Play")(t, { lights = 3, server = { "ring" }, client = { "ring" } })
			w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "braggart", land = "toon", x = 0, z = 0 })
			local row
			expect(w.Until(12, function()
				local _, one = next(w.Rows("shows"))
				row = one
				return one ~= nil
			end)).toBe(true)
			expect(w.Things("chords/molehill") > 0).toBe(true)
			w.Go(row.x + 9, row.z)
			expect(w.Until(4, w.Tap)).toBe(true)
			local beat = 0
			expect(w.Until(90, function()
				local fight = w.c.kernel:Get("Ring"):Fight()
				if fight and fight.beat > beat and fight.foe.turn == fight.beat and not fight.over then
					beat = fight.beat
					w.Size(Braggart.loses(fight.foe.body, 2))
				end
				return lines(w).braggart ~= nil
			end)).toBe(true)
			expect(beat >= 3).toBe(true)
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)

		it("she wrings out the cloud with two ears, and who sat in it shakes itself and stays", function()
			local w = require("./Play")(t, { lights = 8, server = { "clouds" }, client = { "clouds" } })
			w.Big:Play(w.p, 8, "test")
			local Sky, Clouds = w.h:System("Clouds"), nil
			local id
			expect(w.Until(12, function()
				w.Chords:Begin(w.p, "earedCloud")
				Clouds = w.c.kernel:Get("Clouds")
				id = Clouds:Eared("toon")
				return id ~= nil and Clouds:Where(id) ~= nil
			end)).toBe(true)
			w.Size(3)
			w.Live(1)
			expect(w.Until(40, function()
				local at = Clouds:Where(id)
				if Clouds:Held() == id then
					return true
				elseif Clouds:Near() ~= id then
					w.Go(at.X, at.Z + 26, 0) -- its head is so far in front of its feet
				else
					w.Tap()
				end
				return false
			end)).toBe(true)
			w.Live(1.5)
			w.h:Call(w.p, "Clouds.Wring")
			expect(w.Until(5, function()
				return w.Things("chords/cloudcap") > 0
			end)).toBe(true)
			expect(w.Until(12, function()
				return lines(w).earedCloud ~= nil
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/cloudcap") + w.Things("chords/puddle")).toBe(0)
			expect(Sky:Eared("toon")).toBeNil()
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)

		it("she carries the twin egg with the child of the village, through three gates", function()
			local Twin = t.Shared("Chords", "Twin")
			local w = require("./Play")(t, { lights = 3 })
			w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "twinEgg", land = "toon", x = 0, z = 0 })
			local function row()
				local _, one = next(w.Rows("twins"))
				return one
			end
			expect(w.Until(12, row)).toBeTruthy()
			local size = 1
			expect(w.Until(120, function()
				local now = row()
				if now and now.phase ~= "nest" then
					local x, z, dx, dz = Twin.at(now.path, now.s)
					w.Mount:Put(w.p, x + dx * 5 + dz * 17, w.Mount:Where(w.p).y, z + dz * 5 - dx * 17, "film")
					for _, gate in now.gates do
						if not gate.open then
							if now.s >= gate.s - Twin.STOP - 1 and size ~= gate.size then
								size = gate.size
								w.Size(size)
							end
							break
						end
					end
				end
				return lines(w).twinEgg ~= nil
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/twinegg")).toBe(0)
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)
	end)
end
