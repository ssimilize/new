-- One thing on another and in another: where that is, what is refused, and which rooms are sewn together.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Stack, Rooms = t.Shared("Home", "Stack"), t.Shared("Home", "Rooms")
	local Things, Rules = t.Shared("Home", "Things"), t.Shared("Home", "Rules")
	local Vector3 = t.Roblox.Vector3
	local HOUSE = "toon/cottage"

	local function piece(recipe, x, z, size, more)
		local one = { recipe = recipe, x = x, z = z, turn = 0, size = size }
		for key, value in more or {} do
			one[key] = value
		end
		return one
	end
	local function high(id, size)
		return (Stack.top(id)) * Things.scale(Things.get(id), size)
	end
	local function near(a, b)
		return math.abs(a - b) < 0.01
	end

	describe("Home, one on another", function()
		it("makes a keepsake as large as a horse, whatever its model was made in", function()
			for id in t.Shared("Home", "Keeps") do
				local thing = Things.get("dream_" .. id)
				local scale = Things.scale(thing, 1)
				expect(thing.radius * scale <= 11.01 and thing.height * scale <= 8.01).toBe(true)
				expect(Things.scale(thing, 2) > scale).toBe(true)
			end
			expect(Things.get("made_flower").natural).toBe(0)
			expect(Things.get("made_nothing")).toBeNil()
		end)

		it("lets nobody stand in anybody", function()
			local spots = {}
			for index = 1, 12 do
				local r = if index % 3 == 0 then 3.4 else 1.2
				local x, z = Rules.room(spots, "w" .. index, 5, -4, r)
				spots["w" .. index] = { x, z, r }
			end
			expect(spots.w1[1] == 5 and spots.w1[2] == -4).toBe(true)
			for a, one in spots do
				for b, two in spots do
					if a ~= b then
						local far = math.sqrt((one[1] - two[1]) ^ 2 + (one[2] - two[2]) ^ 2)
						expect(far >= one[3] + two[3] - 1e-6).toBe(true)
					end
				end
			end
			local x, z = Rules.room(spots, "w1", 5, -4, 1.2) -- its own spot is no obstacle
			expect(x == 5 and z == -4).toBe(true)
		end)

		it("carries along what stands on it when it grows and turns", function()
			local pieces = {
				p1 = piece(HOUSE, 10, 6, 2),
				p2 = piece("toon_box", 1, 0, 1, { on = "p1", at = "top" }),
				p3 = piece("toon/sheep", 0, 0, 0, { on = "p2", at = "top" }),
			}
			local low = Stack.spot(pieces, "p3")
			expect(near(low.y, high(HOUSE, 2) + high("toon_box", 1))).toBe(true)
			expect(low.x > 10 and near(low.z, 6)).toBe(true)
			pieces.p1.size, pieces.p1.turn = 3, 2
			local tall = Stack.spot(pieces, "p3")
			expect(near(tall.y, high(HOUSE, 3) + high("toon_box", 1))).toBe(true)
			expect(near(tall.x, 10) and tall.z < 6).toBe(true) -- a quarter turn takes what lay to the right to the back
			expect(tall.turn).toBe(2)
			expect(Stack.all(pieces, "p1")).toEqual({ "p1", "p2", "p3" })
			local root, below = Stack.root(pieces, "p3")
			expect(root).toBe("p1")
			expect(below).toBe(2)
			-- Half grown it stands half as high.
			local half = Stack.spot(pieces, "p2", function(slot)
				return slot == "p1" and 1 or nil
			end)
			expect(near(half.y, (Stack.top(HOUSE)))).toBe(true)
		end)

		it("says no to circles, taken places, the thirteenth and the moon", function()
			local pieces = { p1 = piece("toon/cottage", 0, 0, 0) }
			for index = 2, 12 do
				local on = "p" .. index - 1
				expect(Stack.may(pieces, nil, HOUSE, 0, { on = on, at = "top" })).toBe(true)
				pieces["p" .. index] = piece(HOUSE, 0, 0, 0, { on = on, at = "top" })
			end
			expect(Stack.may(pieces, nil, HOUSE, 0, { on = "p12", at = "top" })).toBe(false)
			expect(Stack.may(pieces, nil, HOUSE, 0, { on = "p1", at = "top" })).toBe(false) -- taken
			expect(Stack.may(pieces, nil, HOUSE, 0, { on = "p1", at = "top", x = 1 })).toBe(true)
			expect(Stack.may(pieces, nil, HOUSE, 0, { on = "p1", at = "top", x = 3 })).toBe(false)
			expect(Stack.may(pieces, "p2", HOUSE, 0, { on = "p9", at = "top", x = 1 })).toBe(false) -- on itself
			expect(Stack.may(pieces, "p2", HOUSE, 0, { on = "p2", at = "top" })).toBe(false)
			expect(Stack.may(pieces, nil, "work_oven", 1, { on = "p1", at = "top", x = 1 })).toBe(false)
			-- Slim ones become as high as a hill, 96 studs each: a fourth would touch the moon. A cottage is too wide for that.
			local slim = "neon/mic"
			local tower = {
				p1 = piece(slim, 0, 0, 3),
				p2 = piece(slim, 0, 0, 3, { on = "p1", at = "top" }),
				p3 = piece(slim, 0, 0, 3, { on = "p2", at = "top" }),
			}
			expect(Stack.may(tower, nil, slim, 3, { on = "p3", at = "top" })).toBe(false)
			expect(Stack.may(tower, nil, slim, 0, { on = "p3", at = "top" })).toBe(true)
			expect(Stack.free(pieces, HOUSE, 0, "p1", "top")).toEqual({ on = "p1", at = "top", x = -1, z = 0 })
		end)

		it("puts a heart and eight small things into a room, and tucks them in when it shrinks", function()
			local pieces = { p1 = piece(HOUSE, 0, 0, 2) }
			expect(Stack.hollow(HOUSE)).toBe(true)
			expect(Stack.hollow("toon_piano")).toBe(false)
			expect(Stack.may(pieces, nil, "toon_piano", 2, { on = "p1", at = "heart" })).toBe(false)
			expect(Stack.may(pieces, nil, "toon_piano", 1, { on = "p1", at = "heart" })).toBe(true)
			pieces.p2 = piece("toon_piano", 0, 0, 1, { on = "p1", at = "heart" })
			expect(Stack.free(pieces, "toon_bowl", 1, "p1", "heart")).toBeNil()
			for index = 3, 10 do
				local where = Stack.free(pieces, "toon/sheep", 0, "p1", "shelf")
				pieces["p" .. index] = piece("toon/sheep", 0, 0, 0, where)
				local spot = Stack.spot(pieces, "p" .. index)
				expect(math.sqrt(spot.x ^ 2 + spot.z ^ 2) < Stack.ROOMS[3][1] / 2).toBe(true)
			end
			expect(Stack.free(pieces, "toon/sheep", 0, "p1", "shelf")).toBeNil()
			expect(Stack.may(pieces, nil, "toon/sheep", 0, { on = "p1", at = "corner" })).toBe(false) -- only in a hall
			expect(Stack.tucked(pieces, "p2")).toBe(false)
			pieces.p1.size = 1
			expect(Stack.tucked(pieces, "p2")).toBe(true)
			expect(Stack.tucked(pieces, "p3")).toBe(true)
			-- Four, each in the last one.
			local nested = { p1 = piece(HOUSE, 0, 0, 3) }
			for size = 2, 0, -1 do
				local on = "p" .. 3 - size
				expect(Stack.may(nested, nil, HOUSE, size, { on = on, at = "heart" })).toBe(true)
				nested["p" .. 4 - size] = piece(HOUSE, 0, 0, size, { on = on, at = "heart" })
			end
			expect(Stack.may(nested, nil, HOUSE, 0, { on = "p4", at = "heart" })).toBe(false)
			expect(#Rooms.list(nested)).toBe(3)
		end)

		it("furnishes a house, and her own things come first", function()
			local pieces = { p1 = piece(HOUSE, 0, 0, 2) }
			local function there(nights, ways)
				local has, count = {}, 0
				for _, nook in Rooms.furnish(pieces, "p1", nights, ways) do
					has[string.match(nook.recipe, "home_(%a+)")] = nook
					count += 1
				end
				return has, count
			end
			local has, count = there(false, {})
			expect(count).toBe(8)
			expect(has.hearth.frame.X < -5 and has.hearth.frame.Z < -5).toBe(true) -- in the corner at the back
			expect(has.bed.frame.X > 5).toBe(true)
			-- Everything looks into the room.
			for name, nook in has do
				if name ~= "pennants" then
					local at = nook.frame.Position * Vector3.new(1, 0, 1)
					expect(nook.frame:VectorToWorldSpace(Vector3.zAxis):Dot(at) < 0).toBe(true)
				end
			end
			pieces.p2 = piece("toon/sheep", 0, 0, 0, { on = "p1", at = "shelf", n = 6 })
			has, count = there(false, {})
			expect(has.hearth).toBeNil()
			expect(count).toBe(7)
			expect(there(true, {}).pennants).toBeNil() -- there the nights hang
			has = there(false, { { u = 1, v = 0, wide = 4 } }) -- a house next door, to the right
			expect(has.bed).toBeNil()
			expect(has.sill.frame.X < 0).toBe(true)
			expect(has.picture ~= nil).toBe(true)
		end)

		it("sews houses together that stand beside and on each other", function()
			local wide = Things.get(HOUSE).radius * Things.scale(Things.get(HOUSE), 2)
			local pieces = {
				p1 = piece(HOUSE, 0, 0, 2),
				p2 = piece(HOUSE, 2 * wide + 3, 0, 2),
				p3 = piece(HOUSE, 0, 0, 2, { on = "p2", at = "top" }),
				p4 = piece(HOUSE, -2 * wide - 9, 0, 2),
				p5 = piece("toon_piano", 0, 30, 2),
			}
			expect(Rooms.list(pieces)).toEqual({ "p1", "p2", "p3", "p4" })
			local ways = {}
			for _, seam in Rooms.seams(pieces) do
				ways[seam.a .. seam.b] = seam.way
			end
			expect(ways).toEqual({ p1p2 = "beside", p2p3 = "above" })
			expect(Rooms.house(pieces, "p3")).toEqual({ "p3", "p2", "p1" })
			local above, below = Rooms.poles(pieces, "p2", 1)
			expect(above).toBe("p3")
			expect(below).toBeNil()
			above, below = Rooms.poles(pieces, "p3", 1)
			expect(above).toBeNil()
			expect(below).toBe("p2")
			expect((Rooms.poles(pieces, "p2", 2))).toBeNil() -- too large for up there
			expect(Rooms.house(pieces, "p4")).toEqual({ "p4" })
			pieces.p2.size = 0
			expect(#Rooms.seams(pieces)).toBe(0)
			expect(Rooms.heart(pieces, "p1")).toBeNil()
		end)
	end)
end
