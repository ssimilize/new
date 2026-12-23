--[[
	The tower: the neck of a llama. Nobody has ever seen her feet. Storeys are 60 high and 40 across; her head hangs down
	beside her own neck near the top and looks who is coming, in her nightcap.
]]
local Wool = require(script.Parent.Parent.Wool)

local HIGH = 60

-- One storey: thick wool with a waist at both ends, so that storeys turned against each other fit.
local function neck(Shape, colour, seed)
	local body = Shape.lathe({
		{ 0, -1 },
		{ 16, -1 },
		{ 19, HIGH * 0.12 },
		{ 21.5, HIGH * 0.3 },
		{ 19.5, HIGH * 0.5 },
		{ 21.5, HIGH * 0.7 },
		{ 19, HIGH * 0.88 },
		{ 16, HIGH + 1 },
		{ 0, HIGH + 1 },
	}, { sides = 16, smooth = 1, colour = colour })
	return body:Lumps(1.6, 11, seed)
end

local function wool(make, body, seed, extra, where)
	return Wool.done(
		make,
		body,
		{ unit = 40, puffs = 34, length = 0.27, seed = seed, where = where },
		extra and extra:Minor()
	)
end

return {
	["fluff/neck"] = function(make)
		return wool(make, neck(make.Shape, Wool.LILAC, 2), 3)
	end,

	-- With a scarf wound around it twice, the ends flying.
	["fluff/neck_scarf"] = function(make)
		local Shape = make.Shape
		local scarf = Shape.new()
		for k = 0, 1 do
			scarf:Add(
				Shape.tube(
					Wool.ring(16, function(a)
						return 21.5, math.sin(a + k) * 2.5
					end),
					4.2,
					{ closed = true, sides = 5, smooth = 1, soft = 180, colour = Wool.ROSE }
				)
					:Paint(function(x, y)
						return if math.floor((math.atan2(y, x) / math.pi + 1) * 8) % 2 == 0
							then Wool.ROSE
							else Wool.CREAM
					end)
					:Turn(90, 0, 0),
				0,
				25 + k * 7.5,
				0
			)
		end
		for side = -1, 1, 2 do
			local long = if side == 1 then 26 else 18
			local tail = Shape.sheet(9, long, {
				cells = { 2, 8 },
				colour = Wool.ROSE,
				at = function(u, v)
					local x = (u - 0.5) * 9
					return x + side * (5 + v * 12), 28 - v * long * 0.9, 25 + math.sin(v * 5) * 3 + v * 5
				end,
			})
			tail:Paint(function(_, y)
				return if math.floor(y / 4) % 2 == 0 then Wool.ROSE else Wool.CREAM
			end)
			local back = tail:Clone():Flip()
			scarf:Add(tail)
			scarf:Add(back)
		end
		scarf:Add(Shape.ball(Vector3.new(11, 10, 8), 3):Paint(Wool.PAD), 0, 28, 24)
		return wool(make, neck(Shape, Wool.LILAC, 4), 5, scarf, function(_, y)
			return y < 18 or y > 40
		end)
	end,

	-- With three nests in it: somebody small sleeps in the wool.
	["fluff/neck_nest"] = function(make)
		local Shape = make.Shape
		local nests = Shape.new()
		for i = 0, 2 do
			local bird = Shape.new()
			bird:Add(
				Shape.tube(
					Wool.ring(9, function()
						return 5.6
					end),
					2.2,
					{ closed = true, sides = 5, smooth = 1, soft = 180, colour = Wool.CREAM }
				):Turn(90, 0, 0)
			)
			local colour = ({ Wool.BLUE, Wool.MINT, Wool.PEACH })[i + 1]
			local head = Shape.ball(Vector3.new(9, 8.4, 8.4), 2):Paint(colour):Move(0, 3.4, 0)
			Wool.on(
				head,
				Wool.face(make, 1.9, { nap = i ~= 1, nose = 0.7, noseColour = Wool.GOLD, mouth = "none" }),
				0,
				4,
				bird,
				0.1
			)
			bird:Add(head)
			bird:Add(Shape.ball(Vector3.new(1, 3.4, 1), 1):Paint(colour):Turn(0, 0, 18), 0.4, 8.6, 0)
			nests:Add(bird, CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0, 13 + i * 16, 21))
		end
		return wool(make, neck(Shape, Wool.PLUM, 6), 7, nests)
	end,

	-- Her head, hanging: the neck comes out of the tower at the origin, bends over (+z) and down.
	["fluff/llama"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bend = Wool.limb(
				Shape,
				{ { 0, -8, 4 }, { 0, 12, 10 }, { 0, 25, 26 }, { 0, 24, 44 }, { 0, 10, 52 } },
				function(share)
					return 16 - 4.5 * share
				end,
				Wool.LILAC,
				2
			)
			bend:Add(Shape.puff({ { 0, 2, 54, 14 }, { 0, -3, 58, 12 } }, { detail = 5, colour = Wool.LILAC }))
			local bare = Shape.new()
			local face = Shape.ball(Vector3.new(21, 19, 18), 4, 2.3):Paint(Wool.CREAM):Move(0, -7, 63)
			bare:Add(face)
			Wool.on(
				face,
				Wool.face(make, 5.4, { half = Wool.LILAC, nose = 0.75, apart = 1.15 }),
				0,
				-4.5,
				bare,
				0.3
			)
			-- A fringe that she never cuts.
			for i = -2, 2 do
				bare:Add(
					make.Craft.Details.puff(8, Wool.LILAC, 0xE6DEFF):Turn(50, 0, i * -14),
					i * 4.2,
					5.5 - math.abs(i),
					66
				)
			end
			return Wool.done(make, bend, {
				unit = 40,
				puffs = 36,
				length = 0.22,
				seed = 9,
				where = Wool.bare({ 0, -7, 66, 14 }),
			}, bare:Minor())
		end,
	},

	-- One ear, on the origin, pointing up; it turns to every sound.
	["fluff/llama_ear"] = function(make)
		local Shape = make.Shape
		local ear =
			Shape.slab(Shape.Outline.leaf(17, 7.5, 12), 3, { puff = 1.2, rings = 1, colour = Wool.LILAC })
				:Turn(0, 0, 90)
				:Move(0, 8, 0)
		local inner = Shape.slab(Shape.Outline.leaf(12, 4, 8), 0.8, { rings = 1, colour = Wool.PAD })
			:Turn(0, 0, 90)
			:Move(0, 7.5, 1.9)
		return Wool.done(
			make,
			ear,
			{ locks = 60, length = 0.24, comb = { 0, 1, 0 }, where = Wool.bare({ 0, 7, 4, 6 }) },
			inner:Minor()
		)
	end,

	-- Her nightcap, 75 high; on her head half as big.
	["fluff/nightcap"] = function(make)
		local Shape = make.Shape
		local cap = Shape.lathe({
			{ 21, 0 },
			{ 19, 12 },
			{ 13, 34 },
			{ 7, 58 },
			{ 4, 74 },
			{ 0, 75 },
		}, { sides = 14, smooth = 1, colour = Wool.NIGHT }):Paint(function(_, y)
			return if math.floor(y / 9) % 2 == 0 then Wool.NIGHT else Wool.BLUE
		end)
		local brim = Shape.tube(
			Wool.ring(16, function()
				return 21
			end),
			5.4,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = Wool.CREAM }
		):Turn(90, 0, 0)
		return Wool.done(make, brim, { unit = 40, puffs = 22, length = 0.24, seed = 3 }, cap)
	end,
}
