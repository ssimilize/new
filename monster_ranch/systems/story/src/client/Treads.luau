--[[
	Treads: the footprints one has to do something at (Config.PRINTS), all that is the same in every land: when it is there, what is
	pressed, the prompt that has the right body, and when the film of it runs. What it looks like is a show, one a land.

		local treads = Treads.new(ctx, parent, land, hearts() -> number, Show, spark)
		treads:Down({ ["1"] = true })             the server says which stands are pressed (event Tread)
		treads:Step(dt, feet, size)
		treads.show:Play()                        once more (pictures)
		treads:Destroy()

		Show.new({ ctx, parent, rule, spark, height(x, z) }) -> show
		show:Step(dt, { ready, found, down, feet })   while the camera is near and there is something to be seen
		Show.STANDS = true                        something of it always stands there: Step comes also before it is ready
		show:Press(n)   show:Reset()              a stand went down; all came up again
		show:Play()                               somebody has found it: the film, beside which she keeps her hands
		show:Clear()                              the camera is far away
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Hands = require(script.Parent.Hands)

local SEEN = 640
local NEAR = 8 -- studs around a place for a kitten where the prompt is already there

local Treads = {}
Treads.__index = Treads

function Treads.new(
	ctx: any,
	parent: Instance,
	land: string,
	hearts: () -> number,
	Show: any,
	spark: any
): any
	local rule = Config.PRINTS[land]
	return setmetatable({
		ctx = ctx,
		land = land,
		stands = Show.STANDS,
		hearts = hearts,
		rule = rule,
		hands = Hands.new(ctx),
		down = {},
		found = nil, -- not looked yet
		show = Show.new({
			ctx = ctx,
			parent = parent,
			rule = rule,
			spark = spark,
			height = function(x: number, z: number): number
				return math.max(ctx:Get("Land"):Height(x, z), 0)
			end,
		}),
	}, Treads)
end

function Treads:Down(down: { [string]: boolean })
	local was = self.down
	self.down = down
	if not self.near then
		return
	end
	for n in self.rule.stands do
		if down[tostring(n)] and not was[tostring(n)] then
			self.show:Press(n)
		end
	end
	if
		next(down) == nil
		and next(was) ~= nil
		and self.ctx.Store:Get("profile.Story.prints." .. self.land) ~= true
	then
		self.show:Reset()
	end
end

-- She stands on it in another body: the prompt has the right one. One after the other: only for the next. A large body does not get
-- close to a place for a kitten, so that one is offered from further away.
function Treads:_prompts(ready: boolean, feet: Vector3?, size: number)
	local next_ = 1
	while self.down[tostring(next_)] do
		next_ += 1
	end
	for n, stand in self.rule.stands do
		local near = {
			x = stand.x,
			z = stand.z,
			size = stand.size,
			r = stand.r + (if stand.size == 0 then NEAR else 0),
		}
		local on = ready
			and feet ~= nil
			and size ~= stand.size
			and (self.rule.holds ~= nil or n == next_)
			and Rules.stand({ near }, feet.X, feet.Z, stand.size) ~= nil
		self.hands:Offer("tread_" .. self.land .. n, on, function()
			return {
				icon = "paw",
				x = stand.x,
				z = stand.z,
				up = 6,
				reach = near.r + 4,
				order = 4,
				fn = function()
					local Big = self.ctx:Get("Big")
					if Big then
						Big:Tap(stand.size)
					end
				end,
			}
		end)
	end
end

function Treads:Step(dt: number, feet: Vector3?, size: number)
	local heel = self.rule.heel
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = Vector3.new(eye.X - heel.x, 0, eye.Z - heel.z).Magnitude < SEEN
	local found = self.ctx.Store:Get("profile.Story.prints." .. self.land) == true
	if self.found == false and found and near then
		self.show:Play()
	end
	self.found = found
	local ready = not found and self.hearts() >= Config.PRINT
	near = near and (ready or found or self.stands == true)
	if near then
		self.show:Step(dt, { ready = ready, found = found, down = self.down, feet = feet })
		self:_prompts(ready, feet, size)
	elseif self.near then
		self.show:Clear()
		self.hands:Clear()
	end
	self.near = near
end

function Treads:Destroy()
	self.show:Clear()
	self.hands:Clear()
end

return Treads
