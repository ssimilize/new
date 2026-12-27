--!native
--!optimize 2
--[[
	Motion: how the one body of monster and rider moves, as pure numbers: no parts, no services, the same in a test as in the
	game. The client runs it every frame; what it says at once is what one sees.

		local me = Motion.new(x, y, z, yaw, size)
		Motion.seen(me, dt) -> y                             how high the eye sees her: up a stone she goes softly
		Motion.step(me, input, dt, world) -> { did }        input = { x, z (way, up to 1), hold = jump is down, press = was pressed }
		Motion.resize(me, size) -> flung                    the body changes: speed stays, see below
		Motion.room(me, size, world) -> x, z | nil          where a body of that size finds room near by; nil = nowhere
		Motion.fling(me, vy, vx?, vz?)                      thrown by something
		Motion.leash(me, { x, z, far })                     no further from there: back on the circle, and along it
		Motion.shaken(me, size, far, force) -> hops         somebody heavier came down beside her
		Motion.afoot(me, x, y, z, vx, vy, vz) -> her        the hero alone, on her own feet, out of the saddle at that place: a state like
		                                                    any other, with me.foot = true (Config.FOOT; size is 0 then, and says nothing)

	world = { ground(x, z, feet) -> y,  floor(x, z, top, tall) -> y | nil, thing,  push(x, z, r, low, high, tall) -> x, z, thing, far,
	          roof(x, z, r, low, tall) -> y, thing,  air? = (x, z) -> lift, light, slow (0 to 1),
	          wind? = (x, y, z, size) -> wx, wz in studs a second,  water? = (x, z) -> how high it stands there, else 0,
	          weather? = (x, z) -> coat of content/Skies }      (the client puts it together; dreams bring their own)

	A weather is a law (design/wild/NUMBERS.md 21.2): in an aurora everything weighs half, so every jump, throw and bounce goes twice as
	high and twice as far; in frost water carries everybody but a hill, and on it one slides (me.ice).

	me.law = the law of nature of what she is made of (content/Stuffs, `move`) or nil:
	  runOn    over an edge she runs on in the air, as long as she runs, and falls when she stops or the time is up
	  bounce   comes back up from every fall, more with the jump held; never hits hard
	  squeeze  flat through any gap, sideways and under things (me.flat 0..1)
	  climb    up every wall she walks against (me.climbs)
	  glide    with the jump held she sinks slowly and goes forward (me.glides)
	  slide    faster where world.trail(x, z, size) says it is her own paint
	  jump     higher
	  rewind and unseen are not about moving: the client and the server have them.

	What happened in a step comes back as a list of { name, ... }:
	  jump            left    (an edge)        land force(0..1+) thing        bounce thing force        bump thing speed
	  ice (frozen water is under her)
	  splash depth    runs (over the edge)    looks (down, and falls)    climbs    over (the top of a wall)    flat    glides

	Changing is a move. Speed stays: a horse at a gallop that becomes a kitten shoots along and slows down over a second.
	In the air the rider stays where he is: growing lets the feet down to the ground with all the weight (a slam), shrinking
	pulls the small body up to him, so a hill that jumps and becomes a kitten is very high up. A kitten falls like a leaf.
]]

local Rules = require(game:GetService("ReplicatedStorage").Content.Big)
local Config = require(script.Parent.Config)
local Solids = require(script.Parent.Solids)

local abs, max, min, sqrt, exp, clamp, atan2, sin, cos, pi =
	math.abs, math.max, math.min, math.sqrt, math.exp, math.clamp, math.atan2, math.sin, math.cos, math.pi

local Motion = {}

export type State = {
	x: number,
	y: number,
	z: number,
	vx: number,
	vy: number,
	vz: number,
	yaw: number, -- the way she looks: 0 = to -z, like a CFrame
	turn: number, -- radians a second, for the lean
	size: number,
	foot: boolean?, -- the hero alone, without a monster
	tall: number, -- on the way to the height of `size`
	air: boolean,
	aloft: number, -- seconds since the ground
	want: number, -- seconds a press still counts
	cut: boolean, -- the jump was let go
	slam: boolean,
	on: any, -- the thing she stands on
	skids: boolean, -- she brakes hard to go straight back
	swim: number, -- 0 dry .. 1 swims
	pace: number,
	ice: boolean, -- she stands on frozen water, or did when she left the ground
	level: number, -- the ground under her
	peak: number, -- how high she was since the ground
	law: any, -- of the stuff she is made of
	lent: any, -- the same from somebody's pocket, until she touches something
	run: number, -- seconds she still runs on air
	rise: number, -- how fast the ground lifted her a moment ago: a ramp throws, and more whoever jumps at its edge
	climbs: boolean,
	edge: number, -- where she came to the end of a wall last, and how often in a row she did not get over it
	tries: number,
	glides: boolean,
	flat: number, -- 0 round .. 1 squeezed
	sprung: any, -- the thing that threw her last
	wall: number, -- seconds since she last touched one; wallX, wallZ = the way out of it
	wallX: number,
	wallZ: number,
	stuck: number, -- seconds she has pushed against something without getting on; side = where round it she goes then, 0 = nowhere
	side: number,
	gets: number, -- how fast she has got on lately the way the thumb points, studs a second
	small: boolean, -- what she touched last is no wider than she is tall
}

local function heightOf(size: number): number
	return Rules.SIZES[size + 1].studs
end
Motion.heightOf = heightOf

local function ruleOf(me: any): any
	return if me.foot then Config.FOOT else Rules.SIZES[me.size + 1]
end

local function feelOf(me: any): any
	return if me.foot then Config.FOOT.feel else Config.FEEL[me.size + 1]
end

function Motion.new(x: number, y: number, z: number, yaw: number, size: number): State
	return {
		x = x,
		y = y,
		z = z,
		vx = 0,
		vy = 0,
		vz = 0,
		yaw = yaw,
		turn = 0,
		size = size,
		tall = heightOf(size),
		air = false,
		aloft = 0,
		want = 0,
		cut = false,
		slam = false,
		on = nil,
		skids = false,
		swim = 0,
		pace = 1, -- a share of the speed of her size (a game that makes her heavy)
		ice = false,
		level = y,
		peak = y,
		law = nil,
		run = 0,
		climbs = false,
		edge = -1e4,
		tries = 0,
		glides = false,
		flat = 0,
		sprung = nil,
		rise = 0,
		wall = 1,
		wallX = 0,
		wallZ = 0,
		stuck = 0,
		side = 0,
		gets = 0,
		small = false,
	}
end

local function wrap(a: number): number
	return (a + pi) % (2 * pi) - pi
end
Motion.wrap = wrap

function Motion.afoot(me: State, x: number, y: number, z: number, vx: number, vy: number, vz: number): State
	local her = Motion.new(x, y, z, me.yaw, 0)
	her.foot, her.tall = true, Config.FOOT.studs
	her.vx, her.vy, her.vz = vx, min(vy, Config.TOP), vz
	her.air, her.aloft, her.level = true, 1, me.level
	return her
end

function Motion.speed(me: State): number
	return sqrt(me.vx * me.vx + me.vz * me.vz)
end

local springs: { [string]: boolean } = {}
local function springy(recipe: string): boolean
	local known = springs[recipe]
	if known == nil then
		known = false
		for _, word in Config.SPRINGY do
			known = known or string.find(recipe, word, 1, true) ~= nil
		end
		springs[recipe] = known
	end
	return known
end

function Motion.resize(me: State, size: number): boolean
	if size == me.size then
		return false
	end
	local on, lost = me.on, me.size - size
	if lost > 0 and not me.air and on and on.recipe and springy(on.recipe) then
		-- She held it down with all her weight, and now she weighs nothing.
		me.size = size
		Motion.fling(me, Config.FLING * (0.7 + 0.5 * lost))
		return true
	end
	local grows = size > me.size
	me.size = size
	if grows and me.air and not me.glides then -- who glides opens like a sail instead of coming down
		me.slam = true
		me.cut = false
		me.vy = min(me.vy, -Config.SLAM * Config.FEEL[size + 1].fall)
	end
	return false
end

function Motion.fling(me: State, vy: number, vx: number?, vz: number?)
	me.vy = min(vy, Config.TOP)
	me.vx += vx or 0
	me.vz += vz or 0
	me.air = true
	me.aloft = 1
	me.cut = false
	me.slam = false
	me.on = nil
	me.want = 0
	me.run = 0
	me.climbs = false
end

-- Somebody heavier came down `far` studs beside her with this force (0..1): she hops, the more the lighter she is.
function Motion.leash(me: State, to: any)
	local dx, dz = me.x - to.x, me.z - to.z
	local d = sqrt(dx * dx + dz * dz)
	if d <= to.far or d < 1e-3 then
		return
	end
	dx /= d
	dz /= d
	me.x, me.z = to.x + dx * to.far, to.z + dz * to.far
	local out = me.vx * dx + me.vz * dz
	if out > 0 then
		me.vx -= dx * out
		me.vz -= dz * out
	end
end

function Motion.shaken(me: State, size: number, far: number, force: number): boolean
	local reach = Config.STAMP[size + 1]
	if me.air or me.size >= size or far >= reach then
		return false
	end
	local up = (14 + 16 * (size - me.size)) * force * (1 - far / reach)
	if up < 6 then
		return false
	end
	Motion.fling(me, up)
	return true
end

-- Is there room for a body of this height here? Pushed at most `near` studs.
local function fits(
	x: number,
	y: number,
	z: number,
	size: number,
	world: any,
	near: number
): (number?, number?)
	local tall, feel = heightOf(size), Config.FEEL[size + 1]
	local r = feel.wide * tall
	local ground = world.ground(x, z, y)
	local low = max(y, ground)
	local px, pz = world.push(x, z, r, low + feel.step, low + tall * 0.95, tall)
	for _ = 1, 2 do
		px, pz = world.push(px, pz, r, low + feel.step, low + tall * 0.95, tall)
	end
	local _, _, still, far = world.push(px, pz, r, low + feel.step, low + tall * 0.95, tall)
	if still and far > r * 0.12 then
		return nil
	end
	local dx, dz = px - x, pz - z
	if dx * dx + dz * dz > near * near then
		return nil
	end
	if world.roof(px, pz, r, low + feel.step, tall) < low + tall * 0.95 then
		return nil
	end
	return px, pz
end

function Motion.room(me: State, size: number, world: any): (number?, number?)
	local r = Config.FEEL[size + 1].wide * heightOf(size)
	local x, z = fits(me.x, me.y, me.z, size, world, r * 2.2)
	if x then
		return x, z
	end
	for ring = 1, 2 do
		for i = 0, 7 do
			local a = me.yaw + i * pi / 4
			local far = r * 1.1 * ring
			x, z = fits(me.x + sin(a) * far, me.y, me.z + cos(a) * far, size, world, r)
			if x then
				return x, z
			end
		end
	end
	return nil
end

local EAVES = 6 -- studs a roof may stand out over the wall one climbs

local function roofed(me: State, world: any, r: number, step: number, wasy: number)
	if me.air and me.vy > 0 then
		local roof = world.roof(me.x, me.z, r, wasy + step, me.tall)
		if roof < me.y + me.tall * 0.95 then
			-- Plush hangs on: out along the underside of the eaves, until her head is beside their rim. The next push finds the rim
			-- as a wall, and she climbs that one.
			if me.climbs then
				local y, bit = max(me.y, roof - me.tall * 0.8), max(r * 0.3, 0.3)
				for out = bit, r + EAVES, bit do
					local x, z = me.x + me.wallX * out, me.z + me.wallZ * out
					if world.roof(x, z, r, wasy + step, me.tall) >= y + me.tall * 0.95 then
						me.x, me.y, me.z = x, y, z
						return
					end
				end
			end
			me.y = max(roof - me.tall * 0.95, wasy)
			me.vy = -me.vy * 0.15
		end
	end
end

function Motion.step(me: State, input: any, dt: number, world: any): { any }
	local did = {}
	if dt <= 0 then -- time stands still: nothing happens, and nothing is divided by it
		return did
	end
	local size = me.size
	local rule, feel = ruleOf(me), feelOf(me)
	dt = min(dt, 0.1)

	-- ── the body on the way to its size ──
	local goal = rule.studs
	if me.tall ~= goal then
		local was = me.tall
		local k = 1 - exp(-dt * 3 / Config.GROW)
		me.tall += (goal - was) * k
		if abs(goal - me.tall) < goal * 0.02 then
			me.tall = goal
		end
		if me.air then -- the rider stays where he is, the feet come up or go down
			me.y -= (me.tall - was) * Config.SEAT
		end
	end
	local tall = me.tall
	local r = feel.wide * tall
	local step = feel.step * tall / goal

	local lift, light, slow = 0, 0, 0
	if world.air then
		lift, light, slow = world.air(me.x, me.z)
	end

	-- ── the way ──
	local ix, iz = input.x, input.z
	local wish = min(sqrt(ix * ix + iz * iz), 1)
	-- Along a wall the thumb means the part of it that goes along; else the wall eats her turning, and she slides on the wrong way.
	local tox, toz, towards = ix, iz, wish
	me.wall += dt
	local into = tox * me.wallX + toz * me.wallZ
	local leans = me.wall < 0.06 and into < 0
	if leans then
		tox -= into * me.wallX
		toz -= into * me.wallZ
		if me.side ~= 0 then -- round it: along the wall as far as it lets her, whatever is left of the thumb
			local ax, az = -me.wallZ, me.wallX
			local way = if ax * -iz + az * ix > 0 then me.side else -me.side
			tox, toz = ax * way * wish, az * way * wish
		end
		towards = min(sqrt(tox * tox + toz * toz), 1)
	end
	local weather = if world.weather and not world.inside then world.weather(me.x, me.z) else nil
	local weight = if weather == "aurora" then Config.AURORA else 1
	local slick = me.ice and not me.air
	local law = me.law
	local act = law and law.act
	local top = rule.speed * me.pace * (1 - Config.WADE * me.swim) * (1 - 0.5 * slow)
	local slides = act == "slide" and not me.air and world.trail and world.trail(me.x, me.z, size)
	if slides or act == "squeeze" and me.flat > 0.5 then
		top *= law.speed
	elseif me.glides and act == "glide" then
		top = law.studs[size + 1] * (1 - 0.5 * slow)
	end
	local v = sqrt(me.vx * me.vx + me.vz * me.vz)
	local grip = if me.air then feel.air else 1
	local before = me.yaw
	if towards > 0.05 then
		local want = atan2(-tox, -toz)
		-- where she goes, or where she looks when she stands
		local way = if v > 1.5 then atan2(-me.vx, -me.vz) else me.yaw
		local angle = wrap(want - way)
		local share = min(v / rule.speed, 1)
		local rate = feel.turn * (3 - 2 * share) * (if slick then Config.ICE.turn else grip)
		-- far off the way: brake first, then turn on the spot
		local off = abs(angle)
		-- No room to turn beside a wall: she stops, and goes the other way. The same for exactly back: a curve would always go round
		-- by the same side, and whoever rubs to and fro (Plush's toe) would drift off.
		local skids = v > 1.5 and off > Config.BACK.off and not slick and not me.glides
		local halts = v > 1.5 and leans and off > 1.2 or skids
		if skids and not me.skids and not me.air and v > rule.speed * 0.5 then
			table.insert(did, { "skid", v / rule.speed })
		end
		me.skids = skids
		if halts then
			rate = 0
		elseif v <= 1.5 then
			rate, off = 1e6, 0 -- from a stand she goes at once, the body turns after it
		end
		way += clamp(angle, -rate * dt, rate * dt)
		local pace = top
			* towards
			* (if halts then 0 elseif off > 1.9 then 0.12 elseif off > 1 then 1 - (off - 1) * 0.55 else 1)
		if v > top and pace >= top * towards * 0.99 then -- too fast is a gift: it only fades
			local over = if me.air then Config.OVER_AIR elseif slick then Config.ICE.over else Config.OVER
			v = max(top, v - (v - top * 0.6) * min(dt / over, 1))
		elseif v < pace then
			v = min(
				pace,
				v
					+ (
							if me.glides
								then Config.DIVE
								else feel.rush * (if slick then Config.ICE.rush else grip)
						)
						* dt
			)
		else
			local stop = feel.stop * grip * (if skids then Config.BACK.skid[size + 1] else 1)
			v = max(pace, v - (if slick then rule.speed / Config.ICE.stands else stop) * dt)
		end
		me.vx, me.vz = -sin(way) * v, -cos(way) * v
		local look = clamp(wrap(way - me.yaw), -14 * dt, 14 * dt)
		me.yaw = wrap(me.yaw + look)
	elseif v > 0 then
		local over = if v > top and not me.air then feel.stop * 0.5 else feel.stop
		local now = max(
			0,
			v - (if slick then rule.speed / Config.ICE.stands else over * (if me.air then 0.12 else 1)) * dt
		)
		me.vx *= now / v
		me.vz *= now / v
	end
	me.turn += (wrap(me.yaw - before) / max(dt, 1e-3) - me.turn) * min(dt * 12, 1)

	-- ── jump ──
	me.want = if input.press then Config.BUFFER else max(me.want - dt, 0)
	me.aloft = if me.air then me.aloft + dt else 0
	if me.want > 0 and (not me.air or (me.aloft < Config.COYOTE and me.vy <= me.rise * Config.RAMP + 1)) then
		me.want = 0
		me.vy = feel.jump * (1 + 0.7 * light) * (if act == "jump" then sqrt(law.times) else 1)
			+ (if me.rise > 14 then me.rise * Config.RAMP else 0)
		me.run = 0
		me.air = true
		me.aloft = 1
		me.cut = false
		me.slam = false
		me.on = nil
		me.peak = me.y
		table.insert(did, { "jump" })
	end

	-- ── fall ──
	if me.climbs and act ~= "climb" then -- halfway up the wall her fur has changed: she lets go
		me.climbs, me.air, me.vy = false, true, 0
	end
	local wasy = me.y
	local glides = act == "glide" and me.air and me.vy < 0 and input.hold and not me.slam
	if glides and not me.glides then
		table.insert(did, { "glides" })
	end
	me.glides = glides
	if me.run > 0 then
		-- on air: as long as she does not notice
		me.run -= dt
		if me.run <= 0 or v < rule.speed * 0.25 then
			me.run = 0
			me.air = true
			me.vy = 0
			me.aloft = 1
			table.insert(did, { "looks" })
		end
	elseif me.climbs then
		me.vy = law.studs
		me.y += me.vy * dt
	elseif me.air then
		local g = Config.GRAVITY * (1 - 0.65 * light) * weight
		if me.vy > 0 then
			if not input.hold and me.vy < feel.jump * 1.02 then
				me.cut = true
			end
			if me.cut and act ~= "bounce" then
				g *= Config.CUT
			end
		else
			g *= if glides then Config.SAIL else Config.DROP
		end
		if lift > 0 then
			me.vy += (60 * lift - me.vy) * min(dt * 4, 1)
		else
			me.vy -= g * dt
		end
		local most = feel.fall * (1 - 0.6 * light) * sqrt(weight)
		if glides then
			most = law.fall[size + 1]
			-- it carries her where she looks, even when she only fell
			local most = law.studs[size + 1]
			local gx, gz = -sin(me.yaw) * most, -cos(me.yaw) * most
			if v < most then
				local k = min(dt * 1.6, 1)
				me.vx += (gx - me.vx) * k
				me.vz += (gz - me.vz) * k
			end
		end
		if me.vy < -most then
			me.vy = min(me.vy + g * dt, -most) -- the air carries all of her now: exactly so fast, whatever pulls
			me.vy += (-most - me.vy) * min(dt * 9, 1)
		end
		me.y += me.vy * dt
	end

	-- ── a roof over her head: before the walls, or what she rises into from below pushes her out sideways like a slap ──
	if not me.climbs then -- up a wall she is pushed out under the eaves, and that is right
		roofed(me, world, r, step, wasy)
	end

	-- ── sideways, in steps no longer than the body is wide ──
	local wx, wz = 0, 0
	if world.wind then
		wx, wz = world.wind(me.x, me.y, me.z, size)
	end
	local dx, dz = (me.vx + wx) * dt, (me.vz + wz) * dt
	if leans then -- she keeps her shoulder on it, so that it is known when it ends
		dx -= me.wallX * r * 0.4 * dt
		dz -= me.wallZ * r * 0.4 * dt
	end
	local parts = clamp(math.ceil(sqrt(dx * dx + dz * dz) / max(r * 0.8, 0.3)), 1, 6)
	local fromx, fromz = me.x, me.z
	local bump, deepest, cx, cz = nil, 0, 0, 0
	local thin = false
	for _ = 1, parts do
		local x, z = me.x + dx / parts, me.z + dz / parts
		local nx, nz, thing, far = world.push(x, z, r, me.y + step, me.y + tall * 0.92, tall)
		if act == "squeeze" and (thing or me.flat > 0.5) then
			-- As flat as a sheet, or as thin as one: does that go through?
			local low = min(step, law.studs * 0.4)
			local sx, sz, still = world.push(x, z, r * 0.5, me.y + low, me.y + law.studs, tall)
			if still then
				sx, sz, still =
					world.push(x, z, min(law.studs * 0.5, r), me.y + step, me.y + tall * 0.92, tall)
			end
			if thing and not still then
				nx, nz, thing, far, thin = sx, sz, nil, 0, true
			end
		end
		me.x, me.z = nx, nz
		if thing then
			cx += nx - x
			cz += nz - z
			if far > deepest then
				bump, deepest = thing, far
			end
		end
	end
	if act == "squeeze" then
		if thin and me.flat < 0.5 then
			table.insert(did, { "flat" })
		end
		me.flat = clamp(me.flat + (if thin then 10 else -6) * dt, if thin then 0.55 else 0, 1)
	end
	local climbed = me.climbs
	me.climbs = false
	if act == "climb" and bump and wish > 0.05 then
		local c = sqrt(cx * cx + cz * cz)
		-- she wants into the wall, not along it
		if c > 1e-5 and -(ix * cx + iz * cz) / (c * wish) > 0.4 and me.y + tall < me.level + 400 then
			me.climbs = true
			me.air = true
			me.aloft = 1
			me.slam = false
			me.vy = law.studs
			if not climbed then
				if me.wall > 0.8 then
					me.tries, me.edge = 0, -1e4
				end
				table.insert(did, { "climbs", bump })
			end
		end
	end
	if climbed and not me.climbs then
		-- A little hop over the edge. The wall ends for her one step below its top, so the hop is at least that high, and wide
		-- enough for her middle to come over the edge: else a house hangs there for ever.
		-- Falls she back from the same edge, she hops higher and further each time: some walls are wider than what stands on them.
		me.tries = if abs(me.y - me.edge) < tall * 0.6 then min(me.tries + 1, 4) else 0
		me.edge = me.y
		local most = max(law.studs, r * 1.6) * (1 + me.tries)
		me.vy = max(law.studs * 1.6, sqrt(2 * Config.GRAVITY * Config.CUT * step * 1.15))
			* (1 + 0.4 * me.tries)
		me.vx += -sin(me.yaw) * most
		me.vz += -cos(me.yaw) * most
		table.insert(did, { "over" })
	end
	if bump then
		-- the speed into the wall is lost, the rest slides along it
		local c = sqrt(cx * cx + cz * cz)
		if c > 1e-5 then
			me.wall, me.wallX, me.wallZ = 0, cx / c, cz / c
			into = (me.vx * cx + me.vz * cz) / c
			if into < 0 then
				me.vx -= into * cx / c
				me.vz -= into * cz / c
				if -into > rule.speed * 0.45 and not me.climbs then
					table.insert(did, { "bump", bump, -into })
				end
			end
		end
	end

	-- Straight against a tree lower than her chin a house stood still for half a minute, and nothing was to be seen (25 December 2026).
	-- Whoever does not get on against something no larger than herself goes round it, by the shorter side; if that is shut, by the other.
	if bump then
		me.small = type(bump) == "table" and bump.shape ~= nil and bump.wide < tall * Config.ROUND.wide
	end
	if me.wall > Config.ROUND.free or wish < 0.3 or act == "climb" or not me.small then
		me.stuck, me.side, me.gets = 0, 0, v
	else -- she touches it only every few frames: so all of them count
		local far = ((me.x - fromx) * ix + (me.z - fromz) * iz) / wish
		me.gets += (far / max(dt, 1e-3) - me.gets) * min(dt * 12, 1)
		if me.gets < top * 0.2 then
			local was = me.stuck
			me.stuck += dt
			if me.side == 0 and bump and me.stuck > Config.ROUND.after then
				local mx, mz = Solids.middle(bump)
				me.side = if (me.x - mx) * -iz + (me.z - mz) * ix >= 0 then 1 else -1
			elseif was // Config.ROUND.turns ~= me.stuck // Config.ROUND.turns then
				me.side = -me.side
			end
		end
	end

	roofed(me, world, r, step, wasy) -- and of what she came under now

	-- ── the ground ──
	local level = world.ground(me.x, me.z, max(wasy, me.y))
	local under, thing = world.floor(me.x, me.z, max(wasy, me.y) + step, tall)
	if under and under > level then
		level = under
	else
		thing = nil
	end
	local deep = 0
	local water = if world.water then world.water(me.x, me.z) else 0
	local ice = weather == "frost" and size < 3 and level < water
	local stands = ice and (not me.air or me.y <= water)
	if stands and not me.ice then
		table.insert(did, { "ice" })
	end
	me.ice = stands
	if ice then
		level, thing = water, nil -- it carries her; whoever was in it stands on it
	elseif level < water and not world.inside then -- a room under the land is dry
		local float = Config.FLOAT * tall
		deep = min((water - level) / float, 1)
		level = max(level, water - float)
	end
	if deep > 0.35 and me.swim <= 0.35 then
		table.insert(did, { "splash", deep, -me.vy })
	end
	me.swim = deep
	me.level = level

	if me.air then
		me.peak = max(me.peak, me.y)
		if me.y <= level and me.vy <= 0 then
			local speed = -me.vy
			local spring = thing and Config.BOUNCE[thing.recipe]
			local slam = me.slam
			me.climbs = false
			if not spring and act == "bounce" and deep < 0.35 and speed > feel.jump * 0.42 then
				spring = { if input.hold then law.held / 1.2 else law.share / 0.9, 0 }
			end
			me.y = level
			me.slam = false
			if spring and speed > 12 then
				-- The first time it throws her whatever she does; after that only while she holds the jump, else it runs out.
				local least = if input.hold
						or spring[3]
						or me.sprung ~= thing
					then feel.jump * spring[2]
					else 0
				local up = max(speed * spring[1], least) * (if input.hold then 1.2 else 0.9)
				me.sprung = thing
				me.vy = min(up, Config.TOP)
				me.aloft = 1
				me.cut = false
				me.peak = me.y
				-- the jump is spent on the bounce, so a held key does not hop again at once
				me.want = 0
				table.insert(did, { "bounce", thing, speed / feel.fall })
			else
				me.vy = 0
				me.air = false
				me.on = thing
				me.sprung = thing
				table.insert(
					did,
					{ "land", speed / feel.fall + (if slam then 0.35 else 0), thing, slam, me.peak - me.y }
				)
			end
		elseif me.y < level then -- the slope is faster than the jump
			me.y = level
		end
	else
		local rise = me.vy
		me.rise = max(rise, me.rise - 200 * dt) -- its last hand's breadth is always flat
		local gap = me.y - level
		local flat = sqrt(me.vx * me.vx + me.vz * me.vz)
		if gap <= 0 then
			me.run = 0
			me.vy = rise + (min(-gap / dt, 60) - rise) * min(dt * 14, 1)
			me.y = level
			me.on = thing
		elseif me.run > 0 then
			me.vy = 0 -- on air
		elseif act == "runOn" and flat > rule.speed * 0.5 and gap > max(step * 0.6, flat * dt * 1.3) then
			me.run = law.seconds
			me.vy = 0
			me.on = nil
			table.insert(did, { "runs" })
		elseif rise > 16 and gap > 0.012 * tall then -- over the top of a ramp
			me.air = true
			me.aloft = 0
			me.peak = me.y
			me.on = nil
			table.insert(did, { "left", rise })
		elseif gap <= max(step * 0.6, flat * dt * 1.3) then
			me.vy = rise + (0 - rise) * min(dt * 14, 1)
			me.y = level
			me.on = thing
		else
			me.air = true
			me.vy = if me.rise > 14 then min(me.rise * Config.RAMP, Config.TOP) else 0
			me.aloft = 0
			me.peak = me.y
			me.on = nil
			table.insert(did, { "left", 0 })
		end
	end
	return did
end

-- How high one sees her: a stone or a kerb is one picture for her feet (Motion.step puts her on it at once), for the eye she goes up it
-- softly. Slopes, jumps and journeys are as they are. Once a picture, after the last Motion.step.
function Motion.seen(me: any, dt: number): number
	local was, wasAir = me.seenY, me.seenAir
	me.seenY, me.seenAir = me.y, me.air
	local step = (if me.foot then Config.FOOT.feel else Config.FEEL[me.size + 1]).step
	local rose = if was then me.y - was else 0
	if me.air or wasAir or abs(rose) > step * 1.5 then
		me.even = 0
		me.lag = if abs(rose) > step * 1.5 and not me.air then 0 else (me.lag or 0) * exp(-dt * 14)
		return me.y - me.lag
	end
	-- what the slope of the last pictures lets expect; the rest came at once
	local even = me.even or 0
	local jolt = rose - even * dt
	local flat = sqrt(me.vx * me.vx + me.vz * me.vz)
	me.even = if dt > 0 then even + (clamp(rose / dt, -flat, flat) - even) * (1 - exp(-dt * 14)) else even
	me.lag = clamp(((me.lag or 0) + jolt) * exp(-dt * (if me.size >= 2 then 9 else 14)), -step, step)
	return me.y - me.lag
end

return Motion
