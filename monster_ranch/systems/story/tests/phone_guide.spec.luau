-- What the light on her shoulder does when somebody has followed it (client/Guide): it stands over the thing, shows how, and is glad.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The light, when she has followed it", function()
		it("stands over the thing, shows what to do, and dances around her when it is done", function()
			local Phone = require("./Phone")
			local Config = t.Shared("Story", "Config")
			local phone =
				Phone.start(t, { x = -10, z = 250, friend = true, poured = true, also = { "tasks" } })
			local c, h, p = phone.c, phone.h, phone.p
			local guide = c.kernel:Get("Story"):Guide()
			local lead, spark = guide.lead, guide.spark
			for _, id in { "hideout", "place", "team", "touch" } do
				h:Section(p, "Story").seen[id] = true
				h.kernel.State:Dirty(p, { "profile", "Story", "seen" })
			end
			lead:Drop()
			expect(phone:Until(8, function()
				return lead.goal ~= nil and lead.goal.task ~= nil
			end) ~= nil).toBe(true)
			local goal = lead.goal
			local task = goal.task
			expect(goal.id).toBe("gap")
			phone:Go(goal.x + 14, goal.z + 14)
			expect(phone:Until(6, function()
				return lead.there and spark.post ~= nil
			end) ~= nil).toBe(true)
			c:Advance(1.5)
			local V = t.Roblox.Vector3
			local function flat(a: any, x: number, z: number): number
				return ((a - V.new(x, a.Y, z)) :: any).Magnitude
			end
			expect(flat(spark:At(), goal.x, goal.z) < 4).toBe(true) -- over the thing, not on her shoulder
			-- Nothing comes of it: it says how, as Tasks:Hint knows it.
			phone:Until(Config.LEAD.helps + 3, function()
				return guide.hint ~= nil and lead.idle >= Config.LEAD.helps
			end)
			local hint = h:System("Tasks"):Hint(p, task)
			expect(guide.hint ~= nil).toBe(true)
			expect(guide.hint.size).toBe(hint.size)
			if hint.x then
				phone:Go(hint.x, hint.z)
				c:Advance(1.5)
				expect(flat(spark:At(), hint.x, hint.z) < 4).toBe(true)
			end
			-- And when it is done, once around her in gold, and home.
			h:System("Tasks"):Finish(p, task)
			expect(phone:Until(4, function()
				return spark.joy ~= nil
			end) ~= nil).toBe(true)
			expect(lead.goal).toBe(nil)
			expect(phone:Until(4, function()
				return not spark:Out()
			end) ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
