-- The Tower screen: floors, shadows, the own flag, who lives where, in three languages.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fly = require("./Flights")(t)
	local world, inside, Laws, FRAME = fly.world, fly.inside, fly.Laws, fly.FRAME

	describe("Tower screen", function()
		it("shows floors, shadows and the own flag, and who lives where", function()
			local c = world({ save = { open = 3, best = 610 } })
			c:Open("Worlds.Tower")
			c:Advance(0.6, FRAME)
			expect(c:HasText("Clay Canyon")).toBe(true)
			expect(c:HasText("Plush Hills")).toBe(false)
			expect(c:HasText("610 m")).toBe(true)
			c:Click(c.playerGui:FindFirstChild("Floor2", true))
			c:Advance(0.2, FRAME)
			local home = c.playerGui:FindFirstChild("Home", true)
			expect(c:HasText("Jelly Lagoon", home)).toBe(true)
			expect(home:FindFirstChild("bubblin", true) ~= nil).toBe(true)
			c:Click(c.playerGui:FindFirstChild("Floor4", true))
			c:Advance(0.2, FRAME)
			expect(c:HasText("Fly up to 1 km", home)).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
			local before = #c.playerGui:GetDescendants()
			for _ = 1, 3 do
				c:Close()
				c:Advance(0.6, FRAME)
				c:Open("Worlds.Tower")
				c:Advance(0.6, FRAME)
			end
			expect(#c.playerGui:GetDescendants() <= before).toBe(true)
		end)

		it(
			"shows the others at their height with a crown on the highest, and the narrow tower leads there",
			function()
				local c = world({ save = { open = 3, best = 610 } })
				local h, mates = c.server, {}
				for index, metres in { 200, 4000 } do
					local mate = h:Join(700 + index, "Mate" .. index)
					mates[index] = mate
					local there = c.Instance.new("Player")
					there.Name, there.DisplayName, there.UserId = mate.Name, mate.Name, mate.UserId
					there.Parent = c.world.game:GetService("Players")
					h:System("Worlds"):Reach(mate, metres)
				end
				h.kernel.State:FlushAll()
				c:Open("Worlds.Tower")
				c:Advance(1, FRAME)
				local gui = c.playerGui
				local function mark(player): any
					return gui:FindFirstChild("Mark" .. player.UserId, true)
				end
				expect(mark(mates[2]).Position.Y.Offset < mark(mates[1]).Position.Y.Offset).toBe(true)
				expect(mark(mates[2]):FindFirstChild("Crown", true) ~= nil).toBe(true)
				expect(mark(mates[1]):FindFirstChild("Crown", true)).toBe(nil)
				expect(mark(c.player)).toBe(nil) -- the own mark is the flag
				-- The narrow tower: the first floor, then far up.
				local picture = gui:FindFirstChild("Picture", true)
				c:Click(gui:FindFirstChild("Slim1", true))
				c:Advance(0.2, FRAME)
				local bottom = picture.CanvasPosition.Y
				c:Click(gui:FindFirstChild("Slim9", true))
				c:Advance(0.2, FRAME)
				expect(picture.CanvasPosition.Y < bottom).toBe(true)
				-- Who leaves takes the mark along, and while the screen is open the next one wins the crown.
				h:Leave(mates[2])
				h.kernel.State:FlushAll()
				c:Advance(0.2, FRAME)
				expect(mark(mates[2])).toBe(nil)
				expect(mark(mates[1]):FindFirstChild("Crown", true)).toBe(nil)
				h:System("Worlds"):Reach(mates[1], 900)
				h.kernel.State:FlushAll()
				c:Advance(0.2, FRAME)
				expect(mark(mates[1]):FindFirstChild("Crown", true) ~= nil).toBe(true)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("speaks Spanish and Portuguese", function()
			for locale, words in { ["es-mx"] = "Prados Toon", ["pt-br"] = "Campos Toon" } do
				local c = world({ save = { open = 11, best = Laws.metres(10.4) }, localeId = locale })
				c:Open("Worlds.Tower")
				c:Advance(0.5, FRAME)
				expect(c:HasText(words)).toBe(true)
				for place = 1, 13 do
					c:Click(c.playerGui:FindFirstChild("Floor" .. place, true))
					c:Advance(0.1, FRAME)
				end
				local gaps = inside(c, function()
					return c.kernel.Core.UI.Gaps()
				end)
				local list = {}
				for key, value in gaps do
					table.insert(list, tostring(if type(key) == "number" then value else key))
				end
				expect(table.concat(list, "; ")).toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		end)
	end)
end
