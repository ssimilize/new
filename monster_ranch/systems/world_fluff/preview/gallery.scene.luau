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
	shot("the herd", {
		{ "braid", 0, -70, -40 },
		{ "llama_nap", -110, -40, -40, 25 },
		{ "llama_curlers", 0, -40, -40 },
		{ "llama_mop", 110, -40, -40, -25 },
		{ "mop_down", 110, -40, -40, -25 },
	}, V(0, -20, 220), V(0, 20, 0), 66)
	shot("the ground, from below", {
		{ "cat", 0, 60, 0 },
		{ "cat_head", 70, 76, 62, -70 },
		{ "cat_paw", 40, 50, 92, -70 },
		{ "tail", -30, 64, 100 },
		{ "tail_tip", -8, 64, 104 },
	}, V(0, -70, 210), V(0, 50, 30), 74)
	shot("beasts", {
		{ "calf", -40, 0, 0, 15 },
		{ "bear", 40, 0, 0, -15 },
		{ "bank", 0, 36, -40 },
	}, V(0, -34, 110), V(0, 4, 0), 66)
	shot("a knoll", {
		{ "knoll", 0, 0, 0 },
		{ "tree", -7, 0, -5 },
		{ "cria", 6, 0.6, 5, 10, 1.3 },
		{ "bat", 0, -15, 6, 0, 1.8 },
		{ "feather", 24, 8, 4, 30 },
	}, V(0, 2, 56), V(0, 0, 0), 60)
	shot("the mammoth, the yeti", {
		{ "beast", -60, 0, 0, 20 },
		{ "beast_trunk", -50, -12, 29, 20 },
		{ "beast_ear", -98, 20, 6, 20 },
		{ "beast_ear", -24, 20, -20, 20 },
		{ "beast", 80, 0, 0, -20 },
		{ "beast_lids", 80, 0, 0, -20 },
		{ "yeti", 10, 70, -40 },
		{ "yeti_arm", 40, 72, -40 },
		{ "cushion", 50, 110, -30 },
		{ "fence", 10, -50, 40, 0, 4 },
	}, V(10, 0, 200), V(10, 28, 0), 66)
	shot("comb, mobile", {
		{ "comb", 0, 0, 0 },
		{ "wave", -24, 10, 6 },
		{ "wave", 24, 10, 6 },
		{ "mobile", 150, 0, 0 },
		{ "nap_star", 150, 36, 0 },
		{ "tail", 118, -6, 20 },
		{ "tail_tip", 118, 20, 20 },
	}, V(50, 0, 210), V(50, -6, 0), 60)
end
