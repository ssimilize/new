--!native
--[[
	Egg: soft round lumps that lie on a piece: padded claws, buttons of felt, pompoms, pills. Few triangles.

		Egg.make(w, { { at = Vector3, r = { x, y, z }, turn = CFrame?, top = 0.8 how narrow it is above (1 = an egg with two equal ends) }, ... },
		         { colour, sides = 10, rings = 6 }) -> one Shape with all of them
]]
local Egg = {}

function Egg.make(w: any, list: { any }, o: any): any
	local sides = o.sides or if w.far then 6 else 10
	local rings = o.rings or if w.far then 3 else 6
	local whole = w.Shape.new()
	for _, one in list do
		local rows = {}
		local top = one.top or 1
		for i = 0, rings do
			local a = -math.pi / 2 + math.pi * i / rings
			local up = math.sin(a)
			local wide = math.max(math.cos(a), 0.02) * (if up > 0 then 1 - (1 - top) * up else 1)
			rows[i + 1] = { up * one.r[2], wide * one.r[1], wide * one.r[3], wide * one.r[3] }
		end
		local egg =
			w.Loft.make(rows, { sides = sides, bottom = false, top = false, crisp = 100, colour = o.colour })
		whole:Add(egg, (one.turn or CFrame.identity) + one.at)
	end
	whole:Touch()
	return whole
end

return Egg
