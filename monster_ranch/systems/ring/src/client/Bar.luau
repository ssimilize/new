--[[
	Bar: what the glass shows of a fight beside the ladder: her power (the button of `powers`, lent), and the two of her team
	who wait, and the way out. No numbers, no words, no bar of health: stars are round the heads.

		Bar.new(ctx, show, { Power = fn(), Swap = fn(index), Leave = fn() }) -> bar      bar:Refresh()      bar:Pull(seconds)      bar:Destroy()
		bar.live = { line, size, free, states = { 4 }, hint }        Live, for the ladder of `big`
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UserInputService = game:GetService("UserInputService")

local BigRows = require(ReplicatedStorage.Content.Big)
local Live = require(ReplicatedStorage.Packages.Live)
local Laws = require(ReplicatedStorage.Systems.Ring.Laws)
local Rules = require(ReplicatedStorage.Systems.Ring.Rules)

local Bar = {}
Bar.__index = Bar

-- The first and the second who wait: Z and C, LB and RB (design/wild/HANDS.md 4).
local BENCH: { [string]: number } = { Z = 1, C = 2, ButtonL1 = 1, ButtonR1 = 2 }

-- The ribbon hangs half drawn up while they fight: where it hangs is the brow of my hill.
local REST = -1

local LETTER = { { Enum.KeyCode.Z, "LB" }, { Enum.KeyCode.C, "RB" } }

-- What stands on that key: nothing for a finger. hud knows the keyboards of the world.
local function letter(n: number): string?
	local Env = require(Players.LocalPlayer.PlayerScripts.Core.UI.Env) :: any
	if Env.Pad() then
		return LETTER[n][2]
	end
	local Hud = script.Parent.Parent:FindFirstChild("Hud")
	local Keys = Hud and Hud:FindFirstChild("Keys")
	local keys = Keys and (require(Keys) :: any)
	return if keys and keys.typing(Env) then keys.letter(LETTER[n][1]) else nil
end

function Bar.new(ctx, show, does)
	local self = setmetatable({
		ctx = ctx,
		show = show,
		does = does,
		power = Live.Value(nil :: string?),
		fill = Live.Value(0),
		heart = Live.Value(false), -- the power would bring a heart in this very beat
		pull = Live.Value(REST), -- how far the ribbon is pulled down
		bench = {}, -- [n] = Live { index, line, stars, may }
		withs = {}, -- [n] = Live: the power it adds to a duet right now, also when it sits
		live = {
			line = Live.Value("staticat"),
			size = Live.Value(0),
			free = Live.Value(0),
			states = {},
			hint = Live.Value(nil :: number?),
		},
		links = {},
		backs = {},
	}, Bar) :: any
	for n = 1, 2 do
		self.bench[n] = Live.Value(nil :: any)
		self.withs[n] = Live.Value(nil :: string?)
	end
	for size = 0, 3 do
		self.live.states[size + 1] = Live.Value("no")
	end
	self:Refresh()
	local Powers, Hud = ctx:Get("Powers"), ctx:Get("Hud")
	if Powers and Powers.Lend then
		table.insert(
			self.backs,
			Powers:Lend({
				Power = function()
					return self.power()
				end,
				Fill = function()
					return self.fill()
				end,
				Heart = function()
					return self.heart()
				end,
				Do = does.Power,
			})
		)
	else
		table.insert(
			self.links,
			UserInputService.InputBegan:Connect(function(input, taken)
				if
					not taken and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonX)
				then
					does.Power()
				end
			end)
		)
	end
	if Hud and Hud.Put then
		table.insert(
			self.backs,
			Hud:Put("wake", function()
				return Hud.Kit.Ribbon({ Do = does.Leave, Pull = self.pull })
			end)
		)
	end
	if Hud and Hud.Put and #(show:Team() or {}) > 1 then
		table.insert(
			self.backs,
			Hud:Put("ring", function()
				return self:_seats(Hud.Kit)
			end)
		)
		table.insert(
			self.links,
			UserInputService.InputBegan:Connect(function(input, taken)
				local n = BENCH[input.KeyCode.Name]

				if n and not taken then
					self:_hop(n)
				end
			end)
		)
	end
	return self
end

function Bar:_hop(n: number)
	local now = self.bench[n]()
	if now and now.may then
		self.does.Swap(now.index)
	end
end

-- The two who wait, cut from felt; whoever sits down with stars round her head is chalk.
function Bar:_seats(Kit): any
	local Make = self.ctx.UI.Make
	local children = {}
	for n = 1, 2 do
		local one = self.bench[n]
		table.insert(
			children,
			Kit.Pressable({
				Off = function()
					local now = one()
					return not now or not now.may
				end,
				Do = function()
					self:_hop(n)
				end,
			}, function(on)
				local art = Make("Frame", {
					Name = "Art",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(52, 52),
					Visible = function()
						return one() ~= nil
					end,
					Children = {
						Kit.Outline({
							Line = function()
								local now = one()
								return now and now.line
							end,
							Form = 1,
							Size = 52,
							State = function()
								local now = one()
								return if now and now.may
									then "can"
									elseif now and now.out then "chalk"
									else "no"
							end,
						}),
						-- What it would add to a duet, on its shoulder.
						function()
							local power = self.withs[n]()
							local Powers = self.ctx:Get("Powers")
							local icon = power and Powers and Powers.ICONS and Powers.ICONS[power]
							return icon
									and Kit.Icon(icon, {
										Name = "With",
										Size = 24,
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.new(1, -7, 0, 7),
										ZIndex = 6,
									})
								or nil
						end,
						function()
							local text = letter(n)
							return text
									and Kit.Label({
										Name = "Key",
										Text = text,
										Raw = true,
										Tall = 8,
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.new(0, 6, 1, -6),
										ZIndex = 6,
									})
								or nil
						end,
					},
				})

				local root = Make("TextButton", {
					Name = "Bench" .. n,
					Size = UDim2.fromOffset(56, 56),
					Position = UDim2.fromOffset((n - 1) * 64, 0),
					On = on,
					Children = { art },
				})
				return root, art
			end)
		)
	end
	return Make("Frame", {
		Name = "Bench",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(120, 56),
		Children = children,
	})
end

function Bar:Refresh()
	local show = self.show
	local side = show:Side()
	if not side then
		return
	end
	-- The word of the server is a moment late: whoever has been called back stands there already.
	local now = show.named or if side.stands > 0 then side.stands else math.max(1, side.act)
	local lead = side.team[now]
	local live = self.live
	live.line(lead and lead.line or side.line)
	live.size(show.mine)
	local law = Laws.ById[show.row.law or ""]
	live.free(
		if law and law.purse
			then lead and lead.lights or 0
			else math.max(0, BigRows.cost(side.most) - BigRows.cost(show.mine))
	)
	for size = 0, 3 do
		live.states[size + 1](show:State(size))
	end
	live.hint(show:Hint())
	self.power(lead and lead.power or nil)
	local load = law and law.load or (if show.row.kind == "wild" then Rules.WILD else Rules.CHARGE)

	self.fill(if show:CanPower() then 1 else math.min(0.99, (lead and lead.charge or side.charge) / load))
	self.heart(side.brings == true and show:CanPower())
	local n = 0
	for index, monster in side.team do
		if index ~= now and n < 2 then
			n += 1
			self.withs[n](if side.with == index and show:CanPower() then monster.power or nil else nil)
			local out = monster.stars >= (law and law.need or Rules.STARS)
			self.bench[n]({
				index = index,
				line = monster.line,
				stars = monster.stars,
				out = out,
				may = not out and show:MaySwap(index),
			})
		end
	end
end

-- Once is not enough to leave a fight on a pad: the ribbon hangs down for so long and asks for the second time.
function Bar:Pull(seconds: number)
	self.pulls = (self.pulls or 0) + 1
	local mine = self.pulls
	self.pull(1)
	self.ctx.Stage.Sound:Play("size.no", { volume = 0.5 })
	task.delay(seconds, function()
		if self.pulls == mine then
			self.pull(REST)
		end
	end)
end

function Bar:Destroy()
	self.pulls = -1
	for _, link in self.links do
		link:Disconnect()
	end
	for _, back in self.backs do
		back()
	end
	table.clear(self.links)
	table.clear(self.backs)
end

return Bar
