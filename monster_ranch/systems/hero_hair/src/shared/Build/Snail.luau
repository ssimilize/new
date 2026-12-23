--!native
--[[
	Snail: one fat round curl: a cushion of hair rolled up, a spiral painted on the side that looks out.

		Snail.put(w, hair, {
			at = { turn, height, lift } | Vector3      its middle        out = Vector3?      where its spiral looks (default: away from the head)
			r = 0.4, long = 1.15 (its longer axis), lean = 0 (degrees that axis is turned), flat = 0.8 (how far it stands out)
			turns = 2.1, hand = 1 | -1      turns = 0: no spiral, two lines along it instead
			colour, lit, bind = "neck", name, sides = 12, rows = 8
		})
]]

local Small = require(script.Parent.Small)

local Snail = {}

local LIGHT = Vector3.new(0.22, 0.9, -0.38).Unit
local TURN = math.pi * 2

function Snail.put(w: any, hair: any, o: any)
	local middle = if typeof(o.at) == "Vector3" then o.at else w.Hair.at(o.at[1], o.at[2], o.at[3] or 0.2)
	local out = (o.out or (middle - w.M.head)).Unit
	local up = if math.abs(out.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
	-- Z looks out, Y up the head, X across.
	local x = up:Cross(out).Unit
	local place = CFrame.fromMatrix(middle, x, out:Cross(x), out) * CFrame.Angles(0, 0, math.rad(o.lean or 0))
	local r, long, flat = o.r or 0.4, o.long or 1.15, o.flat or 0.8
	local ball = w.Shape.new()
	ball:Place(
		Small.ball(w, 1, o.colour or hair.base, { sides = o.sides or 12, rows = o.rows or 8 }),
		1,
		0,
		0,
		0,
		r * long,
		0,
		0,
		0,
		r,
		0,
		0,
		0,
		r * flat
	)
	local light = place:VectorToObjectSpace(LIGHT)
	local base, line = o.colour or hair.base, hair.line
	local dark = if type(hair.shadeOf) == "function" then hair.shadeOf(base) else hair.shadeOf
	local turns, hand = o.turns or 2.1, o.hand or 1
	local function lift(px: number, py: number, pz: number): number
		local a, b, c = px / (r * long), py / r, pz / (r * flat)
		return a * light.X + b * light.Y + c * light.Z
	end
	if not w.far then
		ball.rules = {
			{
				field = function(px, py, pz)
					return (-0.16 - lift(px, py, pz)) * r
				end,
				inside = dark,
			},
			{
				field = function(px, py, pz)
					local d = lift(px, py, pz)
					return (0.13 - math.abs(d - 0.8)) * r * 0.9
				end,
				inside = o.lit or hair.tip,
			},
			{
				field = if turns == 0
					then function(px, py)
						local b = py / r
						local a = px / (r * long)
						return math.min(
							0.013
								- math.min(
										math.abs(b - 0.3 * (1 - a * a)),
										math.abs(b + 0.32 * (1 - a * a))
									)
									* r,
							(0.82 - math.abs(a)) * r
						)
					end
					else function(px, py, pz)
						if pz < 0 then
							return -0.1
						end
						local a, b = px / (r * long), py / r
						local rho = math.sqrt(a * a + b * b)
						local f = (rho * turns - hand * math.atan2(b, a) / TURN) % 1
						local wide = 0.021 * math.min(1, 0.3 + rho * 1.2)
						return math.min(wide - math.min(f, 1 - f) * r / turns, (0.93 - rho) * r)
					end,
				inside = line,
			},
		}
	end
	local put = Small.on(w, place, o.bind or "neck")
	put.name, put.finish, put.tones, put.line = o.name or "curl", hair.finish, false, o.ink
	w:Put(ball, put)
end

return Snail
