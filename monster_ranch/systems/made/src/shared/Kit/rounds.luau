-- What one has in one's hands in the rounds at garden, mill and oven (systems/work, shared/Rounds): the root that squeaks, the mole that
-- hangs on it, the heap of flour one falls into, the tray and the dough. They lie here because the work system has no room for more.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GRASS, WHITE, PINK, ORANGE, RED, GREEN = 0x4FBF45, 0xFFFFFF, 0xFF9FD0, 0xFFA23A, 0xFF5A5F, 0x74DB4C

local open = Bits.open

local function toon(make, shape, extra, line)
	local pieces = make.Craft.toon(shape, { unit = 5, strokes = 0, shine = false, line = line })
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 3):Soft(180):Paint(colour)
end

return {
	["toon/round_root"] = function(make) -- pulled out of the bed: it squeaks
		local Shape = make.Shape
		local root = open(
			Shape,
			{ { 0, 0 }, { 0.3, 0.25 }, { 0.75, 1.2 }, { 1, 2.1 }, { 0.8, 2.6 }, { 0, 2.75 } },
			ORANGE,
			14
		)
		root:Add(Bits.tuft(Shape, 1.6, GRASS, 6, 2), 0, 2.6, 0)
		local face =
			Bits.on(root, Bits.face(Shape, 1.15, { mood = "wow", iris = GREEN }), 0, 1.9, Shape.new())
		return toon(make, root, face, 0.1)
	end,
	["toon/round_mole"] = function(make)
		local Shape = make.Shape
		local mole = ball(Shape, 1.5, 1.7, 1.4, 0x6E5A78):Move(0, 0.85, 0)
		for _, side in { -1, 1 } do
			mole:Add(ball(Shape, 0.5, 0.35, 0.5, PINK, 2), side * 0.75, 1.15, 0.35)
		end
		mole:Add(ball(Shape, 0.4, 0.34, 0.4, PINK, 2), 0, 0.95, 0.7)
		local face =
			Bits.on(mole, Bits.face(Shape, 0.8, { mood = "smile", bead = true }), 0, 1.25, Shape.new())
		return toon(make, mole, face, 0.08)
	end,
	["toon/round_flour"] = function(make) -- a heap one falls into
		local Shape = make.Shape
		local heap = Bits.pot(
			Shape,
			{ { 0, 2 }, { 0.9, 1.85 }, { 2, 1.1 }, { 3, 0.35 }, { 3.5, 0 } },
			0xFFFBEF,
			16,
			{ smooth = 1 }
		)
		heap:Add(ball(Shape, 1.6, 0.9, 1.4, WHITE, 2), 2.4, 0.3, 1.2)
		heap:Add(ball(Shape, 1.2, 0.7, 1.1, WHITE, 2), -2.6, 0.25, 0.9)
		return toon(make, heap, nil, 0.1)
	end,
	["toon/round_tray"] = function(make)
		local Shape = make.Shape
		local tray = Shape.box(V(4.2, 0.35, 2.6), { round = 0.16, steps = 1, colour = 0x8FA3C2 })
		for _, side in { -1, 1 } do
			tray:Add(ball(Shape, 0.7, 0.5, 0.9, RED, 2), side * 2.2, 0, 0)
		end
		return toon(make, tray, nil, 0.09)
	end,
	["toon/round_dough"] = function(make)
		local Shape = make.Shape
		local dough = ball(Shape, 2.2, 1.7, 2.1, 0xFFE2AE):Move(0, 0.85, 0)
		local face = Bits.on(dough, Bits.face(Shape, 1.2, { mood = "laugh" }), 0, 0.95, Shape.new())
		return toon(make, dough, face, 0.1)
	end,
}
