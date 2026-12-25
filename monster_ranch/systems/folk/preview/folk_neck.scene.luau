--[[
	One light too few for the hill, and the first at the fire holds it out (NUMBERS 22.8): it sits; it sees her come; it stretches; noses touch.
	  python tools/shot.py folk/folk_neck --strip 5 --size 568x320
]]
return function(s)
	local c = s:Play({ systems = { "big" }, clients = { "big", "folk" } })
	c.kernel.Core.UI.Hud:Mode("off")
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local at = Vector3.new(0, 0, 600)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(400, 1, 400)
	ground.Position = at - Vector3.new(0, 0.45, 0)
	ground.Color = c.globals.Color3.fromRGB(116, 219, 76)
	ground.Parent = s.workspace
	c.character:PivotTo(CFrame.new(at + Vector3.new(0, 3, 160)))
	local me = s.game:GetService("Players").LocalPlayer
	local Fire = c:require(me.PlayerScripts.Systems.Folk.World.Fire)
	local land = {
		Hour = function()
			return 15
		end,
		Height = function()
			return at.Y
		end,
	}
	local fake = setmetatable({
		Player = me,
		Get = function(_, name)
			return if name == "Land" then land elseif name == "Big" then c.kernel:Get("Big") else nil
		end,
		Now = function()
			return 0
		end,
	}, { __index = c.kernel.Core })
	local fire = Fire.new(fake, {
		x = at.X,
		z = at.Z,
		turn = 0,
		day = 1,
		coat = "candy",
		team = {
			{ line = "budling", stuff = "ink", coat = "golden" },
			{ line = "jellow", stuff = "jelly" },
			{ line = "staticat", stuff = "clay" },
		},
	})
	fire:Jar(true)
	-- Hers is a house: it comes up to the one that sits nearest to the road.
	local mine = c.kernel.Core.Critters.New({ line = "staticat", form = 1, size = 16, stuff = "ink" })
	local seat = fire._seats[1].Position
	local out = -((seat - fire.Host.Position) * Vector3.new(1, 0, 1)).Unit -- from the road, over the fire: the tent is behind them
	local side = Vector3.new(-out.Z, 0, out.X)
	local function stand(far)
		local spot = seat + out * far
		mine:Place(CFrame.lookAt(Vector3.new(spot.X, at.Y, spot.Z), Vector3.new(seat.X, at.Y, seat.Z)))
	end
	stand(60)
	s.Core.World.Kit:Ready(nil, 60)
	local far = Vector3.new(at.X, at.Y, at.Z + 200)
	local function on(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			fire:Step(1 / 30, far)
			s:Step(1 / 30)
		end
	end
	local function look(eye, point, wide)
		s:Camera(CFrame.lookAt(eye, point, Vector3.yAxis), wide or 60)
	end
	on(5)
	-- As she sees it who rides there: over the ears of hers.
	stand(30)
	look(seat + out * 62 + Vector3.new(0, 26, 0) + side * 8, seat + Vector3.new(0, 5, 0))
	on(0.5)
	s:Shot("nobody lacks anything")
	fire:Reach(function()
		return mine:Anchor("head").WorldCFrame.Position
	end)
	on(1.6)
	s:Shot("one light too few")
	stand(15)
	look(seat + out * 7 + side * 34 + Vector3.new(0, 11, 0), seat + out * 6 + Vector3.new(0, 6, 0))
	on(1.2)
	s:Shot("from the side")
	look(seat + out * 3 + side * 15 + Vector3.new(0, 6, 0), seat + out * 1.5 + Vector3.new(0, 4, 0))
	on(0.4)
	s:Shot("near")
	fire:Nose(fire._nose)
	fire:Reach(nil)
	on(0.5)
	s:Shot("noses have touched")
end
