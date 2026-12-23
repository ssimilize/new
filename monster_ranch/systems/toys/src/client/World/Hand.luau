--[[
	Hand: the player plays with one thumb. The camera looks over the grass to the giants behind the fence; the thing is in the
	hand, big before the lens. Touch the grass: a ball flies there. Pull a food to a pet: she eats it, or she does not. A
	feather or a spot of light goes where the finger goes.

		local hand = Hand.new(ctx, plot, { basket = fn })     basket(): the player wants something else
		hand:Open(kind, id)      "toy" or "food"              hand:Close()
		hand.On, hand.Thing      Live: playing; { kind, id } or false
		hand:Step(dt)
	What the pets do with it: World/Ball, World/Meal, World/Lure. Each has Down Move Up Step Clear and gets the hand.
]]

local replicated = game:GetService("ReplicatedStorage")
local Foods = require(replicated.Content.Foods)
local Live = require(replicated.Packages.Live)
local Toys = require(replicated.Content.Toys)

local Aim = require(script.Parent.Aim)
local Crew = require(script.Parent.Crew)
local GAMES = {
	ball = require(script.Parent.Ball),
	disc = require(script.Parent.Ball),
	feather = require(script.Parent.Lure),
	spot = require(script.Parent.Lure),
	food = require(script.Parent.Meal),
}
local HINTS = {
	ball = "Touch the grass to throw!",
	disc = "Touch the grass to throw!",
	feather = "Move it with your finger!",
	spot = "Move it with your finger!",
	food = "Pull it to a pet!",
}

local Hand = {}
Hand.__index = Hand

local EYE = Vector3.new(0, 14, -26) -- from what it looks at, in the frame of the plot: the giants are the horizon
local LENS = 58
local REST = Vector3.new(0, -3.1, -8.6) -- of the camera: where the thing waits
local HELD = 0.62 -- how big it is there
local SPARE = "toon/toy_ball" -- for what has no model
local FILL = 0.45 -- seconds until the next one is in the hand
local VEIL = 0.8 -- seconds between two looks at what stands before the lens

function Hand.new(ctx: any, plot: CFrame, options: any)
	local folder = Instance.new("Folder")
	folder.Name = "Toys"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		options = options,
		folder = folder,
		crew = Crew.new(ctx, plot),
		On = Live.Value(false),
		Thing = Live.Value(false),
		hint = Live.Value(false),
		look = Vector3.zero,
		want = Vector3.zero,
		near = 0.5,
		clock = 0,
		filled = 0,
		veiled = {},
		looked = 0,
		learned = {},
	}, Hand)
	return self
end

function Hand:_bar()
	local UI = self.ctx.UI
	self.ctx.Bin:Add(UI.Hud:Add({
		id = "toys_bar",
		slot = "right",
		order = 1,
		build = function()
			return UI.Column({
				Name = "ToysBar",
				Gap = 10,
				Size = UDim2.fromOffset(60, 126),
				Visible = self.On,
				Children = {
					UI.Round({
						Icon = "check",
						Name = "ToysDone",
						Kind = "main",
						Size = 56,
						LayoutOrder = 1,
						Do = function()
							self:Close()
						end,
					}),
					UI.Round({
						Icon = "bag",
						Name = "ToysBasket",
						Size = 56,
						LayoutOrder = 2,
						Do = function()
							self:Close()
							self.options.basket()
						end,
					}),
				},
			})
		end,
	}))
	self.ctx.Bin:Add(UI.Hud:Add({
		id = "toys_hint",
		slot = "top",
		order = 1,
		build = function()
			return UI.Text({
				Name = "ToysHint",
				Text = function()
					return self.hint() or ""
				end,
				Visible = function()
					return self.hint() ~= false
				end,
				Style = "head",
				On = "sky",
				Size = UDim2.fromOffset(380, 34),
			})
		end,
	}))
end

local function me(self: any): Vector3?
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	return root and self.plot:PointToObjectSpace(root.Position)
end

-- What of the ranch stands in a box, the lawn and what lies flat on it aside. Things of the kit answer no queries, so they are looked through.
function Hand:_within(box: CFrame, size: Vector3): { BasePart }
	local out = {}
	local ranch = workspace:FindFirstChild("Ranch")
	for _, part in if ranch then ranch:GetDescendants() else {} do
		if part:IsA("BasePart") and part.Transparency < 1 and part.Size.Magnitude < 30 then
			local at = box:PointToObjectSpace(part.Position)
			local wide = (size + Vector3.one * math.min(part.Size.X, part.Size.Y, part.Size.Z)) / 2
			local top = self.plot:PointToObjectSpace(part.Position).Y + part.Size.Y / 2
			if
				math.abs(at.X) < wide.X
				and math.abs(at.Y) < wide.Y
				and math.abs(at.Z) < wide.Z
				and top > 1.6
			then
				table.insert(out, part)
			end
		end
	end
	return out
end

-- The place nearby where the least stands between the lens and the grass: no flower before the eyes.
function Hand:_clearing(look: Vector3): Vector3
	local best, least = look, math.huge
	for index, x in { 0, 9, -9, 18, -18, 27, -27 } do
		local at = Vector3.new(math.clamp(look.X + x, -32, 32), 0, look.Z)
		local box = self.plot * CFrame.new(at + Vector3.new(0, 5.2, -8.5))
		-- Not far away for one blade of grass.
		local count = index * 0.8 + #self:_within(box, Vector3.new(11, 7, 17))
		if count < least then
			best, least = at, count
		end
	end
	return best
end

-- What still stands right before the lens is not seen while she plays: a lantern as big as a pet would hide the ball.
function Hand:_veil(on: boolean)
	for part in self.veiled do
		part.LocalTransparencyModifier = 0
	end
	table.clear(self.veiled)
	if on then
		local box = workspace.CurrentCamera.CFrame * CFrame.new(0, -1, -8.5)
		for _, part in self:_within(box, Vector3.new(9, 8, 14)) do
			part.LocalTransparencyModifier = 1
			self.veiled[part] = true
		end
	end
end

function Hand:Open(kind: string, id: string)
	local ctx = self.ctx
	local row = if kind == "food" then Foods.ById[id] else Toys.ById[id]
	if not row or ctx.UI.Hud.Now() ~= "ranch" then
		return
	end
	if self.On() then
		self:_clear()
	else
		local at = me(self) or Vector3.zero
		if at.Magnitude > 90 then
			return -- at a neighbour's, or in the air
		end
		self.want = Vector3.new(math.clamp(at.X * 0.6, -26, 26), 0, math.clamp(at.Z + 8, -24, 26))
		self.want = self:_clearing(self.want)
		self.look = self.want
		ctx.UI.Hud:Only("toys", { "toys_bar", "toys_hint" })
		self.camera = ctx.Stage.Camera:Take({
			name = "Toys.Hand",
			priority = 10,
			blend = 0.6,
			step = function(dt: number)
				self.look = self.look:Lerp(self.want, 1 - math.exp(-3 * dt))
				self.near += (self.crew:Near01() - self.near) * (1 - math.exp(-2.5 * dt))
				local target = self.look + Vector3.new(0, 1 + 3.5 * self.near, 0)
				return self.plot * CFrame.lookAt(target + EYE * self.near, target), LENS
			end,
		})
		self.glass = ctx.UI.Glass({
			Keys = { "Space", "ButtonA" },
			Down = function(finger)
				if not self.finger then
					self.finger = finger
					self:_play("Down")
				end
			end,
			Move = function(finger)
				if self.finger == finger then
					self:_play("Move")
				end
			end,
			Up = function(finger)
				if self.finger == finger then
					self:_play("Up")
					self.finger = nil
				end
			end,
		})
		if not self.bar then -- built when it is first needed, not at the start
			self.bar = true
			self:_bar()
		end
		self.On(true)
		ctx.Cue:Publish("Playing", true)
	end
	local mode = if kind == "food" then "food" else row.kind
	self.row = row
	self.recipe = row.world
		.. "/"
		.. (if kind == "food" then "food_" .. id else "toy_" .. string.sub(id, #row.world + 2))
	self.game = GAMES[mode].new(self, row, mode)
	self.hint(if self.learned[mode] then false else HINTS[mode])
	self.mode = mode
	self.Thing({ kind = kind, id = id })
	self:Fill(0)
	ctx.Stage.Sound:Play("pick")
end

-- The player understood it.
function Hand:Learned()
	self.learned[self.mode] = true
	self.hint(false)
end

function Hand:_play(what: string)
	local game, finger = self.game, self.finger
	if not game or not game[what] then
		return
	end
	local at, ground
	if finger.Key then
		-- A key has no place: somewhere ahead, each time a little different.
		at = nil
		ground = self.look + Vector3.new(math.sin(self.clock * 7) * 16, 0, 8 + math.cos(self.clock * 5) * 9)
	else
		at = finger.At
		ground = Aim.ground(self.plot, finger.At)
	end
	game[what](game, ground, at)
end

function Hand:_clear()
	if self.game then
		self.game:Clear()
		self.game = nil
	end
	self:Empty()
	self.finger = nil
end

function Hand:Close()
	if not self.On() then
		return
	end
	self:_clear()
	self.crew:Clear()
	self.glass()
	self:_veil(false)
	self.camera:Release(0.5)
	self.camera, self.glass = nil, nil
	self.hint(false)
	self.Thing(false)
	self.On(false)
	self.ctx.UI.Hud:Only("toys", nil)
	self.ctx.Cue:Publish("Playing", false)
end

function Hand:Destroy()
	self:Close()
	self.folder:Destroy()
end

-- ─── The thing before the lens ───────────────────────────────────────────────────────

-- The next one after so many seconds.
function Hand:Fill(seconds: number?)
	self.fills = self.clock + (seconds or FILL)
end

function Hand:Put(recipe: string, scale: number, colour: Color3?): any
	local Kit = self.ctx.World.Kit
	return Kit:Put(if Kit:Has(recipe) then recipe else SPARE, self.plot * CFrame.new(0, -40, 0), {
		scale = scale,
		parent = self.folder,
		shadow = false,
		colour = colour,
	})
end

function Hand:Drop(thing: any)
	self.ctx.World.Kit:Drop(thing)
end

function Hand:Empty()
	self.fills = nil
	if self.thing then
		self:Drop(self.thing)
		self.thing = nil
	end
end

-- Where the thing waits, in the frame of the plot. `at`: under this finger, so far from the lens.
function Hand:Rest(at: Vector2?, far: number?): Vector3
	if at then
		local from, way = Aim.ray(self.plot, at)
		return from + way * (far or 9)
	end
	return self.plot:PointToObjectSpace(workspace.CurrentCamera.CFrame * REST)
end

function Hand:Step(dt: number)
	if not self.On() then
		return
	end
	self.clock += dt
	if self.fills and self.clock >= self.fills then
		self.fills = nil
		if not self.thing then
			self.thing = self:Put(self.recipe, HELD)
			self.filled = self.clock
			self.ctx.Stage.Sound:Play("pop", { pitch = 1.2, volume = 0.5 })
		end
	end
	if self.clock >= self.looked then
		self.looked = self.clock + VEIL
		self:_veil(true)
	end
	self.crew:Step(dt, self.look)
	local place = self.game:Step(dt)
	if self.thing then
		-- It comes up from below with a swing, and never hangs quite still.
		local age = self.clock - self.filled
		local up = -4 * math.exp(-9 * age) * math.cos(age * 14)
		local still = if self.ctx.Prefs.Motion() then 1 else 0.2
		place = place
			or CFrame.new(self:Rest() + Vector3.new(0, up + 0.12 * math.sin(self.clock * 2.2) * still, 0))
				* CFrame.Angles(0, math.pi + 0.25 * math.sin(self.clock * 1.3) * still, 0)
		self.thing:PivotTo(self.plot * place)
	end
end

return Hand
