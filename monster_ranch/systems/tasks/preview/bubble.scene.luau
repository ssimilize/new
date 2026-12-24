-- The snorer and its bubble. python tools/shot.py tasks/bubble --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local task = "snore_path"
	local f = Film.new(s, { task = task, at = { 6, 52 }, size = 0, lights = 3 })
	f:Look({ 40, 24, 56 }, { 0, 10, 6 }, 54)
	s:Step(1.5)
	s:Shot("somebody sleeps across the path")
	f:Go(0, 17, math.pi)
	f:Eyes()
	local said, was = {}, 0
	local function shot(what: string)
		if not said[what] then
			said[what] = true
			s:Shot(what)
		end
	end
	for _ = 1, 600 do
		local view = f:View()
		if view.done then
			break
		end
		if view.phase == "up" and view.ball.Size.X > 7 then
			shot("inside the bubble")
		elseif view.phase == "full" then
			shot("gold: now")
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		if hint and hint.size ~= was then
			was = hint.size
			f:Size(hint.size)
			if hint.size > 0 then
				s:Step(0.25)
				shot("bang")
			end
		end
		s:Step(0.1)
	end
	f:Look({ 40, 24, 56 }, { 0, 10, 6 }, 54)
	s:Step(1.8)
	s:Shot("it is up")
end
