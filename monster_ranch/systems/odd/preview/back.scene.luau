-- Way 17: two ears too many in my shadow, the mirror at the water, and how it falls; then as somebody else sees it.
--   python tools/shot.py odd/back --strip 2 --size 568x320 --limit 1500
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 10 })
	local x0, z0 = r:Level()
	local x, z = r:Water(x0, z0)
	r:Ground(x0, z0)
	r:Go(x0, z0, 0)
	r:Tap(1)
	r:Begin("onYourBack")
	s:Step(1)
	r:Baked({ "odd/ears", "odd/mirror" })
	s:Step(1)
	local ears = s.workspace:FindFirstChild("odd/ears", true)
	local mine = r.c.kernel:Get("Mount"):Body()
	local body, tall = mine.place.Position, mine.height
	-- Its parts are moved, not its pivot.
	local function where(thing: any): Vector3?
		local part = thing
			and (if thing:IsA("BasePart") then thing else thing:FindFirstChildWhichIsA("BasePart", true))
		return part and part.Position
	end
	local at = where(ears) or body + Vector3.new(4, 0, 0)
	local mid = at:Lerp(body, 0.4)
	local out = Vector3.new(at.X - body.X, 0, at.Z - body.Z).Unit
	-- From beyond the tips, over them to her.
	r:Look(
		at + out * tall * 1.5 + Vector3.new(-out.Z, 0, out.X) * tall * 0.7 + Vector3.new(0, tall * 1.3, 0),
		mid + Vector3.new(0, tall * 0.2, 0)
	)
	s:Step(0.3)
	s:Shot("a shadow with too many ears")
	r:Eyes()

	-- With the water before her: where it lies from here.
	local wet, wx, wz = 0, x, z
	for step = 0, 23 do
		local a = step / 12 * math.pi
		local low = r.Land:Floor(x + 14 * math.sin(a), z + 14 * math.cos(a))
		if low < wet then
			wet, wx, wz = low, x + 14 * math.sin(a), z + 14 * math.cos(a)
		end
	end
	r:Ground(x, z)
	r:Go(x, z, math.atan2(x - wx, z - wz))
	r:Tap(1)
	s:Step(3)
	-- First with her own eyes, as on the phone; then from near, straight into it.
	s:Step(1)
	s:Shot("the mirror shows two")
	r:Tap(2)
	s:Step(2.5)
	local pool = where(s.workspace:FindFirstChild("odd/mirror", true))
	if pool then
		local eye, high = s.workspace.CurrentCamera.CFrame.Position, r.c.kernel:Get("Mount"):Body().height
		local way = Vector3.new(eye.X - pool.X, 0, eye.Z - pool.Z).Unit
		local face = Vector3.new(pool.X, high * 0.6, pool.Z)
		r:Look(face + way * high * 1.7 + Vector3.new(0, high * 0.6, 0), face, 50)
	else
		print("film: no mirror")
	end
	s:Step(0.6)
	s:Shot("both of us, upside down")
	r:Eyes()
	local ground = r.Land:Height(x, z)
	local to = Vector3.new(wx - x, 0, wz - z).Unit
	local side = Vector3.new(-to.Z, 0, to.X)
	r:Look(Vector3.new(x, ground + 16, z) + side * 52 + to * 8, Vector3.new(x, ground + 13, z) + to * 4)
	r:Tap(0)
	s:Step(0.55)
	s:Shot("it hangs in the air")
	s:Step(0.6)
	s:Shot("it lands")
	r:Eyes()
	s:Step(0.8)

	-- On somebody else.
	s:Step(2)
	local q = r:Join(x0 + 4, z0 - 20)
	r:Go(x0, z0 + 22, 0)
	r:Tap(1)
	r:Size(2, q)
	s:Step(1)
	r:Begin("onYourBack", q)
	s:Step(3)
	s:Shot("on somebody else, and mine looks at it")
	local there = r.Mount:Where(q)
	local floor = r.Land:Height(there.x, there.z)
	r:Look(Vector3.new(there.x + 34, floor + 26, there.z + 34), Vector3.new(there.x, floor + 15, there.z))
	s:Step(1)
	s:Shot("from near")
end
