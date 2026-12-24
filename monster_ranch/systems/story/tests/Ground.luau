-- What the pictures of the story share: the server of the spec, the land drawn around the camera, the film run forward.
-- Ground(s, after, all) -> g: all = also the lands that are still folded up in this build.
-- after = fn(server, player): the film is over, and this has happened since. That player leaves and comes back
-- before the picture begins; g.player is the one who plays, g.server where.
return function(s, after, all: boolean?)
	local RS = s.game:GetService("ReplicatedStorage")
	if all then
		require(RS.Content.Lands).choose()
		require(RS.Systems.Land.Ground).Forget()
	end
	local w = require("./Stage")()
	if after then
		w.options.save = function(server, player)
			server:Call(player, "Story.Seen", { step = "mama" })
			after(server, player)
		end
	end
	s:Play(w.options)
	local mine = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Far, Floor = require(mine.Land.Far), require(RS.Systems.Land.Ground)
	local story = s.kernel:Get("Story")
	-- Whoever waits for something to be baked runs the clock of the game on: what is a film stands still meanwhile.
	local held, treads = false, {}
	for _, name in { "Minute", "Print", "Treads", "Washing", "Lambs", "Lion", "Seam", "Bay" } do
		local class = require(mine.Story[name])
		local step = class.Step
		function class.Step(self, ...)
			if name == "Treads" then
				treads[self.land] = self -- to start the film of a footprint at any time: g.print(land)
			end
			if not held then
				step(self, ...)
			end
		end
	end
	local tiles = {}
	local sea = Instance.new("Part")
	sea.Anchored, sea.Size, sea.Position = true, Vector3.new(2048, 0.4, 2048), Vector3.new(0, -0.2, 0)
	sea.Color, sea.Transparency = Color3.fromRGB(38, 176, 224), 0.25
	sea.Material, sea.CastShadow = Enum.Material.SmoothPlastic, false
	sea.Parent = s.workspace
	s:PaintedSky()

	local g: any = { story = story, floor = Floor, stage = w, server = s.h, player = s.player }
	function g.print(land: string): any
		return treads[land].show
	end
	-- These stands are pressed, whatever the server says: g.down("painted", 1, 2)
	function g.down(land: string, ...: number)
		local down = {}
		for _, n in { ... } do
			down[tostring(n)] = true
		end
		treads[land].down = down
	end
	-- The camera there for so many seconds, then the picture.
	function g.look(from: Vector3, at: Vector3, fov: number, seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			s:Camera(CFrame.lookAt(from, at), fov)
			s:Step(1 / 30, 1 / 30)
		end
		s:Camera(CFrame.lookAt(from, at), fov)
	end
	function g.ground()
		local frame = s.workspace.CurrentCamera.CFrame
		local eye, look = frame.Position, frame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z).Unit
		local wanted = {}
		for x = -1920, 1664, 256 do
			for z = -1920, 1664, 256 do
				local way = Vector3.new(x + 128 - eye.X, 0, z + 128 - eye.Z)
				local far = way.Magnitude
				if far < 260 or way.Unit:Dot(flat) > 0.35 and far < 1500 then
					local cells = if far < 330 then 48 elseif far < 800 then 24 else 10
					wanted[x .. " " .. z .. " " .. cells] = { x, z, cells }
				end
			end
		end
		for key, part in tiles do
			if not wanted[key] then
				part:Destroy()
				tiles[key] = nil
			end
		end
		for key, row in wanted do
			if not tiles[key] then
				tiles[key] = Far.tile(row[1], row[2], 256, row[3])
				tiles[key].Parent = s.workspace
			end
		end
	end
	-- Runs until the film is `at` seconds into this phase, by the clock of the film: Minute.time. Coarse steps where nobody looks, fine
	-- ones before a picture. false: the phase went by before.
	function g.to(phase: string, at: number): boolean
		local waited, inside = 0, false
		while waited < 90 do
			local now, time = story:Film()
			if now == phase then
				inside = true
				if time >= at then
					return true
				end
			elseif inside then
				return false
			end
			local step = if inside and at - time < 0.5 then 1 / 30 else 1 / 15
			s:Step(step, step)
			waited += step
		end
		return false
	end
	-- Runs until fn() is true, for at most so many seconds.
	function g.till(fn: () -> any, most: number): boolean
		for _ = 1, math.ceil(most * 30) do
			if fn() then
				return true
			end
			s:Step(1 / 30, 1 / 30)
		end
		return false
	end
	function g.shot(name: string)
		g.ground()
		held = true
		s.Core.World.Kit:Ready(nil, 20)
		held = false
		s:Step(1 / 60, 1 / 60)
		s:Shot(name)
	end
	return g
end
