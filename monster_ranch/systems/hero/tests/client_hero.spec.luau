-- The hero in the client: she stands, moves, blinks, changes clothes, awakens, and leaves nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = t.Roblox

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(1)
		local Hero = c:require(c.core.Hero)
		return c, Hero, t.Shared("Hero", "Looks")
	end
	local CFrame = nil
	local function make(c, Hero, options): any
		local hero
		CFrame = c.globals.CFrame
		c.world:Run(function()
			hero = Hero.New(options)
			hero:Place(CFrame.new(0, 0, 0))
		end)
		for _ = 1, 60 do
			if hero and hero:Ready() then
				break
			end
			c:Advance(0.1)
		end
		assert(hero and hero:Ready(), "the hero is not there after six seconds")
		return hero
	end
	local function run(c, hero, seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			c:Advance(1 / 30, 1 / 30)
			c.world:Run(function()
				hero:Step(1 / 30)
			end)
		end
	end
	local function things(c): number
		return #c.world.game:GetService("Workspace"):GetDescendants()
	end

	describe("Hero", function()
		it("stands on her feet with all her parts, and goes without a trace", function()
			local c, Hero, Looks = client()
			local before = things(c)
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 1)
			expect(#hero.Parts >= 6 and #hero.Parts <= 16).toBe(true)
			expect(hero:Head().Position.Y > 3.5 and hero:Head().Position.Y < 4.8).toBe(true)
			for _, name in { "run", "hop", "fly", "land", "cheer", "stand" } do
				hero:Pose(name)
				run(c, hero, 0.4)
			end
			hero:Face("joy", 0.5)
			run(c, hero, 0.8)
			-- For an entrance she may be somewhere else than where she stands, or not to be seen.
			local head = hero:Head().Position.Y
			c.world:Run(function()
				hero.Shift = CFrame.new(0, 20, 0)
				hero:Show(0)
			end)
			run(c, hero, 0.2)
			expect(hero:Head().Position.Y > head + 19 and hero:Feet().Position.Y < 0.01).toBe(true)
			expect(hero.Parts[1].LocalTransparencyModifier).toBe(1)
			c.world:Run(function()
				hero.Shift = nil
				hero:Show(1)
			end)
			run(c, hero, 0.2)
			expect(hero:Head().Position.Y < head + 1 and hero.Parts[1].LocalTransparencyModifier).toBe(0)
			c.world:Run(function()
				hero:Destroy()
			end)
			expect(things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("wears an aura and lets it go", function()
			local c, Hero, Looks = client()
			local hero =
				make(c, Hero, { look = Looks.storm, own = true, sheet = 256, stage = c.kernel.Core.Stage })
			run(c, hero, 0.2)
			local before = #hero.Model:GetDescendants()
			local aura
			c.world:Run(function()
				aura = hero:Effect("aura/starstorm")
			end)
			run(c, hero, 1.5)
			expect(#hero.Model:GetDescendants() > before + 10).toBe(true)
			local living = 0
			for _, item in hero.Model:GetDescendants() do
				if item.ClassName == "ParticleEmitter" then
					living += item.Rate * item.Lifetime.Max
				end
			end
			expect(living <= 150).toBe(true)
			aura:Stop()
			run(c, hero, 2.5)
			expect(#hero.Model:GetDescendants()).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("is light when she is somebody else", function()
			local c, Hero, Looks = client()
			local hero = make(c, Hero, { look = Looks.storm, detail = "far", stage = c.kernel.Core.Stage })
			run(c, hero, 0.5)
			expect(hero.Triangles <= 8000).toBe(true)
			expect(roblox ~= nil).toBe(true)
		end)

		it("stands in for the flyer of the flight", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local before, flyer, held = things(c), nil, nil
			CFrame = c.globals.CFrame
			local place = CFrame.new(10, 80, -5) * CFrame.Angles(-math.pi / 2, 0, 0)
			c.world:Run(function()
				flyer = Hero.Flyer({ look = plain, now = true, stage = c.kernel.Core.Stage })
				flyer:Hold({
					Place = function(_, cframe)
						held = cframe
					end,
				})
			end)
			local function fly(name, seconds, vx)
				for _ = 1, math.ceil(seconds * 30) do
					c:Advance(1 / 30, 1 / 30)
					c.world:Run(function()
						flyer:Pose(name)
						flyer:Pass(1 / 30)
						flyer:Wind(place.UpVector * -1, vx, 0, place.RightVector, place.LookVector)
						flyer:Place(place)
					end)
				end
			end
			-- Who places her lays her down: her head is where the way goes, and she turns around her middle.
			fly("fly", 1, 0)
			local head = place:PointToObjectSpace(flyer.Hero:Head().Position)
			expect(head.Y > 3.2 and math.abs(head.X) < 0.4).toBe(true)
			expect(held ~= nil and (held.Position - flyer.Middle().Position).Magnitude < 1.6).toBe(true)
			local straight = flyer.Middle().UpVector
			fly("fly", 0.5, 40)
			expect(straight:Dot(flyer.Middle().UpVector) < 0.97).toBe(true)
			for _, name in
				{
					"stand",
					"run",
					"hop",
					"ready",
					"brace",
					"dive",
					"tuck",
					"fall",
					"carry",
					"open",
					"land",
					"cheer",
				}
			do
				fly(name, 0.2, 0)
			end
			for _, name in { "reach", "hug", "fist", "arrow", "stuck", "knock", "wave", "hide", "float" } do
				fly(name, 0.2, 0)
				expect(flyer.Hero._mover.name).toBe(name)
				expect(flyer.Hero._mover._row.source ~= t.Package("Wear").Poses.ROWS.stand).toBe(true)
			end
			expect(flyer.Folder:FindFirstChild("Scarf") ~= nil and flyer.Rim ~= nil).toBe(true)
			c.world:Run(function()
				flyer:Seen(false)
				flyer:Seen(true)
				flyer:Kick(40)
				flyer:Destroy()
			end)
			expect(things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

		it("walks in place of the character, and gives it back", function()
			local c, Hero, Looks = client()
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local character = c.localPlayer.Character
			local root = character.HumanoidRootPart
			local human = character:FindFirstChildOfClass("Humanoid")
			local before, walker = things(c), nil
			c.world:Run(function()
				walker = Hero.Walker({
					character = character,
					look = plain,
					own = true,
					now = true,
					stage = c.kernel.Core.Stage,
				})
			end)
			local function walk(seconds)
				for _ = 1, math.ceil(seconds * 30) do
					c:Advance(1 / 30, 1 / 30)
					c.world:Run(function()
						walker:Step(1 / 30)
					end)
				end
			end
			-- From inside her own head she is not seen; the game keeps the camera eight studs away.
			local camera = c.world.game:GetService("Workspace").CurrentCamera
			local function eye(far: number)
				c.world:Run(function()
					camera.CFrame = c.globals.CFrame.new(root.Position + c.globals.Vector3.new(0, 0, far))
				end)
			end
			eye(1)
			walk(0.3)
			expect(walker.Hero.Parts[1].LocalTransparencyModifier).toBe(1)
			eye(12)
			walk(0.1)
			expect(root.LocalTransparencyModifier).toBe(1)
			expect(walker.Hero.Parts[1].LocalTransparencyModifier < 1).toBe(true)
			expect((walker.Hero:Feet().Position - root.Position).Magnitude < 4).toBe(true)
			c.world:Run(function()
				walker:Pose("wave", 1)
			end)
			walk(0.3)
			expect(walker.Hero._mover.name).toBe("wave")
			walk(1)
			expect(walker.Hero._mover.name).toBe("stand")
			-- The flight shows her: the walker steps aside and comes back.
			c.world:Run(function()
				human.DisplayDistanceType = c.globals.Enum.HumanoidDisplayDistanceType.None
			end)
			walk(0.1)
			expect(walker.Hero.Parts[1].LocalTransparencyModifier).toBe(1)
			c.world:Run(function()
				human.DisplayDistanceType = c.globals.Enum.HumanoidDisplayDistanceType.Viewer
			end)
			walk(0.1)
			expect(walker.Hero.Parts[1].LocalTransparencyModifier < 1 and root.LocalTransparencyModifier == 1).toBe(
				true
			)
			c.world:Run(function()
				walker:Destroy()
			end)
			expect(root.LocalTransparencyModifier).toBe(0)
			expect(things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)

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
			c:Advance(25)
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
			-- Her face, the glow map, and the sheets of two looks.
			expect(most <= 2 + 2 * 2).toBe(true)
			c.world:Run(function()
				hero:Destroy()
			end)
			c:Advance(25)
			expect(c.world.livePictures - before).toBe(1) -- the glow map, 8 x 8, for whoever comes next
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
			c:Advance(25)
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
			c:Advance(25)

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
			c:Advance(25)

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
			expect(strength()).toBe(3)
			for zone = 1, 8 do
				local look = light.deep("toon", zone)
				if look.rule == "night" then
					c.world:Run(function()
						light:Look(look, 0)
					end)
					run(c, hero, 0.5)
					assert(strength() < 2.2, "a lamp in the night: " .. strength())
				end
			end
			for name, look in c:require(c.core.Stage.Looks) do
				if type(look) == "table" and look.id and look.bright then -- every world by day
					c.world:Run(function()
						light:Look(look, 0)
					end)
					run(c, hero, 0.2)
					assert(strength() >= 2.6, name .. " makes her dark: " .. strength())
				end
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
