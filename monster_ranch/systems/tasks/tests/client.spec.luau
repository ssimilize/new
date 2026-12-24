-- The first activities on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local FRAME = 1 / 30

	local function phone(lights: number, x: number, z: number)
		local h = t.TestKernel.new({ systems = Real.SERVER })
		local p = h:Join()
		Real.ready(h, p)
		local c = t.ClientHarness.new(h, p, {
			clients = Real.CLIENT,
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(1, FRAME)
		local r = Real.new(h, c, p, lights)
		r:Go(x, z)
		c:Advance(1.5, FRAME)
		return r, c, h, p
	end

	describe("The living bridge on a phone", function()
		it("is crossed by whoever holds, and lets go when it tickles", function()
			local r, c, h, p = phone(3, -130, 320)
			local view = r:View("sheep_bridge")
			expect(#view.walkers).toBe(6)
			r:Size(1)
			c:Advance(0.6, FRAME)
			r:Ask("sheep_bridge")
			c:Advance(1, FRAME)
			expect(view.wet ~= nil).toBe(true) -- splash
			r:Size(2)
			c:Advance(1, FRAME)
			r:Ask("sheep_bridge")
			c:Advance(1, FRAME)
			expect(r.Mount:Busy(p)).toBe("task")
			expect(c.kernel:Get("Mount"):Busy()).toBe("task")
			local before, finger = r:Stars(), nil
			for _ = 1, 400 do
				local mode = view.lie and view.lie.mode
				if finger and mode == "tickle" then
					finger:Up()
					finger = nil
				elseif not finger and (mode == "rest" or mode == "laugh") then
					finger = c:Finger(t.Roblox.Vector2.new(440, 220))
				end
				c:Advance(0.1, FRAME)
				if view.done then
					break
				end
			end
			expect(view.done).toBe(true)
			if finger then
				finger:Up()
			end
			c:Advance(1.5, FRAME)
			expect(r:Stars() - before).toBe(100)
			expect({ r.Mount:Busy(p), c.kernel:Get("Mount"):Busy() }).toEqual({})
			expect(r.Land:Height(r.Mount:Where(p).x, r.Mount:Where(p).z) > 5).toBe(true) -- dry feet
			expect(c:Problems()).toEqual({})
			h:Leave(p)
		end)

		it("is built when one comes near and goes when one leaves", function()
			local r, c = phone(1, -130, 320)
			expect(r:View("sheep_bridge") ~= nil).toBe(true)
			r:Go(500, -500)
			c:Advance(1.5, FRAME)
			expect(r:View("sheep_bridge")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("The look-out on a phone", function()
		it("turns with a finger, and a tap on what glitters finds it", function()
			local r, c, _, p = phone(8, -418, -376)
			r:Size(3)
			c:Advance(1, FRAME)
			r:Ask("street_look")
			c:Advance(1.5, FRAME)
			local view = r:View("street_look")
			expect(view.up).toBe(true)
			local before = view.turn
			local finger = c:Finger(t.Roblox.Vector2.new(300, 200))
			finger:Move(t.Roblox.Vector2.new(420, 200))
			c:Advance(0.1, FRAME)
			finger:Up()
			expect(math.abs(view.turn - before) > 0.2).toBe(true)
			local camera, stars = c.globals.workspace.CurrentCamera, r:Stars()
			for _ = 1, 3 do
				for _, one in view.sights do
					if not one.found and view.up then
						-- turn towards it, then tap it
						local way = one.part.Position - view.frame.Position
						view.turn, view.tilt = math.atan2(way.X, way.Z), -0.2
						c:Advance(0.8, FRAME)
						local at = camera:WorldToViewportPoint(one.part.Position)
						c:Finger(t.Roblox.Vector2.new(at.X, at.Y)):Up()
						c:Advance(0.4, FRAME)
						break
					end
				end
			end
			c:Advance(1.5, FRAME)
			expect(r:Stars() - stars).toBe(20)
			expect(view.up).toBe(false)
			expect({ r.Mount:Busy(p), c.kernel:Get("Mount"):Busy() }).toEqual({})
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Through the keyhole on a phone", function()
		it("a thing rides in on my back and is large again in its place", function()
			local r, c, _, p = phone(3, -204, -326)
			local place = r.Tasks:Place("mouse_house")
			local Fit = t.Shared("Tasks", "Fit")
			local Plan = t.Shared("Tasks", "Kinds.Keyhole")
			local plan = Plan.make(r:Now("mouse_house").seed)
			local stars = r:Stars()
			local function go(row)
				r:Go(Fit.out(place, row[1], row[2]))
				c:Advance(1.2, FRAME)
			end
			local rows = r:View("mouse_house").rows
			for n, row in plan.things do
				go({ row.out[1] + 14, row.out[2] })
				r:Slide(r:Now("mouse_house").things["a" .. n].key, 0)
				c:Advance(0.6, FRAME)
				go(row.out)
				expect({ rows[n].at, rows[n].thing.studs }).toEqual({ "back", 2 })
				go(row.spot)
				expect(rows[n].at).toBe("in")
				r:Slide(r:Now("mouse_house").things["a" .. n].key, 1)
				c:Advance(1, FRAME)
			end
			expect(r:Stars() - stars).toBe(100)
			expect(r.Mount:Busy(p)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("The mouse hole on a phone", function()
		it("is a burrow below, room after room, and daylight again", function()
			local r, c, _, p = phone(1, -140, 33)
			local ID = "under_the_dog"
			r:Ask(ID)
			c:Advance(1.2, FRAME)
			local view, mount = r:View(ID), c.kernel:Get("Mount")
			expect(#view.rooms).toBe(3)
			expect(math.abs(mount:Place().Position.Y + 240) < 1).toBe(true) -- on its floor
			local stars = r:Stars()
			for _ = 1, 40 do
				local hint = r.Tasks:Hint(p, ID)
				if not view.rooms then
					break
				end
				if hint.x then
					r.Mount:Put(p, hint.x, r.Mount:Where(p).y, hint.z, "film")
				end
				c:Advance(0.4, FRAME)
				if hint.key then
					r:Slide(hint.key, hint.to)
				end
				c:Advance(0.6, FRAME)
			end
			expect(view.rooms).toBeNil()
			expect(r:Stars() - stars).toBe(60)
			expect(mount:Place().Position.Y > 0).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
