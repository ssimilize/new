--!native
--[[
	Snail: one fat round curl: a cushion of hair rolled up, a spiral painted on the side that looks out.

		Snail.put(w, hair, {
			at = { turn, height, lift } | Vector3      its middle        out = Vector3?      where its spiral looks (default: away from the head)
			r = 0.4, long = 1.15 (its longer axis), lean = 0 (degrees that axis is turned), flat = 0.8 (how far it stands out)
			turns = 2.1, hand = 1 | -1, eye = { 0, 0 } (the middle of the spiral, in parts of the curl)
			line = 0x (of the spiral), near = Snail.bodies(list) (others it touches: a drawn line and shade along them)
			colour, lit, bind = "neck", name, sides = 12, rows = 5, round = 116 (degrees: how far around it closes)
		})
]]

local Small = require(script.Parent.Small)

local Snail = {}

local LIGHT = Vector3.new(0.24, 0.94, -0.16).Unit
local TURN = math.pi * 2

local function frame(w: any, o: any): (CFrame, Vector3)
	local middle = if typeof(o.at) == "Vector3" then o.at else w.Hair.at(o.at[1], o.at[2], o.at[3] or 0.2)
	local out = (o.out or (middle - w.M.head)).Unit
	local up = if math.abs(out.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
	-- Z looks out, Y up the head, X across.
	local x = up:Cross(out).Unit
	return CFrame.fromMatrix(middle, x, out:Cross(x), out) * CFrame.Angles(0, 0, math.rad(o.lean or 0)),
		middle
end

function Snail.bodies(w: any, list: any): any
	local bodies = {}
	for i, o in list do
		local place, middle = frame(w, o)
		local r = o.r or 0.4
		bodies[i] = {
			place = place,
			at = middle,
			r = r,
			long = o.long or 1.15,
			flat = o.flat or 0.8,
			high = (middle - w.M.head).Magnitude + r * 0.3,
		}
	end
	return bodies
end

function Snail.put(w: any, hair: any, o: any)
	local place, middle = frame(w, o)
	local r, long, flat = o.r or 0.4, o.long or 1.15, o.flat or 0.8
	-- A dome that looks to Z, down to where it lies in the hair.
	local ball = w.Shape.new()
	local sides, rows = o.sides or 12, o.rows or 5
	if w.far then
		sides, rows = math.max(6, sides // 2), 3
	end
	local owner = ball:Part("ball")
	local colour = o.colour or hair.base
	local last = {}
	for k = 0, rows do
		local e = math.rad((o.round or 116) * k / rows)
		local ring = {}
		for i = 1, if k == 0 then 1 else sides do
			local a = TURN * (i + (k % 2) * 0.5) / sides
			ring[i] = ball:Vertex(
				math.cos(a) * math.sin(e) * r * long,
				math.sin(a) * math.sin(e) * r,
				math.cos(e) * r * flat
			)
		end
		if k > 0 then
			for i = 1, sides do
				local n = i % sides + 1
				if k == 1 then
					ball:Triangle(last[1], ring[i], ring[n], colour, -1, owner)
				elseif k % 2 == 1 then
					ball:Triangle(last[i], ring[i], last[n], colour, -1, owner)
					ball:Triangle(last[n], ring[i], ring[n], colour, -1, owner)
				else
					ball:Triangle(last[i], ring[i], ring[n], colour, -1, owner)
					ball:Triangle(last[i], ring[n], last[n], colour, -1, owner)
				end
			end
		end
		last = ring
	end
	ball:Touch()
	local light = place:VectorToObjectSpace(LIGHT)
	local base, line = o.colour or hair.base, hair.line
	local dark = if type(hair.shadeOf) == "function" then hair.shadeOf(base) else hair.shadeOf
	local turns, hand = o.turns or 2.1, o.hand or 1
	local ex, ey = if o.eye then o.eye[1] else 0, if o.eye then o.eye[2] else 0
	local function lift(px: number, py: number, pz: number): number
		local a, b, c = px / (r * long), py / r, pz / (r * flat)
		return a * light.X + b * light.Y + c * light.Z
	end
	if w.far then
		ball:Paint(function(px, py, pz)
			return if lift(px, py, pz) < -0.12 then dark else base
		end)
	end
	if not w.far then
		hair.snails = (hair.snails or 0) + 1
		local seed = hair.snails * 2.4
		ball.rules = {
			{
				field = function(px, py, pz)
					return (-0.3 - lift(px, py, pz)) * r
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
				-- Between two turns of the spiral lie strands: slips of shade that swell and run out along it.
				field = function(px, py, pz)
					if pz < 0 then
						return -0.1
					end
					local a, b = px / (r * long) - ex, py / r - ey
					local rho, turn = math.sqrt(a * a + b * b), math.atan2(b, a)
					local f = (rho * turns - hand * turn / TURN) % 1
					local broad = 0.34 * math.max(math.sin(turn * 1.5 + seed), 0)
					return math.min(broad - f, f, 1 - rho) * r / turns
				end,
				inside = w.Colour.mix(base, dark, 0.6),
			},
			{
				field = function(px, py, pz)
					if pz < 0 then
						return -0.1
					end
					local a, b = px / (r * long) - ex, py / r - ey
					local rho, turn = math.sqrt(a * a + b * b), math.atan2(b, a)
					local f = (rho * turns - hand * turn / TURN) % 1
					local thin = 0.011 * math.max(math.sin(turn * 2 + seed * 2.3), 0) ^ 0.6
					return math.min(thin - math.abs(f - 0.56) * r / turns, (0.86 - rho) * r)
				end,
				inside = w.Colour.mix(base, o.line or line, 0.62),
			},
			{
				field = function(px, py, pz)
					if pz < 0 then
						return -0.1
					end
					local a, b = px / (r * long), py / r
					local whole = math.sqrt(a * a + b * b)
					a, b = a - ex, b - ey
					local rho = math.sqrt(a * a + b * b)
					local f = (rho * turns - hand * math.atan2(b, a) / TURN) % 1
					local wide = (o.stroke or 0.021) * math.min(1, 0.3 + rho * 1.2)
					return math.min(wide - math.min(f, 1 - f) * r / turns, (0.93 - whole) * r)
				end,
				inside = o.line or line,
			},
		}
	end
	if o.near and not w.far then
		-- Where it touches another one: a drawn line, and the shade of whichever stands further out.
		local own = (middle - w.M.head).Magnitude + r * 0.3
		local list = {}
		for _, body in o.near do
			local gap = (body.at - middle).Magnitude
			if gap > 0.01 and gap < body.r * 1.4 + r * long + 0.1 then
				local rel = place:ToObjectSpace(body.place)
				table.insert(
					list,
					{ rel:Inverse(), body.r * body.long, body.r, body.r * body.flat, body.high > own }
				)
			end
		end
		local function touch(px: number, py: number, pz: number, over: boolean): number
			local best = 9
			for _, body in list do
				if not over or body[5] then
					local q = body[1] * Vector3.new(px, py, pz)
					local a, b, c = q.X / body[2], q.Y / body[3], q.Z / body[4]
					best = math.min(best, (math.sqrt(a * a + b * b + c * c) - 1) * body[4])
				end
			end
			return best
		end
		table.insert(ball.rules, 2, {
			field = function(px, py, pz)
				return 0.1 - touch(px, py, pz, true)
			end,
			inside = dark,
		})
		table.insert(ball.rules, {
			field = function(px, py, pz)
				return 0.024 - touch(px, py, pz, false)
			end,
			inside = line,
		})
	end
	local put = Small.on(w, place, o.bind or "neck")
	put.home = "neck"
	put.lies = true -- under a hat it is pressed flat
	put.name, put.finish, put.tones, put.line = o.name or "curl", hair.finish, false, o.ink
	put.thin = if w.far then false else nil -- few faces already: thinned again a curl breaks into shards
	w:Put(ball, put)
end

return Snail
