-- The beginning in words (shared/First, client/Path) in the real game on a phone: from the first friend to her hideout, one button and the first
-- thing stands there, two more friends, and then it says no more.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local First, Config = t.Shared("Story", "First"), t.Shared("Story", "Config")
	local FRAME = 1 / 30

	describe("The beginning in words", function()
		it("has one line for every step of it, in every language", function()
			local Text = t.Shared("Story", "Text")
			local seen, said = { mama = true }, {}
			local function say(state: any)
				local row = First.row(state)
				local words = if type(row.text) == "table" then row.text[1] else row.text
				said[row.id] = true
				for name, list in Text do
					expect(list[words] ~= nil or name .. ": " .. words).toBe(true)
				end
			end
			expect(First.row({ seen = {} })).toBe(nil) -- the film
			say({ seen = { mama = true, friend = true }, pour = "calm" })
			say({ seen = { mama = true, friend = true }, pour = "asks", who = "Tulibun" })
			for _, id in First.STEPS do
				expect(Config.ById[id] ~= nil).toBe(true)
				say({ seen = seen, team = 1 })
				say({ seen = seen, team = 2 })
				expect(said[id]).toBe(true)
				seen[id] = true
			end
			expect(First.row({ seen = seen })).toBe(nil)
			expect(First.on({ mama = true, hill = true })).toBe(false) -- somebody who has been playing for long
		end)

		it("says how she grows, ticks it off, and sends her to the bridge", function()
			local phone = Phone.start(t, { x = 60, z = 366 })
			local path, layer = phone.story:Path(), phone.c.playerGui.Hud.Layer
			phone.c:Advance(1, FRAME)
			expect(path.said).toBe("horse")
			phone:Be(1)
			expect(phone:Until(4, function()
				return path.row.ticked
			end) ~= nil).toBe(true)
			expect(path.said).toBe("horse") -- the same words with a tick, for a moment
			expect(phone:Until(4, function()
				return path.said == "bridge"
			end) ~= nil).toBe(true)
			expect(layer:FindFirstChild("Path") ~= nil).toBe(true)
			expect(phone.c:Problems()).toEqual({})
		end)

		it("leads her to her hideout, gives her the first thing there, and ends with the third", function()
			local phone = Phone.start(t, { x = -10, z = 330, friend = true, poured = true, all = true })
			local c, h, p = phone.c, phone.h, phone.p
			local Story, Friends, Big = h:System("Story"), h:System("Friends"), h:System("Big")
			local path, home = phone.story:Path(), c.kernel:Get("Home")
			local layer = c.playerGui.Hud.Layer
			local function says(id: string?): boolean
				return phone:Until(6, function()
					return path.said == id
				end) ~= nil
			end
			expect(says("hideout")).toBe(true)
			local line = layer:FindFirstChild("Path")
			expect(line ~= nil and line.Visible).toBe(true)
			-- It lies near: no more than half a minute as a horse.
			local site = h:System("Home"):Site(p)
			local B = Config.BRIDGE
			expect((site.x - B.x) ^ 2 + (site.z - B.z) ^ 2 < 260 ^ 2).toBe(true)
			local goal = nil
			phone:Until(8, function()
				goal = phone.story:Guide().lead.goal
				return goal ~= nil
			end)
			expect({ goal.id, goal.x, goal.z }).toEqual({ "hideout", site.x, site.z })

			phone:Go(site.x + 20, site.z + 10)
			expect(says("place")).toBe(true)
			local function button(): any
				local card = layer:FindFirstChild("Gift")
				return card and card:FindFirstChild("PutOn", true)
			end
			expect(phone:Until(10, button) ~= nil).toBe(true) -- "Your hideout!", and one button
			c:Advance(1, FRAME)
			expect(line.Parent == nil or not layer.Path.Visible).toBe(true) -- the card lies where the line was
			c:Click(button())
			local built = phone:Until(8, function()
				return Story:Did(p, "place")
			end)
			expect(built ~= nil).toBe(true)
			expect(home:Placing()).toBe(true) -- she sees it from above and may push it about
			home:_parts().build:Close()
			expect(says("team")).toBe(true)
			expect(path.row.n).toBe(1) -- Big Mama and the one from the bridge: one more
			expect(Big:Pool(p)).toBe(3)

			Friends:Join(p, { line = "inklet", stuff = "ink", way = "giveBack" })
			expect(Big:Pool(p)).toBe(4) -- a new friend is a new light
			expect(says("done")).toBe(true)
			expect(phone:Until(12, function()
				return path.said == nil
			end) ~= nil).toBe(true)
			expect(layer:FindFirstChild("Path")).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
