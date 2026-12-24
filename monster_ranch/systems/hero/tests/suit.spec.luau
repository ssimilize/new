-- A game for children: whatever she wears or does not wear, there is a T-shirt and there are shorts, in colours of their own.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Vector3 = t.Roblox.Vector3
	local Suit = Wear.Suit
	local Skins = t.Shared("HeroStudio", "Colours").SKINS

	-- How different two colours look (CIE Lab); 10 is another colour, 25 nobody mixes up.
	local function lab(colour: number): (number, number, number)
		local function line(v: number): number
			v /= 255
			return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
		end
		local r, g, b = line(colour // 65536), line(colour // 256 % 256), line(colour % 256)
		local function f(v: number): number
			return if v > 0.008856 then v ^ (1 / 3) else 7.787 * v + 16 / 116
		end
		local x = f((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.9505)
		local y = f(0.2126 * r + 0.7152 * g + 0.0722 * b)
		local z = f((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.089)
		return 116 * y - 16, 500 * (x - y), 200 * (y - z)
	end
	local function apart(a: number, b: number): number
		local l, m, n = lab(a)
		local p, q, r = lab(b)
		return math.sqrt((l - p) ^ 2 + (m - q) ^ 2 + (n - r) ^ 2)
	end

	-- Her body as triangles with colours cut into them; share of the skin at places that must be covered.
	local function bare(options: any, far: boolean?): (number, any)
		local skin = 0xFFE0C8
		local w = Wear.new({ skin = skin })
		if far then
			w:Far()
		end
		Wear.Body.make(w, options)
		local hero = w:Finish()
		local seen, naked = 0, 0
		for _, group in hero.groups do
			if group.ink then
				continue
			end
			local v, c = group.vertices, group.centre
			for i = 1, #group.face, 3 do
				local x, y = 0, 0
				for k = 0, 2 do
					local n = group.face[i + k]
					x, y = x + (v[n * 3 - 2] + c.X) / 3, y + (v[n * 3 - 1] + c.Y) / 3
				end
				-- The trunk from below the collar, and the thighs without the hands beside them.
				if
					(math.abs(x) < 0.45 and y > 1.75 and y < 2.8)
					or (math.abs(x) < 0.5 and y > 1.25 and y <= 1.75)
					-- and on top of her shoulders, beside the neck
					or (math.abs(x) > 0.42 and math.abs(x) < 0.62 and y > 2.86)
				then
					seen += 1
					local colour = group.colours[group.faceColour[i]]
					if apart(colour, skin) < 25 then
						naked += 1
					end
				end
			end
		end
		expect(seen > 40).toBe(true)
		return naked, hero
	end
	local function has(hero: any, name: string): boolean
		for _, piece in hero.pieces do
			if piece.name == name then
				return true
			end
		end
		return false
	end

	describe("T-shirt and shorts", function()
		it("differ clearly from every skin, and from each other", function()
			expect(#Skins >= 10).toBe(true)
			for _, skin in Skins do
				for name, colour in { shirt = Suit.SHIRT, shorts = Suit.SHORTS } do
					local far = apart(skin, colour)
					if far < 25 then
						error(string.format("%s and skin %06X are only %.0f apart", name, skin, far))
					end
				end
			end
			expect(apart(Suit.SHIRT, Suit.SHORTS) >= 25).toBe(true)
		end)

		it("have a list of skins that is the one of the studio", function()
			local Seat = Wear.Seat
			expect(#Seat.SKINS).toBe(#Skins)
			for i, skin in Skins do
				expect(Seat.SKINS[i]).toBe(skin)
				expect(Seat.near(skin)).toBe(true)
			end
			expect(Seat.near(Suit.SHIRT) or Seat.near(Suit.SHORTS)).toBe(false)
		end)

		it("are there whatever a look says, near and far", function()
			for _, options in
				{ false, {}, { suit = false }, { suit = 0xFFE0C8 }, { shoes = true, gloves = true } } :: { any }
			do
				for _, far in { false, true } do
					local naked, hero = bare(options or nil, far)
					expect(naked).toBe(0)
					if not far then
						expect(has(hero, "shirt")).toBe(true)
						expect(has(hero, "shorts")).toBe(true)
					end
				end
			end
		end)

		it("cover sleeves and legs as far as they should", function()
			local M = Wear.Figure.M
			local arm = Wear.Figure.bind("rightshoulder") * Vector3.new(0, -M.upper * 0.45, 0)
			local leg = Wear.Figure.bind("righthip") * Vector3.new(0, -M.thigh * 0.8, 0)
			expect(Suit.fields.shirt(arm.X, arm.Y, arm.Z) < 0).toBe(true)
			expect(Suit.fields.half(leg.X, leg.Y, leg.Z) < 0).toBe(true)
			-- The shoulders are closed, and the shirt hangs over the shorts.
			expect(Suit.fields.shirt(0.42, 2.86, 0) < 0).toBe(true)
			expect(Suit.fields.shirt(0.2, 1.93, 0) < 0 and Suit.fields.half(0.2, 1.93, 0) < 0).toBe(true)
		end)

		it("are what is left when a piece fails", function()
			local broken = {
				id = "broken",
				slot = "top",
				make = function(w)
					w:Cover(Suit.fields.shirt)
					error("not finished yet")
				end,
			}
			local hero = Wear.dress(
				{ colours = { skin = 0xFFE0C8 }, pieces = { broken, "top/nowhere" } },
				function()
					error("there is no such piece")
				end,
				false,
				256
			)
			expect(#hero.failed).toBe(2)
			expect(has(hero, "shirt")).toBe(true)
			expect(has(hero, "shorts")).toBe(true)
		end)

		it("no bare foot stands inside a shoe, and a pair that fails leaves the foot", function()
			local function shoes(work: (any) -> ()): any
				return Wear.dress({
					colours = { skin = 0xFFE0C8 },
					pieces = { { id = "pair", slot = "shoes", make = work } },
				}, nil, false, 256)
			end
			expect(has(shoes(function() end), "foot")).toBe(false)
			expect(has(
				shoes(function()
					error("not finished yet")
				end),
				"foot"
			)).toBe(true)
			expect(has(Wear.dress({ colours = { skin = 0xFFE0C8 } }, nil, false, 256), "foot")).toBe(true)
		end)

		it("stay below what is worn: nothing of them comes through a whole outfit", function()
			local Looks = t.Shared("Hero", "Looks")
			local hero = Wear.dress(Looks.storm, function(path)
				return t.Shared("Hero", "Wear." .. string.gsub(path, "/", "."))
			end, false, 256)
			for _, piece in hero.pieces do
				if (piece.name == "shirt" or piece.name == "shorts") and piece.triangles > 60 then
					error(
						piece.name .. " has " .. piece.triangles .. " triangles under a jacket and trousers"
					)
				end
			end
		end)
	end)
end
