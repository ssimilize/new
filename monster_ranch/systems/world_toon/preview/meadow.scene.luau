-- Who lives between the ranches: village, train, brook, hay, fields, from close by. python tools/shot.py world_toon/meadow --strip 3
return function(s)
	s:Play({ systems = { "pets", "worlds" }, clients = { "worlds", "world_toon" } }, function() end)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("toon"), 100)
	s:Step(3)
	local function named(name: string): any
		for _, thing in s.workspace.Stack:GetDescendants() do
			if thing.Name == name then
				return thing
			end
		end
	end
	local function look(label: string, eye: Vector3, at: Vector3, fov: number, seconds: number?)
		s:Camera(CFrame.lookAt(eye, at), fov)
		s:Step(seconds or 1.5)
		s:Shot(label)
	end
	local function polar(angle: number, radius: number, y: number): Vector3
		local a = angle * 2 * math.pi
		return Vector3.new(math.cos(a) * radius, y, math.sin(a) * radius)
	end
	s:Avatar(CFrame.new(polar(3 / 16, 318, 0)) * CFrame.Angles(0, 2, 0))
	look("village", polar(3 / 16 - 0.004, 268, 13), polar(3 / 16, 360, 9), 66)
	look("brook", polar(1 / 16 + 0.02, 250, 18), polar(1 / 16, 420, 2), 66)
	local engine = named("toon/engine"):GetPivot()
	look(
		"sheep express",
		(engine * CFrame.new(-40, 16, 34)).Position,
		(engine * CFrame.new(0, 6, -26)).Position,
		62,
		0.3
	)
	local bale = named("toon/bale"):GetPivot().Position
	local out = Vector3.new(bale.X, 0, bale.Z).Unit
	look("hay", bale - out * 40 + Vector3.new(0, 8, 0), bale + Vector3.new(0, 5, 0), 56, 0.3)
	local duck = named("toon/duck"):GetPivot().Position
	local home = Vector3.new(duck.X, 0, duck.Z).Unit
	look("ducks", duck - home * 48 + Vector3.new(0, 14, 0), duck, 60, 0.3)
	local mole = named("toon/mole"):GetPivot().Position
	look("mole", mole + Vector3.new(6, 14, 24), mole + Vector3.new(0, 4, 0), 50)
	look("fields", polar(0.16, 440, 70), polar(0.16, 640, 0), 70)
	look("hills", polar(0.3, 480, 24), polar(0.3, 760, 50), 70)
	look("under the sky", polar(3 / 16, 460, 10), polar(3 / 16, 0, 160), 80)
end
