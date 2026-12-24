--[[
	Room: the place behind the screen. A round stage in the sky of the world of the day, on it Gulp, a wardrobe that eats what
	one takes off, and on Gulp's tongue the hero, alive. It is far from the ranch and exists only while the studio is open.

		local room = Room.new(ctx, dress)      dress = Look.dress(look)
		room:Step(dt)                          every frame
		room:Dress(dress)                      other clothes; the effects follow
		room:View(name)                        head face eyes chest legs feet back whole: the camera flies there
		room:Share(x)                          where on the screen she stands, 0..1 from the left
		room:Turn(pixels)  room:Free()         a finger turns her; let go, she spins out
		room:Pose(name?, face?, seconds?)      then back to standing; a scene (Wear.Poses.ACTS) takes as long as it takes
		room:Try(row)                          she has it on now and looks at it: another scene for every place on her
		room:Way(row)                          shows a way to stand, go, fly or dance
		room:Moment(row)                       a rare one: the light goes, a beam falls on her, and everybody holds their breath
		room:Poke(point) -> what?              a finger on the screen: "friend" (it whirls) "hand" (what she holds: she uses it) "head" "belly" "feet" of
		                                       her, "gulp", or nil for nothing
		room:Aim(place) -> Vector2             where a place of the room is on the screen; "her" and "mouth" are known
		room:Bite()  room:Spit()  room:Love()  what Gulp does: snaps, throws out, is charmed
		room:Effect(path?)                     shows one effect, whatever she wears
		room:Direct(director?)                 a Film or a Shoot says where she stands and what the camera sees; nil: the room again.
		                                       director:Step(dt), then .place .floor .eye (in the space of the stage) and .lens
		room.Home                              the middle of the stage; Gulp looks along +z
		room.Hero  room.Head                   the hero; a point over Gulp for words
		room:Destroy()
		Room.ready(ctx) -> boolean             are Gulp, the stage and the parcel made? Asked once, they begin to be
		Room.open(ctx, dress, tailor?)         the same for a screen: hides the HUD, steps, and ends with the scope it is made in
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Live = require(ReplicatedStorage.Packages.Live)
local Rows = require(shared.Rows)

local Wear = require(ReplicatedStorage.Packages.Wear)

local Booth = require(script.Parent.Booth)
local Gulp = require(script.Parent.Gulp)
local Portrait = require(script.Parent.Portrait)

local HOME = CFrame.new(-5200, 900, 5200)
local STAND = CFrame.new(0, 0.58, 4.6) -- on the tongue
local AWAY = CFrame.new(0, -5000, 0) -- until the tongue is there
local IN = CFrame.new(0, 0.28, 0.6) -- the shop of a tailor around her
local BESIDE = CFrame.new(-3.5, 0.3, 2.2) * CFrame.Angles(0, math.rad(52), 0) -- and he, turned to her
local LENS = 34
local TAN = math.tan(math.rad(LENS / 2))

-- at = how high it looks, far = studs away, yaw = from where, up = how much from above. The camera never goes behind her, there
-- is Gulp: she shows her back herself, turn = degrees.
local VIEWS = {
	whole = { at = 2.85, far = 13.6, yaw = 0, up = 4, turn = 0 },
	both = { at = 5.35, far = 21.6, yaw = 0, up = 2, turn = 0 }, -- and Gulp from its feet to its eyes
	head = { at = 3.65, far = 10.4, yaw = 7, up = 3, turn = 0 },
	face = { at = 3.77, far = 8.8, yaw = 5, up = 1, turn = 0 },
	eyes = { at = 3.8, far = 6.8, yaw = 0, up = 0, turn = 0 },
	chest = { at = 2.95, far = 11.2, yaw = 6, up = 4, turn = 0 },
	legs = { at = 1.7, far = 9.6, yaw = 9, up = 5, turn = 0 },
	feet = { at = 1.1, far = 8, yaw = 14, up = 10, turn = 0 },
	-- Whole between the bubble and the card, and between the round buttons and the board: the widest wings too.
	back = { at = 1.75, far = 25, yaw = 0, up = 4, turn = 163, side = -1 },
	behind = { at = 2.9, far = 14.5, yaw = 0, up = 5, turn = 155 }, -- the same where nothing lies over her: a parcel
	-- She makes room for what is beside her: a thing in her right hand, a companion over her left shoulder.
	hand = { at = 3.3, far = 15, yaw = 0, up = 3, turn = 0, side = -1.65 },
	friend = { at = 3.95, far = 14.5, yaw = 0, up = 2, turn = 0, side = 0.15 },
}

local FRONT = CFrame.Angles(0, math.pi, 0) -- a hero looks along -z

-- In Gulp's place, where there is no Gulp.
local NOBODY: any = {}
for _, name in { "Bite", "Spit", "Love", "Step", "Destroy" } do
	NOBODY[name] = function() end
end

local Room = {}
Room.__index = Room

local exp, rad, sin = math.exp, math.rad, math.sin

-- tailor = a row of shared/Tailors: she stands in his shop, he beside her, and Gulp is at home.
function Room.new(ctx: any, dress: any, tailor: any?): any
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero)
	local folder = Instance.new("Folder")
	folder.Name = "HeroStudio"
	folder.Parent = workspace
	local self: any = setmetatable({
		ctx = ctx,
		folder = folder,
		Home = HOME,
		time = 0,
		yaw = 0,
		spin = 0,
		share = 0.21,
		view = VIEWS.whole,
		eye = { at = 3.05, far = 26, yaw = -24, up = 10, side = 0, share = 0.36 },
		effects = {},
	}, Room)
	if tailor then
		self.booth = Booth.new(ctx, HOME * IN, folder, tailor, { stand = BESIDE })
	end
	self.gulp = if tailor then NOBODY else Gulp.new(ctx, HOME, folder)
	self.alone, self.down = false, 0
	-- A soft lamp from the front left, so that no face lies in the shade whatever the sky does.
	local lamp = Instance.new("Attachment")
	lamp.Name = "StudioLamp"
	lamp.WorldPosition = (HOME * CFrame.new(-6, 9, 17)).Position
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color = 32, 0.9, Color3.fromRGB(255, 240, 214)
	light.Parent = lamp
	lamp.Parent = workspace.Terrain
	self.lamp = lamp
	self.Head = Instance.new("Attachment")
	self.Head.Name = "GulpHead"
	self.Head.WorldPosition = (HOME * CFrame.new(2, 11, -2)).Position
	self.Head.Parent = workspace.Terrain

	self.Hero = Hero.New({ look = dress, parent = folder, own = true, stage = ctx.Stage })
	self.Hero.Floor = HOME.Position.Y + STAND.Y
	self:_effects(dress)
	self:Step(0)
	self.camera = ctx.Stage.Camera:Take({
		name = "HeroStudio",
		priority = 14,
		blend = 0,
		step = function(dt)
			return self:_film(dt)
		end,
	})
	return self
end

-- ─── The hero ────────────────────────────────────────────────────────────────────────

function Room:Dress(dress: any)
	self.Hero:Look(dress)
	self:_effects(dress)
	-- She stands in here as she stands everywhere.
	if self.idle ~= dress.idle then
		self.idle = dress.idle
		if not self.poseEnds and not self.director then
			self.Hero:Pose(self.idle or "stand")
		end
	end
end

-- A look made ahead in the background; dressed in it later, she changes at once.
function Room:Warm(dress: any)
	local hero = self.Hero
	hero.Make.warm(dress, hero._far, hero._side)
end
function Room:Warmed(dress: any): boolean
	return self.Hero.Make.ready(dress, self.Hero._far)
end

local STAYS = { "aura" } -- what is there while she stands; the others are shown when they are chosen
function Room:_effects(dress: any)
	for _, slot in STAYS do
		local path = dress.effects[slot]
		local now = self.effects[slot]
		if not now or now.path ~= path then
			if now then
				now.effect:Stop()
				self.effects[slot] = nil
			end
			if path then
				self.effects[slot] = { path = path, effect = self.Hero:Effect(path, true) }
			end
		elseif now.colours ~= dress.colours then
			now.effect:Stop()
			self.effects[slot] = { path = path, effect = self.Hero:Effect(path, true) }
		end
		if self.effects[slot] then
			self.effects[slot].colours = dress.colours
		end
	end
end

function Room:Effect(path: string?)
	if self.shown then
		self.shown:Stop()
		self.shown = nil
	end
	local row = path and Rows.ById[path]
	if not row then
		return
	end
	if row.slot == "awakening" then
		self.awake = self.Hero:Awaken(path)
	elseif row.slot ~= "aura" then
		self.shown = self.Hero:Effect(path, true)
		self.shownEnds = self.time + 4
	end
end

function Room:Pose(name: string?, face: string?, seconds: number?)
	local long = seconds or name and Wear.Poses.seconds(name) or 2
	self.Hero:Pose(name or self.idle or "stand")
	self.Hero:Face(face, if long == math.huge then nil else long)
	self.poseEnds = if name then self.time + long else nil
	self.next = nil
end

-- What she does with a new piece. What has no line here makes her cheer.
local TRY = {
	top = "trytop",
	neck = "trytop",
	gloves = "trytop",
	bottom = "trylegs",
	shoes = "tryfeet",
	hat = "tryhead",
	ears = "tryhead",
	horns = "tryhead",
	halo = "tryhead",
	glasses = "tryhead",
	mask = "tryhead",
	hair = "tryhair",
	wings = "tryback",
	tail = "tryback",
	cape = "tryback",
	pack = "tryback",
	fabric = "twirl",
	hand = "tryhand",
	friend = "tryfriend",
}
local LOOKS =
	{ eyes = "sparkle", pupils = "sparkle", brows = "smug", mouth = "laugh", marks = "wink", makeup = "love" }
function Room:Try(row: any)
	local look = LOOKS[row.slot]
	if look then
		self:Pose("cheer", look, 1.1)
	else
		self:Pose(TRY[row.slot] or "cheer")
	end
end

function Room:Way(row: any)
	if row.slot == "go" then
		-- First as if she had time, then as if she had none.
		self:Pose("walk", nil, 2)
		self.next = { "run", 3.4 }
	elseif row.slot == "fly" then
		self:Pose("ready", nil, 0.3)
		self.next = { "fly", 5 }
	elseif row.slot == "idle" then
		self:Pose("stand", nil, 1)
	elseif row.slot == "dance" then
		self:Pose(row.id, nil, 16)
	else
		self:Pose(row.id, nil, 4)
	end
end

-- ─── A rare one ──────────────────────────────────────────────────────────────────────

local NIGHT = { exposure = -0.9, colour = -0.12, vignette = 0.4 }
function Room:Moment(row: any)
	self:_dawn()
	local stage = self.ctx.Stage
	local much = row.tier >= 5
	-- A cone of light behind her, wide and pale, with a bright one in it: she stands before it and stays to be seen.
	local lamp = Instance.new("Part")
	lamp.Name = "Beam"
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow =
		true, false, false, false, false
	lamp.Transparency, lamp.Size = 1, Vector3.one
	lamp.CFrame = HOME * STAND * CFrame.new(0, 12, -1.6)
	local light = Instance.new("SpotLight")
	light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Bottom, 46, 22, 0
	light.Color = Color3.fromRGB(255, 236, 196)
	light.Parent = lamp
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, 1, 0), Vector3.new(0, -12, 0)
	top.Parent, bottom.Parent = lamp, lamp
	local cones = {}
	for i, wide in { 9, 5.4 } do
		local cone = Instance.new("Beam")
		cone.Attachment0, cone.Attachment1 = top, bottom
		cone.Width0, cone.Width1 = wide * 0.3, wide
		cone.FaceCamera, cone.Segments = true, 1
		cone.Color = ColorSequence.new(Color3.fromRGB(255, 246, 190), Color3.fromRGB(255, 214, 120))
		cone.LightEmission, cone.LightInfluence, cone.Brightness = 0.8, 0, 0
		cone.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.8, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		cone.Parent = lamp
		cones[i] = cone
	end
	lamp.Parent = self.folder
	self.moment = {
		time = 0,
		beam = lamp,
		cones = cones,
		lamp = light,
		light = stage.Light:Push("hero_moment", NIGHT, 0.2),
		much = much,
		row = row,
	}
	stage.Sound:Play("ready")
	self:Pose("ready", "surprised", 0.7)
end

function Room:_dawn()
	local moment = self.moment
	if moment then
		self.moment = nil
		moment.beam:Destroy()
		moment.light:Release(0.5)
	end
end

function Room:_moment(dt: number)
	local moment = self.moment
	if not moment then
		return
	end
	local before = moment.time
	moment.time += dt
	local time = moment.time
	local on = math.clamp(time / 0.25, 0, 1) * math.clamp((2.7 - time) / 0.6, 0, 1)
	for _, cone in moment.cones do
		cone.Brightness = on * (0.95 + 0.05 * sin(time * 9))
	end
	moment.lamp.Brightness = 3 * on
	if before < 0.6 and time >= 0.6 then
		local stage, middle = self.ctx.Stage, self.Hero:Middle().Position
		stage.Fx:Burst(if moment.much then "legendary" else "rare", middle, { size = 1 })
		stage.Sound:Play(if moment.much then "legendary" else "rare")
		stage.Camera:Shake(if moment.much then 0.35 else 0.2)
		stage.Buzz("heavy")
		self:Love()
		self:Pose("victory")
	elseif time > 2.8 then
		self:_dawn()
	end
end

-- ─── A finger ────────────────────────────────────────────────────────────────────────

function Room:Aim(place: any): Vector2
	local camera = workspace.CurrentCamera
	local at = if place == "her"
		then self.Hero:Middle().Position
		elseif place == "mouth" then (HOME * CFrame.new(0, 7.4, -1)).Position
		else place
	if not camera then
		return Vector2.zero
	end
	local point = camera:WorldToViewportPoint(at)
	return Vector2.new(point.X, point.Y)
end

-- What she does when somebody tickles her, one after the other; whoever goes on for long makes her laugh out loud.
local POKED = {
	head = { { "stand", "love" }, { "shrug" }, { "stand", "wink" } },
	belly = { { "giggle" }, { "startled" }, { "giggle" } },
	feet = { { "tryfeet" }, { "hop", "surprised", 0.5 }, { "startled" } },
}
function Room:Poke(point: Vector2): string?
	local hero = self.Hero
	local head, feet = self:Aim(hero:Head().Position), self:Aim(hero:Feet().Position)
	local tall = math.max(20, feet.Y - head.Y)
	if hero.Friend and (point - self:Aim(hero:Beside())).Magnitude < tall * 0.17 then
		self:Pose("tryfriend")
		hero:Feel("love")
		return "friend"
	end
	if hero.Holds then
		-- Beside her, from her fist up: a finger's breadth to both sides.
		local fist = hero:At("rightwrist").Position
		local low, high = self:Aim(fist - Vector3.new(0, 0.4, 0)), self:Aim(fist + Vector3.new(0, 1.7, 0))
		local way = high - low
		local share = math.clamp((point - low):Dot(way) / math.max(1, way:Dot(way)), 0, 1)
		if (point - low - way * share).Magnitude < tall * 0.17 then
			self:Pose("use")
			hero:Feel("use")
			return "hand"
		end
	end
	if math.abs(point.X - head.X) > tall * 0.42 or point.Y > feet.Y + tall * 0.12 then
		return nil
	elseif point.Y < head.Y - tall * 0.42 then
		return if math.abs(point.X - head.X) < tall * 0.6 then "gulp" else nil
	end
	local where = if point.Y < head.Y + tall * 0.22
		then "head"
		elseif point.Y < feet.Y - tall * 0.3 then "belly"
		else "feet"
	self.pokes = if self.time - (self.poked or -9) < 1.4 then (self.pokes or 0) + 1 else 1
	self.poked = self.time
	local list = POKED[where]
	local row = list[(self.pokes - 1) % #list + 1]
	if self.pokes > 5 then
		row = { "applaud", "laugh" }
	end
	self:Pose(row[1], row[2], row[3] or if row[2] then 1.4 else nil)
	hero:Feel("pet")
	return where
end

function Room:Turn(pixels: number)
	self.held = true
	-- Round and round: everybody gets dizzy.
	self.round = (if self.time - (self.turned or 0) < 0.8 then self.round or 0 else 0) + pixels * 0.011
	self.turned = self.time
	self.yaw += pixels * 0.011
	self.spin = pixels * 0.011 * 60
end

function Room:Free()
	self.held = false
end

-- ─── Gulp ────────────────────────────────────────────────────────────────────────────

function Room:Bite()
	self.gulp:Bite()
end

function Room:Spit()
	self.gulp:Spit()
end

function Room:Love()
	self.gulp:Love()
end

-- ─── The camera ──────────────────────────────────────────────────────────────────────

function Room:View(name: string)
	self.view = VIEWS[name] or VIEWS.whole
	self.yaw = (self.yaw + math.pi) % (2 * math.pi) - math.pi
	self.back = true -- she turns to the camera again
end

function Room:Share(x: number)
	self.share = x
end

function Room:Direct(director: any)
	self.director = director
	self.Hero.Floor = HOME.Position.Y + STAND.Y
	self.yaw, self.spin, self.back = 0, 0, false
end

-- Gulp goes down through its stage and is not in the picture; it comes up again when it is asked to.
function Room:Alone(on: boolean)
	if self.alone ~= on then
		self.alone = on
		self.ctx.Stage.Sound:Play(if on then "whoosh" else "pop")
	end
end

function Room:_film(dt: number): (CFrame, number)
	local director = self.director
	if director and director.eye then
		return HOME * director.eye, director.lens
	end
	local eye, view = self.eye, self.view
	local ease = 1 - exp(-dt * 6.5)
	for _, key in { "at", "far", "yaw", "up" } do
		eye[key] += (view[key] - eye[key]) * ease
	end
	eye.side += ((view.side or 0) - eye.side) * ease
	eye.share += (self.share - eye.share) * ease
	local camera = workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(568, 320)
	local ratio = size.X / math.max(1, size.Y)
	local far = eye.far * math.max(1, 1.5 / ratio)
	-- She stands beside the middle of the picture, so the camera turns as much the other way: it looks straight into her face,
	-- and what is behind her, Gulp, stays behind her instead of sliding under the board.
	local aside = (0.5 - eye.share) * 2 * TAN * ratio
	local turn = HOME
		* STAND
		* CFrame.new(0, eye.at, 0)
		* CFrame.Angles(0, rad(eye.yaw) - math.atan(aside), 0)
		* CFrame.Angles(rad(-eye.up), 0, 0)
	return turn * CFrame.new(aside * far + eye.side, 0, far), LENS
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Room:Step(dt: number)
	self.time += dt
	if not self.held then
		self.yaw += self.spin * dt
		self.spin *= exp(-dt * 2.6)
		if self.back then
			local way = rad(self.view.turn) - self.yaw
			self.yaw += way * (1 - exp(-dt * 7))
			self.back = math.abs(way) > 0.01
		end
	end
	if self.round and not self.held and math.abs(self.spin) < 5 then
		if math.abs(self.round) > 14 then
			self:Pose("dizzy")
			self.ctx.Stage.Fx:Burst("dizzy", self.Hero:Head().Position + Vector3.new(0, 1, 0), { size = 0.8 })
			self.ctx.Stage.Sound:Play("wobble")
		end
		self.round = nil
	elseif self.round and not self.held then
		self.round += self.spin * dt
	end
	if self.poseEnds and self.time > self.poseEnds then
		local coming = self.next
		self.poseEnds, self.next = nil, nil
		if coming then
			self.Hero:Pose(coming[1])
			self.poseEnds = self.time + coming[2]
		else
			self.Hero:Pose(self.idle or "stand")
		end
	end
	self:_moment(dt)
	self.Hero._mover.Clock = self.ctx.Stage.Beat() * 0.5
	Portrait.Step(dt, self.ctx.Stage.Beat() * 0.5)
	if self.shown and self.time > self.shownEnds then
		self.shown:Stop()
		self.shown = nil
	end
	-- It looks at her, now and then at whoever sits in front of the screen.
	local eye = workspace.CurrentCamera
	self.down += ((if self.alone then 1 else 0) - self.down) * (1 - exp(-dt * 7))
	self.gulp.Home = HOME * CFrame.new(0, -18 * self.down, 0)
	self.gulp:Step(
		dt,
		if (self.time % 7) < 4.4 or not eye
			then (HOME * STAND * CFrame.new(0, 4.4, 0)).Position
			else eye.CFrame.Position
	)
	if self.booth then
		self.booth:Step(dt, self.Hero:Middle().Position)
	end
	local hero = self.Hero
	local director = self.director
	if director then
		director:Step(dt)
		hero.Floor = HOME.Position.Y + director.floor
		hero:Place(HOME * director.place)
	else
		hero:Place(if self.gulp.Late then AWAY else HOME * STAND * FRONT * CFrame.Angles(0, self.yaw, 0))
	end
	local camera = workspace.CurrentCamera
	if camera and (if director then not director.back else math.cos(self.yaw) > 0.2) then
		hero:LookAt(camera.CFrame.Position)
	else
		hero:LookAt(nil)
	end
	-- A piece that breaks is taken off; the studio goes on.
	local fine, problem = pcall(hero.Step, hero, dt)
	if not fine then
		self:_calm()
		warn("[HeroStudio] a piece broke and was stopped: " .. tostring(problem))
	end
end

function Room:_calm()
	if self.shown then
		self.shown:Stop(true)
		self.shown = nil
	end
	for slot, now in self.effects do
		now.effect:Stop(true)
		self.effects[slot] = { path = now.path, colours = now.colours, effect = { Stop = function() end } }
	end
	if self.awake then
		pcall(self.awake.Home, self.awake)
		self.awake = nil
	end
	self.Hero._show = nil
end

function Room:Destroy()
	self:_dawn()
	if self.booth then
		self.booth:Destroy()
	end
	self.camera:Release(0)
	self.Hero:Destroy()
	self.gulp:Destroy()
	self.lamp:Destroy()
	self.Head:Destroy()
	self.folder:Destroy()
end

local THINGS = table.clone(Gulp.THINGS)
table.insert(THINGS, "toon/studio_parcel")
function Room.ready(ctx: any): boolean
	return ctx.World.Kit:Expect(THINGS)
end

function Room.open(ctx: any, dress: any, tailor: any?): any
	local UI, own = ctx.UI, ctx:Get("HeroStudio")
	UI.Hud:Mode("off")
	local Hud = ctx:Get("Hud") -- of the open world: its edge of the screen goes, too
	if Hud then
		Hud:Quiet("studio", true)
	end
	ctx.Cue:Publish("Open", true)
	local room = Room.new(ctx, dress, tailor)
	own.Room = room
	room.idle = dress.idle
	room:Pose()
	own.Step = function(dt: number)
		room:Step(dt)
	end
	Live.Cleanup(function()
		own.Step, own.Room = nil, nil
		if Hud then
			Hud:Quiet("studio", false)
		end
		room:Destroy()
		Portrait.clear()
		ctx.Cue:Publish("Open", false)
		if UI.Hud.Now() == "off" then
			UI.Hud:Mode("ranch")
		end
	end)
	return room
end

Room.VIEWS = VIEWS

return Room
