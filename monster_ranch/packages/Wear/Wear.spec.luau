-- Wear: what the hero is made of holds together: closed forms, four bones at most, feet on the ground, hair that settles.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Bind = t.Package("Wear.Bind")
	local Thin = t.Package("Wear.Thin")
	local Figure, Loft, Lock, Shape, Poses, Sway =
		Wear.Figure, Wear.Loft, Wear.Lock, Wear.Shape, Wear.Poses, Wear.Sway
	local V = t.Roblox.Vector3.new
	local CFrame = t.Roblox.CFrame

	local function finite(v): boolean
		local sum = v.X + v.Y + v.Z
		return sum == sum and math.abs(sum) < 1e4
	end

	describe("Forms", function()
		local forms = {
			hoop = function()
				return Loft.hoop(1.6, 0.12, 0.06, { sides = 24, colour = 0xFFFFFF })
			end,
			ring = function()
				return Loft.ring(
					{ y = 0, wide = 0.5, high = 0.2, thick = 0.05 },
					{ sides = 16, colour = 0xFFFFFF }
				)
			end,
			star = function()
				return Loft.star(0.4, 0.5, 0.1, 0xFFFFFF)
			end,
			zig = function()
				return Lock.zig(
					{ V(0, 0, 0), V(0.2, 0.4, 0), V(-0.1, 0.8, 0.1), V(0, 1.2, 0) },
					0.1,
					0xFFFFFF
				)
			end,
			lock = function()
				return Lock.make({
					path = { V(0, 0, 0), V(0, 0.5, 0.1), V(0.2, 1, 0.3), V(0.5, 1.4, 0.2) },
					wide = { 0.2, 0.4, 0.3, 0 },
					out = V(0, 0, 1),
					colour = 0xFF0000,
				})
			end,
		}
		for name, make in forms do
			it("the " .. name .. " has its outside out and no holes that show", function()
				local shape = make()
				expect(#shape.f > 0).toBe(true)
				expect(#shape.f % 3).toBe(0)
				for i = 1, #shape.x do
					expect(finite(V(shape.x[i], shape.y[i], shape.z[i]))).toBe(true)
				end
				if name ~= "zig" then -- its two ends are points
					expect(shape:Volume() > 0).toBe(true)
				end
			end)
		end
	end)

	describe("Thin", function()
		local function edges(shape): number
			local open = {}
			local f = shape.f
			for i = 1, #f, 3 do
				for e = 0, 2 do
					local a, b = f[i + e], f[i + (e + 1) % 3]
					local key = math.min(a, b) * 1e6 + math.max(a, b)
					open[key] = (open[key] or 0) + (if a < b then 1 else -1)
				end
			end
			local n = 0
			for _, value in open do
				n += if value ~= 0 then 1 else 0
			end
			return n
		end

		it("takes triangles away without a hole and without changing the size", function()
			local ball = Shape.ball(V(2, 2, 2), 12)
			local before, volume = #ball.f // 3, ball:Volume()
			expect(edges(ball)).toBe(0)
			local thin = Thin.shape(ball, 0.02)
			expect(#thin.f // 3 < before * 0.8).toBe(true)
			expect(edges(thin)).toBe(0)
			expect(math.abs(thin:Volume() / volume - 1) < 0.04).toBe(true)
		end)

		it("goes down to the number it is told", function()
			local ball = Shape.ball(V(2, 2, 2), 12)
			local thin = Thin.shape(ball, 0.02, { most = 80 })
			if #thin.f // 3 > 80 or #thin.f // 3 < 8 then
				error("left: " .. #thin.f // 3 .. " of " .. #ball.f // 3)
			end
			expect(edges(thin)).toBe(0)
		end)

		it("keeps the rings of a joint that bends", function()
			local tube = Shape.tube(
				{ V(0, 0, 0), V(0, 1, 0), V(0, 2, 0), V(0, 3, 0), V(0, 4, 0) },
				0.4,
				{ cap = "round" }
			)
			local function bend(_, y, _, out): number
				local share = math.clamp((y - 1.4) / 1.2, 0, 1)
				out[1], out[2], out[3], out[4] = 1, 1 - share, 2, share
				return 2
			end
			local loose = Thin.shape(tube, 0.05)
			local held = Thin.shape(tube, 0.05, { bind = bend, soft = 0.12 })
			local function middle(shape): number
				local n = 0
				for _, y in shape.y do
					n += if y > 1.4 and y < 2.6 then 1 else 0
				end
				return n
			end
			expect(middle(held) >= middle(loose)).toBe(true)
			expect(middle(held) > 0).toBe(true)
		end)

		it("leaves a border between two colours where it is", function()
			local sheet = Shape.ball(V(2, 2, 2), 10)
			for i = 1, #sheet.f, 3 do
				local y = (sheet.y[sheet.f[i]] + sheet.y[sheet.f[i + 1]] + sheet.y[sheet.f[i + 2]]) / 3
				for e = 0, 2 do
					sheet.c[i + e] = if y > 0 then 0xFF0000 else 0x0000FF
				end
			end
			local function red(shape): number
				local sum = 0
				for i = 1, #shape.f, 3 do
					if shape.c[i] == 0xFF0000 then
						local a, b, c = shape.f[i], shape.f[i + 1], shape.f[i + 2]
						local p = V(shape.x[a], shape.y[a], shape.z[a])
						local q = V(shape.x[b], shape.y[b], shape.z[b])
						local r = V(shape.x[c], shape.y[c], shape.z[c])
						sum += (q - p):Cross(r - p).Magnitude / 2
					end
				end
				return sum
			end
			local before = red(sheet)
			expect(math.abs(red(Thin.shape(sheet, 0.02)) / before - 1) < 0.05).toBe(true)
		end)
	end)

	describe("Bones", function()
		it("are at most four a corner and add up to one", function()
			local w = Wear.new({ skin = 0xFFD9BE })
			local all =
				{ Bind.body(w._fields), Bind.limb("arm", 1, 0.5), Bind.limb("leg", -1, 0.5), Bind.bone(3) }
			local out = {}
			for _, bind in all do
				for i = 0, 400 do
					local x, y, z = (i * 37 % 41) / 20 - 1, (i * 13 % 53) / 10, (i * 7 % 23) / 20 - 0.5
					local ids, shares = Bind.pack(out, bind(x, y, z, out))
					expect(#ids >= 1 and #ids <= 4).toBe(true)
					local sum = 0
					for _, share in shares do
						expect(share >= 0).toBe(true)
						sum += share
					end
					expect(math.abs(sum - 1) < 1e-6).toBe(true)
				end
			end
		end)

		it("stand still when nothing moves: the skin of the bind pose stays where it was cut", function()
			local out = Figure.solve(CFrame.new(0, Figure.FOOT, 0), {
				rightshoulder = V(0, 0, Figure.SPREAD),
				leftshoulder = V(0, 0, -Figure.SPREAD),
			}, {})
			for _, name in { "waist", "neck", "rightwrist", "leftankle" } do
				local warp = Figure.warp(out, CFrame.new(), Figure.INDEX[name])
				-- The shoulder itself lifts a little when an arm is raised; at rest it is where the bind pose has it.
				expect((warp.Position - V(0, 0, 0)).Magnitude < 0.12).toBe(true)
			end
		end)
	end)

	describe("Poses", function()
		it("keep a foot, a knee or a hand on the ground, and never come through it", function()
			for name, row in Poses.ROWS do
				if row.saddle then -- beside a back, not on a ground (core/tests/HeroRide measures those)
					continue
				end
				local mover = Poses.new("stand")
				mover:Set(name)
				local lowest, highest = math.huge, -math.huge
				for i = 1, 150 do
					mover:Step(1 / 60)
					local joints = Figure.solve(mover:Root(CFrame.new()), mover.angles, {})
					for _, joint in joints do
						expect(finite(joint.Position)).toBe(true)
					end
					if i > 90 then
						local low = math.huge
						for _, foot in { "leftankle", "rightankle" } do
							low = math.min(low, joints[Figure.INDEX[foot]].Position.Y)
						end
						lowest, highest = math.min(lowest, low), math.max(highest, low)
					end
				end
				-- The ankle stands 0.35 above its sole.
				if (lowest <= 0.05 and name ~= "sit") or (not row.high and lowest >= 0.95) then
					error(string.format("%s: ankles between %.2f and %.2f", name, lowest, highest))
				end
			end
		end)

		it("survive a slow frame and a change in every frame", function()
			local mover = Poses.new("stand")
			local names = {}
			for name in Poses.ROWS do
				table.insert(names, name)
			end
			table.sort(names)
			for i = 1, 200 do
				mover:Set(names[i % #names + 1])
				mover:Step(if i % 9 == 0 then 0.4 else 1 / 60)
				for _, angle in mover.angles do
					expect(finite(angle)).toBe(true)
					expect(angle.Magnitude < 400).toBe(true)
				end
			end
		end)
	end)

	describe("Hair", function()
		local function chain(): any
			return {
				name = "tail",
				kind = "hair",
				above = Figure.INDEX.neck,
				bones = { 101, 102, 103 },
				points = { V(0, 5, 0.5), V(0, 4.6, 1.2), V(0, 4, 1.4), V(0, 3.2, 1.4) },
				stiff = 0.3,
				damp = 0.5,
				heavy = 0.4,
				wind = 1,
			}
		end
		local function joints(place): { any }
			return Figure.solve(place * CFrame.new(0, Figure.FOOT, 0), {}, {})
		end
		local function tip(sway, row): any
			return sway.warps[row.bones[3]] * row.points[4]
		end

		it("comes to rest close to how it was modelled", function()
			local row = chain()
			local sway = Sway.new({ row })
			for _ = 1, 240 do
				sway:Step(1 / 60, joints(CFrame.new()), {})
			end
			expect((tip(sway, row) - row.points[4]).Magnitude < 0.3).toBe(true)
		end)

		it("never gets longer, whatever she does", function()
			local row = chain()
			local sway = Sway.new({ row })
			for i = 1, 400 do
				local place = CFrame.new(math.sin(i * 0.3) * 9, math.abs(math.sin(i * 0.17)) * 12, i * 0.8)
					* CFrame.Angles(math.sin(i * 0.21), i * 0.05, math.cos(i * 0.13))
				sway:Step(
					if i % 17 == 0 then 0.2 else 1 / 60,
					joints(place),
					{ lift = (i % 100) / 100, wind = V(9, 0, 4) }
				)
				for n = 1, 3 do
					local warp = sway.warps[row.bones[n]]
					local long = (warp * row.points[n + 1] - warp * row.points[n]).Magnitude
					expect(math.abs(long - (row.points[n + 1] - row.points[n]).Magnitude) < 1e-3).toBe(true)
				end
				expect(finite(tip(sway, row) - place.Position)).toBe(true)
			end
		end)

		it("hangs as it was modelled after a jump to another place", function()
			local row = chain()
			local sway = Sway.new({ row })
			sway:Step(1 / 60, joints(CFrame.new()), {})
			local place = CFrame.new(900, 40, -300)
			sway:Step(1 / 60, joints(place), {})
			expect((tip(sway, row) - place * row.points[4]).Magnitude < 0.25).toBe(true)
		end)

		it("rises when power lifts it, but not in front of the face", function()
			local row = chain()
			local fringe = chain()
			fringe.points = { V(0, 5, -0.4), V(0.1, 4.9, -0.9), V(0.1, 4.6, -1.1), V(0.1, 4.4, -1.1) }
			fringe.bones = { 104, 105, 106 }
			local sway = Sway.new({ row, fringe })
			for _ = 1, 150 do
				sway:Step(1 / 60, joints(CFrame.new()), { lift = 1 })
			end
			expect(tip(sway, row).Y > row.points[1].Y + 0.5).toBe(true)
			expect((tip(sway, fringe) - fringe.points[4]).Magnitude < 0.45).toBe(true)
		end)

		it(
			"swings half as often from some way off, goes along with the head in between, and nobody sees it",
			function()
				local rows = { chain(), chain() }
				rows[2].bones = { 104, 105, 106 }
				local whole, half = Sway.new(rows), Sway.new(rows)
				local most, rested = 0, { 0, 0 }
				local seen = {}
				for i = 1, 120 do
					local t = i / 60
					local place = CFrame.new(math.sin(t * 2) * 5, 0, -18 * t)
						* CFrame.Angles(0, math.sin(t * 2) * 0.6, 0)
					local now = joints(place)
					whole:Step(1 / 60, now, {})
					half:Step(1 / 60, now, { half = true })
					local neck = Figure.warp(now, CFrame.new(), rows[1].above)
					for n, row in rows do
						most = math.max(most, (tip(whole, row) - tip(half, row)).Magnitude)
						-- As her head sees it: it stands still in every other frame, and never both of them in the same one.
						local own = neck:PointToObjectSpace(tip(half, row))
						if seen[n] and (own - seen[n]).Magnitude < 1e-4 then
							rested[n] += 1
						end
						seen[n] = own
					end
				end
				expect(most).toBeLessThan(0.45)
				for n = 1, 2 do
					expect(rested[n] >= 55 and rested[n] <= 62).toBe(true)
				end
			end
		)

		it("swings in every second of thirty pictures on a weak phone, and stays the same hair", function()
			local rows = { chain(), chain() }
			rows[2].bones = { 104, 105, 106 }
			local whole, rare = Sway.new(rows), Sway.new(rows)
			local most, rested, seen = 0, { 0, 0 }, {}
			for i = 1, 90 do
				local t = i / 30
				local now = joints(
					CFrame.new(math.sin(t * 2) * 5, 0, -18 * t) * CFrame.Angles(0, math.sin(t * 2) * 0.6, 0)
				)
				whole:Step(1 / 30, now, {})
				rare:Step(1 / 30, now, { half = 1 / 19 })
				local neck = Figure.warp(now, CFrame.new(), rows[1].above)
				for n, row in rows do
					most = math.max(most, (tip(whole, row) - tip(rare, row)).Magnitude)
					local own = neck:PointToObjectSpace(tip(rare, row))
					if seen[n] and (own - seen[n]).Magnitude < 1e-4 then
						rested[n] += 1
					end
					seen[n] = own
				end
			end
			expect(most).toBeLessThan(0.75)
			for n = 1, 2 do
				expect(rested[n] >= 40 and rested[n] <= 48).toBe(true)
			end
		end)

		it("lets a piece say itself how its bones move", function()
			local row, seen = chain(), {}
			row.kind, row.side, row.above = "own", -1, Figure.INDEX.waist
			row.from = { 0, 1, 0 }
			row.move = function(i, s)
				seen = { open = s.open, air = s.air, high = s.high, side = s.side }
				s.own.count = (s.own.count or 0) + 1
				return if i == 1 then CFrame.Angles(0, 0, math.pi / 2) else CFrame.new()
			end
			local sway = Sway.new({ row })
			local fly = { up = -10, sweep = 20, bend = -3, beat = 24, pace = 5.6, flat = 1 }
			for i = 1, 60 do
				sway:Step(1 / 60, joints(CFrame.new(0, -i / 3, 0)), { wings = fly })
			end
			local down = V(0, -20, 0)
			local function at(bone, point): any
				return sway.warps[row.bones[bone]] * row.points[point]
			end
			-- Every bone sits on its own point, the second goes along with the first, the third hangs on her.
			expect((at(1, 1) - row.points[1] - down).Magnitude < 1e-3).toBe(true)
			expect((at(2, 2) - at(1, 2)).Magnitude < 1e-3).toBe(true)
			expect((at(3, 3) - row.points[3] - down).Magnitude < 1e-3).toBe(true)
			expect((at(1, 2) - row.points[2] - down).Magnitude > 0.1).toBe(true)
			expect(seen.side).toBe(-1)
			expect(seen.open).toBe(1)
			-- She falls at 20 studs a second: the air comes from below.
			expect(math.abs(seen.air.Y - 20) < 1 and seen.high.Y > 0.999).toBe(true)
		end)
	end)

	describe("Hands", function()
		-- Which form of each hand one sees: the other one waits inside the head.
		local function shown(hero: any, hands: any): { [number]: string }
			local now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), {}, {})
			local sway = Wear.Sway.new(hero.chains)
			sway:Step(0, now, { hands = hands })
			local neck = Figure.warp(now, CFrame.new(), Figure.INDEX.neck)
			local out = {}
			for _, chain in hero.chains do
				if chain.part == "mitt" or chain.part == "palm" then
					local at = sway.warps[chain.bones[1]] * chain.points[1]
					local hidden = (at - neck * Figure.M.head).Magnitude < 0.01
					if not hidden then
						out[chain.side] = (out[chain.side] or "") .. chain.part
					end
				end
			end
			return out
		end
		local plain = { colours = { skin = 0xFFE0C8 }, pieces = {} }

		it("rest as a closed mitten, and open for what needs fingers", function()
			for _, far in { false, true } do
				local hero = Wear.dress(plain, nil, far)
				for _, name in { "stand", "run", "carry", "sit", "clasp" } do
					local seen = shown(hero, Poses.new(name).hands)
					expect(seen[1]).toBe("mitt")
					expect(seen[-1]).toBe("mitt")
				end
				for _, name in { "wave", "fly", "reach", "cheer", "star" } do
					local seen = shown(hero, Poses.new(name).hands)
					expect(seen[1]).toBe("palm")
					expect(seen[-1]).toBe("palm")
				end
			end
		end)

		it("stay closed around what they hold", function()
			local held = {
				id = "stick",
				slot = "hand",
				make = function(w)
					w:Put(
						w.Loft.ring(
							{ y = 1.4, wide = 0.1, high = 0.6, thick = 0.05 },
							{ sides = 8, colour = 0xFFFFFF }
						),
						{
							name = "stick",
							bind = "rightwrist",
						}
					)
				end,
			}
			local hero = Wear.dress({ colours = { skin = 0xFFE0C8 }, pieces = { held } }, nil, false)
			local seen = shown(hero, Poses.new("stand").hands)
			expect(seen[1]).toBe("palm")
			expect(seen[-1]).toBe("mitt")
		end)

		it("says the colours of her hand and her sleeve, for whoever shows only her hands", function()
			local SKIN, NAVY, RED = 0xFFE0C8, 0x27306B, 0xD8303A
			local function near(a: number, b: number): boolean
				local far = 0
				for _, one in { 65536, 256, 1 } do
					far += math.abs(a // one % 256 - b // one % 256)
				end
				return far < 60
			end
			local function hands(pieces: { any }): any
				local hero = Wear.dress({ colours = { skin = SKIN }, pieces = pieces }, nil, false)
				expect(hero.failed).toEqual({})
				return hero.hands
			end
			-- A sleeve down to the wrist, a glove over the hand, and a thin ring that counts for nothing.
			local function piece(
				id: string,
				slot: string,
				colour: number,
				from: number,
				to: number,
				wide: number
			): any
				return {
					id = id,
					slot = slot,
					make = function(w)
						w:Put(
							w.Shape.lathe(
								{ { 0, from }, { wide, from }, { wide, to }, { 0, to } },
								{ sides = 12, colour = colour }
							),
							{ on = "arm", bind = "limb" }
						)
					end,
				}
			end
			local bare = hands({})
			expect(near(bare.hand, SKIN)).toBe(true)
			local ring = hands({ piece("ring", "gloves", RED, -1.46, -1.43, 0.2) })
			expect(near(ring.hand, SKIN)).toBe(true)
			local both = hands({
				piece("sleeve", "top", NAVY, -1.22, -0.1, 0.28),
				piece("glove", "gloves", RED, -1.75, -1.25, 0.3),
			})
			expect(near(both.sleeve, NAVY)).toBe(true)
			expect(near(both.hand, RED)).toBe(true)
		end)
	end)

	describe("Pauses", function()
		-- Two outfits with a net, rings, painted cloth and a piece that fails halfway.
		local function look(skin: number, wide: number): any
			return {
				colours = { skin = skin, main = 0x85233C, second = 0xFCF0D0 },
				pieces = {
					{
						id = "tunic",
						slot = "top",
						make = function(w)
							local form =
								w.Field.column({ { 1.8, wide, 0.45, 0.45 }, { 2.9, 0.4, 0.34, 0.34 } }, 0.1)
							local net = w.Skin.over(
								form,
								{ -1, 1.7, -0.7, 1, 3, 0.7 },
								0.13,
								{ colour = w.colours.main }
							)
							w.Cut.split(net, function(_, y)
								return y - 2.4
							end, w.colours.second)
							w:Put(net, { name = "tunic" })
							w:Cover(form)
						end,
					},
					{
						id = "torn",
						slot = "bottom",
						make = function()
							error("not finished yet")
						end,
					},
				},
			}
		end
		-- Everything that reaches the game, as one number.
		local function sum(hero: any): string
			local total, many = 0, 0
			for _, group in hero.groups do
				for _, list in { group.vertices, group.normals, group.face, group.faceColour, group.uvs } do
					many += #list
					for i, value in list do
						total = (total * 31 + value * 1000 + i) % 1e9
					end
				end
			end
			return string.format("%d %d %.3f %d", hero.triangles, many, total, #hero.failed)
		end

		it("two heroes made in turns, step by step, are the same as made in one go", function()
			local looks = { look(0xFFE0C8, 0.6), look(0x74432A, 0.75) }
			local whole = {}
			for i, one in looks do
				whole[i] = sum(Wear.dress(one, nil, false, 256))
			end
			expect(whole[1] ~= whole[2]).toBe(true)
			local made, turns, threads = {}, { 0, 0 }, {}
			for i, one in looks do
				threads[i] = coroutine.create(function()
					made[i] = sum(Wear.dress(one, nil, false, 256, function()
						turns[i] += 1
						coroutine.yield()
					end))
				end)
			end
			while coroutine.status(threads[1]) ~= "dead" or coroutine.status(threads[2]) ~= "dead" do
				for _, thread in threads do
					if coroutine.status(thread) ~= "dead" then
						local fine, why = coroutine.resume(thread)
						if not fine then
							error(why, 0)
						end
					end
				end
			end
			expect(turns[1] > 100 and turns[2] > 100).toBe(true)
			expect(made).toEqual(whole)
		end)

		it("leave others alone: who bakes keeps its own pause, before and after", function()
			local old, baked = Shape.Rest, 0
			Shape.Rest = function()
				baked += 1
			end
			local own = 0
			Wear.dress(look(0xFFE0C8, 0.6), nil, true, 64, function()
				own += 1
			end)
			expect(own > 50).toBe(true)
			expect(baked).toBe(0)
			Shape.Rest()
			expect(baked).toBe(1)
			Shape.Rest = old
		end)
	end)

	-- Under a surface that glows only the pictures count (core/client/Hero/Live).
	describe("Pictures", function()
		local function none() end
		local function plain(value: number): (number, number, number)
			return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
		end
		local GOLD, INSIDE, SKIN = 0xF2B32A, 0x31506B, 0x8A5A3C
		local function dressed(): any
			return Wear.dress({
				colours = { skin = SKIN, main = 0x85233C, second = 0xFCF0D0 },
				pieces = {
					{
						id = "bits",
						slot = "hat",
						make = function(w)
							-- A thing whose colours are only in its corners, one of them in two colours.
							local ball = Shape.new():Add(Shape.ball(V(0.3, 0.3, 0.3), 8), V(0, 5, 0))
							for i = 1, #ball.f do
								local first = i - (i - 1) % 3
								ball.c[i] = if ball.y[ball.f[first]] > 5 then GOLD else INSIDE
							end
							w:Put(ball, { bind = "neck", tones = false, line = false, name = "bits" })
						end,
					},
				},
			}, nil, false, 512)
		end
		local function word(pixels: buffer, side: number, u: number, v: number): number
			local at = (math.floor(v * side) * side + math.floor(u * side)) * 4
			return buffer.readu8(pixels, at) * 65536
				+ buffer.readu8(pixels, at + 1) * 256
				+ buffer.readu8(pixels, at + 2)
		end

		it("hold every colour of her: nothing painted counts on its corners", function()
			local hero = dressed()
			expect(hero.failed).toEqual({})
			for _, side in { 512, 256 } do -- a sheet can be packed again, as long as no mesh is made of it
				local painted, seen = {}, {}
				for name, sheet in hero.sheets do
					sheet:Pack(side)
					painted[name] = sheet:Paint(plain, none)
				end
				for _, group in hero.groups do
					if not group.painted or group.base then
						continue
					end
					assert(group.sheet, group.name .. " has no picture")
					for _, colour in group.colours do
						expect(colour).toBe(Wear.Sheet.WHITE)
					end
					for i, slot in group.faceUv do
						assert(slot > 1, group.name .. " looks at the white corner")
						if group.home == "neck" then
							local u, v = group.uvs[slot * 2 - 1], group.uvs[slot * 2]
							seen[word(painted[group.sheet], side, u, v)] = true
						end
						if i % 3 == 0 and #hero.sheets[group.sheet].flats > 0 then
							local a, b = group.faceUv[i - 2], group.faceUv[i - 1]
							for _, flat in hero.sheets[group.sheet].flatSlots do
								if flat[1] == group.uvs and flat[2] == slot then
									assert(a == slot and b == slot, "a triangle between two fields")
								end
							end
						end
					end
				end
				expect(seen[GOLD] and seen[INSIDE] and seen[SKIN]).toBe(true) -- the bits, and the ears
			end
		end)

		it("leave out the ears when the hair covers them", function()
			local function one(ears: boolean?): any
				local hair = {
					id = "bob",
					slot = "hair",
					cap = { ears = ears },
					front = function() end,
					back = function() end,
				}
				return Wear.dress(
					{ colours = { skin = SKIN, hair = GOLD }, pieces = { hair } },
					nil,
					true,
					128
				)
			end
			local seen, covered = one(nil), one(false)
			expect(seen.failed).toEqual({})
			expect(covered.failed).toEqual({})
			expect(seen.triangles > covered.triangles + 20).toBe(true)
		end)

		it("take another fabric: two colours stay two, ink stays ink, and none of them is skin", function()
			local colours = { main = 0xF6F1E4, second = 0x2B3F8C, accent = 0xE8455A }
			for _, id in Wear.Stuff.IDS do
				local stuff = Wear.Stuff.new(id, colours)
				local shown, other, ink = {}, 0, 0
				local function at(colour: number, i: number): number
					local x, y, z = i % 13 * 0.09 - 0.55, i // 13 * 0.11, i % 7 * 0.05
					local a, b = math.sin(i * 1.7) * 0.7, math.cos(i * 2.3) * 0.7
					local c = -math.sqrt(math.max(0.02, 1 - a * a - b * b))
					if stuff.under then
						colour = stuff.under(colour, x, y, z, a, b, c, 130)
					end
					return if stuff.over then stuff.over(colour, x, y, z, a, b, c, 130) else colour
				end
				for i = 1, 260 do
					local main = at(colours.main, i)
					assert(main == math.floor(main) and main >= 0 and main <= 0xFFFFFF, id .. ": no colour")
					shown[main] = true
					other += if at(colours.second, i) ~= main then 1 else 0
					ink += if at(Wear.INK, i) // 65536 < 90 then 1 else 0
				end
				local many = 0
				for _ in shown do
					many += 1
				end
				assert(many > 1, id .. " is plain")
				-- (Patchwork makes one cloth of all.)
				assert(other > (if id == "patchwork" then -1 else 90), id .. ": two colours became one")
				assert(ink == 260, id .. " draws over the lines")
				expect(type(stuff.flat(colours.main))).toBe("number")
			end
			expect(Wear.Stuff.new("velvet", colours)).toBeNil()
			expect(Wear.Stuff.new(nil, colours)).toBeNil()
		end)

		it("are plain again behind a piece of another fabric", function()
			local function one(fabric: string?): any
				local function ball(slot: string): any
					return {
						id = "ball",
						slot = slot,
						make = function(w)
							local form = Shape.new():Add(
								Shape.ball(V(0.4, 0.4, 0.4), 8, w.colours.main),
								V(0, if slot == "top" then 3 else 5, 0)
							)
							w:Put(form, { bind = "neck", name = slot })
						end,
					}
				end
				return Wear.dress({
					colours = { skin = SKIN, main = 0xF6F1E4, second = 0x2B3F8C },
					pieces = { "top/ball", "wings/ball" },
					paints = { top = { main = 0x3355CC, fabric = fabric } },
				}, function(path)
					return ball(string.match(path, "^%w+"))
				end, true, 128)
			end
			local gold, cloth = one("gold"), one(nil)
			expect(gold.failed).toEqual({})
			expect(gold.triangles).toBe(cloth.triangles)
			expect(#gold.groups).toBe(#cloth.groups)
			local differ = 0
			for name, sheet in cloth.sheets do
				local a, b = sheet:Paint(plain, none), gold.sheets[name]:Paint(plain, none)
				expect(buffer.len(a)).toBe(buffer.len(b))
				differ += if buffer.tostring(a) ~= buffer.tostring(b) then 1 else 0
			end
			expect(differ).toBe(1) -- the clothes; hair, wings and skin are as they were
		end)

		it("hold the skin beside the face and the shade under the jaw", function()
			local hero = dressed()
			local face = nil
			for _, group in hero.groups do
				face = if group.base then group else face
			end
			local raw = Wear.Face.paint(hero.face, "neutral", 256)
			local laid = Wear.Face.paint(hero.face, "neutral", 256)
			expect(Wear.Front.new(face, 256, none)(laid)).toBe(laid)
			local fields = 0
			for t = 1, #face.face, 3 do
				local slot = face.faceUv[t]
				local u, v = face.uvs[slot * 2 - 1], face.uvs[slot * 2]
				assert(slot > 1, "the head looks at a corner")
				for _, flat in face.flats do
					if flat.slot == slot then
						expect(word(laid, 256, u, v)).toBe(flat.colour)
						expect(word(raw, 256, u, v)).toBe(SKIN) -- so painted corners still work without a surface
						expect(face.colours[face.faceColour[t]]).toBe(Wear.Head.over(flat.colour, SKIN))
						fields += 1
					end
				end
			end
			expect(fields > 50).toBe(true)
			-- Under the chin it is darker, between the eyes as it was.
			local function at(pixels: buffer, x: number, y: number): number
				local u, v = Wear.Face.uv(x, y)
				local r, g, b = Shape.Colour.split(word(pixels, 256, u, v))
				return r + g + b
			end
			expect(at(laid, 0, 0)).toBe(at(raw, 0, 0))
			local low = math.huge
			for y = -1, -0.8, 0.01 do
				low = math.min(low, at(laid, 0, y) / at(raw, 0, y))
			end
			expect(low < 0.93).toBe(true)
		end)
	end)

	describe("Cloth and skin", function()
		it("are never one colour, and what is far enough stays as it was chosen", function()
			local Apart = Wear.Apart
			-- Cream on peach: from ten studs away he had no shirt on.
			for _, both in
				{
					{ 0xFFE9C4, 0xFFD3B0 },
					{ 0xFFF8EE, 0xFFE9DA },
					{ 0x8C4F2B, 0x935A38 },
					{ 0xD9CCFF, 0xD9CCFF },
					{ 0x563022, 0x563022 },
				}
			do
				local now = Apart.from(both[1], both[2])
				assert(
					Apart.far(now, both[2]) > Apart.ENOUGH * 0.9,
					string.format("%06X on %06X is %06X", both[1], both[2], now)
				)
			end
			local look = { skin = 0xFFD3B0, main = 0x3FB4FF, second = 0x20305A }
			expect(Apart.of(look)).toBe(look)
			local seen = {}
			local function piece(id)
				return function()
					return {
						id = id,
						slot = id,
						make = function(w)
							seen[id] = w.colours.main
						end,
					}
				end
			end
			local find = function(path)
				local slot = string.match(path, "^%w+")
				return piece(slot)()
			end
			Wear.dress({
				colours = { skin = 0xFFD3B0, main = 0xFFE9C4 },
				paints = { bottom = { main = 0xFFD3B0 } },
				pieces = { "top/tee", "bottom/plain", "neck/scarf" },
			}, find, true)
			expect(seen.neck).toBe(0xFFE9C4)
			expect(seen.top).toBe(Apart.from(0xFFE9C4, 0xFFD3B0))
			expect(seen.top ~= seen.neck).toBe(true)
			expect(Apart.far(seen.bottom, 0xFFD3B0) > Apart.ENOUGH * 0.9).toBe(true)
		end)
	end)

	describe("Cards", function()
		it("have all her hair on a body that is far", function()
			-- A small picture of her head: with the hair of a far one a braid was a few blades.
			local hair = {
				id = "curls",
				slot = "hair",
				back = function() end,
				front = function(w)
					for i = -3, 3 do
						w:Put(
							w.Shape.ball(V(0.3, 0.3, 0.3), 3):Paint(0x8A5A3C):Move(i * 0.3, 5, 0),
							{ on = "head", line = 0.03 }
						)
					end
				end,
			}
			local top = {
				id = "tee",
				slot = "top",
				make = function(w)
					assert(w.far == true, "her clothes are far ones")
				end,
			}
			local look = { colours = { skin = 0xFFE0C8 }, pieces = { hair, top } }
			local function count(far)
				local hero = Wear.dress(look, nil, far)
				assert(#hero.failed == 0, table.concat(hero.failed, "\n"))
				return hero.triangles
			end
			local bare = { colours = look.colours, pieces = {} }
			local function body(far)
				return Wear.dress(bare, nil, far).triangles
			end
			expect(body("card")).toBe(body(true))
			expect(count("card") - body("card") > 2 * (count(true) - body(true))).toBe(true)
		end)
	end)

	describe("Faces", function()
		it(
			"are friendly at rest whatever eyes and brows she has, and angry when they are asked to",
			function()
				local Face = Wear.Face
				for eyes in Face.EYES do
					for brows in Face.BROWS do
						for side = -1, 1, 2 do
							for _, look in { "neutral", "smile", "happy", "talk", "calm" } do
								local lift, turn, lean =
									Face.brow({ eyes = eyes, brows = brows }, Face.OF[look], side)
								expect(turn + lean >= 0 and lift > -0.03).toBe(true)
							end
							local _, turn, lean =
								Face.brow({ eyes = eyes, brows = brows }, Face.OF.angry, side)
							expect(turn + lean < -6).toBe(true)
						end
					end
				end
			end
		)

		it("rest with a smile beside somebody she likes, and a lost fight comes before it", function()
			local mood = t.Package("Wear.Mood").new(3)
			local function most(state: any): string
				local seen, best, many = {}, "", 0
				for _ = 1, 300 do
					mood:Step(1 / 30, table.clone(state))
					seen[mood.shown] = (seen[mood.shown] or 0) + 1
					if seen[mood.shown] > many then
						best, many = mood.shown, seen[mood.shown]
					end
				end
				return best
			end
			expect(most({ look = "neutral" })).toBe("neutral")
			expect(most({ look = "neutral", glad = true })).toBe("smile")
			expect(most({ look = "determined", glad = true })).toBe("determined")
			expect(most({ look = "neutral", glad = true, spirit = "lost" })).toBe("pout")
		end)

		it("tell for a while how the last fight went, but a surprise comes first", function()
			local Mood, Face = t.Package("Wear.Mood"), Wear.Face
			local mood = Mood.new(3)
			local function seen(seconds: number, state: any): { string }
				local list = {}
				for _ = 1, seconds * 30 do
					mood:Step(1 / 30, table.clone(state))
					if mood.shown ~= list[#list] then
						table.insert(list, mood.shown)
						expect(Face.OF[mood.shown] ~= nil).toBe(true)
					end
				end
				return list
			end
			seen(1, { look = "neutral" })
			local won = seen(12, { look = "neutral", spirit = "won" })
			expect(won[2]).toBe("smug")
			local lost = seen(12, { look = "happy", spirit = "lost" })
			expect(lost[2]).toBe("pout")
			for _, name in lost do
				expect(name == "joy" or name == "sparkle").toBe(false)
			end
			expect(seen(1, { look = "surprised", spirit = "lost" })[1]).toBe("surprised")
			local over = seen(1, { look = "neutral" })
			expect(over[#over]).toBe("neutral")
		end)
		it("are painted without a hole, every look of them", function()
			local Face = Wear.Face
			local names = Face.LOOKS
			expect(#names >= 10).toBe(true)
			for _, name in names do
				local picture = Face.paint({ skin = 0xFFD9BE, eye = 0xF2673A, eye2 = 0xFFD257 }, name, 64)
				expect(buffer.len(picture)).toBe(64 * 64 * 4)
				for i = 3, 64 * 64 * 4 - 1, 4 do
					if buffer.readu8(picture, i) ~= 255 then
						error("the face " .. name .. " has a hole at " .. i)
					end
				end
			end
		end)
	end)
end
