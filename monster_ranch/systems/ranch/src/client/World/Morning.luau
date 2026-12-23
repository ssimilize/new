--[[
	Morning: the first time a day somebody is at home. The sun comes up, the socks fill one after the other, Big Mama yawns so that
	hats fly, the small ones stretch. No words, no list: a place that is glad.

		local morning = Morning.new(ctx, plot, { own, friends, mama() })
		morning:Wind(left)     how many flights of the morning wind are left (session.Ranch.windLeft); starts it by itself
		morning:Play()
		morning:Step(dt, me)
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Ranch.Config)
local Ranch = require(replicated.Content.Ranch)

-- What the sun does to a ranch in its first minute, on top of the morning of Stage.
local GOLD = {
	-- The sky is gold; the meadow stays green: under a gold tint it was olive.
	clock = 8.4,
	tint = Color3.fromRGB(255, 244, 228),
	shift = Color3.fromRGB(255, 214, 168),
	shade = Color3.fromRGB(196, 180, 230),
	exposure = 0.12,
	colour = 0.16,
	low = Color3.fromRGB(255, 205, 128),
	high = Color3.fromRGB(255, 190, 170),
	air = Color3.fromRGB(255, 214, 158),
	wash = 0.7,
	bloom = 0.8,
}

local Morning = {}
Morning.__index = Morning

function Morning.new(ctx: any, plot: CFrame, tools: any)
	return setmetatable({ ctx = ctx, plot = plot, tools = tools, left = 0 }, Morning)
end

-- A whole day of wind and somebody who has flown before: that is a new morning. A first visit has its own beginning.
function Morning:Wind(left: number)
	local was = self.seen
	self.seen = left
	self.left = left
	if left == Config.WIND and was ~= left and (self.ctx.Store:Get("profile.Worlds.best") or 0) > 0 then
		self.due = true
		self.tools.own:Socks(0)
	elseif not self.t and not self.due then
		self.tools.own:Socks(left)
	end
end

function Morning:Play()
	self.due = false
	self.t = 0
	self.done = {}
	self.tools.own:Socks(0)
	-- At once dark gold, then slowly day.
	local Light = self.ctx.Stage.Light
	self.light = Light:Push("morning", nil, 0)
	self.gold = Light:Push("Ranch.gold", GOLD, 0)
end

local function once(self: any, name: any, at: number, fn: () -> ())
	if self.t >= at and not self.done[name] then
		self.done[name] = true
		fn()
	end
end

function Morning:Step(dt: number, me: Vector3?)
	if self.due and me and self.tools.mama() then
		self:Play()
	end
	if not self.t then
		return
	end
	self.t += dt
	local ctx, tools = self.ctx, self.tools
	local Stage = ctx.Stage
	for index = 1, math.min(self.left, Config.WIND) do
		once(self, index, 0.7 + 0.42 * index, function()
			tools.own:Socks(index)
			Stage.Sound:Play("gust", {
				at = (self.plot * CFrame.new(-50 + index * 17, 8, -56)).Position,
				pitch = 0.9 + 0.07 * index,
				volume = 0.5,
			})
		end)
	end
	once(self, "mama", 2, function()
		local mama = tools.mama()
		if mama then
			mama:Yawn()
		end
	end)
	once(self, "small", 3.2, function()
		local friends = tools.friends
		for index, line in friends:Near((self.plot * CFrame.new(Ranch.MEADOW)).Position, 90, 8, 14) do
			local guest = friends:Take(line, 3.4 + 0.25 * index)
			if guest then
				task.delay(0.22 * index, function()
					if not guest.gone and not guest.body.gone then
						guest.body:Do("stretch", { seconds = 1.6 }):Then(function(act)
							if not act.Cut and not guest.gone then
								guest.body:Do("hop")
							end
						end)
					end
				end)
			end
		end
	end)
	once(self, "sun", 3.4, function()
		self.light:Release(5)
		self.gold:Release(5)
	end)
	if self.t > 8 or not me then
		self:_over()
	end
end

function Morning:_over()
	if self.t then
		self.t = nil
		if not self.done.sun then
			self.light:Release(1)
			self.gold:Release(1)
		end
		self.tools.own:Socks(self.left)
	end
end

function Morning:Destroy()
	self:_over()
end

return Morning
