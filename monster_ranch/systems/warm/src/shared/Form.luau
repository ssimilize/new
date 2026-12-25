--!strict
--[[
	Form: her body as numbers: the meshes are made from them (Kit/kitten) and feet stand on them (Ride). In her own units she sits 100 high,
	paws to ear tips, on 0, her nose along +z. Whoever draws her as tall as `studs` scales by studs / 100.

	  Form.HEAD, Form.BODY      balls { x, y, z, r } for Skin.field; the head around its own middle, which stands at Form.NECK when she sits
	  Form.Head(x, z) -> height | nil      the top of her head there, ears left out, from the middle of the head; nil: beside it
]]
local Skin = require(game:GetService("ReplicatedStorage").Systems.Dusk.Skin) :: any

local Form = {}

Form.HEAD = {
	{ 0, 6, -4, 21 },
	{ -9, 3, -2, 19.5 },
	{ 9, 3, -2, 19.5 },
	-- Cheeks: the widest of her.
	{ -16.5, -7, 4, 11.5 },
	{ 16.5, -7, 4, 11.5 },
	-- Muzzle and chin, small: she is a baby.
	{ -3.4, -9.6, 17.2, 4.6 },
	{ 3.4, -9.6, 17.2, 4.6 },
	{ 0, -7, 17, 4.2 },
	{ 0, -13.4, 13.2, 4.2 },
	-- Sockets.
	{ -12.6, -1, 21.5, -7 },
	{ 12.6, -1, 21.5, -7 },
}
Form.BODY = {
	{ 0, 15, -2, 17 },
	{ 0, 29, 1, 13 },
	{ 0, 38, 1, 9 },
	{ -13, 11, 3, 12 },
	{ 13, 11, 3, 12 },
	{ 0, 12, -12, 12 },
	{ -16, 5, 14, 5.4 },
	{ 16, 5, 14, 5.4 },
	{ -16.4, 4.6, 19, 5 },
	{ 16.4, 4.6, 19, 5 },
}
Form.EYE = { x = 12.6, y = -1.2, wide = 15.4, tall = 17.6 }
Form.NECK = { 0, 57, 3 }
Form.EAR = { x = 16.5, y = 19, z = -3, tall = 25 } -- where an ear stands on her head
Form.ARM = { x = 9.5, y = 33, z = 7, long = 25 } -- her shoulder on the body; so far down to the wrist
Form.TAIL = { 0, 9, -21 }

Form.head = Skin.field(Form.HEAD, 1.8)
Form.body = Skin.field(Form.BODY, 2.6)

function Form.Head(x: number, z: number): number?
	local y = 40
	for _ = 1, 40 do
		local far = Form.head(x, y, z)
		if far < 0.05 then
			return y
		end
		y -= math.max(far * 0.9, 0.05)
		if y < -8 then
			return nil
		end
	end
	return if Form.head(x, y, z) < 0.6 then y else nil
end

return Form
