-- Somebody under a blanket beside the road: still many days, then its own day: the wool flies off and they tumble out.
-- python tools/shot.py wild/blanket --strip 3 --size 568x320 --limit 900
return function(s)
	local c = s:Play({
		systems = { "big", "land", "friends", "mount", "wild" },
		clients = { "big", "land", "wild" },
	})
	local h = s.h
	local Land = h:System("Land")
	h:Advance(((11 - Land:Hour()) % 24) * 60)
	local function go(seconds)
		for _ = 1, math.round(seconds * 15) do
			s:Step(1 / 15)
			h.adapters._step()
			h.adapters._step()
		end
	end
	local soon, late
	for line, one in h:Client(s.player).session.Wild.blankets do
		one.line = line
		if one.knots == 0 then
			soon = one
		elseif one.knots == 8 then
			late = one
		end
	end
	s:PaintedSky()
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local function there(one, off, up, side)
		local x, z = one.x, one.z
		for tx = (x - 128) // 256 * 256, (x + 128) // 256 * 256, 256 do
			for tz = (z - 128) // 256 * 256, (z + 128) // 256 * 256, 256 do
				Far.tile(tx, tz, 256, 48).Parent = s.workspace
			end
		end
		local y = Land:Height(x, z)
		local front = Vector3.new(-math.sin(one.r), 0, -math.cos(one.r))
		local right = Vector3.new(-front.Z, 0, front.X)
		local eye = Vector3.new(x, y, z) + front * off + right * side + Vector3.new(0, up, 0)
		s:Camera(CFrame.lookAt(eye, Vector3.new(x, y + 3, z)), 45)
		return Vector3.new(x, y, z), front
	end
	there(late, 17, 7, 6)
	go(12) -- the wool is a big recipe
	s:Shot(late.line .. ", " .. late.knots .. " days")
	local at, front = there(soon, 44, 17, 14)
	local stand = at + front * 60 -- still too far for it to notice
	h:System("Mount"):Put(s.player, stand.X, Land:Height(stand.X, stand.Z), stand.Z, "film", 0)
	go(10)
	stand = at + front * 18
	h:System("Mount"):Put(s.player, stand.X, Land:Height(stand.X, stand.Z), stand.Z, "film", 0)
	c.character.PrimaryPart.CFrame = CFrame.new(stand + Vector3.new(0, 3, 0))
	go(0.2)
	s:Shot(soon.line .. ", its day")
	for _ = 1, 40 do
		go(0.1)
		if h:LastEvent(s.player, "Wild.Woke") then
			break
		end
	end
	go(1.25)
	s:Shot("the wool flies off")
	go(0.5)
	s:Shot("they tumble out")
	go(5)
	s:Shot("one comes to ask")
end
