-- What belongs to the folk: Nib's den with his washing line, the lanterns of a cup, the blanket, the three prizes.
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk" } })
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = at - Vector3.new(0, 0.45, 0)
	ground.Color = c.globals.Color3.fromRGB(116, 219, 76)
	ground.Parent = s.workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 160)))
	local World = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Folk.World
	local Den, Lanterns = c:require(World.Den), c:require(World.Lanterns)
	local ctx = c.kernel.Core
	local me = s.game:GetService("Players").LocalPlayer
	local fake = setmetatable({
		Player = me,
		Get = function()
			return nil
		end,
		Now = function()
			return 0
		end,
	}, { __index = ctx })
	local toon = c:require(s.game:GetService("ReplicatedStorage").Content.Lands).ById.toon
	local den = Den.new(fake, { land = "toon", den = { x = at.X - toon.x, z = at.Z - toon.z, turn = 0 } })
	den:Opened(5)
	local ring = Lanterns.new(fake, "toon", at.X + 90, at.Z)
	local put = {}
	for n, name in { "prize_peg", "prize_ticket", "prize_leaf", "blanket" } do
		put[n] = s.Core.World.Kit:Put(
			"folk/" .. name,
			CFrame.new(at + Vector3.new(-90 + n * 9 + (if n == 4 then 6 else 0), 0, 0)),
			{}
		)
	end
	s.Core.World.Kit:Ready(nil, 60)
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			den:Step(1 / 30)
			ring:Step(1 / 30)
			s:Step(1 / 30)
		end
	end
	local function look(x, y, z, far)
		local eye = at + Vector3.new(x, y, z)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, far * 0.32, far), eye), 46)
	end
	look(10, 4, 0, 40)
	on(1)
	s:Shot("Nib's den, five sacks opened")
	ring:Row({
		id = "c1",
		cup = 3,
		phase = "play",
		who = {
			["u" .. me.UserId] = { name = "Mia", user = me.UserId, wins = 2, sash = false, out = false },
			u2 = { name = "Leo", user = 2, wins = 1, sash = "quick", out = false },
			f_nib = { name = "Nib", user = false, wins = 0, sash = "brave", out = false },
			f_baa = { name = "Conductor Baa", user = false, wins = 1, sash = "cup", out = false },
		},
	})
	look(90, 5, 0, 52)
	on(1.2)
	s:Shot("a cup of four")
	look(-63, 3.5, 0, 36)
	on(0.5)
	s:Shot("prizes and the blanket")
end
