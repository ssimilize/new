--!native
--[[
	Awaken: plays an awakening (systems/hero*/src/shared/Wear/awakening/<id>.luau) on a hero: her rows, one after the other,
	with everything of the stage they may ask for. Others see it without camera, flash, sound of the band and title.

		local show = hero:Awaken("awakening/starstorm", { film = true, say = "STARSTORM", done = function() end })
		show:Skip()        the end state at once: awake, quiet aura
		show:Home()        back to her own clothes, whenever that is

	For the rows: s.hero .stage .state (what start gave back) and s:Camera(name | nil) s:Aura(strength) s:Awake() s:Lift(to, seconds)
	s:Dark(much, seconds) s:Rim(much, seconds) s:Flash(colour, seconds, much) s:Shake(much) s:Slow(factor, seconds) s:Sound(name) s:Burst(name, where,
	size) s:Duck(volume, seconds) s:Title(seconds)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Wear = require(ReplicatedStorage.Packages.Wear)

type Any = any

local Awaken = {}
Awaken.__index = Awaken

local V3 = Vector3.new
local color3 = Wear.Shape.Colour.color3
local FONT = "rbxasset://fonts/families/LuckiestGuy.json"
local rad, sin, cos, exp = math.rad, math.sin, math.cos, math.exp

-- The world is covered by the night of the piece, not darkened: she stands in full light, the brightest thing there is.
local DARK = { vignette = 0.22, sunGlow = 0 } -- colour and contrast as everywhere: the paint is made for them (Toon.fit)

-- Where the camera stands, seen from her: t since the cut, f = the frame of her feet (she looks along -Z).
local CAMERAS: { [string]: (number, Any) -> (Vector3, Vector3, number) } = {
	-- Into the eyes, coming nearer until they open.
	eyes = function(t, hero)
		local head = hero:Head()
		local near = 5 - 1.5 * (1 - exp(-t * 2.2))
		local at = head.Position - V3(0, 0.04, 0)
		local ahead = (hero:Feet().LookVector * V3(1, 0, 1)).Unit
		return at + ahead * near - V3(0, 0.3, 0), at, 40
	end,
	-- From the ground, walking around her.
	low = function(t, hero)
		local feet = hero:Feet()
		local a = rad(148 + 26 * t)
		return (feet * CFrame.new(sin(a) * 8.4, 0.7 + 0.12 * t, cos(a) * 8.4)).Position,
			(feet * CFrame.new(0, 2.9, 0)).Position,
			58
	end,
	rise = function(t, hero)
		local feet = hero:Feet()
		local a = rad(200 - 14 * t)
		local far = 8 - 0.8 * t
		return (feet * CFrame.new(sin(a) * far, 1.7, cos(a) * far)).Position,
			(feet * CFrame.new(0, 4.1, 0)).Position,
			56
	end,
	-- The peak: close at first, thrown back until she and her wings fill the picture, seen from below; room for the name.
	peak = function(t, hero)
		local feet = hero:Feet()
		local far = 6.8 + 0.5 * (1 - exp(-t * 8)) + 0.1 * t -- her hair stands up now: never nearer than that
		local a = rad(186 - 5 * t)
		return (feet * CFrame.new(sin(a) * far, 1.1, cos(a) * far)).Position,
			(feet * CFrame.new(0, 2.62, 0)).Position,
			60
	end,
	-- Thrown back by the burst.
	wide = function(t, hero)
		local feet = hero:Feet()
		local far = 4.6 + 3 * (1 - exp(-t * 7))
		local a = rad(188 - 7 * t)
		return (feet * CFrame.new(sin(a) * far, 1.25, cos(a) * far)).Position,
			(feet * CFrame.new(0, 3.75, 0)).Position,
			58
	end,
}
Awaken.CAMERAS = CAMERAS

function Awaken.new(hero: Any, piece: Any, options: Any?): Any
	local o: Any = options or {}
	local self: Any = setmetatable({
		hero = hero,
		stage = hero.Stage,
		piece = piece,
		time = 0,
		Done = false,
		Awakened = false,
		_o = o,
		_film = o.film == true and hero.Stage ~= nil,
		_next = 1,
		_own = hero._look,
		_lift = 0,
		_liftTo = 0,
		_liftIn = 1,
	}, Awaken)
	-- The new clothes are made while she gathers herself, and nobody clears them away before she has them on.
	self._new = piece.awake(hero._look, Wear.Shape.Colour.mix)
	hero.Make.warm(self._new, hero:Far(), hero._side, function(template: Any)
		if not self.Done and not hero._gone and not self.Awakened then
			hero.Make.hold(template)
			self._spare = template
		end
	end)
	self.effect = hero:Effect(piece, true)
	if piece.aura then
		self.aura = hero:Effect(piece.aura, true)
		self.aura.kit.strength = 0
	end
	return self
end

function Awaken:_step(dt: number)
	if self.Done then
		return
	end
	-- Nothing begins before its things are made.
	self.state = self.effect.state
	if not self.state then
		return
	end
	self.time += dt
	self._cut = (self._cut or 0) + dt
	local rows = self.piece.rows
	while rows[self._next] and self.time >= rows[self._next][1] do
		local row = rows[self._next]
		self._next += 1
		row[2](self)
	end
	self._lift += (self._liftTo - self._lift) * (1 - exp(-dt * 3 / self._liftIn))
	self.hero.Lift = self._lift
	if self._title then
		self:_drawTitle(dt)
	end
	if self._rim then
		self._shine += (self._shineTo - self._shine) * (1 - exp(-dt * 3 / self._shineIn))
		self._rim.OutlineTransparency = 1 - math.min(1, self._shine)
	end
	if self.time >= self.piece.seconds then
		self:_end()
	end
end

-- Gives back what belongs to everybody: the camera and the light. Her line of light and her name go too.
function Awaken:_release()
	if self._rim then
		self._rim:Destroy()
		self._rim = nil
	end
	if self._title then
		self._title.gui:Destroy()
		self._title = nil
	end
	self:Camera(nil)
	self:Dark(0, 0.3)
end

function Awaken:_end()
	self.Done = true
	self:_drop()
	self.effect:Stop()
	self:_release()
	self.hero:Face(nil)
	self.hero.Lift = self._liftTo * 0.5
	if self.aura then
		self.aura.kit.strength = 0.6
	end
	if self._o.done then
		self._o.done()
	end
end

function Awaken:Skip()
	if self.Done then
		return
	end
	self:Awake()
	self:Aura(0.6)
	self.hero:Pose("stand")
	self:_end()
end

function Awaken:Home()
	if not self.Done then
		self:_end()
	end
	if self.aura then
		self.aura:Stop()
		self.aura = nil
	end
	self.hero.Lift = 0
	self.hero:Look(self._own)
	self.hero._show = nil
end

-- ─── What the rows ask for ───────────────────────────────────────────────────────────

function Awaken:Awake()
	if not self.Awakened then
		self.Awakened = true
		self.hero:Look(self._new, self.hero.Make.ready(self._new, self.hero:Far()))
		self:_drop()
	end
end

-- Also how Hero:Destroy ends it: a hero who goes in the middle of her film must not keep the camera.
function Awaken:_drop()
	if self._spare then
		self.hero.Make.leave(self._spare)
		self._spare = nil
	end
	if self.hero._gone and not self.Done then
		self.Done = true
		self:_release()
	end
end

function Awaken:Aura(strength: number)
	if self.aura then
		self.aura.kit.strength = strength
	end
end

function Awaken:Lift(to: number, seconds: number)
	self._liftTo, self._liftIn = to, seconds
end

function Awaken:Camera(name: string?)
	if not self._film then
		return
	end
	self._cut = 0
	self._camera = name and CAMERAS[name]
	if name and not self._take then
		self._take = self.stage.Camera:Take({
			name = "Awakening",
			priority = 70,
			blend = 0.35,
			step = function()
				local camera = self._camera or CAMERAS.wide
				local from, at, lens = camera(self._cut, self.hero)
				-- She looks at whoever looks at her: no chin seen from below.
				self.hero:LookAt(if self._camera and self._camera ~= CAMERAS.low then from else nil)
				return CFrame.lookAt(from, at), lens, at
			end,
		})
	elseif not name and self._take then
		self._take:Release(0.9)
		self.hero:LookAt(nil)
		self._take = nil
	end
end

function Awaken:Dark(much: number, seconds: number)
	if not self._film then
		return
	end
	if much > 0 and not self._dark then
		self._dark = self.stage.Light:Push("awakening", DARK, seconds)
	elseif much == 0 and self._dark then
		self._dark:Release(seconds)
		self._dark = nil
	end
end

-- A line of light around her and a breath of it over her: she is what shines when the world is dark.
function Awaken:Rim(much: number, seconds: number?)
	if not self._film then
		return
	end
	if not self._rim then
		local rim = Instance.new("Highlight")
		rim.Name = "Rim"
		rim.DepthMode = Enum.HighlightDepthMode.Occluded
		rim.FillColor = color3(self.hero._look.colours.glow)
		rim.OutlineColor = rim.FillColor:Lerp(Color3.new(1, 1, 1), 0.25)
		rim.FillTransparency, rim.OutlineTransparency = 1, 1
		rim.Adornee, rim.Parent = self.hero.Model, self.hero.Model
		self._rim, self._shine = rim, 0
	end
	self._shineTo, self._shineIn = much, seconds or 0.5
end

function Awaken:Flash(colour: number, seconds: number, much: number)
	if self._film then
		self.stage.Fx:Flash(color3(colour), seconds, much)
	end
end

function Awaken:Shake(much: number)
	if self._film then
		self.stage.Camera:Shake(much)
	end
end

function Awaken:Slow(factor: number, seconds: number)
	if self._film then
		self.stage.Slow(factor, seconds)
	end
end

function Awaken:Sound(name: string)
	if self.stage then
		self.stage.Sound:Play(name, { at = self.hero.Parts[1], volume = if self._film then 1 else 0.35 })
	end
end

function Awaken:Duck(volume: number, seconds: number)
	if self._film then
		self.stage.Band:Duck(volume, seconds)
	end
end

function Awaken:Burst(name: string, where: any, size: number?)
	if self.stage then
		self.stage.Fx:Burst(name, where, { size = size or 1, colour = color3(self.hero._look.colours.glow) })
	end
end

-- Her name, big below her feet: it lands, stands still and goes.
function Awaken:Title(seconds: number?)
	if not self._film or not self._o.say or self._title then
		return
	end
	local c = self.hero._look.colours
	local tall = Workspace.CurrentCamera.ViewportSize.Y * 0.15
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.AlwaysOnTop, gui.LightInfluence = "Title", true, 0
	gui.Size = UDim2.fromOffset(tall * (#self._o.say * 0.8 + 2), tall * 2)
	gui.StudsOffsetWorldSpace = V3(0, -0.35, 0)
	local label = Instance.new("TextLabel")
	label.AnchorPoint, label.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.FontFace, label.Text = Font.new(FONT), self._o.say
	label.TextColor3 = Color3.new(1, 1, 1)
	local gold = Instance.new("UIGradient")
	gold.Rotation = 90
	gold.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.45, color3(Wear.Shape.Colour.mix(c.metal, 0xFFFFFF, 0.75))),
		ColorSequenceKeypoint.new(0.75, color3(c.metal)),
		ColorSequenceKeypoint.new(1, color3(c.metal)),
	})
	gold.Parent = label
	local stroke = Instance.new("UIStroke")
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Color, stroke.Thickness = color3(Wear.Shape.Colour.mix(c.accent, 0x1A0C50, 0.8)), tall * 0.13
	stroke.Parent, label.Parent = label, gui
	self._title = { gui = gui, label = label, stroke = stroke, tall = tall, time = 0, long = seconds or 1.6 }
	self:_drawTitle(0)
	-- It stands on the floor under her, wherever she hovers.
	local place = Instance.new("Part")
	place.Name, place.Anchored, place.CanCollide, place.CanQuery, place.CanTouch =
		"Title", true, false, false, false
	place.Size, place.Transparency, place.CFrame = V3(0.05, 0.05, 0.05), 1, self.hero:Feet()
	place.Parent = self.hero.Model
	gui.Adornee, gui.Parent = place, place
	self._title.gui = place
end

function Awaken:_drawTitle(dt: number)
	local title = self._title
	title.time += dt
	local t, out = title.time, math.clamp((title.time - title.long + 0.2) / 0.2, 0, 1)
	-- Three times as big when it comes, there within a sixth of a second, one small rebound.
	local size = 1 + 1.6 * exp(-t * 16) - 0.12 * exp(-t * 7) * sin(math.min(t * 14, math.pi))
	title.label.TextSize = math.max(1, title.tall * size * (1 + 0.03 * t))
	title.label.TextTransparency, title.stroke.Transparency = out, out
end

return Awaken
