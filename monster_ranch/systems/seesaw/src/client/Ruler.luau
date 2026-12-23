--[[
	Ruler: the pole of nine worlds beside the seesaw. A flag at the height of the next jump, a pale one where it would be
	after feeding the jar, the next world above them, and at most two ways to get there, as pictures.

		local ruler = Ruler.new(ctx, stage)      stage = { plot, signs, height, fed, goal } (Live)
		ruler:Step(dt)     ruler:Destroy()
	Above the Moon the scale moves on: the pole always shows nine places, the next one among them.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Live = require(ReplicatedStorage.Packages.Live)
local Spring = require(ReplicatedStorage.Packages.Spring)
local Text = require(ReplicatedStorage.Packages.Text)

local SHOWN = 9
local TALL = Ranch.RULER_STUDS / SHOWN
local FOOT = 1.1
local NEAR = 0.34 -- so close (in worlds) the next one cannot wait
local PALE = Color3.fromRGB(150, 220, 255)

-- What a live value holds now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local Ruler = {}
Ruler.__index = Ruler

local function see(thing: any, share: number)
	local parts = if thing:IsA("BasePart") then { thing } else thing:GetDescendants()
	for _, part in parts do
		if part:IsA("BasePart") then
			part.Transparency = share
		end
	end
end

function Ruler.new(ctx: any, stage: any)
	local self = setmetatable({
		ctx = ctx,
		stage = stage,
		base = stage.plot * CFrame.new(Ranch.RULER),
		panels = {},
		low = -1,
		flag = Spring.new(0, 1.6, 0.5),
		ghost = Spring.new(0, 1.2, 0.8),
		best = Spring.new(0, 1.4, 0.45),
		passed = 0,
		wait = 0,
		room = Live.Value(true),
		time = 0,
		dirty = true,
	}, Ruler)
	local Kit = ctx.World.Kit
	self.folder = Instance.new("Folder")
	self.folder.Name = "Ruler"
	self.folder.Parent = workspace
	self.foot = Kit:Put("toon/ruler", self.base, { parent = self.folder })
	self.top =
		Kit:Put("toon/ruler_top", self.base * CFrame.new(0, FOOT + SHOWN * TALL, 0), { parent = self.folder })
	self.hero = Kit:Put("toon/best", self.base, { parent = self.folder })
	self.pointer = Kit:Put("toon/flag", self.base, { parent = self.folder })
	self.shade = Kit:Put("toon/flag", self.base, { parent = self.folder, colour = PALE, shadow = false })
	see(self.shade, 0.45)
	self.unwatch = Kit:Watch(self.shade, function(gone)
		if not gone then
			see(self.shade, 0.45)
		end
	end)
	self.mark = self:_anchor("Mark")
	self.next = self:_anchor("Next")
	self.low_ = self:_anchor("NextLow") -- on the pole at the place of the goal, but under the star counter
	local _, stop = Live.Scope(function()
		self:_signs()
		return nil
	end)
	self.stop = stop
	return self
end

function Ruler:_anchor(name: string): any
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Transparency = 1
	part.Size = Vector3.one * 0.1
	part.CFrame = self.base
	part.Parent = self.folder
	return part
end

local function face(ctx: any, line: string, size: number, x: number): any
	local store = ctx.Store:Get("profile.Pets.pets")
	local pet = store and store[line]
	local form = Laws.form(if pet then Laws.kg(pet.eaten or 0, pet.rank) else 20)
	return ctx.UI.Portrait({
		Pet = { line = line, form = form },
		Size = size,
		Position = UDim2.fromOffset(x, 4),
	})
end

-- One way to the next world, without a word.
function Ruler:_way(way: any, y: number): any
	local UI = self.ctx.UI
	local children = {}
	local function icon(name: string, x: number, size: number?)
		local tall = size or 26
		table.insert(
			children,
			UI.Icon(name, { Size = tall, Position = UDim2.fromOffset(x, (42 - tall) / 2) })
		)
	end
	local function number(text: string, x: number, wide: number)
		table.insert(
			children,
			UI.Text({
				Text = text,
				Raw = true,
				Style = "head",
				On = "dark",
				Align = "left",
				Position = UDim2.fromOffset(x, 4),
				Size = UDim2.fromOffset(wide, 34),
			})
		)
	end
	if way.kind == "fly" then
		icon("rocket", 4)
		if way.rings > 0 then
			icon("ring", 40)
			number(tostring(way.rings), 70, 40)
		else
			icon("check", 40)
		end
	elseif way.kind == "alone" then
		icon("feather", 4)
		icon("cross", 40)
	elseif way.kind == "join" then
		table.insert(children, face(self.ctx, way.line, 36, 2))
		icon("arrowRight", 42, 22)
		icon("jump", 72)
	elseif way.kind == "place" then
		icon("plus", 2, 22)
		icon("paw", 28)
		icon("star", 60, 20)
		number(Text.stars(way.stars), 82, 46)
	else
		table.insert(children, face(self.ctx, way.line, 36, 2))
		icon("bowl", 40, 22)
		icon("star", 66, 18)
		number(Text.stars(way.stars), 86, 44)
	end
	return UI.Make("Frame", {
		Name = "Way_" .. way.kind,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, y),
		Size = UDim2.fromOffset(132, 42),
		Children = children,
	})
end

function Ruler:_signs()
	local ctx, stage = self.ctx, self.stage
	local UI = ctx.UI
	local home = Live.Map(function()
		return UI.Hud.Current() == "ranch"
	end)
	UI.Touch({
		At = self.mark,
		Size = 9,
		Far = 170,
		Near = 12,
		Icon = "tower",
		Name = "Ruler",
		Do = function()
			if ctx.Router:Has("Worlds.Tower") then
				ctx.Router:Open("Worlds.Tower")
			else
				-- Nothing behind it yet: the flag waves.
				self.flag:Kick(1.5)
				ctx.Stage.Sound:Play("nope", { at = self.mark.Position })
			end
		end,
	})
	local metres = Live.Map(function()
		return Text.height(stage.height())
	end)
	-- Beside the post its two signs speak together, one over the other. From afar the arrow alone shows the height.
	local wide = stage.signs:Add(self.next)
	Live.Effect(function()
		if not home() or not wide() then
			return
		end
		UI.Bubble({
			At = self.mark,
			Side = "right",
			Kind = "main",
			Far = 170,
			Size = Vector2.new(98, 40),
			Children = {
				UI.Text({
					Text = metres,
					Raw = true,
					Style = "head",
					On = "main",
					Position = UDim2.fromOffset(4, 3),
					Size = UDim2.new(1, -8, 0, 34),
				}),
			},
		})
	end)
	-- The goal changes with every mouthful; the card is made anew only when it says something else.
	local word = Live.Map(function()
		local goal = stage.goal()
		local parts = { tostring(goal.place) }
		for _, way in goal.ways do
			table.insert(
				parts,
				way.kind
					.. (way.line or "")
					.. (way.rings or "")
					.. (if way.stars then Text.stars(way.stars) else "")
			)
		end
		return table.concat(parts, " ")
	end)
	Live.Effect(function()
		if not home() then
			return
		end
		word()
		local goal = peek(stage.goal)
		if not wide() then
			-- From afar one picture, on the pole itself: beside it the feather and the head of the player are in the way.
			-- The numbers wait for whoever comes closer.
			stage.signs:Round(self.low_, "flag", { Far = 150 })
			return
		end
		local children = {
			UI.Icon("flag", { Size = 24, Position = UDim2.fromOffset(8, 5) }),
			UI.Text({
				Text = Text.height(goal.metres),
				Raw = true,
				Style = "head",
				On = "dark",
				Align = "left",
				Position = UDim2.fromOffset(38, 2),
				Size = UDim2.fromOffset(98, 32),
			}),
		}
		for index, way in goal.ways do
			table.insert(children, self:_way(way, 34 + (index - 1) * 42))
		end
		-- On the far side of the post, over the height: on the other side stands whoever wants to jump.
		local tall = 40 + 42 * #goal.ways
		-- Where the glass ends there it changes sides, a little higher than the mark, over the heads.
		local right = self.room()
		local card = UI.Bubble({
			At = if right then self.mark else self.next,
			Side = if right then "right" else "left",
			Kind = "dark",
			String = true,
			Far = 150,
			Size = Vector2.new(144, tall),
			Children = children,
		})
		card.SizeOffset = Vector2.new(
			if right then 0.5 else -0.5,
			(if right then tall / 2 + 30 else 12) / card.Size.Y.Offset
		)
	end)
end

-- Nine places from `low` + 1 on.
function Ruler:_paint(low: number)
	local Kit = self.ctx.World.Kit
	for _, panel in self.panels do
		Kit:Drop(panel)
	end
	for index = 1, SHOWN do
		self.panels[index] = Kit:Put(
			"toon/ruler_" .. Laws.art(low + index),
			self.base * CFrame.new(0, FOOT + (index - 1) * TALL, 0),
			{ parent = self.folder }
		)
	end
	if self.low >= 0 then
		local middle = (self.base * CFrame.new(0, 20, 0)).Position
		self.ctx.Stage.Sound:Play("trick.float", { at = middle, volume = 0.5 })
		self.ctx.Stage.Fx:Burst("evolve", middle, { size = 3 })
	end
	self.low = low
end

function Ruler:_y(z: number): number
	return FOOT + math.clamp(z - self.low, 0, SHOWN) * TALL
end

function Ruler:_record(): number
	return Laws.z(self.ctx.Store:Get("profile.Worlds.best") or 0)
end

-- The carved one stands at the height of the best flight and hops on every fourth beat; a new record throws him up.
function Ruler:_hero(dt: number)
	local best = self.best
	local goal = self:_record()
	if goal > best.Goal + 0.001 then
		best:Kick(1.2)
		self.ctx.Stage.Sound:Play("squeak", { at = self.hero:GetPivot().Position })
	end
	best.Goal = goal
	best:Step(dt)
	local beat = self.ctx.Stage.Beat() / 4 % 1
	local up = if beat < 0.12 then math.sin(beat / 0.12 * math.pi) else 0
	if up == self.up and best:Asleep() and self.low == self.stood then
		return
	end
	self.up, self.stood = up, self.low
	self.hero:PivotTo(
		self.base
			* CFrame.new(-2.2, self:_y(best.Position) + 0.3 + 0.35 * up, 0)
			* CFrame.Angles(0, 0, 0.06 * up)
	)
end

-- Is there room for a card on the far side of the post? Looked at now and then, with a little patience.
function Ruler:_look(dt: number)
	self.wait -= dt
	local camera = workspace.CurrentCamera
	if self.wait > 0 or not camera then
		return
	end
	self.wait = 0.4
	local at = camera:WorldToViewportPoint(self.mark.Position)
	local need = 190 -- a bubble is as many points wide on every glass
	self.room(at.X + need + (if peek(self.room) then 0 else 40) < camera.ViewportSize.X)
end

function Ruler:Step(dt: number)
	self:_look(dt)
	local stage = self.stage
	local z, fed = Laws.z(peek(stage.height)), Laws.z(peek(stage.fed))
	local goal = peek(stage.goal).place
	local low = math.max(0, math.ceil(math.max(z + 0.001, goal)) - SHOWN)
	if low ~= self.low then
		self:_paint(low)
		self.dirty = true
	end
	self.time += dt
	if self.first == nil then
		self.first = true
		self.flag:Set(z)
		self.ghost:Set(fed)
		self.best:Set(self:_record())
		self.passed = Laws.place(peek(stage.height))
	end
	self.flag.Goal, self.ghost.Goal = z, math.max(fed, z)
	self:_hero(dt)
	local near = goal - 1 - z < NEAR
	if near and self.panels[goal - low] and self.ctx.UI.Hud.Current() == "ranch" then
		-- The next world cannot wait: it leans out of the pole, on the beat.
		local beat = self.ctx.Stage.Beat()
		local out = math.max(0, math.sin(beat * math.pi)) * 0.7
		self.panels[goal - low]:PivotTo(
			self.base
				* CFrame.new(0, FOOT + (goal - low - 1) * TALL, out)
				* CFrame.Angles(0, 0, 0.035 * math.sin(beat * math.pi))
		)
	end
	if not self.dirty and self.flag:Asleep() and self.ghost:Asleep() then
		return
	end
	self.dirty = false
	self.flag:Step(dt)
	self.ghost:Step(dt)
	-- A click for every world the flag climbs past.
	local place = math.floor(math.max(0, self.flag.Position)) + 1
	if place > self.passed then
		self.ctx.Stage.Sound:Play("ratchet", { at = self.mark.Position })
		self.ctx.Stage.Fx:Burst("stars", self.mark.Position, { size = 3 })
	end
	self.passed = place
	local wag = math.rad(math.clamp(self.flag.Velocity * 30, -25, 25))
	local at = self.base * CFrame.new(2.1, self:_y(self.flag.Position), 0.9)
	self.pointer:PivotTo(at * CFrame.Angles(0, 0, wag))
	self.mark.CFrame = at * CFrame.new(5.4, 0, 0)
	local apart = self.ghost.Position - self.flag.Position > 0.03
	self.shade:PivotTo(self.base * CFrame.new(1.8, if apart then self:_y(self.ghost.Position) else -20, 0.6))
	self.next.CFrame = self.base * CFrame.new(-2.2, self:_y(goal - 1) + 2.5, 0.8)
	self.low_.CFrame = self.base * CFrame.new(0, math.min(self:_y(goal - 1) + 2.5, 15), 0.8)
end

function Ruler:Destroy()
	self.stop()
	self.unwatch()
	local Kit = self.ctx.World.Kit
	for _, thing in self.panels do
		Kit:Drop(thing)
	end
	Kit:Drop(self.foot)
	Kit:Drop(self.top)
	Kit:Drop(self.hero)
	Kit:Drop(self.pointer)
	see(self.shade, 0)
	Kit:Drop(self.shade)
	self.folder:Destroy()
end

-- What stands at a place, for texts of specs.
function Ruler.nameOf(place: number): string
	return Worlds.List[Laws.art(place)].name
end

return Ruler
