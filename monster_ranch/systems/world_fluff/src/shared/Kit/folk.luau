-- Who hangs below the knolls, asleep the wrong way round.
local Wool = require(script.Parent.Parent.Wool)

local function ear(make, colour, inner, long, wide)
	local Shape = make.Shape
	return Shape.ball(Vector3.new(wide, long, wide * 0.5), 2)
		:Paint(colour)
		:Add(Wool.disc(Shape, wide * 0.55, long * 0.62, inner, 8), 0, 0, wide * 0.26)
end

return {
	-- A bat, wrapped in his blanket, upside down (origin above him).
	["fluff/bat"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 0.7, -0.5 }, { 1.7, -2.4 }, { 1.8, -4 }, { 1.2, -5 }, { 0, -5.2 } },
			{ sides = 12, smooth = 1, colour = Wool.MINT }
		)
		body:Paint(function(x, y, z)
			return if math.floor((y + math.atan2(z, x) * 0.7 + 20) / 0.9) % 2 == 0
				then Wool.MINT
				else Wool.CREAM
		end)
		local bare = Shape.new()
		local head = Shape.ball(Vector3.new(3, 2.6, 2.6), 3):Paint(Wool.PLUM):Move(0, -5.6, 0.2)
		bare:Add(head)
		Wool.on(head, Wool.face(make, 0.62, { nap = true, nose = 0.5 }):Turn(0, 0, 180), 0, -5.7, bare, 0.06)
		for side = -1, 1, 2 do
			bare:Add(ear(make, Wool.PLUM, Wool.PAD, 2, 1.1):Turn(0, 0, side * 28), side * 1.1, -7.1, 0.1)
			bare:Add(Shape.ball(Vector3.new(0.5, 0.9, 0.5), 1):Paint(Wool.PLUM), side * 0.4, 0.1, 0)
		end
		return Wool.done(make, body, { locks = 60, length = 0.13 }, bare:Minor())
	end,
}
