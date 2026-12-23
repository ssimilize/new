--[[
	Hare: the people of the Moon, cut from pale stone. Hare.make(make, options) -> shape, face; feet at 0, 9 tall with ears.
		mood  "awake" "nap" "glad" "oh"     arms = "down" "up" "front"     hat, apron     colour     ears = degrees apart
]]
local Stone = require(script.Parent.Stone)

type Any = any

local Hare = {}

function Hare.make(make: Any, options: Any): (Any, Any)
	local Shape = make.Shape
	local o = options or {}
	local coat = o.colour or Stone.PALE
	local dark = Shape.Colour.mix(coat, 0x9AA2D8, 0.55)
	local hare = Shape.ball(Vector3.new(4, 4.2, 3.7), 3, 2.2):Paint(coat):Move(0, 2.1, 0)
	hare:Paint(0xFFFFFF, function(x, y, z)
		return z > 1.1 and math.abs(x) < 1.2 and y < 3.2
	end)
	local head = Shape.ball(Vector3.new(3.9, 3.3, 3.4), 4, 2.3):Paint(coat):Move(0, 5.1, 0.3)
	local face = Stone.face(Shape, head, 0, 5.2, 1.62, o.mood or "awake", { look = o.look })
	-- A nose like a drop of candy.
	face:Add(Shape.ball(Vector3.new(0.5, 0.36, 0.3), 1):Paint(0xFF7F96):Minor(), 0, 4.78, 2.05)
	hare:Add(head)
	for _, side in { -1, 1 } do
		local apart = (o.ears or 12) + (if side == 1 then 8 else 0)
		-- The left ear knows everything, the right one gives up half way.
		local tip = if side == 1 and not o.stiff then { 1.5, 3.1, 0.9 } else { 0.2, 4.6, -0.2 }
		hare:Add(
			Shape.tube({ { 0, 0, 0 }, { 0.1, 2.3, -0.1 }, tip }, function(t)
				return 0.34 + 0.52 * math.sin(math.min(1, t * 1.05) * math.pi * 0.86)
			end, { sides = 6, smooth = 2, flat = 0.5, colour = coat, up = Vector3.zAxis })
				:Paint(0xFFA5B8, function(x, _, z, _, _, nz)
					return nz > 0.55 and math.abs(x) < 3 and z > -2
				end)
				:Turn(-6, 0, -side * apart),
			side * 0.95,
			6.3,
			0
		)
		hare:Add(Shape.ball(Vector3.new(1.4, 0.9, 2.2), 2):Paint(coat), side * 1.15, 0.45, 1.3)
		local arm = if o.arms == "up"
			then { { side * 1.6, 3, 0.4 }, { side * 2.7, 3.9, 0.9 }, { side * 2.9, 5.6, 1.1 } }
			elseif o.arms == "front" then {
				{ side * 1.5, 3, 0.6 },
				{ side * 1.7, 2.7, 2 },
				{ side * 0.9, 2.9, 3.2 },
			}
			else { { side * 1.6, 3.1, 0.4 }, { side * 2.3, 2.3, 1.1 }, { side * 1.7, 1.6, 1.7 } }
		hare:Add(Shape.tube(arm, 0.55, { sides = 5, smooth = 1, colour = coat }))
	end
	hare:Add(Shape.ball(1.5, 2):Paint(0xFFFFFF):Minor(), 0, 1.2, -1.9)
	hare:Paint(dark, function(_, y, z)
		return z < -1.2 and y < 1.6 and y > 0
	end)
	if o.apron then
		local bib = Shape.ball(Vector3.new(3.4, 3.1, 1.2), 2, 2.4):Paint(o.apron):Move(0, 2, 1.55)
		hare:Add(bib)
	end
	if o.hat then
		local hat = Shape.puff(
			{ { 0, 1.7, 0, 1.1 }, { 0.9, 1.5, 0.2, 0.8 }, { -0.9, 1.5, 0, 0.85 }, { 0, 1.5, 0.8, 0.8 } },
			{ detail = 2 }
		):Paint(0xFFFFFF)
		hat:Add(
			Shape.lathe({ { 0, 1.2 }, { 1, 1.2 }, { 1.05, 0 }, { 0, 0 } }, { sides = 8, colour = 0xFFFFFF })
		)
		hare:Add(hat:Turn(4, 0, 9), -0.1, 6.4, 0.7)
	end
	return hare, face
end

function Hare.stone(make: Any, hare: Any, face: Any?, light: Any?): Any
	return Stone.join(
		make,
		make.Craft.moon(hare, {
			unit = 5,
			craters = 0,
			crystals = 0,
			veins = false,
			dust = false,
			facet = 24,
			fine = 9,
		}),
		face,
		light
	)
end

return Hare
