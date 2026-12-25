--!native
--[[
	Hero: the player's own character on the screen, made of numbers (packages/Wear). design/HERO.md has the whole plan.

		local hero = Hero.New({ look, parent?, detail? = "own" | "far" | "crowd", own?, stage?, now?, skip?, sheet? })
		                            detail: "own" 34,000 triangles, "far" (somebody else, near me) 5,000 with 0.75 MB of
		                            pictures, "crowd" the same 5,000 with 0.06 MB
		                            sheet: texels of the pictures of her clothes (1024 near, 512 on a phone, 256 far)
		                            skip: what the ray for her shade on the ground passes through (her invisible body)
		                            look: { colours, face, pieces = { "hair/spark", ... }, body, head }
		                            now = true: made at once, in this frame; else it appears when it is made (hero:Ready())
		hero:Place(cframe)          feet; she looks along -Z. Every frame, by whoever holds her
		hero:Size(k)                1 = as she is made, 0.25 = beside a kitten. At once and cheap: no other mesh, every frame if
		                            you like. She grows and shrinks around her feet, and with her what she wears, her shade and
		                            her effects. hero:Tall() -> studs now. All CFrames she gives are where she is seen
		hero:Pose(name, share?)     packages/Wear/Poses: stand walk run hop ready brace fly dive tuck fall carry open land cheer
		                            float power gather wave star sit; in the flight also clasp flare reach hug fist arrow stuck
		                            knock hide. It blends by itself and brings its own face. Also the name of a scene or a
		                            dance (packages/Wear/Acts): it plays, and ends by itself. "stand" "walk" "run" "fly" she
		                            does her own way: look.idle, look.go, look.fly
		hero:Face(name, seconds?)   a look of her own over that of the pose; nil gives it back
		hero:Feel(name)             something happened to her: "star" "gift" "bump" "launch" "love" "pet" ... (Wear.Mood.FEEL)
		hero:Glad(on)                          at home, beside a friend: her quiet face is a smile
		hero:Spirit("won" | "lost", seconds?)   how the last fight went: one sees it in her back and her face for a minute
		hero:Say(seconds)           she talks for so long
		hero.Still = true           her face as painted: no eye moves, no lid falls (for a picture)
		hero:LookAt(place?)         her eyes go there, then her head, as far as a neck goes, then her chest
		hero:Wind(way?)             how the air moves, studs a second: hair, scarf and wings stream with it
		hero:Step(dt)               everything that lives by itself
		hero.Floor = number?        how high the ground is, where one knows it: spares the ray for her shade
		hero.Shift = CFrame?        laid over her place, in her own space: an entrance that falls from the sky or spins. Her
		                            place, her feet and her shade stay where she is put
		hero.Holds                  is there something in her right hand? She uses it with Pose("use") and Feel("use")
		hero:Wrists() -> { hand, sleeve, trim?, skin, hair }?      0xRRGGBB, for her hands from near (Hero.Near)
		hero:Hands() -> hand, sleeve   their colours, Color3 (skin or glove), for whoever draws only her two hands
		hero.Friend                 is there a companion? hero:Beside() -> Vector3 is where it floats; Feel("love") makes it whirl
		hero.Laid = true            who places her in the air lays her down himself: her poses there do not tilt her
		hero:Do(name, how?)         her hands do something while the rest goes on: "pull3" "pour1" "wave" ... (Deed)
		hero:Rides(ride?, dt) -> place?   a film with a hero of its own: she rides this monster as in the game, before Step, instead
		                            of Pose and Place. ride = { critter, size = 0..3, speed, full = its fastest, turn?, vy?, air?,
		                            climbs?, glides?, swim? }: another size and she flies up or falls by herself. A place of
		                            nil: no map of that fur, do it yourself. ride nil = she gets off
		hero.Bond                   her Ride, while she sits on a monster (Walker, Rides)
		hero.More = { [joint] = Vector3 }?   degrees over those of the pose: she leans into a turn, her legs come after
		hero:Show(much)             1 = there, 0 = nothing of her to see; also after a change of clothes
		hero:Lend(on)               a film shows this player with a figure of its own: she is not seen, whatever Show says meanwhile
		hero:Awaken(id?) -> show    systems/hero: the second everybody waits for
		hero:Effect(piece) -> { Stop }       an aura, a trail, a footstep
		hero:As("far" | "crowd")    another hero comes near, or goes back into the crowd: the same clothes, drawn as one sees them
		                            from there
		hero:Look(look)             other clothes; the old ones stay on until the new ones are made
		hero:At(joint) -> CFrame    a joint now, in the world, in the axes of the body
		hero:Destroy()
		Hero.Flyer({ look, own?, critters?, ... }) -> flyer      stands in for the flyer of the flight (Flyer)
		Hero.Walker({ character, look, own? }) -> walker         in place of a character of Roblox (Walker)
		Hero.Flying() -> flyer?                                  the own one while she is in the air
		Hero.Worn          the effects she wears, in the game: aura, steps, trail, entrance, awakening (Worn)

	In place of the Doll of the flight: .Joints .Index .Parts .CFrames .Height .Foot .Model and hero:Solve(root, angles), which
	poses her with somebody else's angles; Step then only does hair, wings and face.

	Her pictures glow by themselves (Live), or the engine would light them a second time: she looks as painted by day, and
	half as bright at night. Without memory for that she is lit plastic, nearly in full colour.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage.Packages
local Glow = require(Packages.Craft.Glow)
local Wear = require(Packages.Wear)
local Alive = require(script.Alive)
local Awaken = require(script.Awaken)
local Deed = require(script.Deed)
local Flyer = require(script.Flyer)
local Fur = require(script.Fur)
local Hands = require(script.Hands)
local Kit = require(script.Kit)
local Live = require(script.Live)
local Make = require(script.Make)
local Ride = require(script.Ride)
local Rope = require(script.Rope)
local Shade = require(script.Shade)
local Slices = require(script.Slices)
local Avatar = require(script.Avatar)
local Walker = require(script.Walker)
local Worn = require(script.Worn)

local Figure, Poses, Sway = Wear.Figure, Wear.Poses, Wear.Sway

type Any = any

local Hero = {}
Hero.__index = Hero

local NECK = Figure.INDEX.neck
local HEAD = CFrame.new(Figure.M.head - Figure.JOINTS[NECK].at)
local exp, clamp, deg = math.exp, math.clamp, math.deg

function Hero.New(options: Any): Any
	local model = Instance.new("Model")
	model.Name = "Hero"
	local self: Any = setmetatable({
		Model = model,
		Foot = Figure.FOOT,
		Height = Figure.HEIGHT,
		Joints = Figure.JOINTS,
		Index = Figure.INDEX,
		CFrames = Figure.rest(), -- where her joints are seen
		_joints = Figure.rest(), -- the same as if she were of size 1: everything here reckons with these
		_k = 1,
		_about = Vector3.zero, -- what stays where it is when she shrinks: her feet
		Parts = {},
		Stage = options.stage,
		Own = options.own == true,
		Lift = 0, -- 0..1: the hair rises
		Detail = options.detail or "own",
		_far = options.detail == "far" or options.detail == "crowd",
		_side = options.sheet
			or (if options.detail == "far" or options.detail == "crowd" then 256 else Live.side()),
		_place = CFrame.new(),
		_mover = Poses.new("stand"),
		_cframes = {},
		_groups = {},
		_bones = {},
		_now = {}, -- what moves the skin of each joint
		_effects = {},
		_lives = {},
		_glows = {},
		_wind = Vector3.zero,
		_turn = Vector2.zero,
		_turning = Vector2.zero,
		_chest = 0,
		_care = 1,
		_burn = 1,
		_time = 0,
		_serial = 0,
	}, Hero)
	model.Parent = options.parent or Workspace
	self._alive = Alive.new(self)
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
	self._mover.Hold, self.Holds = template.holds, template.holds == true
	self.Friend = template.friend == true
	self._facePart = nil
	self._alive:Fresh()
	self._glows = {}
	for i, group in template.groups do
		local part = template.parts[i]:Clone()
		local bones = {}
		for n, id in group.bones do
			local at = group.at[n]
			bones[n] = {
				bone = part:FindFirstChild("b" .. id),
				id = id,
				rest = Vector3.zero, -- where it lies in the part at size 1
				at = at,
			}
		end
		for _, one in bones do
			one.rest = if one.bone then one.bone.CFrame.Position else one.rest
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
	if self._k ~= 1 then
		self:_resize()
	end
	self:_light()
	if self._facePart and not face then
		Make.bare(self._facePart, Make.face(template, "neutral", function() end))
	end
	for _, one in self._lives do
		one:Stop()
	end
	self._lives, self._livesAt = {}, 0
	self._alive:Step(0)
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
	local base = self._base
	if template.key == "crowdLive" and base ~= template then
		Make.hold(template)
		self._base = template
		if base then
			Make.leave(base)
		end
	end
	if before then
		Make.leave(before)
	end
end

-- Her parts and their bones as large as she is now.
function Hero:_resize()
	local k = self._k
	for i, part in self.Parts do
		part.Size = self._template.parts[i].Size * k
		for _, one in self._bones[i] do
			one.bone.CFrame = one.bone.CFrame.Rotation + one.rest * k
		end
	end
end

function Hero:Size(k: number)
	k = clamp(k, 0.05, 8)
	if k == self._k then
		return
	end
	self._k = k
	if self._template then
		self:_resize()
		self:_solve(0)
	end
	for one in self._effects do
		one.kit:_scale()
	end
end

-- A monster beside her on the ground: how far its fur is from the middle of her, wherever it is nearest between her hands and her
-- forehead, and where; nil: nobody measured it (Fur.side).
function Hero:Side(critter: Any): (number?, Vector3?)
	local from = self:Feet() * Vector3.new(0, 3.5 * self._k, 0)
	local spot, _, gap = Fur.side(critter, from)
	if not spot then
		return nil, nil
	end
	return math.max(0, gap), spot
end

-- Somebody pushes her so many studs back from where she stands, for as long as it is said (two noses: Fond). -> as far as she is now
function Hero:Back(studs: number?): number
	self._mover.Back = studs or self._mover.Back
	return self._mover._back
end

function Hero:Tall(): number
	return Figure.HEIGHT * self._k
end

-- A place of the world as somebody of size 1 on the same feet would see it.
function Hero:_unit(place: Vector3): Vector3
	return self._about + (place - self._about) / self._k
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
	local shape = Make.shape(look)
	local detail = self.Detail
	if self._template and self._shape == shape and self._made == detail then
		return -- only her effects or her way of moving are others: she has all of it on already
	end
	-- true: she has it on; false: she wants another one by now.
	local function sew(rest: () -> (), options: Any): boolean
		local template = Make.get(look, rest, options)
		Make.hold(template)
		local face = self._mask
		if not face or face.side ~= template.side then
			face = mask(template)
		end
		if serial == self._serial and not self._gone then
			self._shape, self._made = shape, detail
			self:_wear(template, face)
			return true
		end
		if face and face ~= self._mask then -- another look was faster
			Live.free(face.image)
		end
		Make.leave(template)
		return false
	end
	local function make()
		local fine = { far = self._far, side = self._side, live = true, crowd = detail == "crowd" }
		-- Not there yet at all: her light version is made ten times as fast (0.25 s of work), and she wears it until the fine one is done.
		-- Without it whoever plays was missing for the first fourteen seconds.
		if self._template or now or self._far then
			sew(if now then Slices.none else Slices.new(), fine)
		elseif sew(Slices.first(), { far = true, side = 256, live = true }) then
			sew(Slices.new(), fine)
		end
	end
	if now then
		make()
	else
		task.spawn(make)
	end
end

-- For a hero of somebody else: "far" has painted clothes, "crowd" only its colours. What she wore in the crowd she keeps, so
-- that she is back in it at once. The other one is made in slices; until then she stays as she is.
function Hero:As(detail: string)
	if detail == self.Detail then
		return
	end
	self.Detail = detail
	if self._look then
		self:Look(self._look)
	end
end

-- As Make asks for it.
function Hero:Far(): any
	return if self.Detail == "crowd" then "crowd" else self._far
end

function Hero:Ready(): boolean
	return self._template ~= nil
end

-- ─── What others say ─────────────────────────────────────────────────────────────────

local SPIRIT = { won = 1, lost = -1 }

-- She has her own way to stand, to go and to fly (look.idle, look.go, look.fly: packages/Wear/Styles).
local GO = {}
for _, way in Poses.Styles.OF.go do
	GO[way.id] = way
end

-- Her arms, back and head do this while her legs go on; nil = nothing more of it. how as in Deed.
function Hero:Do(name: string?, how: Any?): boolean
	local deed = self._deed
	if not name then
		if deed then
			deed:Stop()
		end
		return true
	end
	if not deed then
		deed = Deed.new(Rope.new(self.Model))
		self._deed = deed
	end
	return deed:Do(name, how)
end

-- Where a kitten in her arms has its feet (hero:Do("hold..", { critter })): put it there every frame. nil = she holds none.
function Hero:Cradle(): CFrame?
	return self._deed and self._deed.Cradle
end

-- She rides as in the game (Ride), for whoever makes a film with a hero of their own.
function Hero:Rides(ride: Any?, dt: number): CFrame?
	local place, name = nil, nil
	if ride then
		place, name = Ride.carry(self, ride, dt, true)
	end
	if not place then
		if self.Bond then
			self.Bond, self.Shift = nil, nil
			self:Wind(nil)
		end
		return nil
	end
	self._mover.Lean = Vector2.zero -- her back says it
	self:Pose(name)
	self:Place(place)
	return place
end

-- The hand in which a rope of somebody else ends while she hauls (hero:Do("haul", { at })), in the world.
function Hero:Grip(): Vector3?
	return self._deed and self._deed.Grip
end

-- The same as numbers, with her skin and the other colour of her sleeve: { hand, sleeve, trim?, skin }, for Hero.Near.
function Hero:Wrists(): Any
	return self._template and self._template.hands
end

-- The colours of her hand (skin or glove) and of her sleeve, for whoever shows only her hands; nil until she is made.
function Hero:Hands(): (Color3?, Color3?)
	local hands = self._template and self._template.hands
	if not hands then
		return nil, nil
	end
	local function colour(value: number): Color3
		return Color3.fromRGB(value // 65536, value // 256 % 256, value % 256)
	end
	return colour(hands.hand), colour(hands.sleeve)
end

-- What her hands do besides, or nil.
function Hero:Deeds(): string?
	return self._deed and self._deed.Now
end

function Hero:Pose(name: string, share: number?)
	self._own = true
	self.Doing = name
	local look = self._look or {}
	if name == "walk" or name == "run" then
		local way = GO[look.go]
		name = way and way[name] or name
	elseif name == "stand" or name == "fly" then
		local own = if name == "stand" then look.idle else look.fly
		name = if own and Poses.ROWS[own] then own else name
	end
	self._mover:Set(name, share)
end

function Hero:Face(name: string?, seconds: number?)
	self._look_ = name
	self._lookEnds = if name and seconds then self._time + seconds else nil
end

function Hero:Feel(name: string)
	self._alive.mood:Feel(name)
end

function Hero:Glad(on: boolean)
	self._glad = on
end

-- For so long she thinks of how it went: "won" (chest out, chin up) or "lost" (a round back, a pout). nil = no longer.
function Hero:Spirit(name: string?, seconds: number?)
	self._spirit = if name and SPIRIT[name] then name else nil
	self._spirits = seconds or 60
end

-- busy: her whole body has something else to say (she cheers, a pop throws her, she lies on a kitten).
function Hero:_spirited(dt: number, angles: Any, busy: boolean)
	local name = self._spirit
	if name then
		self._spirits -= dt
		if self._spirits <= 0 then
			self._spirit = nil
		end
	end
	local want = if name and not busy then SPIRIT[name] else 0
	local now = self._pride or 0
	now += (want - now) * (1 - math.exp(-dt * (if busy then 6 else 1.6)))
	self._pride = if math.abs(now) < 0.01 and want == 0 then nil else now
	self._bears = Wear.Mood.Bear(angles, now, self._time, self._mover.wings)
end

function Hero:Say(seconds: number)
	self._alive.mood:Say(seconds)
end

-- Where her eyes go, for whoever drives them (Alive); nil gives them back.
function Hero:_gaze(x: number?, y: number?)
	self.gazeX, self.gazeY = x, y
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

-- Somebody else shows this player (a film with a figure of its own): nothing of her is seen, whoever says Show meanwhile (an entrance that
-- ends, the walker): what they said last counts again when she is back.
function Hero:Lend(on: boolean)
	if on ~= (self._lent == true) then
		self._lent = on
		self:Show(self._shows or 1)
	end
end

function Hero:Show(much: number)
	self._shows = clamp(much, 0, 1)
	self._seen = if self._lent then 0 else self._shows
	for _, part in self.Parts do
		part.LocalTransparencyModifier = 1 - self._seen
	end
	self:_lively()
end

-- What lives on her clothes and in her hair (Wear: live), as long as somebody may see it.
local NEAR = 45
function Hero:_lively()
	local template = self._template
	if not template or #template.lives == 0 then
		return
	end
	local seen = (self._seen or 1) > 0.5
	if seen and not self.Own then
		local camera = Workspace.CurrentCamera
		seen = camera ~= nil and (camera.CFrame.Position - self._place.Position).Magnitude < NEAR
	end
	if seen and #self._lives == 0 then
		for _, live in template.lives do
			table.insert(self._lives, self:Effect(live, true))
		end
	elseif not seen and #self._lives > 0 then
		for _, one in self._lives do
			one:Stop(true)
		end
		self._lives = {}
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

-- Where her companion floats, over her left shoulder (Systems/Hero/Held: FRIEND).
function Hero:Beside(): Vector3
	return self:Feet() * (Vector3.new(-2.12, 4.7, -0.28) * self._k)
end

function Hero:Head(): CFrame
	return self.CFrames[NECK] * (if self._k == 1 then HEAD else CFrame.new(HEAD.Position * self._k))
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Hero:_solve(dt: number)
	local sway = self._sway
	if not sway then
		return
	end
	local out, mood = self._joints, self._alive.mood
	local k, about = self._k, self._about
	for i, frame in out do
		self.CFrames[i] = if k == 1 then frame else frame.Rotation + about + (frame.Position - about) * k
	end
	local warps, now = sway.warps, self._now
	for i = 1, #Figure.JOINTS do
		now[i] = Figure.warp(out, CFrame.identity, i)
	end
	sway:Step(dt, out, {
		joints = now,
		half = self.Half,
		wings = if self._pride then self._bears else self._mover.wings,
		hands = if self._deed then self._deed:Hands(self._mover.hands) else self._mover.hands,
		wind = self._wind,
		lift = self.Lift,
		event = mood.event,
		since = if mood.event then mood.time - mood.felt else nil,
	})
	-- Skin, ink and gold lie on the same bones: how one has moved as her head (or her waist) sees it is reckoned once for all of them.
	local moves = {}
	for i, group in self._groups do
		local home = now[Figure.INDEX[group.home]]
		local frame = home + home:VectorToWorldSpace(group.centre)
		self._cframes[i] = if k == 1 then frame else frame.Rotation + about + (frame.Position - about) * k
		local own = moves[group.home]
		if not own then
			own = { back = home:Inverse(), of = {} }
			moves[group.home] = own
		end
		local back, of = own.back, own.of
		for _, one in self._bones[i] do
			local id, at = one.id, one.at
			local move = of[id]
			if not move then
				move = back * (now[id] or warps[id])
				of[id] = move
			end
			-- = CFrame.new(-at) * move * CFrame.new(at)
			local shift = move:VectorToWorldSpace(at) - at
			one.bone.Transform = move
				+ (if k == 1 then shift else (move.Position + shift) * k - move.Position)
		end
	end
	Workspace:BulkMoveTo(self.Parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

-- What stands around her; a trail and a footstep stay where they are.
local ROUND = { aura = true, awakening = true }

-- Between two steps she goes along with what carries her, as she is: by = how that has moved since her last step.
function Hero:Along(by: CFrame)
	local frames = self._along
	if not frames then
		frames = {}
		self._along = frames
	end
	for i, frame in self._cframes do
		frames[i] = by * frame
	end
	if #frames > 0 then
		Workspace:BulkMoveTo(self.Parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for one in self._effects do
		if ROUND[one.piece.slot] then
			one.kit:Along(by)
		end
	end
end

-- Somebody else's angles (the flight's Flyer): as Doll:Solve.
function Hero:Solve(root: CFrame, angles: { [string]: Vector3 })
	self._own = false
	self._about = (root * CFrame.new(0, -Figure.FOOT, 0)).Position
	Figure.solve(root, angles, self._joints)
	if self._stepped ~= self._time then
		self:_solve(self._late or 0)
		self._stepped, self._late = self._time, 0
	end
end

-- What she looks at: her eyes are there at once, the head comes after them, the chest helps when it is far to the side.
function Hero:_glance(dt: number, root: CFrame, angles: any)
	local want, there = Vector2.zero, false
	if self._at then
		local seen = Figure.waist(root, angles):PointToObjectSpace(self:_unit(self._at))
			- (Figure.M.head - Vector3.new(0, 2.1, 0))
		local flat = math.sqrt(seen.X * seen.X + seen.Z * seen.Z)
		if seen.Z < 0.4 * flat then
			there = true
			want = Vector2.new(
				clamp(deg(math.atan2(-seen.X, -seen.Z)), -84, 84),
				clamp(deg(math.atan2(seen.Y, flat)), -30, 38)
			)
		end
	end
	if dt > 0 and self._alive then
		if there then
			local rest = want - self._turn - Vector2.new(self._chest, 0)
			self:_gaze(clamp(rest.X / 34, -1, 1), clamp(rest.Y / 26, -1, 1))
		else
			self:_gaze(nil)
			local own = self._alive.mood.out.head -- a glance of her own
			want = Vector2.new(own[1], own[2])
		end
	end
	-- A head has weight: it starts late, and settles.
	local spring = 1 + 2 * 0.72 * 11 * dt + 121 * dt * dt
	local goal = Vector2.new(clamp(want.X * 0.8, -58, 58), clamp(want.Y, -26, 34))
	self._turning = (self._turning + (goal - self._turn) * (121 * dt)) / spring
	self._turn += self._turning * dt
	self._chest += ((if there then clamp(want.X * 0.24, -20, 20) else 0) - self._chest) * (1 - exp(-dt * 4))
	self._care += ((if there then 0.35 else 1) - self._care) * (1 - exp(-dt * 7))
	local turn, care = self._turn, self._care
	if turn.Magnitude > 0.05 or care < 0.99 then
		local neck, waist = angles.neck, angles.waist
		angles.neck = Vector3.new(neck.X * care + turn.Y, neck.Y * care + turn.X, neck.Z)
		angles.waist = waist + Vector3.new(0, self._chest, 0)
	end
end

function Hero:Step(dt: number)
	self._time += dt
	local time = self._time
	if not self._template then
		return
	end
	self._alive:Step(dt)
	if self._strength ~= Live.strength() then
		self:_light()
	end
	if self._own ~= false then
		local mover = self._mover
		mover:Step(dt)
		local root = mover:Root(
			if self.Shift then self._place * self.Shift else self._place,
			self.Laid and not self.Bond
		)
		local angles = mover.angles
		if self.More then
			angles = table.clone(angles)
			for name, more in self.More do
				angles[name] = (angles[name] or Vector3.zero) + more
			end
		end
		self._about = self._place.Position
		local bond, deed = self.Bond, self._deed
		if deed and not deed.one then
			deed = nil
		end
		local spirit = self._spirit ~= nil or self._pride ~= nil
		if (bond or deed or spirit) and not self.More then
			angles = table.clone(angles)
		end
		if bond then
			bond.Free = deed and deed.Free
			bond:More(angles)
		end
		if spirit then
			local row = bond and bond.row
			local busy = deed ~= nil or self:_lies() or not Wear.Mood.Quiet(mover.face)
			self:_spirited(dt, angles, busy or row and (row.lay == true or bond.Flying ~= nil) or false)
		end
		if deed then
			deed:Step(dt, self._place, self._k, bond)
			deed:More(angles)
		end
		self:_glance(dt, root, angles)
		Figure.solve(root, angles, self._joints)
		if bond then
			bond:Solve(self._joints, self._about, dt)
		end
		if deed then
			deed:Solve(self._joints, self._about, dt)
		end
		self:_solve(dt)
	else
		self._late = (self._late or 0) + dt
	end
	if (self._seen or 1) > 0.5 then
		self._shade:Step(dt, self:Feet(), self.Own, self.Floor, self._k)
	else
		self._shade:Hide()
	end
	if time > (self._livesAt or 0) then
		self._livesAt = time + 0.5
		self:_lively()
	end
	self:_live(dt)
end

-- ─── Effects ─────────────────────────────────────────────────────────────────────────

--[[
	A piece is { start = function(kit) -> state, step = function(state, dt)?, stop = function(state)?, budget }. start may take
	its time; state.kit is the kit. What comes back can be turned up and down: one.kit.strength = 1.4.
]]
-- later = true: it is made in the background and begins when it is ready. as: whom it takes for her (Paws), nil = herself.
function Hero:Effect(piece: Any, later: boolean?, as: Any?): Any
	if type(piece) == "string" then
		piece = Make.piece(piece)
	end
	local kit = Kit.new(as or self, self._look.colours, piece.budget)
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
		kit:_scale()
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

-- Who lies on the ground has no fire standing over her: her aura burns low until she is up again. (In the flight she lies in
-- the air, and there the place itself lies.) Not lower: at 0.04 an aura takes itself for turned off and is gone.
local EMBERS = 0.06
function Hero:_lies(): boolean
	local waist = self.CFrames[Figure.INDEX.waist]
	return waist ~= nil and self._place.UpVector.Y > 0.7 and waist.UpVector.Y < 0.45
end

function Hero:_live(dt: number)
	self._burn += ((if self:_lies() then EMBERS else 1) - self._burn) * (1 - math.exp(-dt * 5))
	for one in self._effects do
		local kit = one.kit
		if one.state and one.piece.step and (one.on or one.ends > 0) then
			kit.time += dt
			if not one.on then
				one.ends -= dt
				kit.strength *= math.exp(-dt * 12)
			end
			local whole = kit.strength
			if one.piece.slot == "aura" and not self._show then
				kit.strength = whole * self._burn
			end
			one.piece.step(one.state, dt)
			kit.strength = whole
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
	if self._base then
		Make.leave(self._base)
		self._base = nil
	end
	if self._mask then
		self._mask.surface:Destroy()
		Live.free(self._mask.image)
		self._mask = nil
	end
end

Hero.Make, Hero.Live, Hero.Worn = Make, Live, Worn

-- The own hero while she flies, or nil.
function Hero.Flying(): Any
	return Flyer.Mine
end

-- She in the hands of the flight: the same functions as its own flyer (Flyer).
function Hero.Flyer(options: Any): Any
	return Flyer.new(Hero, options)
end

-- She in place of a character of Roblox (Walker).
function Hero.Walker(options: Any): Any
	return Walker.new(Hero, options)
end
Hero.Near = Hands -- her two hands seen from near, for a picture in which one looks down at them
Hero.Avatar = Avatar -- a character of Roblox before its walker is there

return Hero
