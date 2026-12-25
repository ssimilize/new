-- A ranch as a field: the bell finds room, every way has something funny beside it, the table is set.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Field, Waves, Light, Play =
		t.Shared("Night", "Field"),
		t.Shared("Night", "Waves"),
		t.Shared("Night", "Light"),
		t.Shared("Night", "Play")
	local Verbs = t.Shared("Chain", "Verbs")
	local function act(recipe)
		return Verbs.of(recipe).act
	end
	local START = { p1 = { recipe = "work_mill", x = -14, z = 4, turn = 1, size = 1 } }
	local function town()
		local pieces = table.clone(START)
		for i, recipe in
			{
				"toon_slide",
				"toon_gong",
				"jelly_pudding",
				"toon_cannon",
				"plush_bed",
				"toon_tree",
				"clay_mud",
			}
		do
			local a = i / 7 * 2 * math.pi
			pieces["p" .. i + 1] = {
				recipe = recipe,
				x = math.round(math.sin(a) * 26),
				z = math.round(math.cos(a) * 26),
				turn = 0,
				size = 1,
			}
		end
		return pieces
	end
	local function play(pieces, night)
		local plan = Waves.of(night)
		local field = Field.new({ pieces = pieces, plan = plan, act = act })
		local book = Light.new({ hands = { [7] = Light.awake(4, 0, night) }, things = field.things })
		return Play.new({
			plan = plan,
			yard = field.yard,
			book = book,
			acts = field.acts,
			places = field.places,
		}),
			field,
			book
	end

	describe("Field", function()
		it("puts the bell in the middle, and beside what stands there", function()
			local x, z = Field.bell(START)
			expect(x * x + z * z < 12 * 12).toBe(true)
			local pieces = { p1 = { recipe = "toon_gong", x = x, z = z, turn = 0, size = 1 } }
			local a, b = Field.bell(pieces)
			expect((a - x) ^ 2 + (b - z) ^ 2 > 16).toBe(true)
		end)

		it("lends whoever has just moved in enough for each way, and never a thing without an act", function()
			for night = 1, 60, 7 do
				for _, pieces in { START, town() } do
					local one, field = play(pieces, night)
					for index in field.yard do
						local n = 0
						for id in field.places do
							n += if one.near[id][index].small then 1 else 0
						end
						assert(n >= 4, "night " .. night .. " way " .. index .. " has only " .. n)
					end
					for id, what in field.acts do
						expect(what ~= "plain" and field.things[id] ~= nil).toBe(true)
					end
				end
			end
		end)

		it("sets the table with all light there is, as it stood last time where it can", function()
			local one, field, book = play(town(), 12)
			local mine
			for id in field.things do
				mine = if field.lent[id] then mine else id
			end
			assert(mine, "nothing of her own plays")
			Field.table(field, one, 7, { [mine] = 2, p99 = 1 })
			expect(book.hands[7]).toBe(0)
			expect(book.things[mine].coming).toBe(3)
			one:Step(0.1)
			expect(Field.keep(field, book)[mine]).toBe(2)
			expect(book:Sum()).toBe(book.total)
			local again, field2 = play(town(), 12)
			Field.table(field2, again, 7, Field.keep(field, book))
			expect(Field.keep(field2, again.book)).toEqual(Field.keep(field, book))
		end)

		it(
			"leaves something asleep for a guest in every night, and light enough for her to wake it",
			function()
				for night = 1, 60, 7 do
					for _, pieces in { START, town() } do
						local one, field, book = play(pieces, night)
						Field.table(field, one, 7, {})
						local asleep = 0
						for _, thing in book.things do
							asleep += if thing.lights + thing.coming == 0 then 1 else 0
						end
						assert(asleep >= #field.yard, "night " .. night .. ": only " .. asleep .. " asleep")
					end
				end
			end
		)

		it("goes on piece by piece when it is asked to", function()
			local rests = 0
			Field.new({ pieces = town(), plan = Waves.of(30), act = act }, function()
				rests += 1
			end)
			expect(rests >= 6).toBe(true)
		end)
	end)
end
