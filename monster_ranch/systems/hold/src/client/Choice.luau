--[[
	Choice: what the glass shows while it sits in her hands. Above, the hearts of its family; the next one fills while she holds
	it right. Below, when it is held: two pictures. Its lights in a hand: I keep them. Itself, large, with a heart: they go back.
	A third one between them when her basket has what it loves. Under the hearts stands in words how it wants to be held, then
	what is missing until it is hers, and at the end that it is (27 Dec 2026: nobody understood it from the pictures alone).

		Choice.new(ctx, now, { Give = fn(back), Treat = fn(food) }) -> choice
		choice:Fill(share)          0 to 1: how far the next heart is      choice:Hearts(n)
		choice:Fly(place, n)        n hearts come out of a place (world), fly to the next heart of the row and go in there
		choice:Step(dt)
		choice:Ask(food | nil)      the pictures come up                    choice:Done()     and go
		choice:Wants()               the words for the choice       choice:Ends(joined)     and for the good-bye
		choice:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Live = require(ReplicatedStorage.Packages.Live)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Hold.Config)

local Choice = {}
Choice.__index = Choice

local FLY, NEXT, FLYERS = 0.6, 0.07, 10 -- seconds a heart flies, seconds between two, how many there are
local STEP = 40 -- from one heart of the row to the next, points

local HOW = {
	rub = "Rub its belly",
	scratch = "Scratch it behind the ear",
	rock = "Rock it slowly, left and right",
	lift = "Lift it up, then down again",
	still = "Hold your hand on it, very still",
	tickle = "Tap where it wriggles",
	hum = "Hold it while it hums",
	look = "Stroke it while it looks away",
}

local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

function Choice.new(ctx, now, does)
	local self = setmetatable({
		ctx = ctx,
		now = now,
		does = does,
		hearts = Live.Value(now.hearts),
		fill = Live.Value(0),
		bump = Live.Value(0), -- the next heart is larger for a moment: one has flown in
		flyers = {},
		asks = Live.Value(false),
		food = Live.Value(nil :: string?),
		words = Live.Value(HOW[now.game] or HOW.rub :: any),
		backs = {},
	}, Choice) :: any
	local Hud = ctx:Get("Hud")
	if Hud and Hud.Put then
		table.insert(
			self.backs,
			Hud:Put("toast", function()
				return self:_row(Hud.Kit)
			end)
		)
	end
	return self
end

function Choice:_row(Kit): any
	local Make = self.ctx.UI.Make
	local hearts, need = {}, self.now.need
	for n = 1, need do
		table.insert(
			hearts,
			Make("Frame", {
				Name = "Heart" .. n,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset((n - 1) * STEP, 0),
				Size = UDim2.fromOffset(36, 36),
				Children = {
					Kit.Icon(
						"heart",
						{ Size = 34, On = "page", Chalk = true, AnchorPoint = MIDDLE, Position = CENTRE }
					),
					Kit.Icon("heart", {
						Name = "Full",
						On = "page",
						AnchorPoint = MIDDLE,
						Position = CENTRE,
						ZIndex = 2,
						Visible = function()
							return n <= self.hearts() or n == self.hearts() + 1 and self.fill() > 0.12
						end,
						Size = function()
							local size = if n <= self.hearts()
								then 34
								else 8 + 26 * math.floor(self.fill() * 13) / 13
							return size + (if n == math.max(1, self.goal or 1) then self.bump() else 0)
						end,
					}),
				},
			})
		)
	end
	table.clear(self.flyers)
	for n = 1, FLYERS do
		local icon = Kit.Icon("heart", {
			Name = "Flyer" .. n,
			Size = 22,
			On = "page",
			AnchorPoint = MIDDLE,
			ZIndex = 5,
			Visible = false,
		})
		self.flyers[n] = { icon = icon, t = nil }
		table.insert(hearts, icon)
	end
	table.insert(
		hearts,
		Make("Frame", {
			Name = "Words",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 40),
			Size = UDim2.fromOffset(0, 0),
			ZIndex = 4,
			Children = {
				function()
					local text = self.words()
					return text
							and Kit.Label({
								Name = "Word",
								Text = text,
								Tall = 12,
								Most = 330,
								AnchorPoint = Vector2.new(0.5, 0),
							})
						or nil
				end,
			},
		})
	)
	self.row = Make("Frame", {
		Name = "Hearts",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(need * STEP - 4, 36),
		Children = hearts,
	})
	return self.row
end

function Choice:Fly(place: Vector3, count: number)
	local camera, row = Workspace.CurrentCamera, self.row
	if not camera or not row or row.AbsoluteSize.X <= 0 then
		return
	end
	local p = camera:WorldToScreenPoint(place)
	if p.Z <= 0 then
		return
	end
	local scale = row.AbsoluteSize.X / (self.now.need * STEP - 4)
	local from = (Vector2.new(p.X, p.Y) - row.AbsolutePosition) / scale
	local wait = 0
	for n, one in self.flyers do
		if not one.t and count > 0 then
			count -= 1
			-- Not a new heart today: they only rise a little and are gone.
			self.goal = math.min(self.hearts() + 1, self.now.need)
			one.home = self.now.first
			one.from = from
			one.to = if one.home
				then Vector2.new((self.goal - 1) * STEP + 18, 18)
				else from + Vector2.new(n % 2 * 50 - 25, -46)
			one.side = (if n % 2 == 0 then 1 else -1) * (26 + n % 3 * 14)
			one.t = -wait
			wait += NEXT
		end
	end
end

function Choice:Step(dt: number)
	if self.bump() > 0 then
		self.bump(math.max(0, self.bump() - dt * 40))
	end
	for _, one in self.flyers do
		if one.t then
			one.t += dt / FLY
			local u = math.clamp(one.t, 0, 1)
			if one.t >= 1 then
				one.t = nil
				one.icon.Visible = false
				if one.home then
					self.bump(8)
				end
			else
				-- Out of its fur with a swing, slowly at first, then quickly home.
				local go = u * u * (3 - 2 * u)
				local at = one.from:Lerp(one.to, go) + Vector2.new(math.sin(u * math.pi) * one.side, 0)
				one.icon.Position = UDim2.fromOffset(at.X, at.Y)
				one.icon.Visible = one.t > 0
			end
		end
	end
end

-- One picture on a round piece of cloth.
local function picture(
	Make: any,
	Kit: any,
	name: string,
	x: number,
	size: number,
	tone: string,
	act: () -> (),
	inside: { any }
): any
	return Kit.Pressable({ Do = act }, function(on)
		table.insert(
			inside,
			1,
			Kit.Disc({ Size = size, Tone = tone, AnchorPoint = MIDDLE, Position = CENTRE, ZIndex = 0 })
		)
		local art = Make("Frame", {
			Name = "Art",
			BackgroundTransparency = 1,
			AnchorPoint = MIDDLE,
			Position = CENTRE,
			Size = UDim2.fromOffset(size, size),
			Children = inside,
		})
		local root = Make("TextButton", {
			Name = name,
			Text = "",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Position = UDim2.fromOffset(x, 0),
			Size = UDim2.fromOffset(size, size),
			On = on,
			Children = { art },
		})
		return root, art
	end)
end

function Choice:_pictures(Kit): any
	local Make, now = self.ctx.UI.Make, self.now
	local size, food = 92, self.food()
	local lights = now.lights > 0
	local children, wide = {}, 0
	local function add(name: string, tone: string, act: () -> (), inside: { any })
		table.insert(children, picture(Make, Kit, name, wide, size, tone, act, inside))
		wide += size + 28
	end
	local hand = {
		Kit.Icon("hand", {
			Size = 46,
			On = "soft",
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(0.5, 0.54),
			ZIndex = 2,
		}),
	}
	for n = 1, math.min(now.lights, 8) do
		local a = (n - 0.5) / math.min(now.lights, 8) * 2 * math.pi
		table.insert(
			hand,
			Kit.Bead({
				Size = 13,
				Free = true,
				AnchorPoint = MIDDLE,
				Position = UDim2.new(0.5, math.cos(a) * 35, 0.5, math.sin(a) * 35),
				ZIndex = 3,
			})
		)
	end
	add("Keep", "soft", function()
		self.does.Give(false)
	end, hand)
	if food then
		add("Treat", "soft", function()
			self.does.Treat(food)
		end, { self:_food(food) })
	end
	if lights then
		add("Back", "main", function()
			self.does.Give(true)
		end, {
			Kit.Outline({
				Line = now.line,
				Form = now.size + 1,
				Size = 74,
				State = "now",
				AnchorPoint = MIDDLE,
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 2,
			}),
			self:_badge(Kit),
		})
	end
	return Make("Frame", {
		Name = "Choice",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(wide - 28, size),
		Children = children,
	})
end

-- What giving it back brings: its heart, or, when it has given that for a loved pop already, one of its favourite treats.
function Choice:_badge(Kit): any
	local now = self.now
	local place = { AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.84, 0.16), ZIndex = 4 }
	if now.gift then
		return nil -- it brings one already
	elseif now.pleased and now.first and not now.spare then
		return nil -- its treat of today is eaten
	elseif now.pleased and now.first then
		local food = self:_food(Config.favourite(now.line))
		food.Name, food.Size, food.Position, food.ZIndex = "Gift", UDim2.fromOffset(40, 40), place.Position, 4
		return food
	end
	place.Size, place.On = 30, "main"
	return Kit.Icon("heart", place)
end

-- The thing itself in a small window.
function Choice:_food(food: string): any
	local Foods = require(ReplicatedStorage.Content.Foods)
	local Make = self.ctx.UI.Make
	local thing = self.ctx.World.Kit:Get(Foods.ById[food].world .. "/food_" .. food)
	thing:PivotTo(CFrame.new())
	local camera = Make(
		"Camera",
		{ FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(1.6, 2.2, 6), Vector3.new(0, 0.9, 0)) }
	)
	return Make("ViewportFrame", {
		Name = "Food",
		BackgroundTransparency = 1,
		AnchorPoint = MIDDLE,
		Position = CENTRE,
		Size = UDim2.fromScale(0.8, 0.8),
		ZIndex = 2,
		CurrentCamera = camera,
		Children = { camera, thing },
	})
end

function Choice:Fill(share: number)
	local step = math.floor(share * 40) / 40
	if step ~= self.filled then
		self.filled = step
		self.fill(step)
	end
end

function Choice:Hearts(n: number)
	self.hearts(n)
	self.fill(0)
end

-- What is missing until it is hers.
local function missing(self): any
	local lacks = self.now.need - self.hearts()
	return if lacks == 1
		then "One more heart and it is yours"
		else { "%s more hearts and it is yours", lacks }
end

function Choice:Wants()
	self.words(if self.now.lights > 0 then "Give its light back: that is worth a heart" else missing(self))
end

function Choice:Ends(joined: boolean)
	local row = Lines.ById[self.now.line]
	if joined then
		self.words({ "%s is yours!", row.name })
	elseif self.now.first then
		self.words(missing(self))
	else
		self.words("It has met you today. Look for another one")
	end
end

function Choice:Ask(food: string?)
	self:Done()
	self.food(food)
	local Hud = self.ctx:Get("Hud")
	if Hud and Hud.Put then
		self.remove = Hud:Put("ring", function()
			return self:_pictures(Hud.Kit)
		end)
	end
end

function Choice:Done()
	if self.remove then
		self.remove()
		self.remove = nil
	end
end

function Choice:Destroy()
	self:Done()
	for _, back in self.backs do
		back()
	end
	table.clear(self.backs)
end

return Choice
