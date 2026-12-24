-- The boss, his castle and his people, near. python tools/shot.py world_pixel/folk --strip 3 --size 800x450
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_pixel" } }, function() end)
	local Pixel = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldPixel
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("pixel", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local C, V = CFrame.new, Vector3.new
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	Kit:Ready(Kit:Names("pixel"), 60)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local made = {}
		for index, row in list do
			made[index] =
				Kit:Put("pixel/" .. row[1], C(0, 900, 0) * row[2], { scale = row[3] or 1, shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 900, 0), look + V(0, 900, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local Boss = out:require(Pixel.Boss)
	local boss = Boss.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return C(0, 900, 0)
		end,
	}, 1)
	local home = C(0, 900, 0)
	Boss.Pose(boss, home * turn(0, 14, 0), { look = "mean", left = { 26, 13, 10 }, right = { 26, 13, 10 } })
	shot("he shows his teeth", { { "hearts", C(0, 60, 0) } }, V(0, 34, 120), V(0, 32, 0), 44)
	Boss.Pose(boss, home * turn(0, -12, 0), { look = "joy", left = { 27, 31 }, right = { 27, 27 } })
	shot(
		"somebody has come",
		{ { "heart", C(-38, 48, 0) }, { "heart", C(40, 52, 0), 1.4 } },
		V(0, 34, 120),
		V(0, 32, 0),
		44
	)
	Boss.Pose(
		boss,
		home * turn(0, 16, 0),
		{ look = "shut", umbrella = true, right = { 24, 24, 5 }, left = { 27, 24, 8, 0.3 } }
	)
	shot("on his way home", {}, V(0, 40, 160), V(0, 34, 0), 44)
	Boss.Pose(
		boss,
		home * C(0, 65 * 0.84, 0) * turn(0, 24, 0),
		{ look = "mean", left = { 25, 6 }, right = { 25, 7 } }
	)
	shot("the castle", { { "castle", turn(0, 24, 0), 0.84 } }, V(0, 90, 230), V(0, 48, 0), 50)
	Boss.Pose(boss, C(0, -4000, 0), { look = "mean" })
	shot("snake: running, and bitten", {
		{ "snake_head", C(-16, 0, 6) * turn(0, 50, 0) },
		{ "snake_link", C(-25, 0, -2) * turn(0, 50, 0) },
		{ "snake_link", C(-34, 0, -9) * turn(0, 50, 0) },
		{ "snake_tail", C(-43, 0, -16) * turn(0, 50, 0) },
		{ "snake_ouch", C(20, 1, 4) * turn(0, -12, 0) },
		{ "snake_tail", C(31, -1, 4) * turn(0, 90, 0) },
	}, V(0, 14, 56), V(0, 0, 0), 48)
	shot("the thumb and its button", {
		{ "pad", turn(20, -10, 0) },
		{ "button", turn(20, -10, 0) },
		{ "thumb", turn(20, -10, 0) * C(18, 34, 0) * turn(0, 90, 0) * turn(-20, 0, 0) },
	}, V(6, 40, 150), V(12, 16, 0), 48)
	shot("slime, bat", {
		{ "slime", C(-24, 0, 0) * turn(0, 14, 0) },
		{ "slime_flat", C(-6, 0, 0) * turn(0, 6, 0) },
		{ "bat", C(12, 4, 0) * turn(0, -8, 0) },
		{ "bat_down", C(28, 2, 0) * turn(0, -14, 0) },
	}, V(2, 10, 50), V(2, 6, 0), 48)
	shot("platform, goal, cloud, hill", {
		{ "platform", C(-60, -4, 0) * turn(0, 18, 0) },
		{ "goal", C(-14, -16, 0) * turn(0, 8, 0) },
		{ "cloud", C(30, 34, 0) * turn(0, -8, 0) },
		{ "hill", C(66, -34, -60) * turn(0, -12, 0), 1.2 },
	}, V(0, 26, 150), V(4, 6, 0), 50)
	shot("shop, camp", {
		{ "shop", C(-32, -14, 0) * turn(0, 16, 0) },
		{ "camp", C(34, -8, 0) * turn(0, -14, 0) },
	}, V(0, 24, 116), V(0, 8, 0), 48)
	shot("ship, village, coins", {
		{ "ship", C(-52, 14, 0) * turn(0, 14, 0) },
		{ "village", C(58, -8, -40) * turn(0, -16, 0) },
		{ "coins", C(6, -28, 20) * turn(0, 8, 0) },
	}, V(0, 16, 150), V(0, 4, 0), 52)
	shot("blocks of the floor, from below", {
		{ "block", C(-46, 0, 0) * turn(-58, 180, 0) },
		{ "block_open", C(0, 0, 0) * turn(-58, 180, 0) },
		{ "wall", C(44, 0, 0) * turn(-58, 180, 0) },
	}, V(0, 0, 110), V(0, 4, 0), 50)
	shot("star, ring, glow, cactus, nest", {
		{ "star", C(-9, 4, 2) * turn(0, 14, 0), 1.4 },
		{ "ring", C(10, 4, 0) * turn(0, -10, 0) },
		{ "glow", C(9, -7, 0) * turn(0, -10, 0), 0.9 },
		{ "cactus", C(-9, -5, 0) * turn(0, 14, 0) },
		{ "nest", C(0, -8, 2) * turn(14, 20, 0) },
	}, V(0, 0, 30), V(0, 0, 0), 50)
end
