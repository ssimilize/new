-- Down the chute on a phone: the eye is in it from the first moment to the last, and nothing of it is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("From hole to hole on a phone", function()
		it("the five others float over it; one looks along the chute, and is out at the other", function()
			local Plan = t.Shared("Tasks", "Slide")
			local r, c, h, p = phone(1, 0, 0)
			local from, to = r.Tasks:Place("drain"), r.Tasks:Place("posy_root")
			expect(from ~= nil and to ~= nil).toBe(true)
			h:System("Story"):AddHeart(p, "toon", 120, "test")
			h:System("Story"):Sew(p, "toon", "run")
			r:Go(from.x + 5, from.z + 5)
			r:Size(0)
			c:Advance(3, FRAME)
			local function named(what: string): number
				local n = 0
				for _, child in c.globals.workspace:GetChildren() do
					n += if string.find(child.Name, what, 1, true) then 1 else 0
				end
				return n
			end
			expect(named("work_thought")).toBe(5)
			-- how high each thing in and over the hole is, by its name
			local function sizes(): { [string]: number }
				local list = {}
				for _, child in c.globals.workspace:GetChildren() do
					if
						child:IsA("Model")
						and (child:GetPivot().Position - c.kernel:Get("Mount"):Place().Position).Magnitude
							< 60
					then
						list[child.Name] = math.round(child:GetExtentsSize().Y * 10)
					end
				end
				return list
			end
			local first = sizes()

			h:Call(p, "Tasks.Slide", { from = "drain", to = "posy_root" })
			local base = t.Roblox.CFrame.new(from.x, Plan.UNDER, from.z)
				* t.Roblox.CFrame.Angles(0, from.turn or 0, 0)
			local seen = 0
			for _ = 1, math.floor(Plan.SECONDS / FRAME) - 4 do
				c:Advance(FRAME, FRAME)
				if named("task_pass") > 0 then
					local eye = base:PointToObjectSpace(c.globals.workspace.CurrentCamera.CFrame.Position)
					local fine = math.abs(eye.X) < 8
						and eye.Y > 0.5
						and eye.Y < 12
						and eye.Z > 1
						and eye.Z < 150
					expect({ seen, fine, eye.X, eye.Y, eye.Z }).toEqual({ seen, true, eye.X, eye.Y, eye.Z })
					seen += 1
				end
			end
			expect(seen > 30).toBe(true)
			c:Advance(3, FRAME)
			expect(named("task_pass") + named("TaskLamp")).toBe(0)
			local at = r.Mount:Where(p)
			expect((at.x - to.x) ^ 2 + (at.z - to.z) ^ 2 < 40 ^ 2).toBe(true)
			local eye = c.globals.workspace.CurrentCamera.CFrame.Position
			expect(eye.Y > 0).toBe(true)
			-- the second time everything over the hole is as large as the first: a model of the kit keeps no factor
			r:Go(from.x + 5, from.z + 5)
			r:Size(0)
			c:Advance(3, FRAME)
			expect(named("work_thought")).toBe(5)
			for name, high in sizes() do
				if first[name] and string.find(name, "/", 1, true) then
					expect({ name, math.abs(high - first[name]) <= math.max(3, first[name] * 0.1) }).toEqual({
						name,
						true,
					})
				end
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
