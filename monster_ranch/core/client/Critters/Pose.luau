--[[
	Pose: from "how should every bone be turned" to the numbers in the engine. The hot path of the critters:
	no tables, no closures, nothing made per frame but the CFrames themselves.

	Moves and Acts write into a body `b`:
	  b.r[i]   turn of bone i, a vector in the pet's own axes (Rig)      b.o[i]   its shift, 1 = body height
	  b.ro     shift of the whole body from where she stands              b.rr     its turn, around b.pivot
	  b.sq     how tall she is squashed or stretched, 1 = at rest         b.wide   extra width, 0 = at rest
	  b.long   extra length along her body (slugs), 0 = at rest
	  b.plant  how firmly the feet stand (0 in the air, 1 on the ground)   b.free[i]   1 = this leg waves instead
	  b.fz, b.fy   where each foot is put: ahead (-) or behind, and lifted   b.fc  how far the paw curls

	Pose.solve(b, dt) then keeps the volume, lets ears and tails swing after, puts the feet where they stand
	and writes. Everything squashes from the ground up. Bones cannot be scaled in Roblox, so a squash is the mesh
	part's Size, with every joint moved to where it is in the squashed body.
]]

local Spring = require(game:GetService("ReplicatedStorage").Packages.Spring)

local Pose = {}

Pose.Writes = 0 -- bones written since the last Pose.count()
Pose.Sizes = 0
Pose.Bones = 0 -- bones worked out, written or not

local ZERO = Vector3.zero
local new, axisAngle = CFrame.new, CFrame.fromAxisAngle
local v3 = Vector3.new
local clamp, sqrt, atan2, abs = math.clamp, math.sqrt, math.atan2, math.abs

local function turned(w: Vector3): CFrame
	local angle = w.Magnitude
	return if angle > 1e-5 then axisAngle(w / angle, angle) else CFrame.identity
end
Pose.turned = turned

function Pose.count(): (number, number, number)
	local writes, sizes, bones = Pose.Writes, Pose.Sizes, Pose.Bones
	Pose.Writes, Pose.Sizes, Pose.Bones = 0, 0, 0
	return writes, sizes, bones
end

-- Everything back to the rest pose, before the movements add theirs.
function Pose.clear(b)
	local r, o = b.r, b.o
	for i = 1, b.rig.n do
		r[i], o[i] = ZERO, ZERO
	end
	local fz, fy, fc, free = b.fz, b.fy, b.fc, b.free
	for i = 1, #b.rig.legs do
		fz[i], fy[i], fc[i], free[i] = 0, 0, 0, 0
	end
	b.ro, b.rr = ZERO, ZERO
	b.sq, b.wide, b.long, b.plant, b.wind = 1, 0, 0, 1, ZERO
end

-- One step of a damped spring from x = 1, v = 0 and from x = 0, v = 1: with these four numbers a step of
-- every bone of a class is four products.
local function coefficients(speed: number, damping: number, dt: number): (number, number, number, number)
	local xx, vx = Spring.solve(1, 0, 0, speed, damping, dt)
	local xv, vv = Spring.solve(0, 1, 0, speed, damping, dt)
	return xx, xv, vx, vv
end

local function swing(b, dt: number)
	local soft, r = b.rig.soft, b.r
	local x, v = b.softX, b.softV
	-- The force in the pet's own axes: what a hanging thing feels when she speeds up, falls or turns.
	local force = b.force + b.wind
	local twist = b.twist
	local pace = b.pace
	local a1, a2, a3, a4 = coefficients(2.7 * pace, 0.3, dt)
	local t1, t2, t3, t4 = coefficients(1.55 * pace, 0.36, dt)
	for i = 1, #soft do
		local one = soft[i]
		local bone = one.bone
		local flex = one.flex
		local dir = one.dir
		local bend = dir:Cross(force) * flex
		local size = bend.Magnitude
		local limit = one.limit
		if size > limit then
			bend *= limit * (1 + 0.4 * (1 - limit / size)) / size
		end
		local goal = r[bone] + bend + v3(0, twist * flex * (1 - abs(dir.Y)), 0)
		local off, speed = x[i] - goal, v[i]
		if one.class == 1 then
			x[i] = goal + off * a1 + speed * a2
			v[i] = off * a3 + speed * a4
		else
			x[i] = goal + off * t1 + speed * t2
			v[i] = off * t3 + speed * t4
		end
		if one.low and x[i].X > 0.08 and b.plant > 0.5 then
			x[i] = v3(0.08, x[i].Y, x[i].Z)
		end
		r[bone] = x[i]
	end
end

-- Puts the ears and tail where the pose wants them, at rest (a new body, a jump in time).
function Pose.settle(b)
	local soft = b.rig.soft
	for i = 1, #soft do
		b.softX[i], b.softV[i] = b.r[soft[i].bone], ZERO
	end
end

function Pose.solve(b, dt: number)
	local rig, r, o = b.rig, b.r, b.o
	if rig.headRoom < 1 then
		r[rig.head] *= rig.headRoom
	end
	if b.full and dt > 0 then
		swing(b, dt)
	end
	local stiff = rig.stiff
	for i = 1, #stiff do
		local one = stiff[i]
		local w = r[one.bone]
		r[one.bone] = w * (one.most / (one.most + w.Magnitude))
	end

	-- The squash that keeps the volume. Rounded a little, so breathing does not resize the part every frame.
	local tall = clamp(b.sq, 0.55, 1.7)
	local width = 1 / sqrt(tall) + b.wide
	local scale = v3(width, tall, width * (1 + b.long))
	local k = b.k
	local old = b.scale
	if abs(scale.X - old.X) + abs(scale.Y - old.Y) + abs(scale.Z - old.Z) < b.coarse and k == b.kWritten then
		scale = old
	else
		b.scale, b.kWritten, b.resized = scale, k, true
	end

	local pivot = b.pivot * scale
	local body = new(b.ro + pivot) * turned(b.rr) * new(-pivot)
	b.body = body

	-- Where the bones are that hold something.
	local at = b.at
	local core, parent, p, d = rig.core, rig.parent, rig.p, rig.d
	for i = 1, #core do
		local bone = core[i]
		local up = parent[bone]
		if up > 0 then
			at[bone] = at[up] * (turned(r[bone]) + (d[bone] * scale + o[bone]))
		else
			at[bone] = turned(r[bone]) + (p[bone] * scale + o[bone])
		end
	end

	-- Upside down nobody stands.
	local stands = b.plant * clamp((body.UpVector.Y - 0.3) / 0.5, 0, 1)
	if stands > 0.01 then
		local legs, fz, fy, fc, free = rig.legs, b.fz, b.fy, b.fc, b.free
		for i = 1, #legs do
			local plant = stands * (1 - free[i])
			local leg = legs[i]
			local bone, up = leg.bone, leg.parent
			local sole = leg.sole
			local target = body:PointToObjectSpace(v3(sole.X, sole.Y + fy[i], sole.Z + fz[i]))
			local joint = leg.joint
			if up > 0 then
				target = at[up]:PointToObjectSpace(target)
				joint -= p[up]
			end
			joint = joint * scale + o[bone]
			local was, want = leg.reach * scale, target - joint
			local axis = was:Cross(want)
			local sine = axis.Magnitude
			local long, length = was.Magnitude, want.Magnitude
			local straight = if length > 1e-4 then was:Dot(want) / (long * length) else 0
			local bend = if sine > 1e-6 then axis * (atan2(sine, was:Dot(want)) / sine) else ZERO
			-- A foot beside the joint, above it or right under it gives no direction to turn to (she lies, she is
			-- pressed flat): the leg turns less and folds into the body instead.
			local trust = clamp((straight + 0.17) / 0.67, 0, 1) * clamp(length / long * 1.8 - 0.4, 0, 1)
			local slide
			if trust >= 1 then
				slide = want * (1 - long / length)
			else
				bend *= trust
				slide = want - turned(bend):VectorToWorldSpace(was)
			end
			local limit = leg.long * 1.1
			local far = slide.Magnitude
			if far > limit then
				slide *= limit / far
			end
			r[bone] = r[bone] * (1 - plant) + bend * plant
			o[bone] += slide * plant
			local paw = leg.paw
			if paw then
				r[paw] = r[paw] * (1 - plant) + (bend * -0.8 + v3(fc[i], 0, 0)) * plant
			end
		end
	end

	Pose.write(b, scale, k)
end

function Pose.write(b, scale: Vector3, k: number)
	local rig, r, o = b.rig, b.r, b.o
	local bones = b.bones
	if not bones then
		return
	end
	local d, bx, by, bz = rig.d, rig.bx, rig.by, rig.bz
	local lastR, lastE = b.lastR, b.lastE
	local grown = scale * k - Vector3.one * b.kBuilt
	local near = k * 0.0006
	near *= near
	local written = 0
	for i = 1, rig.n do
		local w = r[i]
		local e = d[i] * grown + o[i] * k
		local dw, de = w - lastR[i], e - lastE[i]
		if dw:Dot(dw) > 1.4e-6 or de:Dot(de) > near then
			lastR[i], lastE[i] = w, e
			local x, y, z = bx[i], by[i], bz[i]
			local shift = x * e.X + y * e.Y + z * e.Z
			local angle = w.Magnitude
			if angle > 1e-5 then
				bones[i].Transform = axisAngle((x * w.X + y * w.Y + z * w.Z) / angle, angle) + shift
			else
				bones[i].Transform = new(shift)
			end
			written += 1
		end
	end
	Pose.Writes += written
	Pose.Bones += rig.n
end

-- Where something on the skin is now, 1 = body height: blended over the bones that carry the skin there, as the
-- engine does it.
function Pose.on(b, mark, at: Vector3): CFrame
	local bones, shares = mark.bones, mark.shares
	local p, scale, all = b.rig.p, b.scale, b.at
	local cf = all[bones[1]] * new((at - p[bones[1]]) * scale)
	if #bones > 1 then
		local w = shares[1]
		local place, look, up = cf.Position * w, cf.LookVector * w, cf.UpVector * w
		for i = 2, #bones do
			local other = all[bones[i]] * new((at - p[bones[i]]) * scale)
			w = shares[i]
			place += other.Position * w
			look += other.LookVector * w
			up += other.UpVector * w
		end
		cf = CFrame.lookAt(place, place + look, up)
	end
	return b.body * cf
end

-- Where a mark is now, in studs from where she stands.
function Pose.mark(b, mark): CFrame
	local k = b.k
	if mark.bones[1] == 0 then
		return new(b.ro.X * k, 0, b.ro.Z * k)
	end
	local cf = Pose.on(b, mark, mark.at)
	return cf.Rotation + cf.Position * k
end

-- The outermost points of the skin as she is posed now, in studs from where she stands. For pictures, not for every
-- frame: it works out all bones, not only those that hold something.
function Pose.outline(b, puppet: any?): { Vector3 }
	if puppet then
		return puppet:Outline()
	end
	local rig, r, o, scale, k = b.rig, b.r, b.o, b.scale, b.k
	local parent, p, d = rig.parent, rig.p, rig.d
	local at, out = table.create(rig.n), {}
	for i = 1, rig.n do
		local up = parent[i]
		at[i] = if up > 0
			then at[up] * (turned(r[i]) + (d[i] * scale + o[i]))
			else turned(r[i]) + (p[i] * scale + o[i])
	end
	local list = rig.body.outline
	if not list then -- a body nobody measured: its box
		for i = 0, 7 do
			local corner = v3(i % 2, i // 2 % 2, i // 4) * rig.size + rig.low
			out[i + 1] = b.body * (corner * scale) * k
		end
		return out
	end
	for i = 1, #list, 4 do
		local bone = list[i]
		local point = v3(list[i + 1], list[i + 2], list[i + 3])
		table.insert(out, b.body * (at[bone] * ((point - p[bone]) * scale)) * k)
	end
	return out
end

-- The mesh part's place, in studs from where she stands.
function Pose.part(b): CFrame
	local cf = b.body * new(b.rig.centre * b.scale)
	return cf.Rotation + cf.Position * b.k
end

return Pose
