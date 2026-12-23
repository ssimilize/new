--[[
	Ladder: the nests of all worlds one has passed, at the thumb's side. The best one breathes, a ring runs out on it;
	then it is taken by itself. Tap another one, or walk with the keys.

		local ladder = Ladder.open(ctx, { places = 4, best = 3, size = 1.2, seconds = 4, pick = fn(nest) })
		ladder:Step(dt)   ladder:Walk(1 or -1)   ladder:Take()   ladder:Close()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local Ladder = {}
Ladder.__index = Ladder

local TALL, WIDE = 50, 208
local GAP = 26 -- under the flag of the height
local ROOM = 3 * TALL + 6 -- three at a time: more would lie over the height at the top of a phone

local function plain(UI: any, nest: number, best: any, choose: () -> ()): any
	local world = Worlds.List[nest]
	return UI.Card({
		Size = UDim2.fromOffset(WIDE - 12, TALL - 8),
		Do = choose,
		Wants = best,
		Name = "Nest" .. nest,
		Children = {
			UI.Icon("egg", { Size = 28, Position = UDim2.fromOffset(0, 5) }),
			UI.Text({
				Text = world.name,
				Raw = true,
				Style = "small",
				Align = "left",
				Position = UDim2.fromOffset(33, 2),
				Size = UDim2.fromOffset(WIDE - 94, TALL - 24),
			}),
		},
	})
end

function Ladder.open(ctx: any, options: any)
	local UI = ctx.UI
	local self = setmetatable({
		_left = options.seconds,
		_sound = ctx.Stage.Sound,
		_all = options.seconds,
		_pick = options.pick,
		_nest = Live.Value(options.best),
		_share = Live.Value(1),
		_places = options.places,
		_closed = false,
	}, Ladder)
	local eggs = ctx:Get("Eggs")
	local all = options.places * TALL + 6
	local shown = math.min(all, ROOM)

	local function rung(nest: number): any
		local function choose()
			self:_choose(nest)
		end
		local function best()
			return self._nest() == nest
		end
		return UI.Make("Frame", {
			Name = "Rung" .. nest,
			Size = UDim2.fromOffset(WIDE, TALL),
			Position = UDim2.fromOffset(0, (options.places - nest) * TALL + 4), -- the highest on top, like the tower
			BackgroundTransparency = 1,
			Children = {
				if eggs
					then eggs:Card({ Nest = nest, Size = options.size, Best = best, Do = choose })
					else plain(UI, nest, best, choose),
				UI.Make("Frame", {
					Name = "Runs",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -36, 0.5, -4),
					Size = UDim2.fromOffset(38, 38),
					ZIndex = 5,
					Visible = best,
					Children = { UI.Ring({ Value = self._share, Size = 38, Thick = 7 }) },
				}),
			},
		})
	end

	self._remove = UI.Hud:Add({
		id = "nests",
		slot = "right",
		order = 1,
		modes = { "flight" },
		build = function()
			local children = {}
			for nest = 1, options.places do
				children[nest] = rung(nest)
			end
			local list = UI.Make("ScrollingFrame", {
				Name = "Nests",
				Size = UDim2.fromOffset(WIDE, shown),
				Position = UDim2.fromOffset(0, GAP),
				CanvasSize = UDim2.fromOffset(0, all),
				CanvasPosition = function() -- the marked one in the middle, also when somebody walks with the keys
					local above = (options.places - self._nest() - 1) * TALL
					return Vector2.new(0, math.clamp(above, 0, math.max(0, all - shown)))
				end,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Children = children,
			})
			return UI.Make("Frame", {
				Name = "Ladder",
				Size = UDim2.fromOffset(WIDE, shown + GAP),
				BackgroundTransparency = 1,
				Children = { list },
			})
		end,
	})
	return self
end

function Ladder:_choose(nest: number)
	if not self._closed then
		self:Close()
		self._pick(nest)
	end
end

function Ladder:Walk(step: number)
	self._nest(math.clamp(self._nest() + step, 1, self._places))
	self._sound:Play("tick")
	self._last = nil
	self._left = self._all
end

function Ladder:Take()
	self:_choose(self._nest())
end

function Ladder:Step(dt: number)
	if self._closed then
		return
	end
	self._left -= dt
	self._share(math.clamp(self._left / self._all, 0, 1))
	local second = math.ceil(self._left)
	if second >= 1 and second <= 2 and second ~= self._last then -- soon it picks by itself
		self._last = second
		self._sound:Play("aim", { pitch = if second == 1 then 1.26 else 1 })
	end
	if self._left <= 0 then
		self:Take()
	end
end

function Ladder:Close()
	if not self._closed then
		self._closed = true
		self._remove()
	end
end

return Ladder
