--[[
	Film: the three cameras of a flight. Each returns the step of a Camera:Take.

		Film.climb(view, reduced)    behind and below the back, 14 studs off, never steeper than 52 degrees
		Film.top(view)               a slow half circle around the flyer, who has turned to the view
		Film.dive(view)              above the flyer, looking down past it, never steeper than 68 degrees
	view = { Frame, X, Y, VX, Speed (0..1), Roll (degrees more, for a hit), Over (0..1: on its head),
	         Turn (radians around a tiny planet), Lift (studs over it), Tide (degrees), Hole (0..1: in a floor), Near (0..1: how much of the scene has come), Aside,
	         Named (0..1: a new world says its name up there, the flyer hangs below it), Close (0..1: a quiet moment, from near) }
]]

local Film = {}

local min, rad, exp, clamp = math.min, math.rad, math.exp, math.clamp
local CLIMB, DIVE = math.rad(52), math.rad(68)
local BACK = 14.5 -- studs; the lens is wide, so the flyer is a hand high on a phone
local UNDER = rad(26) -- flatter than the way, always: so what comes stands above the flyer, also near the top
local FOLLOW = 0.6 -- of what the flyer moves in the window

-- What is ahead on the ground, and how steep the way is.
local function lie(frame: CFrame): (Vector3, Vector3, number)
	local right = Vector3.new(frame.XVector.X, 0, frame.XVector.Z).Unit
	return right, -right:Cross(Vector3.yAxis), math.asin(clamp(frame.LookVector.Y, -1, 1))
end

function Film.climb(view: any, reduced: boolean): (number) -> (CFrame, number)
	local x, y, roll, steep, fov, back, aside, turn = 0, 0, 0, rad(12), 84, 13, FOLLOW, 0
	return function(dt)
		local frame = view.Frame
		local right, ahead, up = lie(frame)
		local k = 1 - exp(-dt * 9)
		aside += ((if view.Pair then 0 else FOLLOW) - aside) * (1 - exp(-dt * 4)) -- two of you: both in the picture
		x += (view.X * aside - x) * k
		y += (view.Y * 0.5 - y) * k
		-- Around a tiny planet the camera goes along, by the shorter side: down is always the planet.
		turn += ((view.Turn - turn + math.pi) % (2 * math.pi) - math.pi) * (1 - exp(-dt * 12))
		-- Through the hole of a floor the camera goes on the way itself, or it would look through rock.
		local hole = view.Hole
		local goal = min(up - UNDER * (1 - hole), CLIMB + (rad(84) - CLIMB) * hole)
		steep += (goal - steep) * (1 - exp(-dt * (2.6 + 9 * hole)))
		back += ((if view.Pair then BACK + 7 else BACK) - back) * (1 - exp(-dt * 2))
		fov += (68 + 15 * view.Speed - fov) * (1 - exp(-dt * 3))
		roll += (clamp(-view.VX * 0.24, -8, 8) - 4 - roll) * (1 - exp(-dt * 5))
		local look = ahead * math.cos(steep) + Vector3.yAxis * math.sin(steep)
		local middle = frame * Vector3.new(x, y + view.Lift, 0)
		local from = middle - look * back
		if from.Y < view.Ground + 2 then -- never under the grass
			from = Vector3.new(from.X, view.Ground + 2, from.Z)
		end
		local cframe = CFrame.fromMatrix(from, right, right:Cross(look))
		local lean = if reduced then 0 else roll + view.Roll
		if not reduced then
			lean += view.Tide
		end
		if math.abs(turn) > 0.001 then
			cframe = frame * CFrame.Angles(0, 0, turn) * frame:Inverse() * cframe
		end
		-- On its head the flyer would hang behind the height at the top of a phone: look past it the other way.
		return cframe * CFrame.Angles(
			rad(10 - 12 * view.Over + 11 * (view.Named or 0) * (1 - view.Over)),
			0,
			rad(lean) + math.pi * view.Over
		),
			fov
	end
end

function Film.top(view: any, reduced: boolean): (number) -> (CFrame, number)
	local time = 0
	return function(dt)
		time += dt
		local frame = view.Frame
		local right, ahead = lie(frame)
		local turn = if reduced then 0.5 else 0.5 + 0.85 * (1 - exp(-time * 0.7)) + time * 0.03
		local close = view.Close or 0 -- a quiet moment is seen from near
		local far = (13 + 3 * (1 - exp(-time * 0.8))) * (1 - 0.24 * close)
		turn += 0.55 * close
		local side = right * math.sin(turn) - ahead * math.cos(turn)
		local at = frame.Position + Vector3.new(0, 0.8, 0)
		-- The flyer stands a little beside the middle: the ladder comes in at the thumb's side.
		local from = at + side * far + Vector3.new(0, -3.2 + 2.4 * view.Near, 0)
		local cframe = CFrame.lookAt(from, at + Vector3.new(0, 1.2, 0))
		return cframe * CFrame.new(view.Aside * 3.4 * view.Near, 0, 0), 58
	end
end

function Film.dive(view: any, reduced: boolean): (number) -> (CFrame, number)
	local x, y, roll, steep, fov, back = 0, 0, 0, rad(-20), 66, 14
	local first, round, lift, more = true, 0, 0, 0 -- how far the camera of the top was from this place: it swings over
	return function(dt)
		local frame = view.Frame
		local right, ahead, down = lie(frame)
		local k = 1 - exp(-dt * 9)
		x += (view.X * FOLLOW - x) * k
		y += (view.Y * 0.5 - y) * k
		local near = view.Near -- the scarf is open: the picture comes level with the ranch
		steep += (math.max(down + rad(8), -DIVE) * (1 - near) - rad(9) * near - steep) * (1 - exp(
			-dt * (2.4 + 3 * near)
		))
		back += (17 - 2 * near - back) * (1 - exp(-dt * 2))
		fov += (74 + 8 * view.Speed - fov) * (1 - exp(-dt * 3))
		roll += (clamp(-view.VX * 0.2, -7, 7) - roll) * (1 - exp(-dt * 5))
		local middle = frame * Vector3.new(x, y, 0)
		if first then
			first = false
			local off = middle - workspace.CurrentCamera.CFrame.Position
			round = math.atan2(off:Dot(right), off:Dot(ahead))
			lift = math.asin(clamp(off.Unit.Y, -1, 1)) - steep
			more = off.Magnitude - back
		end
		local fade = exp(-dt * 5)
		round, lift, more = round * fade, lift * fade, more * fade
		local side = right * math.cos(round) - ahead * math.sin(round)
		local away = ahead * math.cos(round) + right * math.sin(round)
		local tall = steep + lift
		local look = away * math.cos(tall) + Vector3.yAxis * math.sin(tall)
		local cframe = CFrame.fromMatrix(middle - look * (back + more), side, side:Cross(look))
		local lean = if reduced then 0 else roll
		return cframe * CFrame.Angles(rad(-2 + 5 * near), 0, rad(lean)), fov
	end
end

return Film
