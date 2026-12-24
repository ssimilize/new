--[[
	Wheel: the eight feelings (shared/Feelings) in a ring around her. Nothing of it stands on the glass: a finger that rests on her, a tap
	on the monster she rides, G, or the right stick pressed opens it; a feeling, a tap beside it or six seconds close it. A tap on her
	while she rides: she hops off (Mount:Foot); while she is on her own feet it opens the wheel, and a tap on her monster is not for us:
	Mount takes it, and she is on it again. The finger is not taken away from anybody: who slides, turns the camera as ever, and a thing
	in front of you two is touched first.
	They are the eight signs of the game too (NUMBERS.md 21.18). The paw (help!) is on key 6 at any time, and in a fight, where the
	wheel stays shut, a tap on her holds it up. The ear asks whom she does not want to see: the discs become the faces of those who are
	near, and a tap on one hides the two from each other (Hud:Hide).
	The ninth disc, in the middle, opens the strip of her own dances and poses (hero_studio, Moves), when there is a studio.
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

local Wheel = {}
Wheel.__index = Wheel

local PLACE = "feel" -- in systems/hud/src/client/Places
local DISC, RADIUS = 54, 90 -- points: eight thumbs side by side, and she is seen in the middle
local SIDE = 2 * RADIUS + DISC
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
local THUMB = 22 -- points around her that are still her: at the size of a kitten she is as small as a pea

local function finger(input: any): boolean
	return input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

function Wheel.new(ctx: any, system: any): any
	local self = setmetatable({
		ctx = ctx,
		system = system,
		Open = false,
		left = 0,
		clock = Live.Value(0),
		downs = {},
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
					self:Toggle(true)
				end
			elseif hit and not afoot then
				self:Toggle(true)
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

function Wheel:Toggle(on: boolean?)
	local open = if on == nil then not self.Open else on
	if open == self.Open or open and not self:_may() then
		return
	end
	local ctx = self.ctx
	if open then
		self.clock(0)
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
	end
	if not open then
		self.asks = nil
	end
	self.Open, self.left, self.time = open, STAYS, 0
	ctx.Stage.Sound:Play(if open then "open" else "close")
end

-- One of the eight. The ear asks first, when there is somebody to ask about.
function Wheel:_choose(id: string)
	local Hud = self.ctx:Get("Hud")
	local near = if id == "hide" and Hud and Hud.Hide then self.system:Beside(#Feelings.LIST) else {}
	self:Toggle(false)
	if #near > 0 then
		self.asks = near
		self:Toggle(true)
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

function Wheel:_build(): any
	local Kit, Make = self.ctx:Get("Hud").Kit, self.ctx.UI.Make
	local now = self.system:Feels()
	local children = {}
	local function disc(n: number, all: number, props: any)
		local way = math.rad((n - 1) * 360 / all - 90)
		props.Size, props.AnchorPoint = DISC, Vector2.new(0.5, 0.5)
		-- They fly out of her, one after the other, and a little too far.
		props.Position = function()
			local u = math.clamp((self.clock() - n * AFTER) / OUT, 0, 1) - 1
			local r = RADIUS * (1 + u * u * (2.6 * u + 1.6))
			return UDim2.new(0.5, math.cos(way) * r, 0.5, math.sin(way) * r)
		end
		children[n] = Kit.Button(props)
	end
	if self.asks then
		for n, player in self.asks do
			disc(n, #self.asks, {
				Name = "Hide_" .. player.UserId,
				Tone = "soft",
				Children = { Faces.of(self.ctx, player.UserId, DISC * 0.86) },
				Do = function()
					self:_hides(player)
				end,
			})
		end
	else
		for n, row in Feelings.LIST do
			disc(n, #Feelings.LIST, {
				Name = "Feel_" .. row.id,
				Icon = row.icon,
				Tone = if now == row.id then "main" else "soft",
				Do = function()
					self:_choose(row.id)
				end,
			})
		end
	end
	-- Dances, poses, awakenings she owns: the studio has the strip for them.
	local Studio = self.ctx:Get("HeroStudio")
	local moves = Studio and Studio.Moves
	if moves and moves.Toggle and not self.asks then
		table.insert(
			children,
			Kit.Button({
				Name = "Feel_more",
				Icon = "pose",
				Size = DISC,
				Tone = "soft",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Do = function()
					self:Toggle(false)
					moves:Toggle()
				end,
			})
		)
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
					self:Toggle(true)
				end
			end
		end
		return
	end
	self.time += dt
	if self.time < OUT + 9 * AFTER + dt then
		self.clock(self.time)
	end
	self.left -= dt
	if self.left <= 0 or not self:_may() then
		self:Toggle(false)
	end
end

return Wheel
