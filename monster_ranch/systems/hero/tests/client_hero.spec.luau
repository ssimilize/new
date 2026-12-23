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
			-- The one she wears and the last three.
			local near = Hero.Make.kept()
			expect(near).toBe(4)
			c.world:Run(function()
				Hero.Make.forget(hero._look)
				hero:Look(plain, true)
			end)
			run(c, hero, 0.1)
			expect((Hero.Make.kept())).toBe(3)
			c.world:Run(function()
				hero:Destroy()
			end)
			expect((Hero.Make.kept())).toBe(3)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
