-- Four sizes find a crumb in four ways, each caught while it is on its way into the bag: a kitten between the blades, a horse whose hooves
-- kick two loose, a house that shakes three out of a tree, a hill around whose paws the ground jumps.
-- The real client and server, the real land and the real rules; only the camera is ours.
--   python tools/shot.py crumbs/find --strip 2 --size 844x475
return function(s)
	local SYSTEMS = { "big", "land", "friends", "mount", "bag", "crumbs", "hero", "hero_studio" }
	s:Play({ systems = SYSTEMS, clients = SYSTEMS }, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local RS = s.game:GetService("ReplicatedStorage")
	local Rules = require(RS.Systems.Crumbs.Rules)
	local Things = require(RS.Systems.Land.Things)
	local Ground = require(RS.Systems.Land.Ground)
	local Studs = require(RS.Content.Big).SIZES
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local Crumbs, Mine, View = c.kernel:Get("Crumbs"), c.kernel:Get("Big"), c.kernel:Get("Land")
	function Big:Pool()
		return 12
	end
	s:PaintedSky()
	View:Ask(10.5, "clear")

	-- Where: on this game day, on a level meadow of Toon. A tree for the house, nothing in the way for the others.
	local day = Rules.day(h.adapters.Clock.Unix())
	local function level(x: number, z: number, far: number): boolean
		local y = Ground.Floor(x, z)
		for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0.7, 0.7 } } do
			if math.abs(Ground.Floor(x + way[1] * far, z + way[2] * far) - y) > far * 0.12 then
				return false
			end
		end
		return y > 2
	end
	local function pick(from: any?, fits: (any) -> boolean): any
		local best, near = nil, math.huge
		for cx = -12, 11 do
			for cz = -12, 11 do
				local crumb = Rules.at(cx, cz, day)
				if crumb and crumb.land == "toon" and fits(crumb) then
					local far = if from then math.abs(crumb.x - from.x) + math.abs(crumb.z - from.z) else 0
					if far > 30 and far < near or not from and not best then
						best, near = crumb, far
					end
				end
			end
		end
		return best
	end
	local toon = Things.of("toon")
	local house = pick(nil, function(crumb)
		local tree = crumb.tree
		return tree and tree.tall > 18 and tree.tall < 46 and tree.wide < 26 and level(tree.x, tree.z, 45)
	end)
	local function open(crumb: any): boolean
		return level(crumb.x, crumb.z, 14)
			and Things.free("toon", crumb.x, crumb.z, 7, toon)
			and Things.free("toon", crumb.x, crumb.z + 16, 6, toon)
	end
	local kitten = pick(house, open)
	local horse = pick(kitten, function(crumb)
		return crumb ~= kitten and crumb ~= house and open(crumb)
	end)

	local bx, bz = house.x // 256 * 256, house.z // 256 * 256
	for x = bx - 512, bx + 512, 256 do
		for z = bz - 768, bz + 256, 256 do -- she looks north
			local far = math.max(math.abs(x + 128 - house.x), math.abs(z + 128 - house.z))
			Far.tile(x, z, 256, if far < 260 then 64 else 24).Parent = s.workspace
		end
	end
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(way: Vector3) -- the engine writes this property, a script may only read it
		s._dump.records[human].props.MoveDirection = way
	end
	local function put(x: number, z: number)
		Mount:Put(s.player, x, Land:Height(x, z), z, "film", 0)
		for _ = 1, 60 do
			s:Step(0.25)
			if View:Settled() then
				break
			end
		end
	end
	local jumped = false
	local Fx = s.Core.Stage.Fx
	local burst = Fx.Burst
	function Fx:Burst(name, at, more)
		jumped = jumped or (name == "land" and more ~= nil and more.size == 9)
		return burst(self, name, at, more)
	end
	local function lies(crumb: any): boolean
		for _, one in Crumbs:Lying() do
			if one.x == crumb.x and one.z == crumb.z then
				return true
			end
		end
		return false
	end
	-- From behind her and a little aside, as low as she is.
	local function shot(name: string, size: number, side: number, behind: number)
		local me, tall = c.kernel:Get("Mount"):Place().Position, Studs[size + 1].studs
		local eye = me + Vector3.new(side, 0, behind) * tall
		eye =
			Vector3.new(eye.X, math.max(Ground.Floor(eye.X, eye.Z) + 0.35 * tall, me.Y + 0.75 * tall), eye.Z)
		s.Core.World.Kit:Ready(nil, 30)
		s:Camera(CFrame.lookAt(eye, me + Vector3.new(0, 0.55 * tall, -0.6 * tall)), 55)
		s:Shot(name)
	end
	-- She walks to it from the south; the picture is `late` seconds after it is hers.
	local function walk(
		name: string,
		size: number,
		crumb: any,
		x: number,
		z: number,
		far: number,
		late: number
	)
		put(x, z + far)
		Mine:Tap(size)
		s:Step(1.4)
		thumb(Vector3.new(0, 0, -1))
		local seen = false
		for _ = 1, 160 do
			s:Step(0.05)
			local there = lies(crumb)
			if seen and not there then
				break
			end
			seen = seen or there
		end
		s:Step(late)
		thumb(Vector3.zero)
		shot(name, size, 1.5, 2.1)
	end

	walk("a kitten: between the blades", 0, kitten, kitten.x, kitten.z, 14, 0.3)
	walk("a horse: her hooves kick them loose", 1, horse, horse.x, horse.z, 26, 0.22)
	s:Step(20, 0.25) -- the purse fills again
	walk("a house: out of a tree", 2, house, house.tree.x, house.tree.z, 60, 0.42)
	Mine:Tap(3)
	s:Step(3)
	jumped = false
	for _ = 1, 500 do -- she only stands there; as soon as the purse has three again, the next ones jump
		s:Step(0.1)
		if jumped then
			break
		end
	end
	s:Step(0.34)
	shot("a hill: the ground jumps", 3, 1.1, 1.9)
	for _, problem in c:Problems() do
		print(problem)
	end
end
