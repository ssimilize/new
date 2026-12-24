--[[
	Choice: what the glass shows while it sits in her hands. Above, the hearts of its family; the next one fills while she holds
	it right. Below, when it is held: two pictures. Its lights in a hand: I keep them. Itself, large, with a heart: they go back.
	A third one between them when her basket has what it loves. No word.

		Choice.new(ctx, now, { Give = fn(back), Treat = fn(food) }) -> choice
		choice:Fill(share)          0 to 1: how far the next heart is      choice:Hearts(n)
		choice:Ask(food | nil)      the pictures come up                    choice:Done()     and go
		choice:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local Choice = {}
Choice.__index = Choice

local MIDDLE, CENTRE = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)

function Choice.new(ctx, now, does)
	local self = setmetatable({
		ctx = ctx,
		now = now,
		does = does,
		hearts = Live.Value(now.hearts),
		fill = Live.Value(0),
		asks = Live.Value(false),
		food = Live.Value(nil :: string?),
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
				Position = UDim2.fromOffset((n - 1) * 40, 0),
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
							return if n <= self.hearts()
								then 34
								else 8 + 26 * math.floor(self.fill() * 13) / 13
						end,
					}),
				},
			})
		)
	end
	return Make("Frame", {
		Name = "Hearts",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(need * 40 - 4, 36),
		Children = hearts,
	})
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
			Kit.Icon("heart", {
				Size = 30,
				On = "main",
				AnchorPoint = MIDDLE,
				Position = UDim2.fromScale(0.84, 0.16),
				ZIndex = 4,
			}),
		})
	end
	return Make("Frame", {
		Name = "Choice",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(wide - 28, size),
		Children = children,
	})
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
