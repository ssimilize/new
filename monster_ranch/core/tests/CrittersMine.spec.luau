-- The monster she rides is never a ball on its way: its four bodies come before everybody else's and stay (Critters.Mine).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)

	describe("Critters: her own four bodies", function()
		it("start at once, however many others stand in the line", function()
			local c = Help.client()
			local Meshes = c:require(c.core.Critters.Meshes)
			local line = Meshes.new()
			line.busy = 4 -- four strangers are being made and take their time
			line:Get("pebblet/3", false)
			line:Get("mossbun/3", false)
			line:Get("staticat/1", false) -- hers, but asked for by somebody else, before she took it
			c.world:Run(function()
				line:Mine({ { "staticat/2" }, { "staticat/1" }, { "staticat/3" }, { "staticat/4" } })
			end)
			local waits = {}
			for i, job in line.queue do
				waits[i] = job.key
			end
			expect(waits).toEqual({ "pebblet/3", "mossbun/3" })
			-- The one she is about to meet does not wait for a place of theirs either.
			c.world:Run(function()
				line:Mine({ { "drizzlet/2" } }, "foe")
			end)
			expect(#line.queue).toBe(2)
			line:Destroy()
		end)

		-- Bus 6: from the first second to the last the wild one was a sleeping bun, for its body was sewn behind those of a herd.
		it("and the one she meets lets the herd wait, in the middle of its sewing", function()
			local c = Help.client()
			local Meshes = c:require(c.core.Critters.Meshes)
			local Stuffs = c:require(c.core.Critters.Stuffs)
			local UNITS = 12 -- frames of work for one body
			local order, done = {}, {}
			Stuffs.make = function(line, stage, _dress, far, rest)
				local key = line .. stage .. (if far then "l" else "")
				for _ = 1, UNITS do
					rest()
					done[key] = (done[key] or 0) + 1
					c.globals.task.wait()
				end
				table.insert(order, key)
				return { parts = {}, Destroy = function() end }
			end
			local meshes = Meshes.new()
			local ink = Stuffs.dress("mochibun", "ink")
			local herd = {}
			c.world:Run(function()
				for i, line in { "tempestray", "mossbun", "yetikit", "boolet", "cindlet" } do
					local one = {
						level = "light",
						pixels = 40 + i,
						Wants = function()
							return true
						end,
					}
					herd[i] = one
					meshes:Get(line .. "/2", true, function() end, { key = "clay", stuff = "clay" }, one)
				end
			end)
			Help.steps(c, 0.1)
			local list = { { "mochibun/2", ink }, { "mochibun/1", ink }, { "mochibun/3", ink } }
			c.world:Run(function()
				meshes:Mine(list, "foe")
			end)
			local before = table.clone(done)
			local waited = 0
			while #order < 2 and waited < 10 do
				Help.steps(c, 1 / 30, 30)
				waited += 1 / 30
			end
			-- Small copy, then whole; nobody of the herd was worked at meanwhile, but for the frame in which it began.
			expect({ order[1], order[2] }).toEqual({ "mochibun2l", "mochibun2" })
			expect(waited < 2 * UNITS / 30 + 0.3).toBe(true)
			for key, count in done do
				if not string.find(key, "mochibun", 1, true) then
					expect(count - (before[key] or 0) <= 2).toBe(true)
				end
			end
			Help.steps(c, 12, 30)
			expect({ order[3], order[4], order[5], order[6] }).toEqual({
				"mochibun1l",
				"mochibun3l",
				"mochibun1",
				"mochibun3",
			})
			expect(#order).toBe(6 + 5) -- and then all of the herd
			local lines = meshes:Made()
			expect(#lines).toBe(11)
			expect(string.find(lines[1], "mochibun/2/ink/light rank 2", 1, true) ~= nil).toBe(true)
			meshes:Destroy()
		end)

		-- labs/eyes, second 76: she slides her cat to horse size for the first time in her life, and a yellow egg stands there for five.
		it("may be told to change before it is made: she grows as she is, never an egg", function()
			local c, Critters, g = Help.client()
			local Shapes = c:require(c.core.Critters.Shapes)
			local make, slow = Shapes.make, false
			Shapes.make = function(...)
				if slow then
					c.globals.task.wait(1.5)
				end
				return make(...)
			end
			local pet = Critters.New({ line = "staticat", form = 1, own = true, still = true })
			pet:Place(g.CFrame.new())
			Help.steps(c, 3)
			expect(pet.mesh ~= nil and pet.egg == nil).toBe(true)
			slow = true
			local bad, frames = 0, 0
			local function look()
				frames += 1
				if pet.egg or not pet.mesh then
					bad += 1
				end
			end
			expect(pet:Pop(2)).toBe(false)
			pet:Resize(9, 0)
			expect(pet.form).toBe(2)
			Help.steps(c, 0.5, 60, look)
			expect(pet.name).toBe("staticat/1") -- the old one, as large as the new one will be
			expect(math.abs(pet.height - 9) < 0.01).toBe(true)
			expect(pet:Pop(1)).toBe(true) -- she thinks better of it
			Help.steps(c, 3, 60, look)
			expect(pet.name).toBe("staticat/1")
			pet:Pop(3)
			Help.steps(c, 5, 60, look)
			expect(pet.name).toBe("staticat/3")
			expect(pet.next).toBeNil()
			expect({ bad, frames }).toEqual({ 0, frames })
			pet:Destroy()
			expect(Help.problems(c)).toBe("")
		end)

		it("come before a herd that asked first, and are never let go of", function()
			local c, Critters, g = Help.client()
			local herd = {}
			for i, line in
				{ "pebblet", "mossbun", "drizzlet", "inklet", "jellow", "twinklet", "yetikit", "cindlet" }
			do
				herd[i] = Critters.New({ line = line, form = 3, own = false, still = true })
				herd[i]:Place(g.CFrame.new(i * 6, 0, -20))
			end
			expect(Critters.Mine("staticat", nil, 2)).toBe(false)
			local waited = 0
			while not Critters.Mine("staticat", nil, 2) and waited < 30 do
				Help.steps(c, 0.1)
				waited += 0.1
			end
			expect(waited < 30).toBe(true)
			for _, one in herd do
				one:Destroy()
			end
			Help.steps(c, 130, 5) -- nobody wears them, nobody asks
			expect(Critters.Mine("staticat")).toBe(true)
			local pet = Critters.New({ line = "staticat", form = 4, own = true, still = true })
			pet:Place(g.CFrame.new())
			c:Advance(1 / 60, 1 / 60)
			expect(pet.egg == nil and pet.mesh ~= nil).toBe(true)
			pet:Destroy()
			Critters.Mine(nil)
			expect(Help.problems(c)).toBe("")
		end)
	end)
end
