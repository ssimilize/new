-- Bolster asleep: from a horse, from a kitten at his toe, from the tail and from above. python tools/shot.py hills/asleep --strip 2
return function(s)
	local Kit = s.Core.World.Kit
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Form, form = require(Hills.Form), require(Hills.Forms).bolster
	local names = {
		"toon/bolster_body",
		"toon/bolster_head",
		"toon/bolster_ear",
		"toon/bolster_paw",
		"toon/mill",
		"toon/mill_sails",
	}
	for _, g in form.groves do
		if not table.find(names, g[1]) then
			table.insert(names, g[1])
		end
	end
	Kit:Ready(names, 100)
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local function cf(p)
		return CFrame.new(p[1], p[2], p[3])
			* CFrame.Angles(0, math.rad(p[5]), 0)
			* CFrame.Angles(math.rad(p[4]), 0, math.rad(p[6]))
	end
	local function on(x, z, turn, sunk)
		return CFrame.new(x, Form.top(form, x, z) - (sunk or 1.5), z) * CFrame.Angles(0, math.rad(turn), 0)
	end
	Kit:Put("toon/bolster_body", CFrame.new())
	Kit:Put("toon/bolster_head", cf(form.head))
	for _, ear in form.ears do
		Kit:Put("toon/bolster_ear", cf(ear))
	end
	for _, paw in form.paws do
		Kit:Put("toon/bolster_paw", cf(paw))
	end
	for _, g in form.groves do
		Kit:Put(g[1], on(g[2], g[3], g[4], g[6]), { scale = g[5] })
	end
	local m = form.mill
	Kit:Put("toon/mill", on(m[1], m[2], m[3], m[5]), { scale = m[4] })
	Kit:Put("toon/mill_sails", on(m[1], m[2], m[3], m[5]), { scale = m[4] })
	s:Avatar(CFrame.new(-30, 0, 170))
	s:Step(0.3)
	local function shot(label, eye, look, fov)
		s:Camera(CFrame.lookAt(eye, look), fov)
		s:Step(0.05)
		s:Shot(label)
	end
	shot("horse", Vector3.new(-90, 12, 230), Vector3.new(-6, 48, 0), 55)
	shot("kitten", Vector3.new(-30, 1.6, 172), Vector3.new(0, 44, 40), 75)
	shot("tail", Vector3.new(230, 60, -120), Vector3.new(0, 40, -10), 50)
	shot("above", Vector3.new(-150, 190, 170), Vector3.new(0, 30, 0), 45)
end
