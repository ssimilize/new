-- The two who go along: they find something to do while she stands, run after her, jump on her when she gallops, and get off again.
-- python tools/shot.py friends/pals --strip 4 --size 960x540
return function(s)
	s:Play({ systems = { "big", "land", "friends" }, clients = { "big", "land", "friends" } }, function() end)
	local h, c, p = s.h, s.c, s.player
	local Friends, Land = h:System("Friends"), h:System("Land")
	local Ground = require(s.game:GetService("ReplicatedStorage").Systems.Land.Ground)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((10 - Land:Hour()) % 24) * 60)
	Friends:Join(p, { line = "inklet", stuff = "ink", way = "giveBack" })
	Friends:Join(p, { line = "mochibun", stuff = "ink", way = "giveBack" })

	-- Whom they follow: a body driven here, in the place of the one mount shows.
	local X, Z = 300, 330
	local lead = s.Core.Critters.New({ line = "staticat", form = 2, stuff = "ink", size = 8, own = true })
	local at = { x = X, z = Z, r = 0, speed = 0 }
	local function put()
		lead:Place(CFrame.new(at.x, Ground.Height(at.x, at.z), at.z) * CFrame.Angles(0, at.r, 0))
	end
	put()
	c.kernel._systems.Mount = {
		state = "ready",
		module = {
			Body = function()
				return lead
			end,
			Place = function()
				return lead.place
			end,
			Lead = function()
				return nil
			end,
			Size = function()
				return 1
			end,
			Busy = function()
				return nil
			end,
		},
	}

	s:PaintedSky()
	for x = 0, 512, 256 do
		for z = -256, 512, 256 do
			Far.tile(x, z, 256, 48).Parent = s.workspace
		end
	end
	local function look(side, up, back)
		local eye = Vector3.new(at.x, Ground.Height(at.x, at.z), at.z)
		s:Camera(CFrame.lookAt(eye + Vector3.new(side, up, back), eye + Vector3.new(0, 3, 0)), 55)
	end
	local function walk(seconds, speed, shots, name)
		for i = 1, shots do
			for _ = 1, math.ceil(seconds / shots * 30) do
				at.speed += (speed - at.speed) * 0.15
				at.z -= at.speed / 30
				put()
				lead:Drive(at.speed)
				look(16, 9, 16)
				s:Step(1 / 30)
			end
			s:Shot(name .. i)
		end
	end
	look(16, 9, 16)
	s:Step(4)
	s:Shot("stand")
	walk(1.2, 9, 1, "walk")
	walk(3, 34, 4, "gallop")
	walk(3, 0, 2, "stop")
	s:Step(5)
	s:Shot("play1")
	s:Step(4)
	s:Shot("play2")
	s:Step(36)
	s:Shot("nap")
end
