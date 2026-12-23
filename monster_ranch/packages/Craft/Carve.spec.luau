-- Carve: a face that is part of the body. Balls sit in hollows, nothing of the skin comes through, the mouth is a hole.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Shape, Craft = t.Package("Shape"), t.Package("Craft")
	local V = t.Roblox.Vector3.new

	local HEADS = {
		ball = function()
			return Shape.ball(V(100, 100, 100), 6)
		end,
		box = function()
			return Shape.box(V(100, 90, 80), { round = 24, steps = 4, cells = 5 })
		end,
		pot = function()
			return Shape.lathe(
				{ { 0, -50 }, { 30, -50 }, { 42, -10 }, { 40, 20 }, { 30, 45 }, { 0, 50 } },
				{ sides = 28, smooth = 2 }
			)
		end,
	}
	local MOODS = {
		{ mouth = "laugh", teeth = 2, wide = 1.8 },
		{ mouth = "grin", teeth = "row", lid = 0.35, angle = 1, brow = 14, nose = true },
		{ mouth = "o", lid = 0, angle = -1, brow = -10, wide = 0.9 },
		{ mouth = "smile", happy = true, nose = { wide = 0.6 } },
		{ mouth = "grump", lid = 0.5, look = { 1, 0.6 } },
		{ mouth = "wave", one = { lid = 1 } },
		{ mouth = false, look = { -1, -1 } },
	}
	local SIZE, Y = 20, 14

	local function each(fn)
		for name, make in HEADS do
			for i, mood in MOODS do
				local options = table.clone(mood)
				options.y, options.size = Y, SIZE
				local head = make():Paint(0xD9694A)
				local whole = head:Clone()
				local face = Craft.Faces.carve(whole, options)
				local before = whole:Clone()
				face.finish(whole)
				fn(string.format("%s, mood %d", name, i), head, before, whole, options, face)
			end
		end
	end
	local function open(options, side)
		local with = if side == 1 and options.one then options.one else options
		return not with.happy and (with.lid or 0) < 1
	end

	describe("Carve", function()
		it("sets eyeballs into hollows: the ball is in front of the skin, its edge behind it", function()
			each(function(name, _, before, whole, options)
				for _, side in { -1, 1 } do
					if open(options, side) then
						local x = side * SIZE * 0.66
						for _, at in { { 0, 0 }, { 0.2, 0 }, { -0.2, 0 }, { 0, -0.14 } } do
							local px, py = x + at[1] * SIZE, Y + at[2] * SIZE
							local skin, ball = before:Front(px, py), whole:Front(px, py)
							if not (ball and skin and ball > skin + SIZE * 0.1) then
								error(string.format("%s: no ball in the hollow at %.1f, %.1f", name, px, py))
							end
						end
					end
				end
			end)
		end)

		it("makes the mouth a hole and not a drawing", function()
			each(function(name, head, before, _, options)
				if options.mouth == "laugh" or options.mouth == "grin" or options.mouth == "o" then
					local low = if options.mouth == "o" then 0 else -SIZE * 0.2
					local y = Y - SIZE * 1.15 + low
					local floor, lip = before:Front(0, y), before:Front(0, Y - SIZE * 1.15 + SIZE * 0.75)
					if not (floor and lip and lip - floor > SIZE * 0.35 and head:Front(0, y) - floor > 0) then
						error(
							string.format("%s: the mouth is only %.1f deep", name, (lip or 0) - (floor or 0))
						)
					end
				end
			end)
		end)

		it("shapes the profile: muzzle and chin stand out of the body", function()
			each(function(name, head, before, _, options)
				if options.mouth and options.mouth ~= "o" then
					local y = Y - SIZE * 0.9
					local out = before:Front(0, y) - head:Front(0, y)
					if out < SIZE * 0.2 or out > SIZE then
						error(string.format("%s: the muzzle stands %.1f out", name, out))
					end
				end
			end)
		end)

		it("has no splinters and nothing inside out", function()
			each(function(name, _, _, whole)
				local bad = whole:Problems()
				if bad.flat > 0 or bad.inside > 0 then
					error(string.format("%s: %d flat, %d inside out", name, bad.flat, bad.inside))
				end
			end)
		end)

		it("costs at most 3400 triangles", function()
			each(function(name, head, _, whole)
				local count = (#whole.f - #head.f) / 3
				if count > 3400 then
					error(string.format("%s: %d triangles", name, count))
				end
			end)
		end)

		it(
			"comes with every craft: the skin gets it, balls and teeth stay clean, nothing grows over them",
			function()
				for _, world in { "toon", "jelly", "clay", "plush", "foil", "painted", "fluff", "moon" } do
					local options = {
						seed = 3,
						face = { y = Y, size = SIZE, mouth = "laugh", teeth = 2, iris = 0x3377CC },
					}
					local kept = table.clone(options)
					local pieces = Craft[world](HEADS.ball():Paint(0xD9694A), options)
					local shape = pieces[1].shape
					local z = shape:Front(SIZE * 0.66, Y)
					local seen = 0
					for i = 1, #shape.f, 3 do
						local a = shape.f[i]
						if
							math.abs(shape.x[a] - SIZE * 0.66) < 2
							and math.abs(shape.y[a] - Y) < 2
							and shape.z[a] > z - 1.5
						then
							seen += if shape.c[i] == 0x241726 then 1 else 0
						end
					end
					if seen == 0 then
						error(world .. ": something lies over the pupil")
					end
					expect(options.where).toBe(kept.where)
					expect(options.unit).toBe(nil)
				end
			end
		)

		it("says where a face has no place and which mouth it does not know", function()
			expect(pcall(Craft.Faces.carve, HEADS.ball(), { x = 300, size = 20 })).toBe(false)
			expect(pcall(Craft.Faces.carve, HEADS.ball(), { size = 20, mouth = "nothing" })).toBe(false)
		end)
	end)
end
