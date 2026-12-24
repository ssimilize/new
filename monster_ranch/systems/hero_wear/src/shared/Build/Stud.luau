--!native
--[[
	Stud: round metal buttons and large rivets that stand out of a piece: only the half one sees, half the triangles of an Egg.

		Stud.make(w, { { at = Vector3, out = Vector3 (where it looks), r = radius, high = how far it stands out (0.6 r) }, ... },
		          { colour, light = colour of its top?, sides = 10 }) -> one Shape with all of them. thin = false in w:Put.
]]
local Stud = {}

function Stud.make(w: any, list: { any }, o: any): any
	local whole = w.Shape.new()
	local sides = o.sides or if w.far then 6 else 10
	for _, one in list do
		local r, high = one.r, one.high or one.r * 0.6
		local rows = {
			{ -0.03, r * 0.96 },
			{ high * 0.3, r },
			{ high * 0.8, r * 0.7 },
			{ high, r * 0.34 },
		}
		local dome = w.Loft.make(rows, {
			sides = sides,
			bottom = false, -- (closed above by a lid: the ink of a tip made of many corners would stick out of it)
			crisp = 100,
			colour = { o.colour, o.colour, o.light or o.colour },
		})
		local up = one.out.Unit
		local across = (if math.abs(up.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis):Cross(up).Unit
		whole:Add(dome, CFrame.fromMatrix(one.at, across, up, across:Cross(up)))
	end
	whole:Touch()
	return whole
end

return Stud
