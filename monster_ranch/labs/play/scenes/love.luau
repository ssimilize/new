-- Ten seconds for ever (lane hero): off her horse, a few steps, she turns and calls it with her hand; it comes; two noses; she strokes it; it
-- grows under her hand to a house and she goes on. Then the same with a kitten. One client, one take each, the camera beside the two.
-- What one looks for: do her hands lie IN the fur, do the noses really touch, does she ever stand in it, is it one movement or five?
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 60,
	server = function(stage)
		thumb.start(stage, -445, 300, 0)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local side, away, up = 80, 15, 1.5
		local eye: Vector3?, look: Vector3? = nil, nil
		local on = false
		-- After everybody else: this film has a camera of its own.
		RunService:BindToRenderStep("love", 3000, function(dt: number)
			local critter = on and my.system("Mount", "Body")
			if not critter then
				eye, look = nil, nil
				return
			end
			local her = my.place() + Vector3.new(0, 2.8, 0)
			local it = critter.place.Position + Vector3.new(0, math.min(critter.height, 26) * 0.45, 0)
			local middle = her:Lerp(it, 0.45)
			local way = (it - her) * Vector3.new(1, 0, 1)
			way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
			local want = middle + (CFrame.Angles(0, math.rad(side), 0) * way) * away + Vector3.new(0, up, 0)
			eye = if eye then (eye :: Vector3):Lerp(want, 1 - math.exp(-dt * 2.2)) else want
			look = if look then (look :: Vector3):Lerp(middle, 1 - math.exp(-dt * 3)) else middle
			local camera = workspace.CurrentCamera
			camera.CFrame, camera.FieldOfView = CFrame.lookAt(eye :: Vector3, look :: Vector3), 40
		end)
		local function love(size: number, name: string)
			my.step(name .. ": off")
			my.size(size)
			my.stop(2)
			side, away, up = 80, if size == 0 then 9 else 15, if size == 0 then 0.8 else 1.5
			stage.note(name .. " off", tostring(my.system("Mount", "Foot", true)))
			my.stop(1.6)
			on = true
			my.stop(0.3)
			local at = my.place()
			my.to(at.X + 3, at.Z - 9, 1.5, 0.6)
			my.stop(0.5)
			my.step(name .. ": she calls it")
			stage.note(name .. " fond", tostring(my.system("Hero", "Do", "fond")))
			my.stop(1.6)
			my.step(name .. ": noses and hand")
			side, away, up = 75, if size == 0 then 7 else 11, 0.6
			my.stop(3.4)
			my.step(name .. ": it grows")
			side, away, up = 65, 26, 0.5
			my.size(2)
			my.stop(4.2)
			my.system("Hero", "Do", "stop")
			my.stop(0.6)
			on = false
			my.system("Mount", "Foot", false)
			my.stop(1.6)
		end
		love(1, "horse")
		love(0, "kitten")
		RunService:UnbindFromRenderStep("love")
		my.done()
	end,
}
