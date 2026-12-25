-- The look: whatever comes in, a whole hero comes out, and a short code brings back the same one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Numbers = t.Shared("HeroStudio", "Numbers")
	local Look, Rows, Slots, Colours =
		t.Shared("HeroStudio", "Look"),
		t.Shared("HeroStudio", "Rows"),
		t.Shared("HeroStudio", "Slots"),
		t.Shared("HeroStudio", "Colours")

	local function dice(seed)
		local at = seed * 7919 + 17
		return function(a, b)
			at = (at * 16807) % 2147483647
			return a + at % (b - a + 1)
		end
	end
	local function all()
		return true
	end

	-- Codes as version 1 wrote them on 24 Dec 2026, with what each said then. Saved outfits are these strings: whatever the
	-- format becomes, they are read like this for ever. Never write them anew from Look.code.
	local KEPT = {
		{
			"BDBBANRJULC17",
			"2 2.52.10.55.19.27.1.47.13.28.42 bottom=cloudbloomers brows=soft eyes=star gloves=spark hair=bedhead shoes=rubberfeet top=hatchlingtee",
		},
		{
			"BHDDBNRJUA7",
			"4 4.10.51.16.38.33.3.45.36.28.11 bottom=cloudbloomers brows=soft eyes=star hair=bedhead shoes=rubberfeet top=hatchlingtee",
		},
		{
			"BRFDTnTSPLraPALiXjNBdDAYTXDMB6L5wzy72AuQ",
			"8 8.22.21.24.38.33.64.5.50.3.62 awakening=tinyterror bottom=paradetin brows=feathers ears=lanternfox entrance=firstcheese eyes=sleepy fabric=ice glasses=moonwire gloves=switchgloves hair=hallpigtails halo=starcrown makeup=pearls marks=plaster mask=windscarf neck=duckonduty pack=lostluggage shoes=moontoes top=zipgrin wings=thousandwishes",
		},
		{
			"BHXPGNkSfSCvP021aA0EnRNQj4i+kae16waoV",
			"4 4.50.11.55.62.35.34.39.25.26.33 aura=readyornot bottom=paradetin brows=stars cape=mapcoat ears=lanternfox entrance=firstcheese eyes=proud glasses=pixelshades hair=bedhead hand=lantern makeup=wings marks=plaster pack=softplates pupils=wide shoes=stonerings tail=koitail top=firstdraft trail=reel",
		},
		{
			"BPDCivmdLNRJUcq*ah1AiEJCWcABDAJ*t5",
			"7 7.10.51.16.38.33.33.45.36.28.11 bottom=cloudbloomers brows=soft eyes=star fabric=stripes friend=crumb hair=bedhead paint.top.9.3.21.galaxy paint.wings.1.2.4. shoes=rubberfeet top=hatchlingtee wings=goodwind",
		},
	}
	-- What a look says, as one line that can stand in this file.
	local function tell(look)
		local out = {}
		for _, part in Look.PARTS do
			table.insert(out, tostring(look[part]))
		end
		local worn = {}
		for slot, id in look.wear do
			table.insert(worn, slot .. "=" .. id)
		end
		for slot, colours in look.paint or {} do
			local row = { "paint." .. slot }
			for _, part in Look.PAINT do
				table.insert(row, tostring(colours[part]))
			end
			table.insert(row, colours.fabric or "")
			table.insert(worn, table.concat(row, "."))
		end
		table.sort(worn)
		return tostring(look.skin) .. " " .. table.concat(out, ".") .. " " .. table.concat(worn, " ")
	end

	describe("HeroStudio look", function()
		it("a code saved long ago is read for ever, as it was meant", function()
			for _, row in KEPT do
				local look = Look.read(row[1])
				expect(look ~= nil).toBe(true)
				expect(tell(look)).toBe(row[2])
			end
			-- A format nobody has written yet is nothing, not a wrong hero.
			expect(Look.read("C" .. string.sub(KEPT[1][1], 2))).toBeNil()
		end)

		it("finds every piece by its file, with a slot, a name and a way to get it", function()
			expect(#Rows.List >= 18).toBe(true)
			for _, row in Rows.List do
				expect(Slots.ById[row.slot] ~= nil).toBe(true)
				expect(#row.name > 0).toBe(true)
				expect(row.way.kind ~= nil).toBe(true)
			end
			for i = 1, Slots.MUST do
				local first = Rows.Slot[Slots.LIST[i].id][1]
				expect(first.way.kind).toBe("start")
			end
			expect(#Colours.BOX).toBe(64)
		end)

		it("a short code brings back the same look", function()
			local longest, sum = 0, 0
			for seed = 1, 100 do
				local look = Look.dice(Look.first(seed), dice(seed), {}, all)
				if seed % 3 == 0 then
					look.main = seed % 64 + 1
				end
				local code = Look.code(look)
				longest, sum = math.max(longest, #code), sum + #code
				local back = Look.read(code)
				expect(back ~= nil).toBe(true)
				expect(Look.code(back)).toBe(code)
				for _, slot in Slots.LIST do
					expect(back.wear[slot.id]).toBe(look.wear[slot.id])
				end
				expect(Look.dress(look)).toBe(Look.dress(back))
			end
			print("codes: longest " .. longest .. ", middle " .. sum / 100)
			-- A piece without a number yet is written by its name; tools/numbers gives it one.
			local first, numbered = Look.first(1), true
			for slot, id in first.wear do
				numbered = numbered and table.find(Numbers[slot] or {}, id) ~= nil
			end
			expect(not numbered or #Look.code(first) <= 16).toBe(true)
			expect(
				Look.read(
					" "
						.. string.sub(Look.code(Look.first(2)), 1, 6)
						.. "-"
						.. string.sub(Look.code(Look.first(2)), 7)
				) ~= nil
			).toBe(true)
		end)

		it("every feature of the face stays in a code, and what says first = true leads its slot", function()
			for _, row in Rows.List do
				if row.first then
					expect(Rows.Slot[row.slot][1].first).toBe(true)
				end
				if Slots.ById[row.slot].kind == "face" then
					local look = Look.first(1)
					look.wear[row.slot] = row.id
					expect(Look.read(Look.code(look)).wear[row.slot]).toBe(row.id)
				end
			end
		end)

		it("rubbish never breaks a hero", function()
			for _, bad in
				{ nil, 5, "", "hello", string.rep("B", 70), string.rep("x", 5000), {}, "BAAAAAAAAAAAA" }
			do
				expect(Look.read(bad)).toBe(nil)
			end
			local code = Look.code(Look.first(1))
			local broken = 0
			for i = 1, #code do
				local other = if string.sub(code, i, i) == "Q" then "R" else "Q"
				if Look.read(string.sub(code, 1, i - 1) .. other .. string.sub(code, i + 1)) == nil then
					broken += 1
				end
			end
			expect(broken).toBe(#code)
			local look, dropped = Look.clean({
				skin = 999,
				hair = 0 / 0,
				main = "red",
				glow = 2.5,
				wear = { wings = "nobody", top = {}, hair = "spark", hacker = "x" },
			})
			expect(Look.code(look)).toBe(Look.code(Look.clean({ wear = { hair = "spark" } })))
			expect(dropped[1]).toBe("wings/nobody")
			expect(Look.clean("what").wear.shoes ~= nil).toBe(true)
			local mine = Look.clean({ wear = { wings = "starfeather" } }, function()
				return false
			end)
			expect(mine.wear.wings).toBe(nil)
			expect(mine.wear.hair ~= nil).toBe(true)
		end)

		it(
			"single pieces keep colours of their own: in the code, on her, and until another piece comes",
			function()
				local look = Look.first(1)
				look.wear.top, look.wear.bottom = "varsity", nil
				local slots = {}
				for _, slot in Slots.LIST do
					if look.wear[slot.id] and Look.paints(slot.id) then
						table.insert(slots, slot.id)
					end
				end
				expect(#slots >= 2).toBe(true)
				local one, two = slots[1], slots[2]
				look.paint = {
					[one] = { main = 9, second = 3, accent = 21 },
					[two] = { main = 1, second = 2, accent = 4 },
				}
				look = Look.clean(look)
				local code = Look.code(look)
				expect(#code <= 140).toBe(true)
				local back = Look.read(code)
				expect(back.paint).toEqual(look.paint)
				expect(Look.code(back)).toBe(code)
				local dress = Look.dress(back)
				expect(dress.paints[one].main).toBe(Colours.BOX[9].hex)
				expect(dress.colours.main).toBe(Colours.BOX[back.main].hex)
				-- What is not worn, what cannot be painted and numbers without a colour are left out.
				local bad = Look.copy(back)
				bad.paint = {
					hair = { main = 1, second = 1, accent = 1 },
					[one] = { main = 999, second = 1, accent = 1 },
				}
				expect((Look.clean(bad)).paint).toBeNil()
				-- Without any the code is as long as it always was.
				local plain = Look.copy(back)
				plain.paint = nil
				expect(#Look.code(plain) < #code).toBe(true)
			end
		)

		it(
			"a fabric for all, another one for a single piece: in the code, on her, and only when it is hers",
			function()
				for _, row in Rows.Slot.fabric do
					expect(t.Package("Wear").Stuff.new(row.id, Look.dress(Look.first(1)).colours) ~= nil).toBe(
						true
					)
				end
				expect(#Rows.Slot.fabric).toBe(#t.Package("Wear").Stuff.IDS)
				local look = Look.first(1)
				local plain = Look.dress(Look.copy(look))
				look.wear.fabric = "stripes"
				look.paint = {
					top = { main = 9, second = 3, accent = 21, fabric = "galaxy" },
					shoes = { main = 1, second = 2, accent = 4 },
				}
				look = Look.clean(look)
				local back = Look.read(Look.code(look))
				expect(back).toEqual(look)
				local dress = Look.dress(back)
				expect(dress.fabric).toBe("stripes")
				expect(dress.shape.fabric).toBe("stripes")
				expect(dress.paints.top.fabric).toBe("galaxy")
				expect(dress.paints.shoes.fabric).toBeNil()
				expect(dress.shape ~= plain.shape).toBe(true)
				local mine, dropped = Look.clean(look, function(path)
					return Rows.ById[path].way.kind == "start"
				end)
				expect(mine.wear.fabric).toBe("stripes")
				expect(mine.paint.top.fabric).toBeNil()
				expect(mine.paint.top.main).toBe(9)
				expect(table.find(dropped, "fabric/galaxy") ~= nil).toBe(true)
			end
		)

		it("another effect or another dance is no other figure: it is not sewn again", function()
			local a, b = Look.first(1), Look.first(1)
			b.wear.dance, b.wear.pose = "starshuffle", "star"
			local first, second = Look.dress(a), Look.dress(b)
			expect(first ~= second).toBe(true)
			expect(first.shape).toBe(second.shape)
			expect(first.pieces).toBe(second.pieces)
			b.main = if b.main == 5 then 6 else 5
			expect(Look.dress(b).shape ~= first.shape).toBe(true)
		end)

		it("dice leave alone what is locked and give only what one has", function()
			local from = Look.first(2)
			for seed = 1, 60 do
				local look = Look.dice(from, dice(seed), { hair = true, face = true }, function(path)
					return Rows.ById[path].way.kind == "start"
				end)
				expect(look.hair).toBe(from.hair)
				expect(look.wear.hair).toBe(from.wear.hair)
				expect(look.eye).toBe(from.eye)
				expect(look.wear.wings).toBe(nil)
				expect(look.wear.top ~= nil).toBe(true)
			end
		end)
	end)
end
