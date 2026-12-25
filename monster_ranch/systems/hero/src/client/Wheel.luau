--[[
	Wheel: the eight feelings (shared/Feelings) in a ring around her. It frames the two and hides neither face: three tenths of the picture's
	height from the middle between them, open at the top where her hair is; under a thumb it opens around the thumb, and the camera lets the
	two step aside (Mount:Aside). Nothing of it stands on the glass: a finger that rests on her, a tap
	on the monster she rides, G, or the right stick pressed opens it; a feeling, a tap beside it or six seconds close it. A tap on her
	while she rides: she hops off (Mount:Foot); while she is on her own feet it opens the wheel, and a tap on her monster is not for us:
	Mount takes it, and she is on it again. The finger is not taken away from anybody: who slides, turns the camera as ever, and a thing
	in front of you two is touched first.
	They are the eight signs of the game too (NUMBERS.md 21.18). The paw (help!) is on key 6 at any time, and in a fight, where the
	wheel stays shut, a tap on her holds it up. The ear asks whom she does not want to see: the discs become the faces of those who are
	near, and a tap on one hides the two from each other (Hud:Hide).
	On each disc she herself does it, small as a thumb (Little): what one sees is what one gets, and no word is needed.
	The ninth disc, the last of the ring, opens the strip of her own dances and poses (hero_studio, Moves), when there is a studio.
	In a fight, a film, a dream or on a page it does not open. Parts and place: systems/hud (Kit.Button, place "feel").

		local wheel = Wheel.new(ctx, system)
		wheel:Toggle(on?)        wheel.Open      is it there?
		wheel:Step(dt)
]]

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Faces = require(script.Parent.Faces)
local Feelings = require(ReplicatedStorage.Systems.Hero.Feelings)
local Live = require(ReplicatedStorage.Packages.Live)
local Little = require(script.Parent.Little)

local Wheel = {}
Wheel.__index = Wheel

local PLACE = "feel" -- in systems/hud/src/client/Places
local DISC, SIDE = 54, 246 -- points: a disc, and what the glass is told of the whole
local RADIUS = 0.3 -- of the height of the picture, from the middle between the two to that of a disc
local STEP = 34.5 -- degrees from disc to disc: nine leave a gap at the top, for her head
local FACE = 24 -- points around the middle of a face that stay free
local EDGE = 6 -- points to the edge of the glass
local ASIDE = 0.12 -- of the height of the picture, between the ring around a thumb and the two
local STAYS = 6 -- seconds
local OUT, AFTER = 0.26, 0.022 -- seconds until a disc is in its place, and between two
local TAP, STILL = 0.32, 14 -- seconds, points: longer or further is no tap
local RESTS = 0.35 -- seconds: from there on it rests on her
-- 1 to 4 are the sizes of her monster (Mount). The sixth goes without the wheel, too.
local KEYS = {
	Five = 5,
	Six = 6,
	Seven = 7,
	Eight = 8,
}
local HELP = 6
local START = { x = 0, y = 0, r = 96 }
local THUMB = 22 -- points around her that are still her: at the size of a kitten she is as small as a pea

local LITTLE, MARK = 0.84, 0.38 -- of a disc
local TURNS = 5 -- every so many frames each of them moves, taking turns: twelve pictures a second, as in a drawn film

local function finger(input: any): boolean
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- Where a thumb is; a mouse and a stick hide nothing.
local function thumbOf(input: any): Vector2?
	return if input.UserInputType == Enum.UserInputType.Touch
		then Vector2.new(input.Position.X, input.Position.Y)
		else nil
end

function Wheel.new(ctx: any, system: any): any
	local self = setmetatable({
		ctx = ctx,
		system = system,
		Open = false,
		left = 0,
		clock = Live.Value(0),
		downs = {},
		now = START,
		where = Live.Value(START), -- the middle of the ring from that of the glass, in points; and how large it is
		little = {},
		frame = 0,
	}, Wheel) :: any
	local bin = ctx.Bin
	bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		if taken then
			return
		elseif finger(input) then
			self.downs[input] = { at = input.Position, t = os.clock() }
		elseif input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonR3 then
			self:Toggle()
		elseif KEYS[input.KeyCode.Name] and (self.Open or KEYS[input.KeyCode.Name] == HELP) then
			self:_choose(Feelings.LIST[KEYS[input.KeyCode.Name]].id)
		elseif self.Open and input.KeyCode == Enum.KeyCode.ButtonB then
			self:Toggle(false)
		end
	end))
	bin:Add(UserInputService.InputEnded:Connect(function(input)
		local down = self.downs[input]
		self.downs[input] = nil
		if down and os.clock() - down.t < TAP and (input.Position - down.at).Magnitude < STILL then
			local hit = not self.Open and self:_hits(input.Position)
			local Mount = ctx:Get("Mount")
			local afoot = Mount and Mount.Afoot and Mount:Afoot()
			if self.Open then
				self:Toggle(false)
			elseif hit == "hero" and Mount and Mount.Busy and Mount:Busy() == "ring" then
				self:_choose("help")
			elseif hit == "hero" then
				if afoot or not (Mount and Mount.Foot and self:_may() and Mount:Foot(true)) then
					self:Toggle(true, thumbOf(input))
				end
			elseif hit and not afoot then
				self:Toggle(true, thumbOf(input))
			end
		end
	end))
	bin:Add(function()
		self:Toggle(false)
	end)
	return self
end

-- "hero" or "monster": is that a finger on you two? The line from the feet of her monster to her head, as thick as the monster; and she
-- herself, from her feet to her head, as thick as she is and a thumb more.
function Wheel:_hits(point: Vector3): string?
	local ctx, walker, camera = self.ctx, self.system:Of(), Workspace.CurrentCamera
	if not walker or not walker.Hero:Ready() or not camera then
		return nil
	end
	local inset = GuiService:GetGuiInset()
	local ray = camera:ViewportPointToRay(point.X + inset.X, point.Y + inset.Y)
	local Mount, Big = ctx:Get("Mount"), ctx:Get("Big")
	local critter = Mount and Mount.Body and Mount:Body()
	local head, own = walker.Hero:Head().Position, walker.Hero:Feet().Position
	local afoot = Mount and Mount.Afoot and Mount:Afoot()
	local feet = if critter and not afoot then critter.place.Position else own
	local tall = walker.Hero:Tall()
	-- The point of a line that comes nearest to the ray: how far beside it, and how far away.
	local function near(from: Vector3): (number, number)
		local best, far = math.huge, 0
		for i = 0, 6 do
			local at = from:Lerp(head, i / 6)
			local along = (at - ray.Origin):Dot(ray.Direction)
			local beside = (ray.Origin + ray.Direction * along - at).Magnitude
			if along > 0 and beside < best then
				best, far = beside, along
			end
		end
		return best, far
	end
	local hit
	local beside, far = near(own)
	local stud = 2 * far * math.tan(math.rad(camera.FieldOfView) / 2) / math.max(camera.ViewportSize.Y, 1) -- studs, there
	if beside < math.max(tall * 0.3, THUMB * stud) then
		hit = "hero"
	else
		beside, far = near(feet)
		if beside < math.max(if critter and not afoot then critter.height * 0.42 else 0, tall * 0.35) then
			hit = "monster"
		end
	end
	local thing = hit and Big and Big.Under and Big:Under(ray.Origin, ray.Direction)
	if
		thing
		and thing.key ~= (Mount and Mount.Lead and Mount:Lead())
		and (thing.at - ray.Origin).Magnitude <= far
	then
		return nil
	end
	return hit
end

function Wheel:_may(): boolean
	local Mount, Hud = self.ctx:Get("Mount"), self.ctx:Get("Hud")
	return self.system:Of() ~= nil
		and Hud ~= nil
		and Hud.Put ~= nil
		and not (Mount and Mount.Busy and Mount:Busy())
		and self.ctx.Router:Current() == nil
end

-- Where the ring is: around the two, or around the thumb that opened it, always whole on the glass.
function Wheel:_place(dt: number?)
	local camera, walker, root = Workspace.CurrentCamera, self.system:Of(), self.root
	if not camera or not walker then
		return
	end
	local scale = if root then root.AbsoluteSize.Y / SIDE else 0
	if scale <= 0 then
		scale = 1
	end
	local inset, view = GuiService:GetGuiInset(), camera.ViewportSize
	local middle = if root and root.AbsoluteSize.Y > 0
		then root.AbsolutePosition + root.AbsoluteSize / 2
		else view / 2 - inset
	local wide, high = view.X / scale, view.Y / scale
	local most = high / 2 - DISC / 2 - EDGE
	local radius = math.min(RADIUS * high, most)
	local Mount = self.ctx:Get("Mount")
	local x, y, faces = 0, 0, {}
	local function face(at: Vector3)
		local point = camera:WorldToViewportPoint(at)
		if point.Z > 0 then
			table.insert(faces, (Vector2.new(point.X, point.Y) - inset - middle) / scale)
		end
	end
	face(walker.Hero:Head().Position)
	local critter = Mount and Mount.Body and Mount:Body()
	if critter and critter.Local then
		face((critter.place * critter:Local("mouth")).Position)
	end
	local aside = self.thumb and Mount and Mount.Aside
	if aside then
		local at = (self.thumb - middle) / scale
		x, y = at.X, at.Y
	elseif #faces > 0 then
		local a, b = faces[1], faces[#faces]
		x, y = (a.X + b.X) / 2, (a.Y + b.Y) / 2
		radius = math.clamp((a - b).Magnitude / 2 + FACE + DISC / 2, radius, math.max(most, radius))
	end
	local out = radius + DISC / 2 + EDGE
	local farX, farY = math.max(wide / 2 - out, 0), math.max(high / 2 - out, 0)
	x, y = math.clamp(x, -farX, farX), math.clamp(y, -farY, farY)
	if aside then
		-- They stand beside it, on the side where there is more room.
		local side = if x < 0 then 1 else -1
		Mount:Aside((x + side * (out + ASIDE * high)) / (high / 2))
	end
	local now = self.now
	if dt then -- with them, but not with every step they take
		local k = 1 - math.exp(-dt * 7)
		x, y, radius = now.x + (x - now.x) * k, now.y + (y - now.y) * k, now.r + (radius - now.r) * k
	end
	if not dt or math.abs(x - now.x) + math.abs(y - now.y) + math.abs(radius - now.r) > 0.3 then
		self.now = { x = x, y = y, r = radius }
		self.where(self.now)
	end
end

-- thumb: where a finger opened it, on a phone.
function Wheel:Toggle(on: boolean?, thumb: Vector2?)
	local open = if on == nil then not self.Open else on
	if open == self.Open or open and not self:_may() then
		return
	end
	local ctx = self.ctx
	if open then
		self.clock(0)
		self.thumb = thumb
		self.off = ctx:Get("Hud"):Put(PLACE, function()
			return self:_build()
		end, {
			Back = function()
				self:Toggle(false)
			end,
		})
	elseif self.off then
		local at = GuiService.SelectedObject
		if at and self.root and at:IsDescendantOf(self.root) then
			GuiService.SelectedObject = nil
		end
		self.off()
		self.off, self.root = nil, nil
		for _, little in self.little do
			little:Destroy()
		end
		table.clear(self.little)
	end
	if open then
		self:_place()
	else
		self.asks = nil
		local Mount = ctx:Get("Mount")
		if self.thumb and Mount and Mount.Aside then
			Mount:Aside(nil)
		end
		self.thumb = nil
	end
	self.Open, self.left, self.time = open, STAYS, 0
	ctx.Stage.Sound:Play(if open then "open" else "close")
end

-- One of the eight. The ear asks first, when there is somebody to ask about.
function Wheel:_choose(id: string)
	local Hud = self.ctx:Get("Hud")
	local near = if id == "hide" and Hud and Hud.Hide then self.system:Beside(#Feelings.LIST) else {}
	local thumb = self.thumb
	self:Toggle(false)
	if #near > 0 then
		self.asks = near
		self:Toggle(true, thumb)
	else
		self.system:Feel(id)
	end
end

-- That one. She covers her ears for herself: nobody is told.
function Wheel:_hides(player: any)
	self:Toggle(false)
	self.ctx:Get("Hud"):Hide(player.UserId)
	self.system:Do("feel", { id = "hide" })
end

local function colour(value: number?): Color3?
	return value and Color3.fromRGB(value // 65536, value // 256 % 256, value % 256)
end

function Wheel:_build(): any
	local Kit, Make = self.ctx:Get("Hud").Kit, self.ctx.UI.Make
	local now = self.system:Feels()
	local children = {}
	local function disc(n: number, all: number, props: any)
		-- Clockwise from the right of her head, around below the two, to the left of it.
		local way = math.rad(90 + (n - (all + 1) / 2) * STEP)
		props.Size, props.AnchorPoint = DISC, Vector2.new(0.5, 0.5)
		-- They fly out of her, one after the other, and a little too far.
		props.Position = function()
			local u = math.clamp((self.clock() - n * AFTER) / OUT, 0, 1) - 1
			local where = self.where()
			local r = where.r * (1 + u * u * (2.6 * u + 1.6))
			return UDim2.new(0.5, where.x + math.cos(way) * r, 0.5, where.y + math.sin(way) * r)
		end
		children[n] = Kit.Button(props)
	end
	-- Dances, poses, awakenings she owns: the studio has the strip for them.
	local Studio = self.ctx:Get("HeroStudio")
	local moves = Studio and Studio.Moves
	local more = moves and moves.Toggle and not self.asks
	local all = if self.asks then #self.asks else #Feelings.LIST + (if more then 1 else 0)
	if self.asks then
		for n, player in self.asks do
			disc(n, all, {
				Name = "Hide_" .. player.UserId,
				Tone = "soft",
				Children = { Faces.of(self.ctx, player.UserId, DISC * 0.86) },
				Do = function()
					self:_hides(player)
				end,
			})
		end
	else
		local walker = self.system:Of()
		local hers = walker and walker.Hero.Wrists and walker.Hero:Wrists() or {}
		local skin, hair = colour(hers.skin), colour(hers.hair)
		local stuff = Kit.Stuff()
		for n, row in Feelings.LIST do
			local on = now == row.id
			local little = Little.new(row.acts[1], {
				Size = DISC * LITTLE,
				Bust = row.bust,
				Limbs = stuff.soft.text,
				Main = stuff[if on then "soft" else "main"].base,
				Skin = skin,
				Hair = hair,
			})
			table.insert(self.little, little)
			local drawn: { any } = { little.Gui }
			if row.mark then
				drawn[2] = Kit.Icon(row.mark, {
					Size = DISC * MARK,
					On = if on then "main" else "soft",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.84, 0.2),
					ZIndex = 3,
				})
			end
			disc(n, all, {
				Name = "Feel_" .. row.id,
				Children = drawn,
				Tone = if on then "main" else "soft",
				Do = function()
					self:_choose(row.id)
				end,
			})
		end
	end
	if more then
		disc(all, all, {
			Name = "Feel_more",
			Icon = "pose",
			Tone = "soft",
			Do = function()
				self:Toggle(false)
				moves:Toggle()
			end,
		})
	end
	self.root = Make("Frame", {
		Name = "Feelings",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(SIDE, SIDE),
		Children = children,
	})
	if UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
		task.defer(function()
			if self.Open and self.root then
				GuiService.SelectedObject = self.root:FindFirstChildWhichIsA("GuiButton", true)
			end
		end)
	end
	return self.root
end

function Wheel:Step(dt: number)
	if not self.Open then
		for input, down in self.downs do
			if not down.rests and os.clock() - down.t > RESTS then
				down.rests = true -- asked once
				if (input.Position - down.at).Magnitude < STILL and self:_hits(input.Position) == "hero" then
					self:Toggle(true, thumbOf(input))
				end
			end
		end
		return
	end
	self.time += dt
	self.frame += 1
	self:_place(dt)
	for n, little in self.little do
		little.waits = (little.waits or 0) + dt
		if (n + self.frame) % TURNS == 0 then
			little:Step(math.min(little.waits, 0.2))
			little.waits = 0
		end
	end
	if self.time < OUT + 9 * AFTER + dt then
		self.clock(self.time)
	end
	self.left -= dt
	if self.left <= 0 or not self:_may() then
		self:Toggle(false)
	end
end

return Wheel
