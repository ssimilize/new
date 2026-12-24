--[[
	The tower: three llamas who never stop. Their necks are braided, cream, caramel and cocoa, nobody has ever seen their feet,
	and every two hundred studs one of them looks out of the braid to see who is coming. One has just been woken up and
	still wears her nightcap, one is in the middle of doing her hair and chews a daisy, and one cannot see a thing for fringe
	until somebody flies by. Storeys are 120 high; heads look to +z, their neck comes out of the braid at the origin.
]]
local Wool = require(script.Parent.Parent.Wool)

local HIGH = 120
local CREAM, CARAMEL, COCOA = 0xFFF0DC, 0xF0AC74, 0xA9796E
local TAU = 2 * math.pi

local SHAG = { 0.16, -1, 0.1 } -- which way the wool of a neck lies: down, and a little around

-- One of the three: her neck out of the braid, her skull with a face carved into it, a snout, ears, wool around all of it.
-- `hair` = what is on her head, `skin` = of the snout, `face` = more options of the eyes.
local function llama(o: any)
	return {
		landmark = true,
		make = function(make: any)
			local Shape = make.Shape
			local wool = o.wool
			local body = Shape.tube(
				{ { 0, -14, 0 }, { 0, -10, 26 }, { 0, 6, 47 }, { 0, 30, 50 }, { 0, 52, 47 } },
				function(t)
					return 21 - 3.4 * math.sin(t * math.pi)
				end,
				{ sides = 14, smooth = 2, colour = wool, soft = 180 }
			)
			body:Add(Shape.ball(Vector3.new(62, 56, 52), 4, 2.15):Paint(wool):Soft(180), 0, 62, 50)
			-- The snout, long and soft, broader at its end.
			local snout = Shape.ball(Vector3.new(36, 27, 40), 4, 2.35):Paint(o.skin):Soft(180)
			snout:Warp(function(x, y, z)
				local out = math.clamp(z / 20, -1, 1)
				return x * (1 + 0.1 * out), y * (1 + 0.06 * out) - 1.5 * out, z
			end)
			body:Add(snout:Turn(6, 0, 0), 0, 52, 80)
			for _, side in { -1, 1 } do
				-- Ears like bananas.
				local ear = Shape.tube(
					{ { 0, 0, 0 }, { side * 7, 14, 1 }, { side * 7.5, 28, 0 }, { side * 1.5, 40, -1 } },
					function(t)
						return 1.4 + 6.4 * math.sin((0.16 + 0.84 * t) * math.pi) ^ 0.8
					end,
					{ sides = 10, smooth = 2, cap = "round", flat = 0.62, colour = wool, soft = 180 }
				)
				ear:Paint(function(_, _, z, _, _, nz, colour)
					return if nz > 0.55 and z > 0 then 0xFF9FA6 else colour
				end)
				body:Add(ear:Turn(-6, side * -18, side * (o.ears or -20)), side * 21, 82, 44)
			end
			local face = table.clone(o.face or {})
			for key, value in
				{
					cute = true,
					cell = 0.56,
					y = 72,
					size = 21,
					apart = 0.86,
					mouth = false,
					skin = wool,
					cheeks = 0xFF9E9E,
					lashes = true,
				}
			do
				if face[key] == nil then
					face[key] = value
				end
			end
			local function free(x: number, y: number, z: number): boolean
				-- Eyes, cheeks and snout stay bare.
				return y < 84 and not (z > 58 and y > 32 and math.abs(x) < 34)
			end
			local pieces = make.Craft.fluff(body, {
				unit = 80,
				seed = o.seed,
				face = face,
				tufts = {
					count = 78,
					length = 0.2,
					width = 1,
					pale = o.pale or 0.3,
					comb = { 0.1, -1, 0.12 },
					where = free,
				},
				where = free,
			})
			local out = pieces[1].shape
			-- What a llama's nose looks like: a soft Y, two nostrils, a lip in two halves.
			local last = Shape.new()
			local tip = Shape.ball(Vector3.new(17, 10, 9), 3, 2.2):Paint(o.nose or 0xE27E88):Soft(180)
			last:Add(tip, 0, 57, 100)
			for _, side in { -1, 1 } do
				last:Add(
					Shape.ball(Vector3.new(3.4, 4.6, 2.4), 2):Paint(0x7E3448):Turn(0, 0, side * 24),
					side * 4.4,
					57,
					104.2
				)
				last:Add(Shape.tube(
					if o.chews and side == 1
						then { { 0, 52, 101.6 }, { 0, 46.5, 101.6 }, { 5, 42.6, 101 }, { 13, 48, 96 } }
						else {
							{ 0, 52, 101.6 },
							{ 0, 46.5, 101.6 },
							{ side * 5, 43.6, 101 },
							{ side * 14, 50, 95.6 },
						},
					0.8,
					{ sides = 6, smooth = 2, cap = "round", colour = 0xB85C6C, soft = 180 }
				))
			end
			out:Add(last:Bare())
			if o.hair then
				o.hair(make, Shape, out)
			end
			return pieces
		end,
	}
end

-- Thick tufts from one point on the crown to all sides, `from` to `to` in degrees around it (0 = to the front).
local function mop(make: any, Shape: any, o: any): any
	local out = Shape.new()
	local Details = make.Craft.Details
	for i = 0, o.count - 1 do
		local a = math.rad(o.from + (o.to - o.from) * (i + 0.5) / o.count)
		local row = i % (o.rows or 2)
		local long = o.long * (1 - 0.2 * row)
		local dx, dz = math.sin(a), math.cos(a)
		local out1, down = o.out or 0.9, (o.down or 0.8) - 0.5 * row
		local size = math.sqrt(out1 * out1 + down * down)
		local place = { dx * 5, row * 4, dz * 5, dx * out1 / size, -down / size, dz * out1 / size }
		-- Its round side looks up and out.
		Details.stand(
			out,
			Details.tuft(o.wide or 0.62, o.root, o.tip, if i % 2 == 0 then 0.12 else -0.12),
			place,
			long,
			-dx * down / size,
			-out1 / size,
			-dz * down / size,
			0
		)
	end
	return out:Minor()
end

return {
	-- The braid: three necks around each other, one turn a storey, so that storeys fit onto each other.
	["fluff/braid"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for k, colour in { CREAM, CARAMEL, COCOA } do
				local points = {}
				for i = 0, 10 do
					local t = i / 10
					local a = (t + k / 3) * TAU
					points[i + 1] = { math.cos(a) * 17, t * (HIGH + 4) - 2, math.sin(a) * 17 }
				end
				out:Add(Shape.tube(points, function(t)
					return 18.4 + 1.4 * math.sin(t * TAU * 2 + k)
				end, { sides = 10, smooth = 1, colour = colour, soft = 180 }))
			end
			return make.Craft.fluff(out, {
				unit = 70,
				seed = 3,
				tufts = {
					count = 100,
					length = 0.27,
					width = 1.05,
					comb = SHAG,
					pale = 0.26,
					where = function(x, _, z)
						return x * x + z * z > 27 ^ 2
					end,
				},
			})
		end,
	},

	-- She was asleep a minute ago.
	["fluff/llama_nap"] = llama({
		wool = CREAM,
		skin = 0xFFD9BE,
		seed = 4,
		face = { lid = 0.46, angle = -0.7, iris = 0x6C5BD0, look = { 0, -0.2 } },
		ears = -46,
		hair = function(make, Shape, out)
			local cap = Shape.tube(
				{ { 0, -4, 0 }, { 0, 12, -4 }, { 9, 29, -9 }, { 29, 35, -10 }, { 46, 22, -8 }, { 51, 2, -5 } },
				function(t)
					return 28 * (1 - t) ^ 0.8 + 5
				end,
				{ sides = 12, smooth = 1, cap = "round", colour = 0xFF9468, soft = 180 }
			)
			cap:Split(function(x, y)
				return math.sin((math.atan2(y + 6, x - 34) + 0.4) * 9)
			end, 0xFFC890)
			cap:Add(Shape.ball(17, 3):Paint(0xFFF6EA):Soft(180):Lumps(1.6, 5, 2), 52, -8, -4)
			cap:Add(
				Shape.tube(
					Wool.ring(16, function()
						return 28
					end),
					6.4,
					{ closed = true, sides = 8, smooth = 1, soft = 180, colour = 0xFFF6EA }
				):Turn(90, 0, 0)
			)
			cap:Turn(-14, 0, -8)
			out:Add(cap, 0, 89, 38)

			out:Add(
				mop(make, Shape, {
					count = 9,
					from = -80,
					to = 80,
					long = 24,
					down = 0.7,
					root = 0xF3DCC4,
					tip = 0xFFFDF6,
				}),
				0,
				90,
				66
			)
		end,
	}),
	-- She is not ready, and you are early.
	["fluff/llama_curlers"] = llama({
		wool = CARAMEL,
		skin = 0xFFE3C6,
		seed = 6,
		face = { lid = 0.06, iris = 0x3E9E8A, look = { 0.1, -0.1 } },
		ears = -34,
		chews = true,
		hair = function(make, Shape, out)
			for i, at in { { 0, 97, 54, 0 }, { -17, 95, 42, 26 }, { 17, 95, 42, -26 } } do
				-- A roll with her hair wound around its middle.
				local roll = Shape.lathe({
					{ 0, -14 },
					{ 7, -14 },
					{ 8, -9 },
					{ 11, -8 },
					{ 12, 0 },
					{ 11, 8 },
					{ 8, 9 },
					{ 7, 14 },
					{ 0, 14 },
				}, { sides = 12, colour = if i == 1 then 0xFF8FB4 else 0x9C8CF0, soft = 60 })
				roll:Split(function(_, y)
					return 8.4 - math.abs(y)
				end, 0xF7C08E)
				out:Add(roll:Turn(0, 0, 90 + at[4]), at[1], at[2], at[3])
			end
			out:Add(
				mop(make, Shape, {
					count = 7,
					from = -62,
					to = 62,
					long = 17,
					rows = 1,
					down = 0.9,
					root = 0xE09A62,
					tip = 0xFFD3A6,
				}),
				0,
				90,
				70
			)
			-- The daisy.
			local daisy = Shape.tube(
				{ { 10, 45, 99 }, { 18, 43, 106 }, { 27, 47, 110 } },
				0.9,
				{ sides = 6, smooth = 2, colour = 0x6FB96A, soft = 180 }
			)
			for i = 0, 6 do
				local a = i / 7 * TAU
				daisy:Add(
					Shape.ball(Vector3.new(6, 9, 2.4), 1):Paint(0xFFFFFF):Soft(180):Turn(0, 0, math.deg(a)),
					28 - math.sin(a) * 5.4,
					48 + math.cos(a) * 5.4,
					111.5
				)
			end
			daisy:Add(Shape.ball(Vector3.new(6, 6, 4), 2):Paint(0xFFC93E):Soft(180), 28, 48, 112.6)
			out:Add(daisy:Bare())
		end,
	}),
	-- Somebody is under there.
	["fluff/llama_mop"] = llama({
		wool = COCOA,
		skin = 0xE7B79A,
		seed = 8,
		pale = 0.24,
		face = { lid = 0, iris = 0x4E8BE0, look = { 0, -0.1 }, pupil = 0.66 },
		ears = -28,
	}),
	["fluff/mop_down"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(30, 16, 28), 2):Paint(0xA9796E):Soft(180):Move(0, 90, 48)
		out:Add(
			mop(make, Shape, {
				count = 15,
				from = -104,
				to = 104,
				long = 40,
				wide = 0.44,
				rows = 3,
				out = 0.9,
				down = 1.5,
				root = 0x8E6158,
				tip = 0xD9A892,
			}),
			0,
			96,
			62
		)
		return { make.Craft.piece(out, "Snow", { tile = "fluff", unit = 80 }) }
	end,
	-- ... and then the wind of somebody who flies by.
	["fluff/mop_up"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(30, 16, 28), 2):Paint(0xA9796E):Soft(180):Move(0, 90, 48)
		out:Add(
			mop(make, Shape, {
				count = 15,
				from = -120,
				to = 120,
				long = 40,
				wide = 0.44,
				rows = 3,
				out = 0.9,
				down = -0.9,
				root = 0x8E6158,
				tip = 0xD9A892,
			}),
			0,
			92,
			52
		)
		return { make.Craft.piece(out, "Snow", { tile = "fluff", unit = 80 }) }
	end,
}
