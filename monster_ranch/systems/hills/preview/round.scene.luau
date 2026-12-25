-- The friend Hill of Toon on its walk at sunset: it gets up, the basket comes down, the view from up there, and the gate to Plush.
-- python tools/shot.py hills/round --strip 6 --size 568x320 --limit 1200
return function(s)
	s:Play({ systems = { "big", "land" }, clients = { "big", "land", "world_toon", "world_plush", "hills" } })
	local RS = s.game:GetService("ReplicatedStorage")
	local Scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Rounder, Bed = require(Scripts.Hills.Rounder), require(Scripts.Hills.Bed)
	local Round, Far = require(RS.Systems.Hills.Round), require(Scripts.Land.Far)
	local Land, Kit = s.c.kernel:Get("Land"), s.Core.World.Kit
	local ctx = s.c.kernel:_context("Hills")
	s:PaintedSky()
	Land:Ask(18.5, "clear")
	local function ground(x, z)
		return math.max(Land:Height(x, z), Land:Water(x, z))
	end
	local row = Round.ById.toon
	for x = -1024, 768, 256 do
		for z = -768, 768, 256 do
			Far.tile(x, z, 256, 48).Parent = s.workspace
		end
	end
	local begin
	local bed = Bed.new(ctx, row.hill)
	local one = Rounder.new(ctx, row, bed, ground)
	function one:_at()
		return begin
	end
	begin = ctx:Now()
	local kitten = s.Core.Critters.New({ line = "budling", form = 1, size = 2.4, still = true })
	local horse = s.Core.Critters.New({ line = "inklet", form = 2, size = 8, still = true })
	-- t = seconds since it got up; where = the place they stand on
	local function to(t, where)
		begin = ctx:Now() - t + 1.5
		for _ = 1, 15 do
			s:Step(0.1)
			local now = ctx:Now()
			one:Step(now)
			local floor = where(row, begin, now, ground)
			kitten:Place(floor * CFrame.new(-3, 0, 3) * CFrame.Angles(0, math.pi, 0))
			horse:Place(floor * CFrame.new(3, 0, -2) * CFrame.Angles(0, math.pi - 0.4, 0))
		end
	end
	local function look(name, t, where, from, at, fov)
		to(t, where)
		local head = Round.head(row, begin, ctx:Now(), ground)
		s:Camera(CFrame.lookAt(head * from, head * at), fov or 60)
		for _ = 1, 40 do
			s:Step(0.05)
			if Land:Settled() then
				break
			end
		end
		Kit:Ready(nil, 30)
		to(t, where)
		s:Shot(name)
	end
	local function stop(n)
		for t = 0, row.long, 0.5 do
			if Round.when(row, 0, t).stop == n then
				return t
			end
		end
		return 0
	end
	local first, last = stop(1), stop(3)
	look("it gets up", 4.5, Round.head, Vector3.new(-120, 20, 260), Vector3.new(0, -30, 0))
	look("it walks", first - 20, Round.head, Vector3.new(-190, -60, 250), Vector3.new(0, -70, 0))
	look("the basket", first + 14.6, Round.basket, Vector3.new(-60, -128, 190), Vector3.new(0, -70, 20), 72)
	look(
		"a kitten looks up",
		first + 14.9,
		Round.basket,
		Vector3.new(16, -134, 118),
		Vector3.new(0, -40, 10),
		80
	)
	look("the view", last - 12, Round.head, Vector3.new(4, 17, -30), Vector3.new(0, 4, 60), 74)
	look("the gate to Plush", last + 12, Round.head, Vector3.new(110, 40, -180), Vector3.new(0, -50, 60), 64)
	one:Destroy()
end
