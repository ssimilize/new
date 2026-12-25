-- Way 17: two ears too many in my shadow, the mirror at the water, and how it falls; then as somebody else sees it.
--   python tools/shot.py odd/back --strip 2 --size 568x320 --limit 1500
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 10 })
	local x0, z0 = r:Meadow()
	local x, z = r:Water(x0, z0)
	r:Ground(x0, z0)
	r:Go(x0, z0, 0)
	r:Begin("onYourBack")
	s:Step(1)
	r:Baked({ "odd/ears", "odd/mirror" })
	s:Step(1)
	local ears = s.workspace:FindFirstChild("odd/ears", true)
	local body = r.c.kernel:Get("Mount"):Body().place.Position
	-- Its parts are moved, not its pivot.
	local part = ears
		and (if ears:IsA("BasePart") then ears else ears:FindFirstChildWhichIsA("BasePart", true))
	local at = if part then part.Position else body + Vector3.new(4, 0, 0)
	local mid = (at + body) / 2
	local out = Vector3.new(at.X - body.X, 0, at.Z - body.Z).Unit
	r:Look(
		mid + out * 9 + Vector3.new(-out.Z, 0, out.X) * 9 + Vector3.new(0, 17, 0),
		mid + Vector3.new(0, 1, 0)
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
	-- Over her shoulder into the puddle, and the shore behind it: she is in the picture as well.
	local function glance()
		local row = r.Odd:Now(r.p, "onYourBack").mirror
		if not row then
			print("film: no mirror")
			return
		end
		local tall = r.c.kernel:Get("Mount"):Body().height
		local here = r.Mount:Where(r.p)
		local way = Vector3.new(here.x - row.x, 0, here.z - row.z).Unit
		local aside = Vector3.new(-way.Z, 0, way.X)
		local pool = Vector3.new(row.x, tall * 0.5, row.z)
		r:Look(pool + way * tall * 3.1 + aside * tall * 1.1 + Vector3.new(0, tall * 1.5, 0), pool, 45)
	end
	glance()
	s:Step(0.6)
	s:Shot("the mirror shows two")
	r:Tap(2)
	s:Step(2.5)
	glance()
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
