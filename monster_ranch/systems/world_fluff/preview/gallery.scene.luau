-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_fluff/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("fluff", 0)
	s.Core.Stage.Light:Push(
		"fluff.air",
		s.c:require(s.game:GetService("ReplicatedStorage").Systems.WorldFluff.Wool).AIR,
		0.01
	)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "fluff/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6] })
		end
		local avatar = s:Avatar(CFrame.new(eye + (look - eye) * 0.4 + Vector3.new(0, 294, 0)))
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 300, 0), look + Vector3.new(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		avatar:Destroy()
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local V = Vector3.new
	s:Step(3)
	if s.PaintedSky then
		s:PaintedSky()
	end
	shot("items", {
		{ "star", -27, 0, 4, 10 },
		{ "ring", -17, 0, 0, 15 },
		{ "glow", -5, 0, 0, -10 },
		{ "puff", 7, 0, 0, 10 },
		{ "nest", 17, -2, 0, -20 },
		{ "cell", 28, 0, 0, -15 },
	}, V(0, 2, 40), V(0, 0, 0), 50)
	shot("tower", {
		{ "neck", 0, -120, -30 },
		{ "neck_scarf", 0, -60, -30, 20 },
		{ "neck_nest", 0, 0, -30 },
		{ "llama", 0, 60, -30, 0 },
		{ "llama_ear", -9, 72, 22, 0 },
		{ "llama_ear", 9, 72, 22, 0 },
		{ "nightcap", 0, 60, -30 },
	}, V(60, -40, 130), V(0, 28, 0), 72)
	shot("ground, from below", {
		{ "floor_pillow", -40, 60, 0 },
		{ "floor_torn", 46, 60, -10 },
		{ "cat_nap", 0, 60, 52, 180 },
		{ "cat_awake", 0, 60, -60 },
	}, V(0, -34, 60), V(0, 40, 0), 78)
	shot("beasts", {
		{ "bear", -44, 0, 0, 15 },
		{ "whale", 0, 14, 0, -40 },
		{ "rabbit", 44, 0, 0, -15 },
		{ "peak", -20, -30, -20 },
		{ "bank", 26, -30, 0 },
	}, V(0, -24, 88), V(0, -4, 0), 62)
	shot("islands", {
		{ "pillow", -24, 6, 0, 20 },
		{ "tuft", 20, 6, 0 },
		{ "hut", 16, 6.6, 2, -10 },
		{ "tree", 26, 6, 0 },
		{ "bed", -26, 6, 4, 20 },
		{ "pile", -14, 6, 2 },
		{ "sloth", 22, -4, 8 },
		{ "bat", -16, -5, 10 },
	}, V(0, -6, 56), V(0, 4, 0), 60)
	shot("folk", {
		{ "sheep", -18, -4, 0, 30 },
		{ "owl", -11, -4, 0, 8 },
		{ "chick", -5, -4, 0 },
		{ "alpaca", 0.5, -4, 0, 25 },
		{ "dustbunny", 6, -4, 0 },
		{ "mouse", 11.5, -4, 0, 10 },
		{ "moth", -8, 6, 0, 10 },
		{ "bee", 7, 5, 0, -25 },
		{ "sloth", 18, 8, 0 },
		{ "bat", 24, 6, 0 },
	}, V(2, 1, 28), V(2, 0.8, 0), 55)
	shot("props", {
		{ "hut", -18, -4 },
		{ "tree", -9, -4 },
		{ "lamp", -2.5, -4 },
		{ "bed", 6, -4, -2, -25 },
		{ "bottle", 13, -4, 2 },
		{ "brush", 18.5, -4, 0, -10 },
		{ "pile", 26, -4, -2 },
		{ "fence", 0, 7, 0, 20 },
		{ "feather", -14, 8, 4, 30 },
	}, V(3, 1, 32), V(3, 1.5, 0), 55)
	shot("the beast, a mountain", {
		{ "beast", -40, 0, 0, 20 },
		{ "beast_ear", -64, 32, 8, 20 },
		{ "beast_ear", -22, 32, -8, 20 },
		{ "beast_nap", -40, 0, 0, 20 },
		{ "beast", 70, 0, 0, -20 },
		{ "beast_sneeze", 70, 0, 0, -20 },
		{ "mountain", 0, 70, -40 },
		{ "mountain_arm", 24, 72, -40 },
		{ "cushion", 40, 100, -30 },
	}, V(10, 0, 190), V(10, 28, 0), 62)
	shot("comb, mobile", {
		{ "comb", 0, 0, 0 },
		{ "wave", -24, 10, 6 },
		{ "wave", 24, 10, 6 },
		{ "mobile", 150, 0, 0 },
		{ "moon", 150, 36, 0 },
		{ "tail", 118, -6, 20 },
		{ "tail_tip", 118, 20, 20 },
	}, V(50, 0, 210), V(50, -6, 0), 60)
end
