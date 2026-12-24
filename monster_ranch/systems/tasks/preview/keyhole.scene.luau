-- Through the keyhole, from the wardrobe at the door to the mouse on it. python tools/shot.py tasks/keyhole --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "mouse_house", at = { 6, 46 }, turn = 0.6, size = 1, lights = 3 })
	local plan =
		require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Keyhole).make(f:Now().seed)
	local frame = f.frame
	f:Look({ 34, 24, 66 }, { 0, 9, 16 }, 58)
	s:Step(2)
	s:Shot("it will never fit through that door")
	local n = 0
	for _, row in plan.things do
		n += 1
		f:Slide(f:Now().things["a" .. n].key, 0)
		f:Size(0)
		f:Go(row.out[1], row.out[2])
		s:Step(1.2)
		if n == 1 then
			f:Look({ row.out[1] + 6, 6, row.out[2] + 13 }, { row.out[1], 2, row.out[2] }, 55)
			s:Shot("small enough to ride on a back")
		end
		f:Go(0, 26, math.pi)
		f:Look({ 3, 5, 40 }, { 0, 3, 18 }, 60)
		s:Step(0.4)
		if n == 1 then
			s:Shot("through the mouth of the house")
		end
		f:Go(row.spot[1] * 0.4, row.spot[2] * 0.4 + 4, math.pi)
		f:Look({ -row.spot[1] * 0.5, 9, 17 }, { row.spot[1] * 0.7, 3, row.spot[2] * 0.6 }, 66)
		s:Step(0.8)
		if n == 1 then
			s:Shot("inside it knows where it belongs")
		end
		f:Go(row.spot[1], row.spot[2])
		s:Step(1)
		f:Go(row.spot[1] * 0.4, row.spot[2] * 0.4 + 4, math.pi)
		f:Slide(f:Now().things["a" .. n].key, 1)
		s:Step(0.8)
	end
	s:Step(0.8)
	s:Shot("home")
	return frame
end
