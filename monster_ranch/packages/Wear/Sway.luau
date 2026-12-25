--!native
--!optimize 2
--[[
	Sway: what hangs on her and comes after: hair, scarves, tails, and wings that beat. Pure numbers.

		local sway = Sway.new(hero.chains)
		sway:Step(dt, out, { wind?, wings?, lift?, fast? })
			out     CFrames of the joints in the world, as Figure.solve gives them
			wind    Vector3: how the air moves, studs a second (the way she makes herself is added by itself)
			hands   { [1] = right, [-1] = left }: Vector3 of the two front fingers, the last one and the thumb: 0 open, 1 closed
			wings   { up, sweep, bend, beat, pace, flat } of the pose: flat = 1 beats towards the back, for one who lies in the air    lift  0..1: hair rises (awakening)
			half    true = seen from some way off: hair and cloth are reckoned thirty times a second, half of them now and half in the
			        next frame, and go along with head and body in between. A number: so many seconds between two, for a weak phone
			joints  what Figure.warp says of the joints, when somebody has asked already
		sway.warps[bone] = CFrame      what moves the skin of this bone from the bind pose into the world

	A chain is a row of points. Each one is drawn back to where the modelled shape has it, comes late, falls when she leans,
	streams away from where she flies, never gets longer and stays out of head and body. A chain of the kind "own" says itself
	how it moves (Move).
]]

local Figure = require(script.Parent.Figure)
local Move = require(script.Parent.Move)

type Any = any

local Sway = {}
Sway.__index = Sway

local V3 = Vector3.new
local sin, cos, max, min, rad = math.sin, math.cos, math.max, math.min, math.rad
local HEAD, BODY = Figure.M.head, V3(0, 2.35, 0)
local NECK, WAIST = Figure.INDEX.neck, Figure.INDEX.waist
local DOWN = V3(0, -1, 0)

local SOFT = { hair = true, cloth = true, tail = true }
local HALF = 1 / 31 -- seconds

local MOST = { hair = 70, cloth = 95, tail = 80, wing = 0, hand = 0 }

function Sway.new(chains: { Any }): Any
	local self = setmetatable({ chains = {}, warps = {}, time = 0, feel = Move.new() }, Sway)
	for n, chain in chains do
		local points, count = chain.points, #chain.bones
		local stiff = chain.stiff or 0.5
		local own: Any = {
			row = chain,
			quick = 3.5 + 24 * stiff ^ 1.4,
			calm = 0.16 + 0.7 * (chain.damp or 0.5),
			heavy = 34 * (chain.heavy or 0.4),
			wind = chain.wind or 1,
			dance = chain.dance, -- { how much, how fast }: never still, like fire
			most = cos(rad((chain.most or MOST[chain.kind or "hair"] or 70) * (1 - 0.6 * stiff))),
			long = {},
			at = {},
			speed = {},
			head = {},
			body = {},
			behind = {},
			keep = {},
			kept = {}, -- bones as the joint above sees them, for the frames in between
			late = 0,
			turn = n * 1.7,
			rise = Sway.rise(points[1], points[#points], n),
		}
		for i = 1, count do
			own.long[i] = (points[i + 1] - points[i]).Magnitude
			-- How near it may come: never nearer than it was modelled.
			own.head[i] = min((points[i + 1] - HEAD).Magnitude * 0.985, 1.2)
			own.body[i] = min((points[i + 1] - BODY).Magnitude * 0.985, 0.95)
			own.speed[i] = Vector3.zero
			-- What hangs behind her stays behind her, also when she leans.
			local depth = points[i + 1].Z
			own.behind[i] = if depth > 0.4 then min(depth * 0.62, 0.62) else -9
		end
		self.chains[n] = own
	end
	return self
end

-- Where a lock points when power lifts it: away from the head and up, like a flame that burns out of its root. What ends in
-- front of the face only stirs, or she would be bald.
function Sway.rise(root: Vector3, tip: Vector3, n: number): { way: Vector3, much: number }
	local out = (root - HEAD) * V3(1, 0, 1)
	out = if out.Magnitude > 0.05 then out.Unit else V3(0, 0, 1)
	local low = math.clamp((HEAD.Y + 0.9 - root.Y) / 1.6, 0, 1)
	local face = math.clamp((-0.15 - tip.Z) / 0.5, 0, 1) * math.clamp((HEAD.Y + 1.35 - tip.Y) / 0.3, 0, 1)
	-- What hangs long beside the face floats next to it: straight up it would be a feeler.
	local beside = math.clamp((root.Y - tip.Y - 0.9) / 0.5, 0, 1) * math.clamp((0.45 - tip.Z) / 0.3, 0, 1)
	return {
		way = (V3(0, 1, 0) + out * (0.36 + 0.75 * low) + V3(0, 0, 0.12 * (n % 3 - 1))).Unit,
		much = (1 - 0.9 * face) * (1 - 0.68 * beside),
	}
end

-- Everything back to the modelled shape (after a jump to another place).
function Sway:Rest()
	for _, own in self.chains do
		table.clear(own.at)
		own.from = nil
		for i in own.speed do
			own.speed[i] = Vector3.zero
		end
	end
end

local function wing(self: Any, own: Any, warp: CFrame, wings: Any)
	local row = own.row
	local side, warps = row.side or 1, self.warps
	local phase, flat = self.beat or 0, wings.flat or 0
	for i, id in row.bones do
		local p = row.points[i]
		local late = (i - 1) * 0.75
		-- Down is quick, up is slow.
		local beat = wings.beat * (sin(phase - late) + 0.22 * sin(2 * (phase - late)))
		local up, sweep
		if i == 1 then
			up, sweep = wings.up + beat * (1 - flat), wings.sweep + beat * flat
		else
			up, sweep = wings.bend + beat * 0.55 * (1 - flat), wings.sweep * 0.22 + beat * 0.55 * flat
		end
		up += (own.sag or 0) * (if i == 1 then 0.6 else 0.4)
		warp *= CFrame.new(p) * CFrame.Angles(0, rad(-sweep * side), rad(up * side)) * CFrame.new(-p)
		warps[id] = warp
	end
end

-- A finger or a thumb closes: every bone turns around its own axis (Hand says which and how far). From 1.5 on the hand is a
-- mitten: what is not shown waits inside the head.
local function hand(self: Any, own: Any, warp: CFrame, hands: any, neck: CFrame)
	local row = own.row
	local all = hands[row.side]
	if type(all) == "number" then
		all = V3(all, all, all)
	end
	local soft = min(all.X, all.Y, all.Z) > 1.5 and not row.held
	if (row.part == "mitt") ~= soft then
		local away = neck * CFrame.new(row.hide)
		for _, id in row.bones do
			self.warps[id] = away
		end
		return
	end
	local much = min(if row.part == "thumb" then all.Z elseif row.part == "last" then all.Y else all.X, 1)
	much = if row.held then max(much, 0.94) else much -- whatever the pose says, she does not let go
	for i, id in row.bones do
		local p, turn = row.points[i], row.turns[i]
		if turn then
			warp *= CFrame.new(p) * CFrame.fromAxisAngle(turn[1], turn[2] * much) * CFrame.new(-p)
		end
		self.warps[id] = warp
	end
end

local function push(x: Vector3, middle: Vector3, far: number): Vector3
	local away = x - middle
	local long = away.Magnitude
	return if long < far and long > 1e-4 then middle + away * (far / long) else x
end

local REST_HANDS = { [1] = 2, [-1] = 2 }
local REST_WINGS = { up = 0, sweep = 0, bend = 0, beat = 0, pace = 1 }

function Sway:Step(dt: number, out: { CFrame }, options: Any?)
	local o: Any = options or {}
	dt = min(dt, 0.1)
	self.time += dt
	local time = self.time
	local rare = if type(o.half) == "number" then o.half else HALF
	local half = o.half and dt > 0
	self.halves = if half then (self.halves or 0) + 1 else 0
	local wings, hands = o.wings or REST_WINGS, o.hands or REST_HANDS
	self.beat = (self.beat or 0) + dt * wings.pace
	local whole = dt
	local wind, lift = o.wind or Vector3.zero, o.lift or 0
	local known = o.joints or {}
	local head, body
	local function joint(index: number): CFrame
		local warp = known[index]
		if not warp then
			warp = Figure.warp(out, CFrame.identity, index)
			known[index] = warp
		end
		return warp
	end
	head, body = joint(NECK) * HEAD, joint(WAIST) * BODY
	local warps, felt = self.warps, false
	for n, own in self.chains do
		local row = own.row
		local warp = joint(row.above)
		local first = warp
		dt = whole
		if SOFT[row.kind or "hair"] then
			dt += if dt > 0 then own.late else 0
			-- In the second frame every other one goes first: from then on they take turns.
			if half and self.halves > 1 and dt < rare and not (self.halves == 2 and n % 2 == 1) then
				own.late = dt
				for i, id in row.bones do
					warps[id] = warp * own.kept[i]
				end
				continue
			end
			own.late = 0
		end
		local points = row.points
		local from = warp * points[1]
		-- Her own way through the air, and how it changes: that is what throws the hair.
		local moved = if own.from then (from - own.from) else Vector3.zero
		own.from = from
		local pace = if dt > 0 then moved / dt else Vector3.zero
		local look = warp.LookVector
		local spun = own.look ~= nil and own.look:Dot(look) < 0.5
		own.look = look
		if dt == 0 or spun or pace.Magnitude > 400 then
			-- A jump, not a way: everything hangs as it was modelled.
			pace = Vector3.zero
			table.clear(own.at)
			table.clear(own.speed)
		end
		local jolt = pace - (own.pace or pace)
		own.pace = pace
		if jolt.Magnitude > 9 then
			jolt = jolt.Unit * 9
		end
		if row.kind == "hand" then
			hand(self, own, warp, hands, joint(NECK))
			continue
		end
		if row.kind == "own" then
			if not felt then
				felt = true
				Move.feel(self.feel, dt, {
					time = time,
					phase = self.beat,
					wings = wings,
					wind = wind,
					lift = lift,
					event = o.event,
					since = o.since,
					body = joint(WAIST),
				})
			end
			Move.run(self.feel, row, own.keep, warp, warps)
			continue
		end
		if row.kind == "wing" then
			local sag = -((pace.Y > 0 and 1 or 0.6) * pace.Y) * 0.5 - jolt.Y * 2
			own.sag = (own.sag or 0) + (math.clamp(sag, -16, 16) - (own.sag or 0)) * (1 - math.exp(-dt * 8))
			wing(self, own, warp, wings)
			continue
		end
		local air = wind - pace
		local strong = air.Magnitude
		if strong > 26 then
			air *= 26 / strong
			strong = 26
		end
		local steps = max(1, math.ceil(dt * 60 - 0.01))
		local h = dt / steps
		local quick, calm = own.quick, own.calm
		local k, c = quick * quick, 2 * calm * quick
		-- The modelled shape already hangs: only what is new pulls.
		local fall = (DOWN - warp:VectorToWorldSpace(DOWN)) * own.heavy * (1 - lift)
		local much = if row.kind == "hair" or row.kind == nil then lift * own.rise.much else lift * 0.35
		local flame = joint(row.above):VectorToWorldSpace(own.rise.way)
		local most = if much > 0 then min(own.most, cos(rad(40 + 105 * much))) else own.most
		local flutter = own.wind * (0.5 + strong * 0.9 + much * 5)
		local sideways = warp.RightVector
		local back = joint(if row.kind == "cloth" then WAIST else NECK)
		for i, id in row.bones do
			local base = warp * points[i]
			-- Half as the bone before it says, half as it was modelled: or a long row would curl up from the smallest breeze.
			local way = points[i + 1] - points[i]
			local rest = base + (warp:VectorToWorldSpace(way) + first:VectorToWorldSpace(way)) * 0.5
			if much > 0 then
				-- From the root on, or a long lock first goes sideways and then up, like the leg of a spider.
				local aim = (rest - base).Unit:Lerp(flame, much * (0.84 + 0.16 * i / #row.bones))
				rest = base + (if aim.Magnitude > 1e-3 then aim.Unit else flame) * own.long[i]
			end
			local short = min(1, own.long[i] / 0.75)
			local x = own.at[i]
			local speed = (own.speed[i] or Vector3.zero) - jolt * 0.75
			if x then
				x += moved
				local t = time * (3.1 + strong * 0.22 + much * 4) + own.turn - i * 0.8
				local force = fall
					+ air * (own.wind * 3.4)
					+ sideways * (flutter * sin(t))
					+ Vector3.yAxis * (flutter * 0.5 * sin(t * 1.37 + 1))
				local dance = own.dance
				if dance then
					local beat = time * dance[2] + own.turn * 2.3
					force += (sideways * Move.wave(beat, own.turn) + warp.UpVector * Move.wave(
						beat * 1.3,
						own.turn + 2
					)) * dance[1]
				end
				force *= short
				for _ = 1, steps do
					speed = (speed + ((rest - x) * k + force) * h) / (1 + c * h + k * h * h)
					x += speed * h
				end
			else
				x = rest
			end
			x = push(x, head, own.head[i])
			x = push(x, body, own.body[i])
			local least = own.behind[i]
			if least > -9 then
				local inside = back:PointToObjectSpace(x)
				if inside.Z < least then
					x = back * V3(inside.X, inside.Y, least)
				end
			end
			-- As long as it is, and not further round than it may.
			local want, is = warp:VectorToWorldSpace(way).Unit, x - base
			is = if is.Magnitude > 1e-4 then is.Unit else want
			local turn = want:Dot(is)
			if turn < most then
				local aside = is - want * turn
				if aside.Magnitude > 1e-5 then
					is = want * most + aside.Unit * math.sqrt(1 - most * most)
					turn = most
				else
					is, turn = want, 1
				end
			end
			local settled = base + is * own.long[i]
			if own.at[i] and dt > 0 then
				-- What the limits took away does not come back as a kick.
				speed += (settled - x) * min(20, 0.3 / dt)
			end
			own.at[i], own.speed[i] = settled, speed
			if turn < 0.99999 then
				local axis = want:Cross(is)
				local bend = CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(turn, -1, 1)))
				warp = CFrame.new(base) * bend * CFrame.new(-base) * warp
			end
			warps[id] = warp
		end
		if half then
			local undo = first:Inverse()
			for i, id in row.bones do
				own.kept[i] = undo * warps[id]
			end
		end
	end
end

return Sway
