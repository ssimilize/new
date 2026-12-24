-- The look-out: painted feet, the view from the head, a find. python tools/shot.py tasks/lookout --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f =
		Film.new(s, { task = "street_look", at = { 0, 30 }, turn = 0.4, size = 1, lights = 8, sight = 560 })
	f:Look({ -44, 34, 62 }, { 4, 3, 0 }, 58)
	s:Step(1.5)
	s:Shot("whose feet are these")
	f:Size(3)
	f:Go(0, 0)
	s:Step(1)
	f:Look({ -120, 60, 190 }, { 0, 42, 0 }, 58)
	s:Shot("mine")
	f:Eyes()
	f:Ask()
	s:Step(2.5)
	s:Shot("from up here everything glitters")
	local view = f:View()
	for n = 1, 3 do
		local one = view.sights[n]
		if one then
			local way = one.part.Position - view.frame.Position
			view.turn, view.tilt = math.atan2(way.X, way.Z), -0.16
			s:Step(1.4)
			s:Shot("somebody is there " .. n)
			f.real:Run(function()
				view:_find(n)
			end)
			s:Step(0.7)
		end
	end
	s:Step(1.5)
	s:Shot("found")
end
