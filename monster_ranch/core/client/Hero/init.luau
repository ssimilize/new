--!native
--[[
	Hero: the player's own character on the screen, made of numbers (packages/Wear). design/HERO.md has the whole plan.

		local hero = Hero.New({ look, parent?, detail? = "own" | "far", own?, stage?, now?, skip?, sheet? })
		                            sheet: texels of the pictures of her clothes (1024 near, 512 on a phone, 256 far)
		                            skip: what the ray for her shade on the ground passes through (her invisible body)
		                            look: { colours, face, pieces = { "hair/spark", ... }, body, head }
		                            now = true: made at once, in this frame; else it appears when it is made (hero:Ready())
		hero:Place(cframe)          feet; she looks along -Z. Every frame, by whoever holds her
		hero:Pose(name, share?)     packages/Wear/Poses: stand run hop ready brace fly dive tuck fall carry open land cheer
		                            float power gather wave star sit; in the flight also clasp flare reach hug fist arrow stuck
		                            knock hide. It blends by itself and brings its own face
		hero:Face(name, seconds?)   a look of her own over that of the pose; nil gives it back
		hero:LookAt(place?)         the head follows a place, as far as a neck goes
		hero:Wind(way?)             how the air moves, studs a second: hair, scarf and wings stream with it
		hero:Step(dt)               everything that lives by itself
		hero.Floor = number?        how high the ground is, where one knows it: spares the ray for her shade
		hero.Shift = CFrame?        laid over her place, in her own space: an entrance that falls from the sky or spins. Her
		                            place, her feet and her shade stay where she is put
		hero.Laid = true            who places her in the air lays her down himself: her poses there do not tilt her
		hero.More = { [joint] = Vector3 }?   degrees over those of the pose: she leans into a turn, her legs come after
		hero:Show(much)             1 = there, 0 = nothing of her to see; also after a change of clothes
		hero:Awaken(id?) -> show    systems/hero: the second everybody waits for
		hero:Effect(piece) -> { Stop }       an aura, a trail, a footstep
		hero:Look(look)             other clothes; the old ones stay on until the new ones are made
		hero:At(joint) -> CFrame    a joint now, in the world, in the axes of the body
		hero:Destroy()
		Hero.Flyer({ look, own?, critters?, ... }) -> flyer      stands in for the flyer of the flight (Flyer)
		Hero.Walker({ character, look, own? }) -> walker         in place of a character of Roblox (Walker)

	In place of the Doll of the flight: .Joints .Index .Parts .CFrames .Height .Foot .Model and hero:Solve(root, angles), which
	poses her with somebody else's angles; Step then only does hair, wings and face.

	Her pictures glow by themselves (Live), or the engine would light them a second time: she looks as painted by day, and
	half as bright at night. Without memory for that she is lit plastic, nearly in full colour.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage.Packages
local Glow = require(Packages.Craft.Glow)
local Wear = require(Packages.Wear)
local Awaken = require(script.Awaken)
local Flyer = require(script.Flyer)
local Kit = require(script.Kit)
local Live = require(script.Live)
local Make = require(script.Make)
local Shade = require(script.Shade)
local Walker = require(script.Walker)

local Figure, Poses, Sway = Wear.Figure, Wear.Poses, Wear.Sway

type Any = any

local Hero = {}
Hero.__index = Hero

local NECK = Figure.INDEX.neck
local HEAD = CFrame.new(Figure.M.head - Figure.JOINTS[NECK].at)
local exp, clamp, deg = math.exp, math.clamp, math.deg

-- Meshes are made in slices: after 4 ms of work the frame gets its turn.
local function slices(at_once: boolean?): () -> ()
	local began = os.clock()
	return function()
		if not at_once and os.clock() - began > 0.004 then
			RunService.Heartbeat:Wait()
			began = os.clock()
		end
	end
end

function Hero.New(options: Any): Any
	local model = Instance.new("Model")
	model.Name = "Hero"
	local self: Any = setmetatable({
		Model = model,
		Foot = Figure.FOOT,
		Height = Figure.HEIGHT,
		Joints = Figure.JOINTS,
		Index = Figure.INDEX,
		CFrames = Figure.rest(),
		Parts = {},
		Stage = options.stage,
		Own = options.own == true,
		Lift = 0, -- 0..1: the hair rises
		_far = options.detail == "far",
		_side = options.sheet or (if options.detail == "far" then 256 else Live.side()),
		_place = CFrame.new(),
		_mover = Poses.new("stand"),
		_cframes = {},
		_groups = {},
		_bones = {},
		_effects = {},
		_glows = {},
		_wind = Vector3.zero,
		_turn = Vector2.zero,
		_blink = 2,
		_time = 0,
		_shown = nil,
		_serial = 0,
	}, Hero)
	model.Parent = options.parent or Workspace
	self._shade = Shade.new(model, options.skip or { model })
	self:Look(options.look, options.now)
	return self
end

-- ─── Clothes ─────────────────────────────────────────────────────────────────────────

-- Her face as she shows it: one live picture, kept through all changes of clothes. nil: there is no memory for it.
local function mask(template: Any): Any
	local side = template.side
	local image = if template.live then Live.image(side, template.key == "nearLive") else nil
	if not image then
		return nil
	end
	local fine, surface = pcall(function()
		image:WritePixelsBuffer(Vector2.zero, Vector2.new(side, side), template.rows.neutral.pixels)
		return Live.surface(image, Glow.PAINT)
	end)
	if not fine then
		Live.free(image)
		return nil
	end
	return { image = image, surface = surface, side = side, shows = nil }
end

-- The template is held already; face is what mask() gave.
function Hero:_wear(template: Any, face: Any)
	local old, before, last = self.Parts, self._template, self._mask
	self._mask = face
	self.Parts, self._groups, self._bones, self._cframes = {}, {}, {}, {}
	self._template = template
	self.Triangles, self.Pieces = template.triangles, template.pieces
	self._sway = Sway.new(template.chains)
	self._facePart, self._shown = nil, nil
	self._glows = {}
	for i, group in template.groups do
		local part = template.parts[i]:Clone()
		local bones = {}
		for n, id in group.bones do
			local at = group.at[n]
			bones[n] = {
				bone = part:FindFirstChild("b" .. id),
				id = id,
				to = CFrame.new(-at),
				back = CFrame.new(at),
			}
		end
		self.Parts[i], self._groups[i], self._bones[i] = part, group, bones
		self._cframes[i] = CFrame.identity
		if group.name == "face" then
			self._facePart = part
			if face then
				face.fresh = true
				face.surface.Parent = part
			end
		end
		table.insert(self._glows, part:FindFirstChild("Glow"))
	end
	self:_light()
	self:_faceNow(true)
	self:_solve(0)
	for _, part in self.Parts do
		part.LocalTransparencyModifier = 1 - (self._seen or 1)
		part.Parent = self.Model
	end
	for _, part in old do
		part:Destroy()
	end
	-- Only now: no part shows their pictures any more.
	if last and last ~= face then
		Live.free(last.image)
	end
	if before then
		Make.leave(before)
	end
end

-- As bright as the place she is in.
function Hero:_light()
	local strength = Live.strength()
	self._strength = strength
	for _, surface in self._glows do
		surface.EmissiveStrength = strength
	end
end

function Hero:Look(look: Any, now: boolean?)
	self._serial += 1
	local serial = self._serial
	self._look = look
	local options = { far = self._far, side = self._side, live = true }
	local function make()
		local template = Make.get(look, slices(now), options)
		Make.hold(template)
		local face = self._mask
		if not face or face.side ~= template.side then
			face = mask(template)
		end
		if serial == self._serial and not self._gone then
			self:_wear(template, face)
			return
		end
		if face and face ~= self._mask then -- another look was faster
			Live.free(face.image)
		end
		Make.leave(template)
	end
	if now then
		make()
	else
		task.spawn(make)
	end
end

function Hero:Ready(): boolean
	return self._template ~= nil
end

-- ─── What others say ─────────────────────────────────────────────────────────────────

function Hero:Pose(name: string, share: number?)
	self._own = true
	self._mover:Set(name, share)
end

function Hero:Face(name: string?, seconds: number?)
	self._look_ = name
	self._lookEnds = if name and seconds then self._time + seconds else nil
end

function Hero:LookAt(place: Vector3?)
	self._at = place
end

function Hero:Wind(way: Vector3?)
	self._wind = way or Vector3.zero
end

function Hero:Place(cframe: CFrame)
	self._place = cframe
	self._own = true
	if self._time == 0 then
		self:Step(0)
	end
end

function Hero:Show(much: number)
	self._seen = clamp(much, 0, 1)
	for _, part in self.Parts do
		part.LocalTransparencyModifier = 1 - self._seen
	end
end

function Hero:At(joint: string): CFrame
	return self.CFrames[Figure.INDEX[joint] or 1]
end

-- Behind her, between the shoulders; where an aura or a pack begins.
function Hero:Middle(): CFrame
	return self.CFrames[Figure.INDEX.waist]
end

-- On the ground, or where the ground would be under one who floats.
function Hero:Feet(): CFrame
	return self._place
end

function Hero:Head(): CFrame
	return self.CFrames[NECK] * HEAD
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Hero:_solve(dt: number)
	local sway = self._sway
	if not sway then
		return
	end
	local out = self.CFrames
	sway:Step(
		dt,
		out,
		{ wings = self._mover.wings, hands = self._mover.hands, wind = self._wind, lift = self.Lift }
	)
	local warps, joints = sway.warps, #Figure.JOINTS
	local now = {}
	for i = 1, joints do
		now[i] = Figure.warp(out, CFrame.identity, i)
	end
	for i, group in self._groups do
		local home = now[Figure.INDEX[group.home]]
		self._cframes[i] = home * CFrame.new(group.centre)
		local back = home:Inverse()
		for _, one in self._bones[i] do
			one.bone.Transform = one.to * back * (now[one.id] or warps[one.id]) * one.back
		end
	end
	Workspace:BulkMoveTo(self.Parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Somebody else's angles (the flight's Flyer): as Doll:Solve.
function Hero:Solve(root: CFrame, angles: { [string]: Vector3 })
	self._own = false
	Figure.solve(root, angles, self.CFrames)
	if self._stepped ~= self._time then
		self:_solve(self._late or 0)
		self._stepped, self._late = self._time, 0
	end
end

-- Writes a face into her picture: the rows it has of its own, and the plain ones where the last face had some.
local function show(live: Any, plain: Any, face: Any)
	local side, last = live.side, live.shows
	live.shows = if face == plain then nil else face
	local pixels, from, count = face.pixels, face.from, face.count
	if live.fresh then -- other clothes, perhaps another skin
		live.fresh = false
		from, count = 0, side
	elseif face == plain then
		if not last then
			return
		end
		from, count = last.from, last.count
	elseif last then
		from = math.min(face.from, last.from)
		count = math.max(face.from + face.count, last.from + last.count) - from
	end
	if from ~= face.from or count ~= face.count then
		pixels = buffer.create(count * side * 4)
		buffer.copy(pixels, 0, plain.pixels, from * side * 4, count * side * 4)
		if face ~= plain then
			buffer.copy(pixels, (face.from - from) * side * 4, face.pixels)
		end
	end
	live.image:WritePixelsBuffer(Vector2.new(0, from), Vector2.new(side, count), pixels)
end

local QUICK = { "neutral", "blink", "happy", "joy", "determined", "power" }

function Hero:_faceNow(at_once: boolean?)
	local part, template = self._facePart, self._template
	if not part then
		return
	end
	if self._lookEnds and self._time > self._lookEnds then
		self._look_, self._lookEnds = nil, nil
	end
	local name = self._look_ or self._mover.face or "neutral"
	if self._blinking and (name == "neutral" or name == "determined" or name == "happy") then
		name = "blink"
	end
	if name == self._shown then
		return
	end
	local live = self._mask
	local face = (if live then template.rows else template.faces)[name]
	if face == nil then
		local paint = if live then Make.rows else Make.face
		if at_once then
			face = paint(template, name, function() end)
		else
			task.spawn(paint, template, name, slices())
			return
		end
	end
	if not face then
		return
	end
	self._shown = name
	if live then
		show(live, template.rows.neutral, face)
	else
		Make.bare(part, face)
	end
end

function Hero:Step(dt: number)
	self._time += dt
	local time = self._time
	if not self._template then
		return
	end
	-- Now and then the lids fall, sometimes twice.
	if time > self._blink then
		self._blinking = not self._blinking
		self._count = (self._count or 0) + 1
		self._blink = time
			+ (
				if self._blinking
					then 0.11
					elseif self._count % 6 == 0 then 0.13
					else 2.4 + (self._count * 0.77) % 2.6
			)
	end
	self:_faceNow()
	if self._strength ~= Live.strength() then
		self:_light()
	end
	if self._own ~= false then
		local mover = self._mover
		mover:Step(dt)
		local root = mover:Root(if self.Shift then self._place * self.Shift else self._place, self.Laid)
		local angles = mover.angles
		if self.More then
			angles = table.clone(angles)
			for name, more in self.More do
				angles[name] = (angles[name] or Vector3.zero) + more
			end
		end
		-- The head goes after what she looks at.
		local want = Vector2.zero
		if self._at then
			local out = Figure.solve(root, angles, self.CFrames)
			local seen = out[Figure.INDEX.waist]:PointToObjectSpace(self._at)
				- (Figure.M.head - Vector3.new(0, 2.1, 0))
			local flat = math.sqrt(seen.X * seen.X + seen.Z * seen.Z)
			if seen.Z < 0.4 * flat then
				want = Vector2.new(
					clamp(deg(math.atan2(-seen.X, -seen.Z)), -62, 62),
					clamp(deg(math.atan2(seen.Y, flat)), -26, 34)
				)
			end
		end
		self._turn += (want - self._turn) * (1 - exp(-dt * 9))
		if self._turn.Magnitude > 0.05 then
			local neck = angles.neck
			local share = if self._at then 0.35 else 1
			angles.neck = Vector3.new(neck.X * share + self._turn.Y, neck.Y * share + self._turn.X, neck.Z)
		end
		Figure.solve(root, angles, self.CFrames)
		self:_solve(dt)
	else
		self._late = (self._late or 0) + dt
	end
	if (self._seen or 1) > 0.5 then
		self._shade:Step(dt, self:Feet(), self.Own, self.Floor)
	else
		self._shade:Hide()
	end
	self:_live(dt)
	-- One face after the other is painted ahead, so that no swap waits.
	if not self._far and (self._painted or 0) < #QUICK and time > 0.4 + (self._painted or 0) * 0.2 then
		self._painted = (self._painted or 0) + 1
		local name = QUICK[self._painted]
		local live = self._mask ~= nil
		if (if live then self._template.rows else self._template.faces)[name] == nil then
			task.spawn(if live then Make.rows else Make.face, self._template, name, slices())
		end
	end
end

-- ─── Effects ─────────────────────────────────────────────────────────────────────────

--[[
	A piece is { start = function(kit) -> state, step = function(state, dt)?, stop = function(state)?, budget }. start may take
	its time; state.kit is the kit. What comes back can be turned up and down: one.kit.strength = 1.4.
]]
-- later = true: it is made in the background and begins when it is ready.
function Hero:Effect(piece: Any, later: boolean?): Any
	if type(piece) == "string" then
		piece = Make.piece(piece)
	end
	local kit = Kit.new(self, self._look.colours, piece.budget)
	local one: Any = { kit = kit, piece = piece, on = true }
	self._effects[one] = true
	function one.Stop(_, at_once: boolean?)
		if not one.on then
			return
		end
		one.on = false
		if one.state and piece.stop then
			piece.stop(one.state)
		end
		local last = if at_once then 0 else kit:Stop()
		if last > 0 and not self._gone then
			one.ends = 0.25
			one.fades = last
		else
			self._effects[one] = nil
			kit:Destroy()
		end
	end
	local function start()
		local state = piece.start(kit) or {}
		state.kit = kit
		one.state = state
		if not one.on or self._gone then
			kit:Destroy()
		end
	end
	if later then
		task.spawn(start)
	else
		start()
	end
	return one
end

function Hero:_live(dt: number)
	for one in self._effects do
		local kit = one.kit
		if one.state and one.piece.step and (one.on or one.ends > 0) then
			kit.time += dt
			if not one.on then
				one.ends -= dt
				kit.strength *= math.exp(-dt * 12)
			end
			one.piece.step(one.state, dt)
			kit:_flush()
		end
		if not one.on then
			one.fades -= dt
			if one.fades <= 0 then
				self._effects[one] = nil
				kit:Destroy()
			end
		end
	end
	if self._show then
		self._show:_step(dt)
	end
end

function Hero:Awaken(piece: Any?, options: Any?): Any
	if self._show then
		return self._show
	end
	local show = Awaken.new(
		self,
		if type(piece) == "table" then piece else Make.piece(piece or "awakening/starstorm"),
		options
	)
	self._show = show
	return show
end

function Hero:Destroy()
	self._gone = true
	for effect in table.clone(self._effects) do
		effect:Stop(true)
	end
	self.Model:Destroy()
	if self._show then
		self._show:_drop()
	end
	if self._template then
		Make.leave(self._template)
		self._template = nil
	end
	if self._mask then
		self._mask.surface:Destroy()
		Live.free(self._mask.image)
		self._mask = nil
	end
end

Hero.Make, Hero.Live = Make, Live

-- She in the hands of the flight: the same functions as its own flyer (Flyer).
function Hero.Flyer(options: Any): Any
	return Flyer.new(Hero, options)
end

-- She in place of a character of Roblox (Walker).
function Hero.Walker(options: Any): Any
	return Walker.new(Hero, options)
end

return Hero
