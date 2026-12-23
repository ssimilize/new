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
