-- The hole that has to be sewn, on the phone: what lies there, what comes after her, and how the quilt closes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Story", "Config").PLUSH
	local FRAME = 1 / 20

	describe("The red thread, on a phone", function()
		local function start(x: number, z: number, step: number, done: { string })
			local phone = Phone.start(t, { friend = true, poured = true, x = x, z = z })
			local Story = phone.h:System("Story")
			for _, name in done do
				Story:Turn(phone.p, "plush", step, name)
			end
			Story:Turn(phone.p, "plush", step)
			local c = phone.c
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Seam")
			local me = { phone = phone, c = c }
			function me.count(name: string): number
				local n = 0
				for _, thing in shelf:GetChildren() do
					if thing.Name == "plush/" .. name then
						n += 1
					end
				end
				return n
			end
			function me.go(at: any)
				phone:Go(at.x, at.z)
				c:Advance(0.55, FRAME)
			end
			function me.land(): any
				return Story:Land(phone.p, "plush")
			end
			c:Advance(0.5, FRAME)
			return me
		end

		it("brings her the cat, and the paw claps shut over a kitten", function()
			local me = start(C.END.x + 40, C.END.z + 40, 0, {})
			local phone, c = me.phone, me.c
			expect(me.count("cat") .. " " .. me.count("yarn") .. " " .. me.count("seam_loop")).toBe("1 1 1")
			phone:Be(1)
			c:Advance(1, FRAME)
			me.go(C.END)
			phone:Tap()
			c:Advance(1.2, FRAME)
			expect(me.count("cat") .. " " .. me.count("seam_loop") .. " " .. me.count("seam_bump")).toBe(
				"0 0 1"
			)
			me.go(C.TEARS[1])
			c:Advance(0.4, FRAME)
			expect(me.count("paw")).toBe(1)
			phone:Be(0)
			expect(phone:Until(6, function()
				return me.land().done.tear1
			end)).toBeTruthy()
			c:Advance(2, FRAME)
			expect(me.count("paw") .. " " .. me.count("seam_bump")).toBe("0 1")
			phone:Be(1)
			c:Advance(1, FRAME)
			me.go(C.TEARS[2])
			c:Advance(6, FRAME)
			-- Caught as a horse: the cat lies there with it, and the end is hers to take.
			expect(me.land().done.tear2).toBe(nil)
			expect(me.count("cat") .. " " .. me.count("seam_loop")).toBe("1 1")
			expect(c:Problems()).toEqual({})
		end)

		it("sews a star and pulls it shut", function()
			local me = start(C.NEEDLE.x, C.NEEDLE.z + 8, 1, { "tear1", "tear2", "tear3" })
			local phone, c = me.phone, me.c
			expect(me.count("seam_hole") .. " " .. me.count("seam_star")).toBe("1 0")
			phone:Tap()
			local has = phone:Until(5, function()
				return me.land().done.needle
			end)
			local where, Hud = phone.h:System("Mount"):Where(phone.p), c.kernel:Get("Hud")
			local prompt = Hud.Prompt and Hud:Prompt()
			expect(
				if has
					then "has it"
					else string.format(
						"%.0f %.0f from it, at step %d, prompt %s",
						where.x - C.NEEDLE.x,
						where.z - C.NEEDLE.z,
						me.land().step,
						tostring(prompt and prompt.id)
					)
			).toBe("has it")
			for _, n in { 1, 3, 5, 1, 2, 4, 6, 2 } do
				me.go(C.POSTS[n])
			end
			expect(me.land().step).toBe(2)
			me.go(C.LOOP)
			for n = 1, 2 do
				phone:Tap()
				expect(phone:Until(6, function()
					return me.land().done["pull" .. n]
				end)).toBeTruthy()
				c:Advance(1, FRAME)
				expect(me.count("seam_patch")).toBe(6)
			end
			me.go(C.BALL)
			phone:Tap()
			expect(phone:Until(5, function()
				return phone.big:Size("s_ball", 3) == 0
			end)).toBeTruthy()
			me.go(C.LOOP)
			phone:Tap()
			expect(phone:Until(8, function()
				return me.land().step == 3
			end)).toBeTruthy()
			c:Advance(3, FRAME)
			expect(me.count("seam_star") .. " " .. me.count("seam_hole") .. " " .. me.count("seam_bump")).toBe(
				"1 0 1"
			)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
