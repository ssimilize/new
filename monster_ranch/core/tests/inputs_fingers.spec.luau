-- Found by reading (previews/reports/inputs.md, 25 Dec): two fingers at once.
-- A cloud: a hill rests a finger on it while the other thumb walks. The first thumb to lift, whichever it is, ends the touch on the cloud
-- (clouds, Touch: InputEnded compares the kind of input, not the finger).
-- The evening of her ranch: the glass tells of every finger, but the evening keeps only one hold and never asks whose it is: a second one that
-- touches somewhere gives or takes lights, and when it lifts, the first one slides for nothing (work, Evening: _move and Up).
-- Those called "control" are green; the others are red until the fault is mended. Whoever mends it may take it along.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Clouds", "Config")
	local Phone = require("../../systems/odd/tests/Phone")
	local Vector2, Vector3 = t.Roblox.Vector2, t.Roblox.Vector3
	local FRAME = 1 / 30

	local function sky()
		local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "clouds" } })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "land", "friends", "mount", "clouds" },
			viewport = Vector2.new(568, 320),
		})
		c:Advance(0.5)
		local lead = h:System("Mount"):Lead(p)
		h:System("Clouds")
			._row("toon_1", { x = 60, z = 180 - Config.HEAD - 30, at = h:System("Clouds")._now() })
		h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
		c:Advance(1, FRAME)
		h:System("Big"):Play(p, 8, "test")
		expect((h:System("Big"):SetSize(p, lead, 3))).toBe(true)
		h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
		c:Advance(1.5, FRAME)
		local Clouds = c.kernel:Get("Clouds")
		expect(Clouds:Near()).toBe("toon_1")
		-- the cloud on the glass, and what her fingers ask for
		local seen = c.world.workspace.CurrentCamera:WorldToScreenPoint(Clouds:Where("toon_1"))
		expect(seen.Z > 0).toBe(true)
		local asked = {}
		local Net = c.kernel.Net
		local real = Net.Request
		Net.Request = function(self, name, ...)
			if string.sub(name, 1, 7) == "Clouds." then
				table.insert(asked, name)
			end
			return real(self, name, ...)
		end
		return c, Vector2.new(seen.X, seen.Y), asked
	end

	-- One worker in the garden, the ranch from above, and the sizes that are asked for.
	-- Made once (it takes half a minute): every case begins with nobody larger and no finger down.
	local made: any = nil
	local function dusk()
		if made then
			table.clear(made.wants)
			table.clear(made.evening.wish)
			made.evening.hold = nil
			return made.c, made.at, made.wants
		end
		local r = Phone.boot(t, { more = { "home", "work" } })
		local h, c, p = r.h, r.c, r.p
		local x, z = r:Ranch()
		local Home, Friends = h:System("Home"), h:System("Friends")
		if not Home:Find(p, "work_garden") then
			Home:Add(p, "work_garden", 14, 0)
		end
		local id = Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		local save = h:Section(p, "Work")
		save.places.garden = { id = id, size = 0, since = 1, work = 0 }
		save.first, save.soon = false, false
		r:Go(x, z + 6)
		h:Advance(21)
		c:Advance(1.5, FRAME)
		local evening = c.kernel:Get("Home"):Yard().extras.work_evening
		c.world:Run(function()
			evening:Open()
		end)
		c:Advance(2.5, FRAME)
		expect(evening.On).toBe(true)
		expect(evening.crew.rows.garden ~= nil).toBe(true)
		local wants = {}
		evening.Slide = function(_, place, size)
			table.insert(wants, place .. " " .. size)
			evening.wish[place] = size
			return true
		end
		local _, spot = evening.crew:Slot("garden")
		local at = evening.yard:Frame(spot).Position + Vector3.new(0, 5, 0)
		local seen = c.world.workspace.CurrentCamera:WorldToScreenPoint(at)
		made = { c = c, at = Vector2.new(seen.X, seen.Y), wants = wants, evening = evening }
		return made.c, made.at, made.wants
	end
	local UP = Vector2.new(0, -48) -- one size

	describe("Two fingers and a cloud", function()
		it("control: a finger that rests on it takes it", function()
			local c, at, asked = sky()
			local finger = c:Finger(at)
			c:Advance(0.6, FRAME)
			finger:Up()
			expect(asked).toEqual({ "Clouds.Take" })
		end)

		it("the walking thumb lifts meanwhile: the finger still rests, so it is taken and not hit", function()
			local c, at, asked = sky()
			local thumb = c:Finger(Vector2.new(70, 285))
			c:Advance(0.2, FRAME)
			local finger = c:Finger(at)
			c:Advance(0.1, FRAME)
			thumb:Up()
			c:Advance(0.6, FRAME)
			finger:Up()
			expect(asked).toEqual({ "Clouds.Take" })
		end)
	end)

	describe("Two fingers in the evening", function()
		it("control: one slide up is one light", function()
			local c, at, wants = dusk()
			local finger = c:Finger(at)
			finger:Move(at + UP * 0.5)
			finger:Move(at + UP)
			finger:Up()
			expect(wants).toEqual({ "garden 1" })
		end)

		it("a second finger that moves elsewhere gives nobody a light", function()
			local c, at, wants = dusk()
			local finger = c:Finger(at)
			local other = c:Finger(Vector2.new(at.X + 200, 60))
			other:Move(Vector2.new(at.X + 196, 62))
			other:Up()
			finger:Up()
			expect(wants).toEqual({})
		end)

		it("a second finger that lifts does not take the first one's slide away", function()
			local c, at, wants = dusk()
			local finger = c:Finger(at)
			local other = c:Finger(at + Vector2.new(120, 0))
			other:Up()
			finger:Move(at + UP * 0.5)
			finger:Move(at + UP)
			finger:Up()
			expect(wants).toEqual({ "garden 1" })
		end)
	end)
end
