-- HeroStudio in the open world: every page is of cloth and fits a phone and a tablet.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local start, FRAME = require("./lib/Wild")(t), 1 / 15

	local function count(root)
		local many = 0
		for _, one in root:GetDescendants() do
			many += if one:IsA("GuiObject") then 1 else 0
		end
		return many
	end

	describe("HeroStudio client in the open world", function()
		it("every page of the wardrobe is of cloth, on a phone and on a tablet", function()
			for _, size in { Vector2.new(568, 320), Vector2.new(1024, 768) } do
				local w = start({ known = true, viewport = size })
				w.own:Open("outfit")
				w.c:Advance(1, FRAME)
				for _, page in { "face", "hair", "outfit", "back", "motion", "sets" } do
					w.click("Page_" .. page, 0.5)
					local many = count(w.find("HeroStudio"))
					if size.X < 600 then
						expect(many < 1400).toBe(true)
					end
				end
				w.click("Page_outfit")
				w.click("Paint")
				w.click("Pot_3")
				w.click("Tool_Hangers")
				w.click("Close", 1.4)
				expect(w.c:Problems({ "left out" })).toEqual({})
			end
		end)
	end)
end
