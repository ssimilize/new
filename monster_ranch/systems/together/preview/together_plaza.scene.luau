-- The plaza before a Great Launch: the clock wakes, the giants leap in, everybody hops on, the plank snaps.
return function(s)
	local QUARTER = 1798891200
	local c, h, players = require(game:GetService("ReplicatedStorage").Systems.Together.Cast)(s, QUARTER - 23)
	local Spots = c:require(s.game:GetService("ReplicatedStorage").Systems.Together.Spots)
	local lookAt = c.globals.CFrame.lookAt
	local function view(from, at, fov)
		s:Camera(lookAt(Spots.PLAZA * from, Spots.PLAZA * at), fov)
	end
	c.character:PivotTo(Spots.PLAZA * CFrame.new(Spots.STAND + Vector3.new(4, 3, 14)))
	view(Vector3.new(60, 26, 44), Vector3.new(6, 6, -44), 62)
	s:Step(1.5)
	s:Shot("plaza, clock asleep")
	view(Vector3.new(44, 9, -24), Vector3.new(30, 9, -56), 60)
	s:Step(2)
	s:Shot("clock awake")
	for index, p in players do
		h:Call(p, "Together.Join", {})
		s:Step(0.35)
		if index == 3 then
			view(Vector3.new(60, 26, 44), Vector3.new(6, 6, -44), 62)
			s:Step(0.1)
			s:Shot("they leap in")
		end
	end
	s:Step(3)
	view(Vector3.new(70, 40, 60), Vector3.new(0, 4, -40), 68)
	s:Step(0.2)
	s:Shot("all there")
	s:Step(math.max(0.1, QUARTER - h.kernel.Clock.Now() + 0.3))
	s:Shot("go")
	for _, wait in { 0.6, 0.9, 1.2, 1, 0.8, 0.8, 0.5, 0.5 } do
		s:Step(wait)
		s:Shot(string.format("+%.1f", h.kernel.Clock.Now() - QUARTER))
	end
end
