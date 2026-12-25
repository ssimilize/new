--[[
	Shade (only the lamp fish): now that his lamp burns he shows what one can do with it. A sheet hangs before him, and on it is the outline of a
	beast. Whoever stands between the lamp and the sheet throws a shadow: the nearer to the lamp, the larger. It has to fit, in height and place,
	for a moment. A horse close to the lamp is as large as a house in the middle: how one does it is up to everybody.

	play = { n, high, side, fits = somebody fills it now }     the outline is so high and stands so far beside the middle, in studs of the sheet
	Facts  { what = "fits", user, x, z }
	Shade.cast(see, x, z, size) -> aside, high | nil            the shadow of a body at x, z
]]

local Shade = { id = "shade", size = 1, need = 3, few = 1.7, own = "angler", any = true }

Shade.LAMP, Shade.SHEET = 50, 214 -- studs before him
Shade.WIDE, Shade.HIGH = 176, 112
Shade.TALL = { [0] = 2, [1] = 8, [2] = 26, [3] = 96 }
local FAR = Shade.SHEET - Shade.LAMP
local NEAR = 22 -- nobody stands in the lamp
local HIGHS = { 15, 34, 62, 94 }
local HOLD = 0.9
Shade.EXACT, Shade.ASIDE = 0.17, 13 -- share of the height, studs

function Shade.cast(see: any, x: number, z: number, size: number): (number?, number?)
	local dx, dz = x - see.x, z - see.z
	local ahead, aside = -(dx * see.fx + dz * see.fz), -(dx * see.fz - dz * see.fx)
	local d = ahead - Shade.LAMP
	if d < NEAR or d > FAR - 6 then
		return nil, nil
	end
	local big = FAR / d
	if math.abs(aside * big) > Shade.WIDE / 2 + 20 then
		return nil, nil
	end
	return aside * big, Shade.TALL[size] * big
end

-- The place in the meadow from which a body of this size fills an outline; nil: from nowhere.
function Shade.from(see: any, play: any, size: number): (number?, number?)
	local d = Shade.TALL[size] * FAR / play.high
	if d < NEAR or d > FAR - 6 then
		return nil, nil
	end
	local ahead, aside = Shade.LAMP + d, play.side * d / FAR
	return see.x - see.fx * ahead - see.fz * aside, see.z - see.fz * ahead + see.fx * aside
end

local function another(visit: any)
	local mem, rng = visit.mem, visit.rng
	if #mem.left == 0 then
		mem.left = table.clone(HIGHS)
	end
	local high = table.remove(mem.left, rng:Int(1, #mem.left)) :: number
	local room = Shade.WIDE / 2 - 10 - high * 0.42
	visit.see.play = {
		n = (visit.see.play and visit.see.play.n or 0) + 1,
		high = high,
		side = math.floor((rng:Next() * 2 - 1) * room),
		fits = false,
	}
	mem.held, visit.moved = 0, true
end

function Shade.begin(visit: any)
	-- The first one is small enough for a horse and for a house.
	visit.mem = { left = { 34 }, held = 0, casts = {} } -- casts: how high her first shadow was; 0 = has had her part
	visit.see.play = { n = 0 }
	another(visit)
	visit.mem.left = { 15, 62, 94 }
end

function Shade.step(visit: any, _now: number, dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, mem = visit.see, visit.mem
	local play, who = see.play, nil
	for _, me in folk do
		local aside, high = Shade.cast(see, me.x, me.z, me.size)
		if high then
			-- A shadow among the others that tries: it has grown or shrunk by a third. One that only stands there has nothing.
			local was = mem.casts[me.user] or high
			mem.casts[me.user] = was
			if was > 0 and math.abs(high / was - 1) > 0.33 then
				mem.casts[me.user] = 0
				helps(visit, me.user, 1)
			end
		end
		if
			aside
			and high
			and math.abs(high / play.high - 1) < Shade.EXACT
			and math.abs(aside - play.side) < Shade.ASIDE
		then
			who = me
			helps(visit, me.user, dt * 3)
		end
	end
	if (who ~= nil) ~= play.fits then
		play.fits, visit.moved = who ~= nil, true
	end
	mem.held = if who then mem.held + dt else 0
	if who and mem.held >= HOLD then
		helps(visit, who.user, 5)
		table.insert(facts, { what = "fits", user = who.user, x = who.x, z = who.z })
		another(visit)
		return 1
	end
	return 0
end

return Shade
