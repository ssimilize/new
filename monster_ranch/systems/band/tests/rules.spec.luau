-- Band, the rules: a place for everybody, recordings as text, the beat, and a part for every line.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Band", "Rules")
	local Config = t.Shared("Band", "Config")
	local Text = t.Shared("Band", "Text")
	local Lines = t.Content("Lines")

	local function stage(rows)
		local seats = {}
		for part, row in rows do
			seats[part] = { user = row[1], name = "", line = row[2], kg = 20 }
		end
		return seats
	end

	describe("Band rules", function()
		it("every line has a part, notes and a drum, and any four worlds fill the stage", function()
			local parts = {}
			for _, line in Lines.List do
				local row = Config.LINES[line.id]
				expect(row ~= nil).toBe(true)
				expect(table.find(Config.PARTS, row.part) ~= nil).toBe(true)
				parts[row.part] = (parts[row.part] or 0) + 1
				for _, part in Config.PARTS do
					local name = Rules.sound(line.id, part)
					expect(Text.es[name] ~= nil and Text.pt[name] ~= nil).toBe(true)
				end
			end
			for _, part in Config.PARTS do
				expect((parts[part] or 0) >= 3).toBe(true)
			end
		end)

		it("puts a pet where she likes it best, then anywhere", function()
			expect((Rules.place({}, 1, "pebblet"))).toBe("drum")
			expect((Rules.place({}, 1, "pebblet", "tune"))).toBe("tune")
			local seats = stage({ drum = { 2, "castlet" } })
			expect((Rules.place(seats, 1, "pebblet"))).toBe("bass")
			-- A wish for a taken place is no way to get it.
			expect((Rules.place(seats, 1, "pebblet", "drum"))).toBe("bass")
			-- My own pet there makes room, and one who is here moves.
			expect((Rules.place(seats, 2, "budling", "drum"))).toBe("drum")
			expect((Rules.place(seats, 2, "castlet", "arp"))).toBe("arp")
		end)

		it("makes room for a friend, and never takes somebody's only pet", function()
			local full = {}
			for index, part in Config.PARTS do
				full[part] = { 1, Lines.List[index].id }
			end
			local part, leaves = Rules.place(stage(full), 2, "pebblet")
			expect(part ~= nil and part == leaves).toBe(true)
			expect(Rules.place(stage(full), 1, "gravitoad")).toBe(nil)
			full.choir, full.shake, full.arp = { 2, "pebblet" }, { 2, "budling" }, { 2, "inklet" }
			-- 5 to 3: one more for the second is fair, 4 to 4; then it is even.
			expect(select(2, Rules.place(stage(full), 2, "castlet")) ~= nil).toBe(true)
			full.chop = { 2, "castlet" }
			expect(Rules.place(stage(full), 2, "mossbun")).toBe(nil)
			for index, name in Config.PARTS do
				full[name] = { index, "pebblet" }
			end
			expect(Rules.place(stage(full), 9, "pebblet")).toBe(nil)
		end)

		it("writes a recording as 64 letters and reads it back", function()
			local steps = {}
			for index = 1, 32 do
				steps[index] = { e = index % 11, hit = index % 4 == 1 }
			end
			local way = Rules.pack(steps)
			expect(#way).toBe(64)
			expect(Rules.isWay(way)).toBe(true)
			expect(Rules.unpack(way)).toEqual(steps)
			for _, bad in { "", string.rep("5", 64), string.rep("b0", 32), string.rep("50", 31), way .. "50" } do
				expect(Rules.isWay(bad)).toBe(false)
			end
			expect(Rules.isWay(nil)).toBe(false)
		end)

		it("hears how close to the beat a thumb came", function()
			expect(Rules.judge(12.05)).toBe(3)
			expect(Rules.judge(11.9)).toBe(3)
			expect(Rules.judge(12.2)).toBe(2)
			expect(Rules.judge(12.5)).toBe(1)
		end)
	end)
end
