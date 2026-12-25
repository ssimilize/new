-- Umble asleep round her ranch: from the way to the gate, from under his nose, one eye, stroked, the sign before him, and at night.
-- python tools/shot.py home/umble --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local set = Set.new(s, { "hills", "walk" }, function(h, p)
		local Home = h:System("Home")
		for _, one in { { "toon/cottage", 10, 2 }, { "decor_tree", -14, 8 }, { "decor_fountain", 0, 14 } } do
			pcall(Home.Add, Home, p, one[1], one[2], one[3])
		end
		local save = h:Section(p, "Story")
		save.seen.eye = true
		save.seen.friend = true
	end, 13)
	local h, p = set.h, set.p
	local Giant = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Walk.Giant) -- there only once the set stands
	set.real:Size(0)
	set.s.Core.World.Kit:Ready(Giant.Names(true), 90)
	local frame = set.home:Yard().plot
	local function look(from, to, fov)
		local eye, at = frame * from, frame * to
		s:Camera(CFrame.lookAt(eye, at), fov or 50)
		s:Step(0.3, 1 / 30)
	end
	local V = Vector3.new
	set:Go(4, 150)
	set:Settle()
	set:Shot("coming home")
	look(V(34, 26, 190), V(-22, 14, 60), 50)
	set:Shot("from the meadow")
	set:Go(-28, 132)
	s:Step(1.4, 1 / 15)
	set:Shot("one eye")
	local him = set.home:Yard().extras.place.pieces.eye
	set.real:Run(function()
		him:Stroke()
	end)
	s:Step(0.9, 1 / 30)
	set:Shot("his nose is stroked: the eye goes back by itself")
	s:Step(2.4, 1 / 15)
	h:System("Bag"):Add(p, "star", "all", 300, "scene")
	h:System("Bag"):Add(p, "stuff", "ink", 20, "scene")
	s:Step(1.5, 1 / 15)
	look(V(30, 13, 108), V(-14, 14, 62), 55)
	set:Shot("the sign, and he waits")
	-- The three places of the first long play: against him as a horse, at the gate one step to the left at night (below), and beside his cheek.
	set.real:Size(1)
	set:Go(-20, 96)
	s:Step(1.4, 1 / 15)
	set:Shot("a horse against his cheek")
	look(V(-50, 24, 78), V(20, 26, 150), 70) -- the lens in the middle of his head: all of him is glass, the sky is the sky
	set:Shot("the lens inside of him")
	look(V(16, 12, 152), V(-34, 20, 84), 50)
	s:Step(1, 1 / 30)
	set:Shot("and out again")
	set:Till(21.5)
	s:Step(1.5, 1 / 15)
	set:Go(-8, 50)
	s:Step(1.4, 1 / 15)
	set:Shot("night, one step to the left of the gate")
	look(V(34, 26, 190), V(-22, 14, 60), 50)
	set:Shot("at night")
	look(V(120, 60, 420), V(-10, 10, 20), 40)
	set:Shot("from the hills")
end
