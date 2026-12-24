-- The hero in the client: she stands, moves, blinks, changes clothes, awakens, and leaves nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local roblox = t.Roblox

	local lib = require("./lib/Client")(t)
	local client, make, run, things = lib.client, lib.make, lib.run, lib.things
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
				hero.Shift = c.globals.CFrame.new(0, 20, 0)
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
			local function living(): number
				local sum = 0
				for _, item in hero.Model:GetDescendants() do
					if item.ClassName == "ParticleEmitter" then
						sum += item.Rate * item.Lifetime.Max
					end
				end
				return sum
			end
			local awake = living()
			expect(awake <= 150).toBe(true)
			-- She lies down: her fire burns low, and it is back when she gets up. What others said of its strength stays.
			c.world:Run(function()
				hero:Pose("nap")
			end)
			run(c, hero, 2.5)
			expect(living() < awake * 0.1).toBe(true)
			expect(aura.kit.strength).toBe(1)
			c.world:Run(function()
				hero:Pose("stand")
			end)
			run(c, hero, 2.5)
			expect(living() > awake * 0.9).toBe(true)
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
			local CFrame = c.globals.CFrame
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

		it("hides my avatar while she is being made, but not for ever", function()
			local c, Hero, Looks = client()
			local character = c.localPlayer.Character
			local root = character.HumanoidRootPart
			local plain = table.clone(Looks.storm)
			plain.pieces = {}
			local function walker(own: boolean)
				local one
				c.world:Run(function()
					one = Hero.Walker({
						character = character,
						look = plain,
						own = own,
						now = true,
						stage = c.kernel.Core.Stage,
					})
				end)
				one.Hero.Ready = function() -- she cannot be made
					return false
				end
				return one
			end
			local function step(one, seconds: number)
				c.world:Run(function()
					for _ = 1, seconds * 4 do
						one:Step(0.25)
					end
				end)
			end
			-- Neither mine nor anybody else's is ever seen: not while the hero is made, not when she cannot be made, and no name is read.
			local human = character:FindFirstChildOfClass("Humanoid")
			for _, own in { true, false } do
				local one = walker(own)
				expect(root.LocalTransparencyModifier).toBe(1)
				step(one, 20)
				expect(root.LocalTransparencyModifier).toBe(1)
				expect(human.NameDisplayDistance).toBe(0)
				-- The camera of Roblox writes to the same property, and a hat arrives late.
				c.world:Run(function()
					root.LocalTransparencyModifier = 0
					local hat = c.globals.Instance.new("Part")
					hat.Name = "Hat"
					hat.Parent = character
				end)
				expect(character.Hat.LocalTransparencyModifier).toBe(1)
				step(one, 3.5)
				expect(root.LocalTransparencyModifier).toBe(1)
				c.world:Run(function()
					one:Destroy()
					character.Hat:Destroy()
				end)
				expect(root.LocalTransparencyModifier).toBe(1)
			end
			expect(c:Problems()).toEqual({})
		end)

		it("has ideas of her own about what she holds and who is with her", function()
			local c = client()
			local Mind = c:require(c.core.Hero.Mind)
			-- What a hero with these does in five minutes of standing around: her scenes, what she feels, where she looks.
			local function stand(has: any): (any, any, any)
				local played, felt, looked = {}, {}, {}
				local beside = c.globals.Vector3.new(-2, 5, 0)
				local hero = {
					Holds = has.holds == true,
					Friend = has.friend == true,
					Feel = function(_, name)
						felt[name] = true
					end,
					LookAt = function(_, at)
						if at == beside then
							looked.friend = true
						end
					end,
					Beside = function()
						return beside
					end,
				}
				c.world:Run(function()
					local mind = Mind.new(hero, { seed = 3 })
					for _ = 1, 300 * 10 do
						local act = mind:Step(0.1, c.globals.CFrame.new(), "stand", 0)
						if act then
							played[act] = true
						end
					end
				end)
				return played, felt, looked
			end
			local played, felt, looked = stand({ holds = true, friend = true })
			expect(played.use and played.tryfriend and felt.use and felt.love and looked.friend).toBe(true)
			-- With empty hands and nobody beside her she does not pretend.
			played, felt, looked = stand({})
			expect(next(played) ~= nil).toBe(true)
			expect(played.use or played.tryfriend or felt.use or looked.friend).toBe(nil)
		end)

		it("walks in place of the character, and leaves nothing behind", function()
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
			expect(root.LocalTransparencyModifier).toBe(1)
			expect(things(c)).toBe(before)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
