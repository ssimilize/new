--[[
	Wheel: the eight feelings (shared/Feelings) in a ring around her. Nothing of it stands on the glass: a tap on you two, the hero or the
	monster she rides, G, or the right stick pressed opens it; a feeling, a tap beside it or six seconds close it. The finger is not taken
	away from anybody: who slides, turns the camera as ever, and a thing in front of you two is touched first.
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
		elseif self.Open and input.KeyCode == Enum.KeyCode.ButtonB then
			self:Toggle(false)
		end
	end))
	bin:Add(UserInputService.InputEnded:Connect(function(input)
		local down = self.downs[input]
		self.downs[input] = nil
		if down and os.clock() - down.t < TAP and (input.Position - down.at).Magnitude < STILL then
			if self.Open then
				self:Toggle(false)
			elseif self:_hits(input.Position) then
				self:Toggle(true)
			end
		end
	end))
	bin:Add(function()
		self:Toggle(false)
	end)
	return self
end

-- Is that a tap on you two? The line from the feet of her monster to her head, as thick as the monster.
function Wheel:_hits(point: Vector3): boolean
	local ctx, walker, camera = self.ctx, self.system:Of(), Workspace.CurrentCamera
	if not walker or not walker.Hero:Ready() or not camera then
		return false
	end
	local inset = GuiService:GetGuiInset()
	local ray = camera:ViewportPointToRay(point.X + inset.X, point.Y + inset.Y)
	local Mount, Big = ctx:Get("Mount"), ctx:Get("Big")
	local critter = Mount and Mount.Body and Mount:Body()
	local head = walker.Hero:Head().Position
	local feet = if critter then critter.place.Position else walker.Hero:Feet().Position
	local thick = math.max(if critter then critter.height * 0.42 else 0, walker.Hero:Tall() * 0.35)
	-- The point of the line that comes nearest to the ray.
	local best, far = math.huge, 0
	for i = 0, 6 do
		local at = feet:Lerp(head, i / 6)
		local along = (at - ray.Origin):Dot(ray.Direction)
		local beside = (ray.Origin + ray.Direction * along - at).Magnitude
		if along > 0 and beside < best then
			best, far = beside, along
		end
	end
	if best > thick then
		return false
	end
	local thing = Big and Big.Under and Big:Under(ray.Origin, ray.Direction)
	return not thing
		or thing.key == (Mount and Mount.Lead and Mount:Lead())
		or (thing.at - ray.Origin).Magnitude > far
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
		local fine, off = pcall(ctx:Get("Hud").Put, ctx:Get("Hud"), PLACE, function()
			return self:_build()
		end)
		if not fine then
			return -- hud has no place for it
		end
		self.off = off
	elseif self.off then
		local at = GuiService.SelectedObject
		if at and self.root and at:IsDescendantOf(self.root) then
			GuiService.SelectedObject = nil
		end
		self.off()
		self.off, self.root = nil, nil
	end
	self.Open, self.left, self.time = open, STAYS, 0
	ctx.Stage.Sound:Play(if open then "open" else "close")
end

function Wheel:_build(): any
	local Kit, Make = self.ctx:Get("Hud").Kit, self.ctx.UI.Make
	local now = self.system:Feels()
	local children = {}
	for n, row in Feelings.LIST do
		local way = math.rad((n - 1) * 360 / #Feelings.LIST - 90)
		children[n] = Kit.Button({
			Name = "Feel_" .. row.id,
			Icon = row.icon,
			Size = DISC,
			Tone = if now == row.id then "main" else "soft",
			AnchorPoint = Vector2.new(0.5, 0.5),
			-- They fly out of her, one after the other, and a little too far.
			Position = function()
				local u = math.clamp((self.clock() - n * AFTER) / OUT, 0, 1) - 1
				local r = RADIUS * (1 + u * u * (2.6 * u + 1.6))
				return UDim2.new(0.5, math.cos(way) * r, 0.5, math.sin(way) * r)
			end,
			Do = function()
				self.system:Feel(row.id)
				self:Toggle(false)
			end,
		})
	end
	-- Dances, poses, awakenings she owns: the studio has the strip for them.
	local Studio = self.ctx:Get("HeroStudio")
	local moves = Studio and Studio.Moves
	if moves and moves.Toggle then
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
