-- The hole of the Plush Land before, on the way, and what stays there. python tools/shot.py story/stays_seam --strip 3 --size 568x320
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local shared = s.game:GetService("ReplicatedStorage").Systems.Story
	local Config = require(shared.Config)
	local C = Config.PLUSH
	local Story, player = g.server:System("Story"), g.player
	local mine = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local seam, swing
	local Seam, Swing = require(mine.Story.Seam), require(mine.Story.Swing)
	local stepS, stepW = Seam.Step, Swing.Step
	function Seam.Step(self, ...)
		seam = self
		return stepS(self, ...)
	end
	function Swing.Step(self, ...)
		if self.look.land == "plush" then
			swing = self
		end
		return stepW(self, ...)
	end
	local pet = s.Core.Critters.New({ line = "budling", form = 1, size = 11, stuff = "ink", still = true })
	local function rides(at: Vector3, to: Vector3, seconds: number, up: number?, back: number?)
		local way = V(to.X - at.X, 0, to.Z - at.Z).Unit
		at = V(at.X, math.max(at.Y, g.floor.Height(at.X, at.Z)), at.Z)
		pet:Place(CFrame.lookAlong(at, way))
		g.look(at - way * (back or 26) + V(0, up or 15, 0), at + way * 30 + V(0, 8, 0), 62, seconds)
	end
	local function turn(step: number, names: { string })
		for _, name in names do
			Story:Turn(player, "plush", step, name)
		end
		Story:Turn(player, "plush", step)
	end
	local hole = V(C.HOLE.x, g.floor.Height(C.HOLE.x, C.HOLE.z), C.HOLE.z)
	local from = hole + V(-30, 1, -112)
	rides(from, hole, 1.5, 26, 34)
	g.shot("a hole in the quilt")
	turn(1, { "tear1", "tear2", "tear3", "needle", "seam1", "seam3", "seam5", "seam2" })
	g.server.kernel.Net:Fire(player, "Story.Thread", { what = "post", n = 4 })
	rides(from, hole, 1.5, 26, 34)
	g.shot("a star is sewn")
	turn(2, { "seam4", "seam6", "pull1", "pull2" })
	rides(from, hole, 1.2, 26, 34)
	g.shot("two pulls")
	turn(3, { "keep_budling" })
	rides(from, hole, 4, 26, 34)
	g.shot("shut, and the needle stays")
	local keep = hole + V(C.KEEP.x, 0, C.KEEP.z)
	pet:Place(CFrame.lookAlong(keep + V(-17, 2, 6), V(1, 0, -0.35).Unit))
	g.look(keep + V(-14, 17, 34), keep + V(-3, 3, 0), 55, 1)
	g.shot("who has sewn it")
	-- On the rope.
	swing.rope:Set(-52, -56, 14, 20, 0, 0)
	for _ = 1, 3 do
		s:Step(1 / 60, 1 / 60)
	end
	local foot = swing.top + V(swing.rope.x, swing.rope.y, swing.rope.z)
	pet:Place(CFrame.lookAlong(foot - V(0, 9, 0), V(1, 0, -0.25).Unit))
	g.look(foot + V(-34, 14, 14), foot + V(20, -8, -6), 66, 0)
	g.shot("a rope to swing on")
	local slide = V(C.SLIDE.x, hole.Y, C.SLIDE.z)
	rides(slide + V(-26, 1, -20), slide, 0.6, 15, 22)
	g.shot("a loop: who pulls it?")
	seam:Thread({ what = "slide", n = 0 })
	pet:Place(CFrame.new(hole + V(0, 13, 0)) * CFrame.Angles(0.5, 2.4, 0))
	g.look(hole + V(-62, 52, -64), hole, 62, 0.75)
	pet:Place(CFrame.new(hole + V(0, 13, 0)) * CFrame.Angles(0.5, 2.4, 0))
	g.shot("the patch opens")
	g.look(hole + V(-150, 60, -240), hole + V(0, 40, 0), 55, 2)
	g.shot("from the road, for ever")
end
