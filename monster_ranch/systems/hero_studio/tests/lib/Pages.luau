-- Taps every slot and every piece of these pages, one after the other, and says what complained.
return function(t)
	local FRAME = 1 / 15
	local Rows = t.Shared("HeroStudio", "Rows")
	local start = require("./Client")(t)
	return function(names: { string })
		local w = start()
		w.save.first = true
		w.own:Open()
		w.c:Advance(0.6, FRAME)
		local tapped = 0
		for _, page in t.Shared("HeroStudio", "Slots").PAGES do
			if not table.find(names, page.id) then
				continue
			end
			w.click("Page_" .. page.id, 0.3)
			for _, slot in page.slots do
				if #Rows.Slot[slot] > 0 then
					for _ = 1, 4 do -- only whole kinds are on the screen, the arrow brings the others
						if not w.find("Slot_" .. slot) then
							w.click("MoreSlots", 0.2)
						end
					end
					w.click("Slot_" .. slot, 0.2)
					for _, row in Rows.Slot[slot] do
						local cell = w.find("Piece_" .. slot .. "_" .. row.id)
						if cell then
							tapped += 1
							w.c:Click(cell)
							w.c:Advance(0.2, FRAME)
						end
					end
				end
			end
		end
		w.c:Advance(1, FRAME)
		return tapped, w.c:Problems({ "left out" })
	end
end
