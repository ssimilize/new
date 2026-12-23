--[[
	Shelf: the medals as things. Nine cups on two shelves, eight pictures of first times over them, a pennant for each world that
	is open, and a post that measures the heaviest pet in her true size.

		local shelf = Shelf.new(ctx, plot, own)      own = false: the shelf of a neighbour, cups only, nothing to touch
		shelf:Cups("120340010")                      one digit a family: Rules.cups. A better one drops in with a thud
		shelf:Got(got, quiet)                        pictures, pennants and post (own)
		shelf:Step(dt)      shelf:Ready() -> boolean      shelf:Destroy()
		shelf.Middle        a part in the middle of it, for a finger

	Two things a frame are built, never more.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Spring = require(ReplicatedStorage.Packages.Spring)
local Text = require(ReplicatedStorage.Packages.Text)
local shared = ReplicatedStorage.Systems.Milestones
local Config = require(shared.Config)
local Medals = require(shared.Medals)

local Shelf = {}
Shelf.__index = Shelf

local A_FRAME = 2
local METAL = {
	Color3.fromRGB(255, 158, 92), -- bronze
	Color3.fromRGB(240, 243, 248), -- silver
	Color3.fromRGB(255, 214, 40), -- gold
	Color3.fromRGB(255, 178, 240), -- a star: pink gold, and it sparkles
}
local FACE = Font.new("rbxasset://fonts/families/FredokaOne.json")
local INK = Color3.fromRGB(74, 44, 30)
local FROM_ABOVE = 5 -- studs a new thing falls
local POST = Vector3.new(-14.3, 0, 0.9)
local PIECE = 4
local S = Config.SCALE

-- Where the cups stand: five below, four above. The front is +z.
local CUPS: { Vector3 } = {}
for index = 1, 9 do
	CUPS[index] = if index <= 5
		then Vector3.new((index - 3) * 2.85, 1.3, 1.35) * S
		else Vector3.new((index - 7.5) * 3, 5, 1.35) * S
end
local function picture(index: number): CFrame
	local x = (index - 4.5) * 1.78
	return CFrame.new(Vector3.new(x, 13.5 - 0.02 * x * x, 0.95) * S)
		* CFrame.Angles(0, 0, math.rad(4 * math.sin(index * 2.6)))
end
local function pennant(index: number): CFrame
	local x = (index - 4.5) * 1.75
	return CFrame.new(Vector3.new(x, 10.5 - 0.02 * x * x, 2.1) * S) * CFrame.Angles(math.rad(-6), 0, 0)
end

function Shelf.new(ctx: any, plot: CFrame, own: boolean)
	local self = setmetatable({
		ctx = ctx,
		own = own,
		at = plot * CFrame.new(Config.WALL) * CFrame.Angles(0, math.rad(Config.TURN), 0),
		folder = Instance.new("Folder"),
		line = {},
		cups = {},
		falls = {},
		have = {},
		time = 0,
	}, Shelf)
	self.folder.Name = "Medals"
	self.folder.Parent = workspace
	self:_later(function()
		self:_put("toon/mile_shelf", CFrame.identity, { scale = S })
	end)
	if own then
		local part = Instance.new("Part")
		part.Name = "Middle"
		part.Anchored, part.Transparency = true, 1
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Size = Vector3.one * 0.1
		part.CFrame = self.at * CFrame.new(0, 7 * S, 1.5)
		part.Parent = self.folder
		self.Middle = part
		-- Nobody walks through it.
		local wall = Instance.new("Part")
		wall.Name = "Wall"
		wall.Anchored, wall.Transparency = true, 1
		wall.CanCollide, wall.CanQuery, wall.CanTouch, wall.CastShadow = true, false, false, false
		wall.Size = Vector3.new(15.5, 12, 2.6) * S
		wall.CFrame = self.at * CFrame.new(0, 6 * S, 0.9 * S)
		wall.Parent = self.folder
	end
	return self
end

function Shelf:_later(fn: () -> ())
	table.insert(self.line, fn)
end

function Shelf:Ready(): boolean
	return #self.line == 0
end

function Shelf:_put(name: string, at: CFrame, options: any?): any
	local o = options or {}
	o.parent = self.folder
	return self.ctx.World.Kit:Put(name, self.at * at, o)
end

-- It comes from above, lands with a thud and nods a little.
function Shelf:_drop(thing: any, at: CFrame, power: number)
	local spring = Spring.new(FROM_ABOVE, 1.7, 0.42)
	spring.Goal = 0
	table.insert(self.falls, { thing = thing, at = at, spring = spring, power = power, t = 0 })
	thing:PivotTo(self.at * CFrame.new(0, FROM_ABOVE, 0) * at)
end

-- ─── Cups ────────────────────────────────────────────────────────────────────────────

function Shelf:Cups(digits: string, quiet: boolean?)
	for index, family in Medals.List do
		local metal = tonumber(string.sub(digits, index, index)) or 0
		local old = self.cups[index]
		if metal > 0 and (not old or old.metal ~= metal) then
			local cup = { metal = metal } :: any
			self.cups[index] = cup
			self:_later(function()
				if old and old.thing then
					self:_forget(old.thing)
					self.ctx.World.Kit:Drop(old.thing)
				end
				local at = CFrame.new(CUPS[index]) * CFrame.Angles(0, math.rad(5 * math.sin(index * 2)), 0)
				cup.thing = self:_put(
					"toon/mile_cup_" .. family.id,
					at,
					{ colour = METAL[metal], shadow = self.own, scale = S }
				)
				cup.at = at
				if not quiet then
					self:_drop(cup.thing, at, 1)
				end
			end)
		end
	end
end

function Shelf:_forget(thing: any)
	for index = #self.falls, 1, -1 do
		if self.falls[index].thing == thing then
			table.remove(self.falls, index)
		end
	end
end

-- ─── Pictures, pennants, post ────────────────────────────────────────────────────────

local function sheet(part: any, dots: number): any
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Sheet"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = dots
	gui.LightInfluence = 0.5
	gui.MaxDistance = 110
	gui.Parent = part
	return gui
end

local function plate(folder: any, size: Vector3, cframe: CFrame): any
	local part = Instance.new("Part")
	part.Name = "Plate"
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Transparency = 1
	part.Size, part.CFrame = size, cframe
	part.Parent = folder
	return part
end

function Shelf:_picture(index: number, stat: string, quiet: boolean?)
	local at = picture(index)
	local frame = self:_put("toon/mile_frame", at, { scale = S })
	local part = plate(self.folder, Vector3.new(1.5, 1.5, 0.1) * S, self.at * at * CFrame.new(0, 0, 0.12 * S))
	local gui = sheet(part, 50 / S)
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.fromScale(1, 1)
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Color3.fromHSV((0.53 + index * 0.13) % 1, 0.42, 1)
	back.Parent = gui
	local UI = self.ctx.UI
	table.insert(
		self.stops,
		UI.Mount(back, function()
			return UI.Icon(Medals.ByStat[stat].icon, {
				Size = 58,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			})
		end)
	)
	if not quiet then
		self:_drop(frame, at, 0.5)
	end
end

-- The mark of a weight, as high as a pet of this weight really is.
function Shelf:_mark(kg: number, reached: boolean, quiet: boolean?)
	local high = Laws.bodyStuds(kg)
	local at = CFrame.new(POST + Vector3.new(0.35, high, 0.55))
	local mark = self:_put("toon/mile_mark", at, {
		colour = if reached then METAL[3] else Color3.fromRGB(196, 205, 222),
		shadow = false,
	})
	local part = plate(self.folder, Vector3.new(3.2, 1.2, 0.1), self.at * at * CFrame.new(2.5, 0, 0.26))
	local label = Instance.new("TextLabel")
	label.Name = "Weight"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = FACE
	label.TextScaled = true
	label.TextColor3 = INK
	label.TextTransparency = if reached then 0 else 0.35
	label.Text = Text.weight(kg)
	label.Parent = sheet(part, 30)
	if reached and not quiet then
		self:_drop(mark, at, 0.7)
	end
	return { mark, part }
end

function Shelf:_post(steps: number, quiet: boolean?)
	local ladder = Medals.ByStat.kg.steps
	-- The post ends over the next mark: there is always one more.
	local high = Laws.bodyStuds(ladder[math.min(steps + 1, #ladder)]) + 1.2
	for piece = (self.pieces or 0) + 1, math.ceil(high / PIECE) do
		self.pieces = piece
		self:_later(function()
			local at = CFrame.new(POST + Vector3.new(0, (piece - 1) * PIECE, 0))
			local post = self:_put("toon/mile_post", at, { shadow = piece < 4 })
			if not quiet then
				self:_drop(post, at, 0.8)
			end
		end)
	end
	self:_later(function()
		if self.next then
			self.ctx.World.Kit:Drop(self.next[1])
			self.next[2]:Destroy()
			self.next = nil
		end
		for step = (self.marks or 0) + 1, steps do
			self:_mark(ladder[step], true, quiet)
		end
		self.marks = steps
		if ladder[steps + 1] then
			self.next = self:_mark(ladder[steps + 1], false)
		end
	end)
end

function Shelf:Got(got: { [string]: number }, quiet: boolean?)
	local have = self.have
	self.stops = self.stops or {}
	for index, stat in Medals.FIRSTS do
		if (got[stat] or 0) > 0 and not have[stat] then
			have[stat] = true
			self:_later(function()
				self:_picture(index, stat, quiet)
			end)
		end
	end
	for index = 1, math.min(got.place or 0, 8) do
		if index > (have.pennants or 0) then
			have.pennants = index
			self:_later(function()
				local at = pennant(index)
				local flag = self:_put("toon/mile_pennant", at, {
					colour = Worlds.List[index + 1].skin.main,
					scale = S,
					shadow = false,
				})
				self.ctx.World.Life:Add(flag, { swing = 5, period = 4, phase = index / 8 })
			end)
		end
	end
	if have.kg ~= (got.kg or 0) then
		have.kg = got.kg or 0
		self:_post(have.kg, quiet)
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Shelf:Step(dt: number)
	for _ = 1, A_FRAME do
		local fn = table.remove(self.line, 1)
		if fn then
			fn()
		end
	end
	for index = #self.falls, 1, -1 do
		local fall = self.falls[index]
		fall.t += dt
		local before = fall.spring.Position
		local y = fall.spring:Step(dt)
		-- It cannot go through the shelf: what is left of the swing makes it nod.
		if before > 0 and y <= 0 and not fall.landed then
			fall.landed = true
			if self.own then
				local Stage = self.ctx.Stage
				local at = (self.at * fall.at).Position
				Stage.Sound:Play("clunk", { at = at, volume = fall.power })
				Stage.Fx:Burst("dust", at, { size = 0.8 * fall.power })
				Stage.Fx:Burst("sparkle", at + Vector3.new(0, 1.5, 0), { size = 1.4 * fall.power })
			end
		end
		local nod = if fall.landed then y * 5 else 0
		fall.thing:PivotTo(
			self.at
				* CFrame.new(0, if fall.landed then math.abs(y) * 0.25 else math.max(0, y), 0)
				* fall.at
				* CFrame.Angles(0, 0, math.rad(nod))
		)
		if fall.t > 3 then
			fall.thing:PivotTo(self.at * fall.at)
			table.remove(self.falls, index)
		end
	end
	-- A star cup glitters now and then.
	self.time += dt
	if self.own and self.time > 2.2 then
		self.time = 0
		self.turn = ((self.turn or 0) % #CUPS) + 1
		local cup = self.cups[self.turn]
		if cup and cup.metal >= 3 and cup.thing then
			self.ctx.Stage.Fx:Burst(
				"sparkle",
				(self.at * CFrame.new(CUPS[self.turn] + Vector3.new(0, 2, 0.4))).Position,
				{ size = 0.7 }
			)
		end
	end
end

function Shelf:Destroy()
	for _, stop in self.stops or {} do
		stop()
	end
	self.line = {}
	for _, thing in self.folder:GetChildren() do
		if thing.Name ~= "Plate" and thing.Name ~= "Wall" and thing.Name ~= "Middle" then
			self.ctx.World.Kit:Drop(thing)
		end
	end
	self.folder:Destroy()
end

return Shelf
