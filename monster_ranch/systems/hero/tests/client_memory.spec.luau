-- The pictures and meshes of a hero: how many there are, who shares them, and that they go again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = t.Roblox

	local lib = require("./lib/Client")(t)
	local client, make, run = lib.client, lib.make, lib.run
	describe("Hero, memory", function()
		it("does not keep every look she ever tried on", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local hero = make(c, Hero, { look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			local first = hero.Parts[1]
			for _ = 1, 5 do
				local other = table.clone(plain)
				c.world:Run(function()
					hero:Look(other, true)
				end)
				run(c, hero, 0.1)
			end
			expect(hero.Parts[1] ~= first and hero:Ready()).toBe(true)
			-- The one she wears and the last one: a look has live pictures, 12 MB.
			local near = Hero.Make.kept()
			expect(near).toBe(2)
			c.world:Run(function()
				Hero.Make.forget(hero._look)
				hero:Look(plain, true)
			end)
			run(c, hero, 0.1)
			expect((Hero.Make.kept())).toBe(1)
			c.world:Run(function()
				hero:Destroy()
			end)
			expect((Hero.Make.kept())).toBe(1)
			c:Advance(25, 0.1)
			expect((Hero.Make.kept())).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		-- Every painted part glows, and what it shows is there. -> pictures by part name
		local function glows(hero): { [any]: any }
			local out = {}
			for i, part in hero.Parts do
				local group, surface = hero._groups[i], part:FindFirstChild("Glow")
				if group.sheet or group.name == "face" then
					assert(surface, group.name .. " does not glow")
					local image = surface.ColorMapContent.Object
					local one = image:ReadPixelsBuffer(roblox.Vector2.zero, roblox.Vector2.one)
					image:WritePixelsBuffer(roblox.Vector2.zero, roblox.Vector2.one, one) -- an error when it was destroyed
					assert(surface.EmissiveMaskContent.Object, "no glow map")
					out[group.name .. i] = image
				else
					assert(not surface, group.name .. " has no picture and yet a surface")
				end
			end
			return out
		end
		local function all(image): string
			return buffer.tostring(image:ReadPixelsBuffer(roblox.Vector2.zero, image.Size))
		end
		local function faceOf(hero): any
			return hero._facePart:FindFirstChild("Glow").ColorMapContent.Object
		end

		it("glows by herself, and ten changes of clothes leave no picture behind", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local before = c.world.livePictures
			local hero = make(c, Hero, { look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.2)
			glows(hero)
			local face, most = faceOf(hero), 0
			for i = 1, 10 do
				local other = table.clone(plain)
				other.pieces = if i % 2 == 0 then { "hair/spark" } else {}
				c.world:Run(function()
					hero:Look(other, i % 3 ~= 0) -- some at once, some in the background
				end)
				run(c, hero, 0.1)
				if i % 3 == 0 then
					c:Advance(1)
				end
				glows(hero)
				expect(faceOf(hero)).toBe(face)
				most = math.max(most, c.world.livePictures - before)
			end
			-- Her face, the glow map, the smooth one, and the sheets of two looks.
			expect(most <= 3 + 2 * 2).toBe(true)
			c.world:Run(function()
				hero:Destroy()
			end)
			c:Advance(25, 0.1)
			expect(c.world.livePictures - before).toBe(2) -- the glow map and the smooth one, 8 x 8, for whoever comes next
			expect((select(2, Hero.Live.kept()))).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("changes her face in one picture and gets the old one back", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local hero = make(c, Hero, { look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			hero.Still = true
			hero:Pose("stand")
			hero:Face("neutral")
			run(c, hero, 2)
			local image = faceOf(hero)
			local calm = all(image)
			local seen = {}
			for _, name in { "joy", "blink", "power", "neutral", "sad", "neutral" } do
				hero:Face(name)
				run(c, hero, 0.5)
				local now = all(image)
				if name == "neutral" then
					expect(now == calm).toBe(true)
				else
					expect(now ~= calm and not seen[now]).toBe(true)
					seen[now] = true
					-- The picture is that face, with nothing left of the one before.
					local rows = hero._template.rows
					local own, first = rows[name], rows.neutral
					local wanted = buffer.fromstring(buffer.tostring(first.pixels))
					buffer.copy(wanted, own.from * own.side * 4, own.pixels)
					expect(now == buffer.tostring(wanted)).toBe(true)
				end
			end
			expect(c:Problems()).toEqual({})
		end)

		it("shares her clothes with one who wears the same, not her face", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local options = { look = plain, detail = "far", stage = c.kernel.Core.Stage }
			local one, two = make(c, Hero, options), make(c, Hero, options)
			local a, b = glows(one), glows(two)
			for name, image in a do
				expect(image == b[name]).toBe(string.sub(name, 1, 4) ~= "face")
			end
			local _, bytes = Hero.Live.kept()
			expect(bytes / 1048576 <= 1).toBe(true) -- two of them
			c.world:Run(function()
				one:Destroy()
			end)
			c:Advance(25, 0.1)
			glows(two)
			run(c, two, 0.5)
			expect(c:Problems()).toEqual({})
		end)

		it("takes smaller pictures on a small device, and none at all where there is no memory", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local before = c.world.livePixels
			c.world.maxPixels = before + 1024 * 1024 + 64 -- a sheet of 1024 fits, but then there is none for her face
			local options =
				{ look = plain, own = true, sheet = 1024, now = true, stage = c.kernel.Core.Stage }
			local hero = make(c, Hero, options)
			local sheet = nil
			for i, group in hero._groups do
				if group.sheet == "cloth" then
					sheet = hero.Parts[i]:FindFirstChild("Glow")
				end
			end
			expect(sheet.ColorMapContent.Object.Size.X).toBe(512)
			glows(hero)
			expect(faceOf(hero).Size.X).toBe(512)
			c.world:Run(function()
				hero:Destroy()
			end)
			c:Advance(25, 0.1)

			c.world.maxPixels = before + 400 * 400
			options.look = table.clone(plain)
			hero = make(c, Hero, options)
			for i, group in hero._groups do
				if group.sheet == "cloth" then
					sheet = hero.Parts[i]:FindFirstChild("Glow")
				end
			end
			expect(sheet.ColorMapContent.Object.Size.X).toBe(256)
			glows(hero)
			expect(faceOf(hero).Size.X).toBe(256)
			c.world:Run(function()
				hero:Destroy()
			end)
			c:Advance(25, 0.1)

			c.world.maxPixels = nil
			Hero.Live.ALL = 0
			options.look = table.clone(plain)
			hero = make(c, Hero, options)
			run(c, hero, 0.5)
			for i, group in hero._groups do
				local one = hero.Parts[i]
				expect(one:FindFirstChild("Glow")).toBe(nil)
				if group.sheet or group.name == "face" then
					expect(one.Material.Name).toBe("SmoothPlastic")
					expect(one.TextureContent.SourceType.Name).toBe("Object")
				end
			end
			expect((Hero.Live.kept())).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("is no lamp at night", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local light = c.kernel.Core.Stage.Light
			c.world:Run(function()
				light:Look("toon", 0)
			end)
			local hero = make(c, Hero, { look = plain, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.5)
			local function strength(): number
				local all = nil
				for _, part in hero.Parts do
					local surface = part:FindFirstChild("Glow")
					if surface then
						all = all or surface.EmissiveStrength
						assert(all == surface.EmissiveStrength, "one part of her is brighter than another")
					end
				end
				return all
			end
			local DAY, NIGHT = Hero.Live.DAY, Hero.Live.NIGHT
			expect(DAY > NIGHT).toBe(true)
			expect(strength()).toBe(DAY)
			for zone = 1, 8 do
				local look = light.deep("toon", zone)
				if look.rule == "night" then
					c.world:Run(function()
						light:Look(look, 0)
					end)
					run(c, hero, 0.5)
					assert(strength() < NIGHT * 1.1, "a lamp in the night: " .. strength())
				end
			end
			for name, look in c:require(c.core.Stage.Looks) do
				if type(look) == "table" and look.id and look.bright then -- every world by day
					c.world:Run(function()
						light:Look(look, 0)
					end)
					run(c, hero, 0.2)
					assert(strength() >= DAY * 0.86, name .. " makes her dark: " .. strength())
				end
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
