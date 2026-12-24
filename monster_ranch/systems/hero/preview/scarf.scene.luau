-- The scarf of wins on somebody who rides: three hands, twelve and thirty-two, at rest and at a gallop, on a horse and on a house; and
-- two riders whose monsters touch noses.
-- python tools/shot.py hero/scarf --strip 3 --size 640x360
return function(s)
	s:Play({ systems = {}, clients = { "hero", "hero_wear" } })
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Systems = game:GetService("ReplicatedStorage").Systems
	local Looks = require(Systems.Hero.Looks)
	local OneMore = require(Systems.HeroWear.Build.OneMore)
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(1600, 2, 1600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace

	local function rider(line: string, size: number, studs: number, look: any, own: boolean): any
		local character = Instance.new("Model")
		local root = Instance.new("Part")
		root.Name, root.Size, root.Anchored = "HumanoidRootPart", Vector3.new(2, 2, 1), true
		root.Parent = character
		character.PrimaryPart = root
		Instance.new("Humanoid").Parent = character
		character.Parent = workspace
		local critter =
			s.Core.Critters.New({ line = line, form = size + 1, size = studs, own = true, still = true })
		local walker = Hero.Walker({
			character = character,
			look = look,
			own = own,
			stage = s.Core.Stage,
			critters = s.Core.Critters,
			now = true,
		})
		return { critter = critter, walker = walker, root = root, size = size, at = CFrame.new(), speed = 0 }
	end
	local function run(riders: { any }, seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			for _, one in riders do
				one.at *= CFrame.new(0, 0, -one.speed / 30)
				one.critter:Place(one.at)
				one.critter:Drive(if one.speed > 0 then one.speed else nil)
				one.root.CFrame = one.at
				one.walker:Carry({
					place = one.at,
					ride = {
						critter = one.critter,
						size = one.size,
						speed = one.speed,
						full = if one.size == 1 then 60 else 36,
						turn = 0,
						vy = 0,
						air = false,
					},
				})
				one.walker:Step(1 / 30)
			end
			s:Step(1 / 30)
		end
	end
	local function look(one: any, side: number, away: number)
		local middle = one.walker.Hero:Middle().Position
		local eye = middle
			+ (one.at.Rotation * CFrame.Angles(0, math.rad(side), 0)):VectorToWorldSpace(
				Vector3.new(0, 0, away)
			)
		s:Camera(
			CFrame.lookAt(eye + Vector3.new(0, away * 0.22, 0), middle - Vector3.new(0, away * 0.08, 0)),
			48
		)
	end
	-- Whoever is far from the lens is not drawn: it goes along for the last steps.
	local function see(one: any, name: string, side: number, away: number)
		for _ = 1, 12 do
			look(one, side, away)
			run({ one }, 1 / 30)
		end
		look(one, side, away)
		s:Shot(name)
	end

	for i, of in { { "cindlet", 1, 8 }, { "mossbun", 2, 26 } } do
		local one = rider(of[1] :: string, of[2] :: number, of[3] :: number, Looks.storm, true)
		one.at = CFrame.new(i * 60, 0, 300)
		for _, hands in { 3, 12, 32 } do
			one.walker:Hang(OneMore.of(hands))
			one.speed = 0
			run({ one }, 2)
			see(one, string.format("%d hands, %s", hands, of[1] :: string), 55, 17)
			one.speed = if of[2] == 1 then 60 else 36
			run({ one }, 1.6)
			see(one, "at a gallop", 70, 17)
		end
		one.walker:Destroy()
		one.critter:Destroy()
	end

	-- Nose to nose: as near as their heads are long.
	local a = rider("cindlet", 1, 8, Looks.storm, true)
	local b = rider("mossbun", 1, 8, Looks.storm, false)
	run({ a, b }, 0.2)
	local _, long = a.critter:Bounds()
	local _, other = b.critter:Bounds()
	a.at = CFrame.lookAlong(Vector3.new(0, 0, long.Z * 0.5), Vector3.new(0, 0, -1))
	b.at = CFrame.lookAlong(Vector3.new(0, 0, -other.Z * 0.5), Vector3.new(0, 0, 1))
	run({ a, b }, 1.5)
	for _, one in { a, b } do
		one.critter:Do("peek")
		one.walker.Mind:Notice(Vector3.new(0, 5, 0), 1.6, 0.9)
	end
	local function both(name: string)
		s:Camera(CFrame.lookAt(Vector3.new(19, 9, 0), Vector3.new(0, 6, 0)), 48)
		s:Shot(name)
	end
	run({ a, b }, 0.7)
	both("two noses")
	a.walker:Pose("hello")
	b.walker:Pose("hello")
	run({ a, b }, 0.6)
	both("hello")
	run({ a, b }, 0.6)
	both("hello, still")
end
