-- The snore organ on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30
	local SLIDE = 46 -- points of a finger for one size (big/client/Touch)

	describe("The snore organ on a phone", function()
		it("four are slid with a finger until the tune is right, and nothing is left behind", function()
			local Fit = t.Shared("Tasks", "Fit")
			local Plan = t.Shared("Tasks", "Kinds.Organ")
			local r, c, h = phone(1, -330, -440)
			local place = r.Tasks:Place("snore_meadow")
			r:Go(Fit.out(place, 0, 4))
			c:Advance(2, FRAME)
			local now = r:Now("snore_meadow")
			local plan = Plan.make(now.seed, "toon")
			local view = r:View("snore_meadow")
			local stars = r:Stars()
			expect(#view.sleepers).toBe(Plan.MANY)

			local function slide(n: number, by: number)
				local one = view.sleepers[n]
				c.world.raycastResult = { Instance = one.thing.hit, Position = one.thing.hit.Position }
				local from = t.Roblox.Vector2.new(400, if by > 0 then 200 else 100)
				local finger = c:Finger(from)
				c.world.raycastResult = nil
				finger:Move(from - t.Roblox.Vector2.new(0, by * SLIDE))
				finger:Up()
				c:Advance(0.7, FRAME)
			end
			-- out of the large ones first, then into the small ones
			for pass = 1, 2 do
				for n = 1, Plan.MANY do
					local by = plan.wanted[n] - view.sleepers[n].size
					if by ~= 0 and (pass == 2 or by < 0) then
						local Hand = c.kernel:Get("Big")
						local before = string.format(
							"start %s wanted %s sizes %s by %d free %d/%d",
							table.concat(plan.start, ""),
							table.concat(plan.wanted, ""),
							table.concat(r:Now("snore_meadow").sizes, ""),
							by,
							Hand:Free(),
							h:System("Big"):Free(r.p)
						)
						slide(n, by)
						if view.sleepers[n].size ~= plan.wanted[n] then
							print(
								"organ:",
								before,
								"then",
								Hand:Free(),
								h:System("Big"):Free(r.p),
								h:System("Big"):Size(now.keys[n])
							)
						end
						expect({ n, view.sleepers[n].size }).toEqual({ n, plan.wanted[n] })
					end
				end
			end
			c:Advance(3, FRAME)
			expect(view.done ~= nil).toBe(true)
			expect(r:Stars() - stars).toBe(80)
			c:Advance(8, FRAME)
			expect(c:Problems()).toEqual({})

			r:Go(place.x + 600, place.z + 600)
			h:Advance(1)
			c:Advance(2, FRAME)
			expect(r:View("snore_meadow")).toBeNil()
			local left = {}
			for _, child in c.globals.workspace:GetChildren() do
				if child.Name == "OrganBubble" or child.Name == "OrganMouth" or child.Name == "TaskBody" then
					local key = child:GetAttribute("Body")
					if not key or table.find(now.keys, key) then
						table.insert(left, child.Name)
					end
				end
			end
			expect(left).toEqual({})
		end)
	end)
end
