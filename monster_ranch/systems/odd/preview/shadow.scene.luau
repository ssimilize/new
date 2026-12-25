-- Way 9: the shadow in the evening grass, an ear that sticks out, two that are one, and how it stands up.
--   python tools/shot.py odd/shadow --strip 2 --size 568x320 --limit 1500
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 17.4 })
	-- Fifty level studs in a row: the ground of the film is coarser than the true one and swallows what lies on a slope.
	local x0, z0 = r:Meadow()
	local best = math.huge
	for x = x0 - 160, x0 + 160, 8 do
		for z = z0 - 160, z0 + 160, 8 do
			local y, worst = r.Land:Height(x, z), 0
			for far = -10, 52, 6 do
				for _, across in { -14, 0, 14 } do
					worst = math.max(worst, math.abs(r.Land:Height(x + far, z + across) - y))
				end
			end
			if y > 2 and worst < best and r:Dry(x + 20, z) and #r.Land:Things(x + 20, z, 30) == 0 then
				best, x0, z0 = worst, x, z
			end
		end
	end
	r:Go(x0, z0)
	r:Ground(x0, z0)
	s:Step(1)
	r:Begin("shadow")
	local run = r.Odd:Now(r.p, "shadow")
	run.side, run.heads, run.sizes = 1, 1, { 1, 0, 2 }
	local names = { "odd/shade_eyes", "odd/feet" }
	for n = 1, 6 do
		table.insert(names, "odd/shade" .. n)
	end
	r:Baked(names)

	-- She stands at its feet as large as it is; true as soon as the two are one.
	local function fits(): boolean
		local step = run.step
		run.x, run.z = x0, z0
		r:Go(x0, z0, 0)
		r:Tap(run.sizes[step])
		for _ = 1, 24 do
			s:Step(0.25)
			if run.fit then
				return true
			end
		end
		print("film: the two do not become one at step " .. step)
		return false
	end
	local function look(tall: number)
		local ground = r.Land:Height(x0, z0)
		local x = x0 + tall * 0.8
		-- Low and near, from beyond its ears: they come first.
		r:Look(
			Vector3.new(x0 + tall * 2.9, ground + tall * 0.95 + 1, z0 + tall * 1.25),
			Vector3.new(x + tall * 0.2, ground, z0)
		)
	end

	fits() -- so that it lies here
	r:Go(x0 - 8, z0 + 22, -0.5)
	s:Step(1)
	s:Shot("nobody stands there")
	look(8)
	s:Step(0.5)
	s:Shot("a shadow with eyes")
	r:Go(x0, z0, 0)
	r:Tap(0)
	s:Step(1.2)
	s:Shot("too small: ears stick out")
	fits()
	s:Step(1.6)
	s:Shot("two are one")
	for _ = 1, 3 do
		if run.over then
			break
		end
		local step = run.step
		fits()
		for _ = 1, 20 do
			if run.step ~= step or run.over then
				break
			end
			s:Step(0.25)
		end
	end
	local ground = r.Land:Height(run.x, run.z)
	r:Look(Vector3.new(run.x + 34, ground + 24, run.z + 62), Vector3.new(run.x + 6, ground + 12, run.z))
	s:Step(0.9)
	s:Shot("it stands up")
	s:Step(1.2)
	s:Shot("and is somebody")
end
