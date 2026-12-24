-- HeroStudio, client: on a small phone nothing is cut off: cards under their ropes, the kinds of a page, the card of a parcel,
-- where a piece hangs.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start = require("./lib/Client")(t)

	-- Is `inner` wholly inside `outer`, up and down (and across)?
	local function inside(inner, outer, across: boolean?): boolean
		local a, b = inner.AbsolutePosition, outer.AbsolutePosition
		local c, d = a + inner.AbsoluteSize, b + outer.AbsoluteSize
		return a.Y >= b.Y - 0.5 and c.Y <= d.Y + 0.5 and (not across or a.X >= b.X - 0.5 and c.X <= d.X + 0.5)
	end

	describe("HeroStudio client, fit", function()
		it(
			"cards hang whole under their ropes, and the kinds of a page are whole with an arrow for the rest",
			function()
				local w = start()
				w.own:Open("hair")
				w.c:Advance(2.5, 1 / 15)
				local cards = 0
				for _, thing in w.find("Line"):GetDescendants() do
					if string.sub(thing.Name, 1, 6) == "Piece_" then
						cards += 1
						expect(inside(thing, w.find("Line"))).toBe(true)
					end
				end
				expect(cards > 0).toBe(true)
				for _, page in { "hair", "face", "outfit" } do
					w.click("Page_" .. page, 0.6)
					local paint = w.find("Paint")
					local seen = {}
					for _ = 1, 5 do
						local last = 0
						for _, thing in w.find("Slots"):GetChildren() do
							if string.sub(thing.Name, 1, 5) == "Slot_" or thing.Name == "MoreSlots" then
								seen[string.sub(thing.Name, 6)] = true
								last = math.max(last, thing.AbsolutePosition.X + thing.AbsoluteSize.X)
							end
						end
						expect(last <= paint.AbsolutePosition.X).toBe(true)
						if w.find("MoreSlots") then
							w.click("MoreSlots", 0.2)
						end
					end
					for _, info in t.Shared("HeroStudio", "Slots").PAGES do
						for _, slot in if info.id == page then info.slots else {} do
							if #t.Shared("HeroStudio", "Rows").Slot[slot] > 0 then
								expect(slot .. tostring(seen[slot])).toBe(slot .. "true")
							end
						end
					end
				end
			end
		)

		it("where a borrowed piece hangs is said on one line, in every language", function()
			local w = start()
			w.own:Open("back")
			w.c:Advance(1, 1 / 15)
			w.pull("Piece_wings_starfeather")
			w.click("Piece_wings_starfeather")
			local card = w.find("Borrowed")
			local how, get = card:FindFirstChild("How", true), card:FindFirstChild("Get", true)
			expect(inside(how, card, true) and inside(card:FindFirstChild("Way", true), card, true)).toBe(
				true
			)
			expect(how.AbsolutePosition.X + how.AbsoluteSize.X <= get.AbsolutePosition.X).toBe(true)
			local Sets, Text = t.Shared("HeroStudio", "Sets"), t.Shared("HeroStudio", "Text")
			local names, long = { "Dream worlds" }, {}
			for _, list in { Sets.List, t.Content("Worlds").List } do
				for _, row in list do
					table.insert(names, row.name)
				end
			end
			for _, tongue in { "en", "es", "pt" } do
				for _, name in names do
					local said = name
					for _, texts in { Text, t.Shared("Worlds", "Text") } do
						said = texts[tongue] and texts[tongue][name] or said
					end
					how.Text = said
					if not how.TextFits or how.TextBounds.Y > 22 then
						table.insert(long, said)
					end
				end
			end
			expect(long).toEqual({})
		end)

		it("the card of a parcel has eight pixels between everything", function()
			local w = start({ bag = { "wings/starfeather" } })
			w.Router:Open("HeroStudio.Unpack")
			for _ = 1, 80 do
				w.c:Advance(0.1, 1 / 15)
				if w.find("Later") then
					break
				end
			end
			w.c:Advance(1.2, 1 / 15)
			local card, keep, later = w.find("Found"), w.find("Keep"), w.find("Later")
			local bar
			for _, thing in card:GetDescendants() do
				if thing:IsA("GuiObject") and thing.Name == "Bar" then
					bar = thing
				end
			end
			local function gap(over, under): number
				return under.AbsolutePosition.Y - over.AbsolutePosition.Y - over.AbsoluteSize.Y
			end
			expect(bar ~= nil).toBe(true)
			expect(gap(bar, keep) >= 8).toBe(true)
			expect(gap(keep, later) >= 8).toBe(true)
			expect(inside(later, card, true)).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
