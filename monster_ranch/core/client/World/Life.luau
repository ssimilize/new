--!native
--[[
	Life: small movements for hundreds of things in one step. Everything follows Stage.Beat, only what is near the
	camera moves, and no two things are in the same phase unless you ask for it.

		Life:Add(instance, movements) -> handle      a part or a Model that stands still by itself; it moves around the
		                                             place it has now, as if held at its pivot
		    movements, together as you like:
		      bob = 0.4       studs up and down               sway = 4      degrees to and fro, like a tree in the wind
		      drift = 1       studs, slowly in a circle       swing = 12    degrees, like a lamp on a chain (pivot on top)
		      spin = 1        turns in one period             flap = 30     degrees, a wing: quick down, slow up
		      hop = 1         studs, jumps on the beat        breathe = 0.04   grows and shrinks by this share
		      blink = 2       lamps (Neon pieces) dim in turn: every so many beats; pieces of one Kit thing run in a row
		    period = 4        beats of one round              phase = 0.25  where in the round it starts (default: all different;
		                                                                    hop, flap and blink stay on the beat)
		    poses = 12        moves in steps, so many a second (default for things of the clay world)
		    far = 200         studs up to which it moves (default: by its size)
		handle:Move(cframe)       its middle is here now       handle:Stop()     ends it; the thing stays where it is
		handle:Stretch(vector)    longer or flatter from its pivot, for things whose pieces are not turned
		Life:Count() -> all, moving
		Life:Destroy()

	A thing that is destroyed or given back to World.Kit is forgotten by itself. With reduced motion everything moves a
	third as much, nothing hops, and lamps stay on.
]]

type Any = any

local Life = {}
Life.__index = Life

local TAU = 2 * math.pi
local LOOK = 12 -- each frame the distance of one thing in so many is measured again
local REACH = { 0.55, 1, 1.4 } -- by Prefs.Quality
local LOST = 5 -- seconds a thing may be without a parent after it was added

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

function Life.new(kernel: Any, kit: Any?)
	local self = setmetatable({
		_kernel = kernel,
		_kit = kit,
		_rows = {},
		_given = 0,
		_turn = 0,
		_frame = 0,
		_clock = 0, -- seconds
		_beat = 0,
		_seen = 0, -- the beat of the stage in the last frame
		_parts = {},
		_places = {},
		_moving = 0,
	}, Life)
	self._job = kernel.Steps:Add(function(dt)
		self:_step(dt)
	end, { name = "World.Life" })
	return self
end

-- ─── One thing ──────────────────────────────────────────────────────────────────

-- Its parts, where they are from its pivot, and which are lamps.
local function gather(row: Any)
	local instance = row.instance
	local parts, offsets, sizes, lamps = {}, {}, {}, nil
	local back = instance:GetPivot():Inverse() -- there the Kit has just put them, wherever Move has said meanwhile that it lives
	local list = instance:GetDescendants()
	if instance:IsA("BasePart") then
		table.insert(list, 1, instance)
	end
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, part in list do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			local offset = back * part.CFrame
			table.insert(offsets, offset)
			table.insert(sizes, part.Size)
			low, high = low:Min(offset.Position - part.Size / 2), high:Max(offset.Position + part.Size / 2)
			if row.blink and part.Material == Enum.Material.Neon then
				lamps = lamps or {}
				table.insert(
					lamps,
					{ part = part, colour = part.Color, place = part:GetAttribute("Blink") or 1, on = true }
				)
			end
		end
	end
	row.parts, row.offsets, row.sizes, row.lamps = parts, offsets, sizes, lamps
	row.count = #parts
	row.size = if #parts > 0 then (high - low).Magnitude else 1
	row.grown = 1
	row.stretched = nil
end

local Handle = {}
Handle.__index = Handle

function Handle:Move(cframe: CFrame)
	self._row.base = cframe
end

-- Where it lives. Its parts may still be elsewhere: far away nobody moves them until somebody looks.
function Handle:Home(): CFrame
	return self._row.base
end

function Handle:Stretch(by: Vector3)
	local row = self._row
	row.stretch = by
	-- The first time at once, or it would be seen for one frame as it was made. And while nobody looks: Step passes over it then,
	-- and whoever stretches may Stop before anybody looks again.
	if not row.stretched or row.rate == 0 then
		row.stretched = by
		for i = 1, row.count do
			local offset = row.offsets[i]
			row.parts[i].Size = row.sizes[i] * by
			row.parts[i].CFrame = row.base * (offset + offset.Position * (by - Vector3.one))
		end
	end
end

function Handle:Stop()
	self._row.gone = true
end

function Life:Add(instance: Any, movements: Any): Any
	local base = instance:GetPivot()
	self._given += 1
	local phase = movements.phase
	local row = {
		instance = instance,
		base = base,
		bob = movements.bob or 0,
		sway = math.rad(movements.sway or 0),
		drift = movements.drift or 0,
		swing = math.rad(movements.swing or 0),
		spin = movements.spin or 0,
		flap = math.rad(movements.flap or 0),
		hop = movements.hop or 0,
		breathe = movements.breathe or 0,
		blink = movements.blink,
		period = movements.period or 4,
		phase = phase or self._given * 0.618 % 1, -- the golden cut: no two neighbours alike
		onBeat = phase or 0,
		poses = movements.poses or (if string.sub(instance.Name, 1, 5) == "clay/" then 12 else nil),
		pose = -1,
		far = movements.far,
		rate = 1, -- 0 = too far, else it moves in every so many frames
		slot = #self._rows,
		since = self._clock,
	}
	gather(row)
	if self._kit then
		row.unwatch = self._kit:Watch(instance, function(gone)
			if gone then
				row.gone = true
			else
				gather(row)
			end
		end)
	end
	self:_look(row)
	table.insert(self._rows, row)
	return setmetatable({ _row = row }, Handle)
end

-- How often does this one have to move?
function Life:_look(row: Any)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame
	local way = row.base.Position - eye.Position
	local distance = way.Magnitude
	local reach = (row.far or 90 + row.size * 9) * (REACH[self._kernel.Prefs.Quality()] or 1)
	if distance > reach or (way:Dot(eye.LookVector) < -row.size - 10) then
		row.rate = 0
	elseif distance > reach * 0.4 then
		row.rate = if self._kernel.Prefs.Quality() == 1 then 4 else 2
	else
		row.rate = if self._kernel.Prefs.Quality() == 1 then 2 else 1
	end
end

-- ─── All of them ────────────────────────────────────────────────────────────────

-- The beat of the world: the one of the stage, but slower while the world is slowed, and in step again afterwards.
function Life:_count(dt: number)
	local stage = self._kernel.Core.Stage
	if not (stage and stage.Beat) then
		self._beat += dt * 2
		return
	end
	local now, speed = stage.Beat(), stage.Time()
	local gone = math.max(0, now - self._seen)
	self._seen = now
	self._beat += gone * speed
	if speed >= 1 then
		local behind = (now - self._beat) % 4
		if behind > 1e-3 and behind < 3.999 then
			self._beat += math.min(behind, gone * 0.25)
		end
	end
end

local function blink(row: Any, beat: number, calm: boolean)
	for _, lamp in row.lamps do
		local on = calm or (beat / row.blink + row.onBeat) // 1 % 3 + 1 == lamp.place
		if on ~= lamp.on then
			lamp.on = on
			local c = lamp.colour
			lamp.part.Color = if on then c else Color3.new(c.R * 0.45, c.G * 0.42, c.B * 0.5)
		end
	end
end

function Life:_step(dt: number)
	self._clock += dt
	self._frame += 1
	self:_count(dt)
	local rows, count = self._rows, #self._rows
	if count == 0 then
		return
	end
	-- A few are looked at in every frame: how far they are, and if they are still there.
	for _ = 1, math.ceil(count / LOOK) do
		self._turn = self._turn % #rows + 1
		local row = rows[self._turn]
		if row.instance.Parent then
			row.placed = true
		elseif row.placed or self._clock - row.since > LOST then
			row.gone = true
		end
		if row.gone then
			if row.unwatch then
				row.unwatch()
			end
			rows[self._turn] = rows[#rows]
			rows[#rows] = nil
			if #rows == 0 then
				break
			end
		else
			self:_look(row)
		end
	end

	local parts, places = self._parts, self._places
	table.clear(parts)
	table.clear(places)
	local n, moving = 0, 0
	local beat, frame = self._beat, self._frame
	local much = if self._kernel.Prefs.Motion() then 1 else 0.33
	for _, row in rows do
		local rate = row.rate
		if rate == 0 or row.gone or (rate > 1 and (frame + row.slot) % rate ~= 0) then
			continue
		end
		local now = beat
		if row.poses then
			-- Two beats a second.
			now = beat * row.poses // 2 * 2 / row.poses
			if now == row.pose then
				continue
			end
			row.pose = now
		end
		moving += 1
		local period = row.period
		local round = now / period + row.phase
		local wave = math.sin(round * TAU)
		local x, y, z, rx, ry, rz = 0, 0, 0, 0, 0, 0
		if row.bob ~= 0 then
			y = row.bob * wave * much
		end
		if row.sway ~= 0 then
			rz = row.sway * wave * much
			rx = row.sway * 0.45 * math.sin(round * TAU * 0.62 + 1.3) * much
		end
		if row.drift ~= 0 then
			x += row.drift * math.sin(round * TAU * 0.5) * much
			z += row.drift * math.cos(round * TAU * 0.5) * much
		end
		if row.swing ~= 0 then
			rz += row.swing * wave * much
			rx += row.swing * 0.25 * math.cos(round * TAU) * much
		end
		if row.spin ~= 0 then
			ry = (round * row.spin % 1) * TAU
		end
		if row.flap ~= 0 or row.hop ~= 0 then
			local place = (now / period + row.onBeat) % 1
			if row.flap ~= 0 then
				-- Down in the first third, back up in the rest.
				local share = if place < 0.34 then smooth(place / 0.34) else 1 - smooth((place - 0.34) / 0.66)
				rz += row.flap * (0.5 - share)
			end
			if row.hop ~= 0 and much == 1 then
				y += row.hop * 4 * place * (1 - place)
				rz += 0.05 * math.sin(place * TAU)
			end
		end
		local here = row.base * (CFrame.fromEulerAnglesXYZ(rx, ry, rz) + Vector3.new(x, y, z))
		local own, offsets = row.parts, row.offsets
		local stretch = row.stretch
		if stretch then
			if row.stretched ~= stretch then
				row.stretched = stretch
				for i = 1, row.count do
					own[i].Size = row.sizes[i] * stretch
				end
			end
			for i = 1, row.count do
				local offset = offsets[i]
				n += 1
				parts[n], places[n] = own[i], here * (offset + offset.Position * (stretch - Vector3.one))
			end
		elseif row.breathe ~= 0 then
			local grown = 1 + row.breathe * wave * much
			-- Sizes are dear: only when it shows.
			if math.abs(grown - row.grown) > 0.004 then
				row.grown = grown
				for i = 1, row.count do
					own[i].Size = row.sizes[i] * grown
				end
			end
			grown = row.grown
			for i = 1, row.count do
				local offset = offsets[i]
				n += 1
				parts[n], places[n] = own[i], here * (offset - offset.Position * (1 - grown))
			end
		else
			for i = 1, row.count do
				n += 1
				parts[n], places[n] = own[i], here * offsets[i]
			end
		end
		if row.lamps then
			blink(row, beat, much < 1)
		end
	end
	self._moving = moving
	if n > 0 then
		workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Life:Count(): (number, number)
	return #self._rows, self._moving
end

function Life:Destroy()
	self._job:Disconnect()
	for _, row in self._rows do
		if row.unwatch then
			row.unwatch()
		end
	end
	self._rows = {}
end

return Life
