-- A coat is a picture laid over a body, one for each shape: a weather dresses all wild ones in sight in one frame and undresses them again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps, problems = Help.client, Help.steps, Help.problems

	local SHAPES = {
		{ "staticat", 1 },
		{ "staticat", 2, "jelly" },
		{ "staticat", 2, "plush" },
		{ "aurowl", 1 },
		{ "aurowl", 1, "plush" },
	}

	-- Two dozen of five shapes, all in sight: no level of quality shows less light bodies at once (Limits).
	local function herd(quality: number)
		local c, Critters, g = client({ Quality = quality, Motion = true, Effects = true })
		c:require(c.core.Cover).Share = function()
			return 0.05
		end
		local pets = {}
		for i = 1, 24 do
			local shape = SHAPES[(i - 1) % #SHAPES + 1]
			pets[i] = Critters.New({
				line = shape[1],
				form = shape[2],
				stuff = shape[3],
				size = 4,
				own = false,
				still = true,
				detail = "light",
			})
			pets[i]:Place(g.CFrame.new((i - 1) % 6 * 4 - 10, 0, -(i // 6) * 4))
		end
		for _ = 1, 60 do -- a body takes its seconds, on a full PC more of them
			steps(c, 1, 30)
			local all = true
			for _, pet in pets do
				all = all and pet.mesh ~= nil and pet.worn == pet.dress and pet.level ~= "off"
			end
			if all then
				break
			end
		end
		steps(c, 1, 30)
		return c, Critters, pets
	end
	local function pictures(pets)
		local out = {}
		for i, pet in pets do
			out[i] = pet.mesh.TextureContent
		end
		return out
	end

	describe("Critters: the look of a weather", function()
		it("is painted ahead, once for each shape, and changes everybody in one frame", function()
			local c, Critters, pets = herd(3)
			for _, pet in pets do
				expect(pet.mesh ~= nil).toBe(true)
			end
			local plain = pictures(pets)
			expect(Critters.Stats().painted).toBe(0)
			Critters.Ahead("golden", 5)
			steps(c, 2, 30)
			expect(Critters.Stats().painted).toBe(#SHAPES)
			expect(Critters.Stats().coats).toBeLessThan(0.36 * #SHAPES) -- MB
			for i, now in pictures(pets) do
				expect(now == plain[i]).toBe(true)
			end
			for _, pet in pets do
				pet:Coat("golden", true)
			end
			local gold = pictures(pets)
			for i, pet in pets do
				expect(pet.looks.painted).toBe(true)
				expect(gold[i] ~= plain[i]).toBe(true)
				expect(gold[i] == gold[(i - 1) % #SHAPES + 1]).toBe(true)
			end
			steps(c, 1, 30)
			expect(Critters.Stats().painted).toBe(#SHAPES)
			for _, pet in pets do
				pet:Coat(nil, true)
			end
			for i, now in pictures(pets) do
				expect(now == plain[i]).toBe(true)
			end
			steps(c, 42, 4)
			expect(Critters.Stats().painted).toBe(0)
			expect(problems(c)).toBe("")
		end)

		it("gives lamp and sparks to the nearest only, and leaves nothing behind", function()
			local c, _, pets = herd(1)
			local bare = {}
			for _, coat in { "golden", "none" } do -- a place to hang things on stays on her: that is counted in
				for _, pet in pets do
					pet:Coat(if coat == "none" then nil else coat)
				end
				steps(c, 0.5, 30)
			end
			for i, pet in pets do
				bare[i] = #pet.model:GetDescendants()
			end
			for _, pet in pets do
				pet:Coat("golden")
			end
			steps(c, 1, 30)
			local all, thin, lamps, emitters = 0, 0, 0, 0
			for _, pet in pets do
				all += if pet.glow == 2 then 1 else 0
				thin += if pet.glow == 1 then 1 else 0
				for _, one in pet.model:GetDescendants() do
					lamps += if one:IsA("PointLight") then 1 else 0
					emitters += if one:IsA("ParticleEmitter") then 1 else 0
				end
			end
			expect(all).toBe(3)
			expect(thin).toBe(5)
			expect(lamps).toBe(3)
			expect(emitters <= 8).toBe(true)
			for _, pet in pets do
				pet:Coat(nil)
			end
			steps(c, 0.5, 30)
			for i, pet in pets do
				expect(#pet.model:GetDescendants()).toBe(bare[i])
			end
			expect(problems(c)).toBe("")
		end)

		it("keeps a small copy of a picture true, and never colours the face", function()
			local c, _, g = client()
			local Kept = c:require(c.core.Critters.Kept)
			local side = 64
			local pixels = buffer.create(side * side * 4)
			for y = 0, side - 1 do
				for x = 0, side - 1 do
					local r, gr, b = 40 + x // 4 * 8, 60 + y // 4 * 8, 90
					buffer.writeu32(pixels, (y * side + x) * 4, r + gr * 256 + b * 65536 + 0xFF000000)
				end
			end
			local function rest() end
			local kept = Kept.new(pixels, side, { { x = 32, y = 0, side = 32 } }, 32, rest)
			expect(kept.side).toBe(32)
			local function worst(out, fromX: number, toX: number): number
				local far = 0
				for y = 0, 15 do
					for x = fromX, toX do
						for part = 0, 2 do
							local now = buffer.readu8(out, (y * 32 + x) * 4 + part)
							local was = buffer.readu8(pixels, (y * 2 * side + x * 2) * 4 + part)
							far = math.max(far, math.abs(now - was))
						end
					end
				end
				return far
			end
			expect(worst(Kept.paint(kept, nil, rest), 0, 31)).toBeLessThan(5)
			local red = Kept.ramp({
				strength = 1,
				stops = { { 0, g.Color3.new(0, 0, 0) }, { 1, g.Color3.new(1, 0, 0) } },
			})
			local out = Kept.paint(kept, red, rest)
			expect(worst(out, 16, 31)).toBeLessThan(5) -- the face
			expect(buffer.readu8(out, 5)).toBe(0) -- no green is left on the skin
			local one = Kept.toned(red, g.Color3.new(1, 1, 1))
			expect(one.R).toBeNear(1, 0.01)
			expect(one.G).toBeNear(0, 0.01)
		end)

		it("plush has no shine, whoever wears it and in any weather", function()
			local c, Critters, g = client({ Quality = 3, Motion = true, Effects = true })
			local Shapes = c:require(c.core.Critters.Shapes)
			local Lines = c:require(c.core.Critters.Kit.Lines)
			local function rest() end
			local matt, born = Shapes.CLOTH, 0
			-- Some were born in plush and keep their own body; all others borrow it.
			for _, row in t.Content("Lines").List do
				if Lines.get(row.id).look == "plush" then
					local template = Shapes.make(row.id, "1", true, rest)
					expect(template.parts[1].part.Material == matt).toBe(true)
					template.Destroy()
					born += 1
				end
			end
			expect(born).toBe(4)
			local borrowed = c:require(c.core.Critters.Stuffs.Recipes)
				.make("aurowl", "1", "plush", true, rest)
			expect(borrowed.parts[1].part.Material == matt).toBe(true)
			expect(borrowed.parts[1].part.Reflectance).toBe(0)
			borrowed.Destroy()
			for line, shine in { mochibun = false, staticat = true } do
				local pet = Critters.New({ line = line, form = 1, size = 3, still = true, own = false })
				pet:Place(g.CFrame.new(0, 0, 0))
				steps(c, 4, 10)
				pet:Coat("frost", true)
				steps(c, 0.5, 10)
				expect(pet.mesh ~= nil).toBe(true)
				expect(pet.mesh.Reflectance > 0).toBe(shine)
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it("a head that lies in the part `face` wears the coat, its eyes and its mouth do not", function()
			local c, _, g = client()
			local Kept = c:require(c.core.Critters.Kept)
			local Shapes = c:require(c.core.Critters.Shapes)
			local function rest() end
			local V3, V2 = g.Vector3.new, g.Vector2.new
			local function sheet(
				high: number,
				bones: { number }
			): any -- two halves side by side, each with a bone of its own
				local part: any = { places = {}, uvs = {}, faces = {}, bones = {} }
				for half = 0, 1 do
					for corner = 0, 3 do
						local u, v = (half + corner % 2) / 2, corner // 2
						table.insert(part.places, V3(u, v * high, 0))
						table.insert(part.uvs, V2(u, v))
						table.insert(part.bones, { bones[half + 1] })
					end
					table.insert(part.faces, { half * 4 + 1, half * 4 + 2, half * 4 + 3 })
					table.insert(part.faces, { half * 4 + 2, half * 4 + 4, half * 4 + 3 })
				end
				return part
			end
			local function isDrawn(bone: number): boolean
				return bone == 2
			end
			local face, body = sheet(1, { 1, 2 }), sheet(1, { 1, 1 })
			local skin = Kept.skin(face, body, isDrawn, rest)
			expect(Kept.skin(face, sheet(40, { 1, 1 }), isDrawn, rest)).toBe(nil) -- a nose is left alone
			local side = 32
			local pixels = buffer.create(side * side * 4)
			for i = 0, side * side - 1 do
				buffer.writeu32(pixels, i * 4, 200 + 180 * 256 + 190 * 65536 + 0xFF000000)
			end
			local kept = Kept.new(pixels, side, { { x = 0, y = 0, side = side, skin = skin } }, side, rest)
			local red = Kept.ramp({
				strength = 1,
				stops = { { 0, g.Color3.new(0, 0, 0) }, { 1, g.Color3.new(1, 0, 0) } },
			})
			local out = Kept.paint(kept, red, rest)
			for y = 0, side - 1 do
				expect(buffer.readu8(out, (y * side + 14) * 4 + 1)).toBe(0) -- the skin is red
				expect(buffer.readu8(out, (y * side + 17) * 4 + 1)).toBeNear(180, 4) -- the eye is what it was
			end
			-- The real ones: the rabbit's head lies there, the kitten's does not.
			for line, has in { mochibun = true, tinselkit = true, pengling = true, staticat = false } do
				local rig = Shapes.rig(line, "1")
				local parts = c:require(c.core.Critters.Unpack).parts(Shapes.raw(line, "1", true), rest)
				local found
				for _, one in parts do
					if one.name == "face" then
						found = Shapes.skin(one, parts, rig, rest)
					end
				end
				expect(found ~= nil).toBe(has)
			end
			expect(problems(c)).toBe("")
		end)

		it("keeps a pattern readable in gold, also one that is only of hue", function()
			local c, _, g = client()
			local Kept = c:require(c.core.Critters.Kept)
			local Looks = c:require(c.core.Critters.Looks)
			local side = 32
			local pixels = buffer.create(side * side * 4)
			local bud, belly = { 250, 140, 185 }, { 170, 205, 70 } -- a pink and a lime that are as bright
			for y = 0, side - 1 do
				for x = 0, side - 1 do
					local one = if x < side / 2 then bud else belly
					buffer.writeu32(
						pixels,
						(y * side + x) * 4,
						one[1] + one[2] * 256 + one[3] * 65536 + 0xFF000000
					)
				end
			end
			local function rest() end
			local kept = Kept.new(pixels, side, {}, side, rest)
			local ramp = Kept.ramp(Looks.skin(t.Content("Coats").ById.golden), kept.middle, kept.spread)
			local out = Kept.paint(kept, ramp, rest)
			local function light(x: number): (number, number)
				local r, gr, b =
					buffer.readu8(out, x * 4), buffer.readu8(out, x * 4 + 1), buffer.readu8(out, x * 4 + 2)
				expect(r > gr and gr > b).toBe(true) -- gold, both of them
				return (r * 77 + gr * 141 + b * 38) / 65536
			end
			expect(light(24) - light(8) > 0.12).toBe(true)
			-- What is painted for a lid is what is painted for the skin around it.
			local lid = Kept.toned(ramp, g.Color3.fromRGB(bud[1], bud[2], bud[3]))
			expect(lid.R).toBeNear(buffer.readu8(out, 8 * 4) / 255, 0.03)
			expect(lid.G).toBeNear(buffer.readu8(out, 8 * 4 + 1) / 255, 0.03)
		end)

		it("golden: a sun only when she shows off, no blocks, and no glitter before the lens", function()
			local c, Critters, g = client({ Quality = 3, Motion = true, Effects = true })
			local pet = Critters.New({ line = "aurowl", form = 1, size = 20, own = true, still = true })
			pet:Place(g.CFrame.new(0, 0, -60))
			local camera = c.world.workspace.CurrentCamera
			camera.CFrame = g.CFrame.new(0, 6, 0)
			steps(c, 8, 30)
			pet:Coat("golden")
			steps(c, 1, 30)
			local function count(name: string): number
				local n = 0
				for _, one in pet.model:GetDescendants() do
					n += if one.Name == name then 1 else 0
				end
				return n
			end
			expect(count("Bit")).toBe(0)
			expect(count("sun")).toBe(0)
			local glitter = pet.looks.kits[1].glitter[1].emitter
			expect(glitter.Enabled).toBe(true)
			local peak = 0
			for _, key in glitter.Size.Keypoints do
				peak = math.max(peak, key.Value)
			end
			pet:Do("cheer")
			steps(c, 0.3, 30)
			local sun = pet.model:FindFirstChild("sun", true)
			expect(sun ~= nil).toBe(true)
			expect(sun:FindFirstChildWhichIsA("ParticleEmitter").Enabled).toBe(true)
			steps(c, 8, 30)
			expect(sun:FindFirstChildWhichIsA("ParticleEmitter").Enabled).toBe(false)
			camera.CFrame = g.CFrame.new(0, 10, -52) -- a kitten before a giant
			steps(c, 0.6, 30)
			expect(glitter.Enabled).toBe(false)
			camera.CFrame = g.CFrame.new(0, 10, -40)
			steps(c, 0.6, 30)
			expect(glitter.Enabled).toBe(true)
			for _, key in glitter.Size.Keypoints do
				expect(key.Value <= peak and key.Value < 1).toBe(true)
			end
			expect(problems(c)).toBe("")
		end)
	end)
end
