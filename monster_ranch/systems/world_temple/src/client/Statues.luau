--[[
	Statues: those who cheat. One statue is a body, two arms and two pupils; it has poses, and is of stone in between.

		Statues.New(place, kind, cframe, scale) -> statue      kind "cat" "bear" "bunny"
		Statues.Pose(statue, cframe, left, right, eye)          arms as CFrames about the shoulder; eye = whom the pupils look at
		Statues.Loiter(place, dt)      those that stand about on the islands: they change their pose while the camera looks elsewhere
]]

type Any = any

local C, rad = CFrame.new, math.rad

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(rad(x), rad(y), rad(z))
end

local Statues = {}

-- { left arm, right arm, lean }: what one does when nobody looks.
Statues.POSES = {
	{ turn(-150, 0, -24), turn(-150, 0, 24), 0 }, -- hands up
	{ turn(0, 0, -14), turn(-88, 0, 10), 6 }, -- reaching for something
	{ turn(-40, 0, 70), turn(0, 0, 16), -8 }, -- a paw behind the back
	{ turn(-165, 0, 30), turn(30, 0, 20), 10 }, -- scratching an ear
	{ turn(-95, 30, 0), turn(-95, -30, 0), 0 }, -- counting pieces
}

function Statues.New(place: Any, kind: string, cframe: CFrame, scale: number): Any
	local statue: Any = { scale = scale }
	statue.body = place:Put("temple/statue_" .. kind, cframe, { scale = scale, shadow = false })
	statue.left = place:Put("temple/arm", cframe, { scale = scale, shadow = false })
	statue.right = place:Put("temple/arm", cframe, { scale = scale, shadow = false })
	statue.gaze = place:Put("temple/gaze", cframe, { scale = scale, shadow = false })
	Statues.Pose(statue, cframe, turn(0, 0, -14), turn(0, 0, 14), nil)
	return statue
end

function Statues.Pose(statue: Any, cframe: CFrame, left: CFrame, right: CFrame, eye: Vector3?)
	local s = statue.scale
	statue.cframe = cframe
	statue.body:PivotTo(cframe)
	statue.left:PivotTo(cframe * C(-2 * s, 6 * s, 0.2 * s) * left)
	statue.right:PivotTo(cframe * C(2 * s, 6 * s, 0.2 * s) * right)
	Statues.Look(statue, eye)
end

-- Only the pupils move: that is what gives them away.
function Statues.Look(statue: Any, eye: Vector3?)
	local s = statue.scale
	local x, y = 0, 0
	if eye then
		local to = statue.cframe:PointToObjectSpace(eye) - Vector3.new(0, 9.5 * s, 0)
		local far = math.max(to.Magnitude, 1)
		x, y = math.clamp(to.X / far * 0.6, -0.26, 0.26), math.clamp(to.Y / far * 0.6, -0.26, 0.26)
	end
	statue.gaze:PivotTo(statue.cframe * C(x * s, (9.5 + y) * s, 3.2 * s) * turn(-4, 0, 0))
end

function Statues.Loiter(place: Any, dt: number)
	local list = place.Data.statues
	if not list then
		return
	end
	local camera = workspace.CurrentCamera
	local eye, look = camera.CFrame.Position, camera.CFrame.LookVector
	for _, statue in list do
		local to = statue.cframe.Position - eye
		local far = to.Magnitude
		local seen = far < 1 or to:Dot(look) / far > 0.55
		if seen then
			statue.free = 0
			if far < 500 then
				Statues.Look(statue, eye)
			end
		else
			statue.free = (statue.free or 0) + dt
			if statue.free > 0.25 and not place.Still then
				-- Nobody looks: quickly something forbidden.
				statue.free = -0.6
				statue.pose = (statue.pose or 0) % #Statues.POSES + 1
				local pose = Statues.POSES[statue.pose]
				Statues.Pose(statue, statue.home * turn(0, 0, pose[3]), pose[1], pose[2], eye)
			end
		end
	end
end

return Statues
