--!native
--[[
	Guard: she never looks at nothing (design/wild/CAMERA.md). The last step before the camera is set: never under the ground,
	never inside a thing or a body, and the one the picture is about stays in it. Pure: it asks `scene`, so a spec can fly every
	shot of a film through the real lands.

		Guard.step(state, scene, shot, cframe, fov, dt) -> CFrame
			state     an empty table a camera keeps between frames; empty it for a cut
			shot      { subject = Vector3?, size = studs?, film, who, things, through, horizon }
			          subject: the middle of who it is about; size: how tall; film: set right at once, in play within a quarter of a
			          second; who: the critter (or thing) that is the subject, or is ridden: nobody is ever saved from her own back
			horizon   true: the eye stays above her head, so that the sky line is free over it (riding a hill)
			bodies    false: this camera keeps out of them by itself (the ride: it knows their shape, here they are only balls)
			things    false: solid things are left out; through = fn(thing) -> true for one that is seen through just now, or true: all of them
		Guard.blind(scene, shot, cframe, fov, wide) -> reason | nil
			wide = width by height of the picture. The rule broken, in words: "under the ground", "inside a body", "out of the
			picture", "hidden by the ground", "covered by toon/hill"
		scene = {
			height = fn(x, z) -> studs | nil,
			cast = fn(from, way, far, fat, fn(thing, distance, broad, inside))      all solid things on a line; thing = { recipe, tall, soft }
			ink = fn(x, z, more?)    -> studs | nil      the lowest the eye may be there because of a black line around what lies there,
			                                     or because of the water she stands in
			bodies = fn() -> { { at = middle, r = radius, who = critter } },
		}      each of the three may be missing

	Without a subject only ground and bodies are kept out of the eye: nobody can know what else was meant.
]]

local abs, atan2, clamp, exp, max, min, rad, sqrt, tan =
	math.abs, math.atan2, math.clamp, math.exp, math.max, math.min, math.rad, math.sqrt, math.tan
local V = Vector3.new

local Guard = {}

local OVER = { least = 0.6, most = 6, share = 0.35 } -- studs over the ground: a share of who it follows; from below she looks best
local CLOSE = 1.2 -- times her radius: nearer than that is fur
local LOOKS = 12 -- at the ground along a line
local SOFT = 0.08 -- seconds; three of them are the quarter of a second
local ASKS = 0.045 -- seconds between two looks along the line in play: every third frame. What they say goes through SOFT anyway
local INNER, LONG = 0.8, 0.5 -- of the picture, and how long somebody may be outside of it
local SOON = 2.5 -- studs: so far off a black line lifts the eye already
local NEAREST = 0.12 -- share of the way it never comes nearer than

local function wrap(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

local function heading(way: Vector3): (number, number)
	return atan2(-way.X, -way.Z), atan2(way.Y, sqrt(way.X * way.X + way.Z * way.Z))
end

-- Where a ray goes into a ball and out of it; nil = past it.
local function ball(from: Vector3, way: Vector3, at: Vector3, r: number): (number?, number)
	local to = from - at
	local b = to:Dot(way)
	local d = b * b - to:Dot(to) + r * r
	if d <= 0 then
		return nil, 0
	end
	d = sqrt(d)
	return if -b + d > 0 then -b - d else nil, -b + d
end

local function seen(shot: any, thing: any): boolean -- it is not faded just now
	local through = shot.through
	return through ~= true and not (through and through(thing))
end
local function solid(shot: any, thing: any): boolean
	return not thing.soft and seen(shot, thing)
end

-- How much higher the eye has to be so that the ground is not in its way to her.
local function lift(scene: any, at: Vector3, eye: Vector3, over: number): number
	local most = 0
	for i = 1, LOOKS do
		local t = i / LOOKS
		local h = scene.height(at.X + (eye.X - at.X) * t, at.Z + (eye.Z - at.Z) * t)
		if h then
			local need = (h + over * t - at.Y) / t + at.Y - eye.Y
			-- the first steps are her own meadow: standing on a slope is no reason to fly
			if need > most and t >= 0.2 then
				most = need
			end
		end
	end
	return most
end

function Guard.step(state: any, scene: any, shot: any, cframe: CFrame, fov: number, dt: number): CFrame
	local eye, subject = cframe.Position, shot.subject
	local size = shot.size or 0
	local over = clamp(size * OVER.share, OVER.least, OVER.most)
	local k = if shot.film or not state.on then 1 else 1 - exp(-dt / SOFT)
	state.on = true

	local share, up, out = 1, 0, 0 -- how far along the way, how much higher, how much farther
	if subject then
		local way = eye - subject
		local far = way.Magnitude
		if far < 0.05 then
			way, far = -cframe.LookVector * 0.05, 0.05
		end
		local dir = way / far
		state.old = (state.old or 0) + dt
		local fresh = shot.film or state.who ~= shot.who or state.good == nil or state.old >= ASKS
		if fresh and scene.height then
			up = lift(scene, subject, eye, over)
			if up > far * 1.5 then -- a wall of ground: over it she would be a dot, so nearer instead
				local good = 1
				for i = LOOKS, 1, -1 do
					local t = i / LOOKS
					local h = scene.height(subject.X + way.X * t, subject.Z + way.Z * t)
					if h and h + over * t > subject.Y + way.Y * t then
						good = (i - 1) / LOOKS
					end
				end
				share, up = max(good, NEAREST), 0
			end
		end
		if fresh and scene.cast and shot.things ~= false then
			local fat = min(far * 0.03, 1)
			scene.cast(
				subject,
				dir,
				far,
				fat,
				function(thing: any, enter: number, broad: number, inside: boolean?)
					-- What she stands in or under does not count, nor what is thin or low: that one looks past. But the eye itself is in
					-- nothing, however small (bus 6: a duck and a water lily from within, when a friend became a hill in the pond).
					local stands = solid(shot, thing) and thing.tall > size * 0.6 and broad > far * 0.18
					if
						enter > 0
						and (stands or inside and (shot.film or not thing.soft) and seen(shot, thing))
					then
						share = min(share, (enter - fat) / far)
					end
				end
			)
		end
		if fresh then
			state.good, state.high, state.who, state.old = share, up, shot.who, 0
		else
			share, up = state.good, state.high
		end
		if scene.bodies and shot.bodies ~= false then
			for _, body in scene.bodies() do
				if body.who ~= shot.who or body.who == nil then
					local enter, leave = ball(subject, dir, body.at, body.r)
					if enter and enter > 0 and enter < far and (leave > far or body.r > size * 0.8) then
						share = min(share, enter / far)
					end
				end
			end
		end
		share = clamp(share, NEAREST, 1)
		if size > 0 then
			out = max(size * 0.5 * CLOSE / far - share, 0)
		end
	end
	state.share = (state.share or 1)
		+ (share - (state.share or 1)) * (if share < (state.share or 1) then k else min(k, dt * 3))
	state.up = (state.up or 0) + (up - (state.up or 0)) * k
	state.out = (state.out or 0) + (out - (state.out or 0)) * k

	local at = eye
	if subject then
		at = subject
			+ (eye - subject) * (state.share + state.out)
			+ V(0, state.up + state.out * size * 0.4, 0)
		if shot.horizon then
			at = V(at.X, max(at.Y, subject.Y + size * 0.55), at.Z)
		end
	elseif scene.bodies then -- out of the fur by the shortest way that does not lead down
		for _, body in scene.bodies() do
			local to = at - body.at
			local r = body.r * 1.05
			if (shot.who == nil or body.who ~= shot.who) and to.Magnitude < r then
				local side = V(to.X, max(to.Y, r * 0.2), to.Z)
				at = body.at + side.Unit * r
			end
		end
	end
	if scene.height then
		local h = scene.height(at.X, at.Z)
		if h and at.Y < h + over then
			at = V(at.X, h + over, at.Z)
		end
		if scene.ink then -- over the black line of what lies there, and on the way up before it is there
			local soon = scene.ink(at.X, at.Z, SOON)
			local low = if soon then scene.ink(at.X, at.Z) else nil
			local want = if soon then clamp(soon - SOON * 0.5 - at.Y, 0, SOON * 2) else 0
			state.line = (state.line or 0)
				+ (want - (state.line or 0)) * (if shot.film then 1 else 1 - exp(-dt * 12))
			at = V(at.X, max(at.Y + state.line, low or at.Y), at.Z)
		end
	end

	-- She stays where she was in the picture, though the eye has moved.
	local pitch, yaw, roll = cframe:ToOrientation()
	if subject then
		if
			(at - eye).Magnitude > 0.01
			and (subject - eye).Magnitude > 0.1
			and (subject - at).Magnitude > 0.1
		then
			local y0, p0 = heading(subject - eye)
			local y1, p1 = heading(subject - at)
			yaw += wrap(y1 - y0)
			pitch = clamp(pitch + p1 - p0, rad(-85), rad(85))
		end
		if not shot.film then
			local there = CFrame.fromOrientation(pitch, yaw, roll):VectorToObjectSpace(subject - at)
			local half = tan(rad(fov) / 2) * INNER
			local gone = there.Z > -0.1
				or abs(there.Y) > -there.Z * half
				or abs(there.X) > -there.Z * half * 1.6
			state.gone = if gone then (state.gone or 0) + dt else 0
			state.turn = clamp((state.turn or 0) + (if state.gone > LONG then dt * 2 else -dt * 1.5), 0, 1)
			if state.turn > 0 then
				local y1, p1 = heading(subject - at)
				yaw += wrap(y1 - yaw) * state.turn
				pitch += (p1 - pitch) * state.turn
			end
		end
	end
	return CFrame.new(at) * CFrame.fromOrientation(pitch, yaw, roll)
end

-- What a look meets first within `far`: nil = nothing.
local function meets(scene: any, shot: any, from: Vector3, way: Vector3, far: number): string?
	local found, name = far, nil :: string?
	if scene.height then
		-- short steps near the eye, long ones far away
		local t = 0
		for i = 1, 16 do
			t = far * (i / 16) ^ 2
			local h = scene.height(from.X + way.X * t, from.Z + way.Z * t)
			if h and from.Y + way.Y * t < h - 0.05 then
				found, name = t, "the ground"
				break
			end
		end
	end
	if scene.cast and shot.things ~= false then
		scene.cast(from, way, far, 0, function(thing: any, enter: number)
			if enter < found and thing ~= shot.who and solid(shot, thing) then
				found, name = max(enter, 0), thing.recipe or "a thing"
			end
		end)
	end
	if scene.bodies then
		for _, body in scene.bodies() do
			if body.who == nil or body.who ~= shot.who then
				local enter = ball(from, way, body.at, body.r * 0.8)
				if enter and enter < found then
					found, name = max(enter, 0), "a body"
				end
			end
		end
	end
	return name
end

function Guard.blind(scene: any, shot: any, cframe: CFrame, fov: number, wide: number): string?
	local eye, subject = cframe.Position, shot.subject
	local size = shot.size or 2
	if scene.height then
		local h = scene.height(eye.X, eye.Z)
		if h and eye.Y < h then
			return "under the ground"
		end
	end
	if scene.bodies then
		for _, body in scene.bodies() do
			if (eye - body.at).Magnitude < body.r * 0.8 then
				return "inside a body"
			end
		end
	end
	local half = tan(rad(fov) / 2)
	local near = 8
	if subject then
		local there = cframe:PointToObjectSpace(subject)
		local r = size * 0.5
		if there.Z > 0 or abs(there.Y) - r > -there.Z * half or abs(there.X) - r > -there.Z * half * wide then
			return "out of the picture"
		end
		near = max(-there.Z * 0.6, 1)
		local free, why = 0, nil
		for _, off in { V(0, 0, 0), V(r * 0.6, 0, 0), V(-r * 0.6, 0, 0), V(0, r * 0.7, 0), V(0, -r * 0.5, 0) } do
			local to = subject + cframe:VectorToWorldSpace(off) - eye
			local far = to.Magnitude
			local what = if far > r then meets(scene, shot, eye, to / far, far - min(r, far * 0.5)) else nil
			if what then
				why = what
			else
				free += 1
			end
		end
		if free < 2 then
			return "hidden by " .. tostring(why)
		end
	end
	local covers: { [string]: number } = {}
	for x = -2, 2 do
		for y = -1, 1 do
			local way = cframe:VectorToWorldSpace(V(x * 0.42 * half * wide, y * 0.66 * half, -1).Unit)
			local what = meets(scene, shot, eye, way, near)
			if what then
				covers[what] = (covers[what] or 0) + 1
				if covers[what] > 7 then
					return "covered by " .. what
				end
			end
		end
	end
	return nil
end

return Guard
