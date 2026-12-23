--[[
	Room: the place behind the screen. A round stage in the sky of the world of the day, on it Gulp, a wardrobe that eats what
	one takes off, and on Gulp's tongue the hero, alive. It is far from the ranch and exists only while the studio is open.

		local room = Room.new(ctx, dress)      dress = Look.dress(look)
		room:Step(dt)                          every frame
		room:Dress(dress)                      other clothes; the effects follow
		room:View(name)                        head face eyes chest legs feet back whole: the camera flies there
		room:Share(x)                          where on the screen she stands, 0..1 from the left
		room:Turn(pixels)  room:Free()         a finger turns her; let go, she spins out
		room:Pose(name?, face?, seconds?)      then back to standing
		room:Bite()  room:Spit()  room:Love()  what Gulp does: snaps, throws out, is charmed
		room:Effect(path?)                     shows one effect, whatever she wears
		room.Home                              the middle of the stage; Gulp looks along +z
		room.Hero  room.Head                   the hero; a point over Gulp for words
		room:Destroy()
		Room.ready(ctx) -> boolean             are Gulp, the stage and the parcel made? Asked once, they begin to be
		Room.open(ctx, dress)                  the same for a screen: hides the HUD, steps, and ends with the scope it is made in
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Live = require(ReplicatedStorage.Packages.Live)
local Rows = require(shared.Rows)

local Portrait = require(script.Parent.Portrait)

local HOME = CFrame.new(-5200, 900, 5200)
local STAND = CFrame.new(0, 0.58, 4.6) -- on the tongue
local GULP = CFrame.new(0, 0, -4.4)
local LENS = 34
local TAN = math.tan(math.rad(LENS / 2))

-- at = how high it looks, far = studs away, yaw = from where, up = how much from above. The camera never goes behind her, there
-- is Gulp: she shows her back herself, turn = degrees.
local VIEWS = {
	whole = { at = 2.85, far = 13.6, yaw = 0, up = 4, turn = 0 },
	head = { at = 3.65, far = 10.4, yaw = 7, up = 3, turn = 0 },
	face = { at = 3.77, far = 8.8, yaw = 5, up = 1, turn = 0 },
	eyes = { at = 3.8, far = 6.8, yaw = 0, up = 0, turn = 0 },
	chest = { at = 2.95, far = 11.2, yaw = 6, up = 4, turn = 0 },
	legs = { at = 1.7, far = 9.6, yaw = 9, up = 5, turn = 0 },
	feet = { at = 1.1, far = 8, yaw = 14, up = 10, turn = 0 },
	back = { at = 2.9, far = 13, yaw = 0, up = 5, turn = 148 },
}

local FRONT = CFrame.Angles(0, math.pi, 0) -- a hero looks along -z

local Room = {}
Room.__index = Room

local exp, sin, rad = math.exp, math.sin, math.rad

function Room.new(ctx: any, dress: any): any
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
		eye = { at = 3.05, far = 26, yaw = -24, up = 10, share = 0.36 },
		jaw = 0,
		jawTo = 0,
		door = 0,
		doorWay = 0,
		hop = 0,
		hopWay = 0,
		blink = 2,
		things = {},
		effects = {},
	}, Room)
	local Kit = ctx.World.Kit
	local function put(key: string, name: string)
		self.things[key] = Kit:Put(name, HOME, { parent = folder, shadow = false })
	end
	put("stage", "toon/studio_stage")
	put("tongue", "toon/gulp_tongue")
	put("body", "toon/gulp_body")
	put("eaten", "toon/gulp_eaten")
	put("top", "toon/gulp_top")
	put("left", "toon/gulp_door2")
	put("right", "toon/gulp_door")
	for _, side in { "L", "R" } do
		put("eye" .. side, "toon/gulp_eye")
		put("lid" .. side, "toon/gulp_lid")
	end
	self.things.stage:PivotTo(HOME)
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
		self.Hero:Awaken(path)
	elseif row.slot ~= "aura" then
		self.shown = self.Hero:Effect(path, true)
		self.shownEnds = self.time + 4
	end
end

function Room:Pose(name: string?, face: string?, seconds: number?)
	self.Hero:Pose(name or self.idle or "stand")
	self.Hero:Face(face, seconds)
	self.poseEnds = if name then self.time + (seconds or 2) else nil
end

function Room:Turn(pixels: number)
	self.held = true
	self.yaw += pixels * 0.011
	self.spin = pixels * 0.011 * 60
end

function Room:Free()
	self.held = false
end

-- ─── Gulp ────────────────────────────────────────────────────────────────────────────

function Room:Bite()
	self.jaw, self.jawTo = 1, 0
	self.bite = self.time
	self.doorWay = 9
end

function Room:Spit()
	self.jawTo = 0
	self.jaw = -0.8
	self.hopWay = 9
	self.doorWay = -7
end

function Room:Love()
	self.hopWay = 6
	self.love = self.time + 1.6
end

function Room:_gulp(dt: number)
	local things, time = self.things, self.time
	local beat = self.ctx.Stage.Beat()
	local base = HOME * GULP
	-- It hops on its feet and breathes with the beat.
	self.hopWay += (-self.hop * 90 - self.hopWay * 7) * dt
	self.hop += self.hopWay * dt
	local sway = sin(beat * math.pi) * 1.1
	local body = base
		* CFrame.new(0, math.max(0, self.hop), 0)
		* CFrame.Angles(rad(self.hop * -3), 0, rad(sway))
	things.tongue:PivotTo(base)
	things.body:PivotTo(body)
	things.eaten:PivotTo(body * CFrame.Angles(0, 0, rad(sin(beat * math.pi - 0.6) * 0.5)))
	-- The jaw: a little open, shut when it bites, wide when it spits.
	self.jaw += (self.jawTo - self.jaw) * (1 - exp(-dt * 9))
	local open = 10 - self.jaw * 12 + 1.2 * sin(beat * math.pi * 2)
	local top = body * CFrame.new(0, 9, -2.2) * CFrame.Angles(rad(-open), 0, 0)
	things.top:PivotTo(top)
	self.doorWay += (-self.door * 80 - self.doorWay * 6) * dt
	self.door += self.doorWay * dt
	local wide = 58 + 4 * sin(beat * math.pi + 0.8) - self.door * 34
	things.left:PivotTo(body * CFrame.new(4.55, 5.4, 2.5) * CFrame.Angles(0, rad(wide), 0))
	things.right:PivotTo(body * CFrame.new(-4.55, 5.4, 2.5) * CFrame.Angles(0, rad(-wide), 0))
	-- It looks at her, now and then at whoever sits in front of the screen.
	if time > self.blink then
		self.shut = time + 0.14
		self.blink = time + 2.2 + (time * 7.3) % 2.4
	end
	local shut = if self.shut and time < self.shut then 1 else 0
	local camera = workspace.CurrentCamera
	local at = if (time % 7) < 4.4 or not camera
		then (HOME * STAND * CFrame.new(0, 4.4, 0)).Position
		else camera.CFrame.Position
	self.gaze = if self.gaze then self.gaze:Lerp(at, 1 - exp(-dt * 7)) else at
	for index, side in { "L", "R" } do
		local way = if index == 1 then -1 else 1
		local place = top * CFrame.new(way * 1.75, 3.2, 2.9)
		local ball = CFrame.lookAt(place.Position, self.gaze, top.UpVector) * FRONT
		things["eye" .. side]:PivotTo(ball)
		local lid = if self.love and time < self.love then 30 else -34
		things["lid" .. side]:PivotTo(place * CFrame.Angles(rad(lid + (62 - lid) * shut), 0, rad(way * -9)))
	end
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

function Room:_film(dt: number): (CFrame, number)
	local eye, view = self.eye, self.view
	local ease = 1 - exp(-dt * 6.5)
	for _, key in { "at", "far", "yaw", "up" } do
		eye[key] += (view[key] - eye[key]) * ease
	end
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
	return turn * CFrame.new(aside * far, 0, far), LENS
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
	if self.poseEnds and self.time > self.poseEnds then
		self.poseEnds = nil
		self.Hero:Pose(self.idle or "stand")
	end
	if self.shown and self.time > self.shownEnds then
		self.shown:Stop()
		self.shown = nil
	end
	self:_gulp(dt)
	local hero = self.Hero
	hero:Place(HOME * STAND * FRONT * CFrame.Angles(0, self.yaw, 0))
	local camera = workspace.CurrentCamera
	if camera and math.cos(self.yaw) > 0.2 then
		hero:LookAt(camera.CFrame.Position)
	else
		hero:LookAt(nil)
	end
	hero:Step(dt)
end

function Room:Destroy()
	self.camera:Release(0)
	self.Hero:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	self.lamp:Destroy()
	self.Head:Destroy()
	self.folder:Destroy()
end

local THINGS = {
	"toon/studio_stage",
	"toon/gulp_tongue",
	"toon/gulp_body",
	"toon/gulp_eaten",
	"toon/gulp_top",
	"toon/gulp_door",
	"toon/gulp_door2",
	"toon/gulp_eye",
	"toon/gulp_lid",
	"toon/studio_parcel",
}
function Room.ready(ctx: any): boolean
	return ctx.World.Kit:Ready(THINGS, 0)
end

function Room.open(ctx: any, dress: any): any
	local UI, own = ctx.UI, ctx:Get("HeroStudio")
	UI.Hud:Mode("off")
	ctx.Cue:Publish("Open", true)
	local room = Room.new(ctx, dress)
	own.Room = room
	own.Step = function(dt: number)
		room:Step(dt)
	end
	Live.Cleanup(function()
		own.Step, own.Room = nil, nil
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
