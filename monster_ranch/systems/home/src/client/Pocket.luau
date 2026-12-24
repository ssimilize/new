--[[
	Pocket: out in the lands: a thing as small as a kitten, close by, is offered, and one touch puts it into the bag.

		local pocket = Pocket.new(ctx)       pocket:Look(at | nil)   four times a second
		pocket:Take(row) -> ok, why          also for specs; row = a thing of the land
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Home.Config)
local Things = require(replicated.Systems.Home.Things)

local Pocket = {}
Pocket.__index = Pocket

function Pocket.new(ctx: any)
	return setmetatable({ ctx = ctx, key = nil, stop = nil, busy = false }, Pocket)
end

function Pocket:_nearest(at: Vector3): any
	local Land, Big = self.ctx:Get("Land"), self.ctx:Get("Big")
	local best, found = Config.NEAR - 2, nil
	for _, row in Land:Things(at.X, at.Z, Config.NEAR) do
		if row.key and row.natural and Big:Size(row.key, row.natural) == 0 and Things.get(row.recipe) then
			local far = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2)
			if far < best and not self.ctx.Store:Get("global.Land.gone." .. row.key) then
				best, found = far, row
			end
		end
	end
	return found
end

function Pocket:Look(at: Vector3?)
	local Land, Big = self.ctx:Get("Land"), self.ctx:Get("Big")
	local row = at and Land and Big and not self.busy and self:_nearest(at) or nil
	local key = row and row.key or nil
	if key == self.key then
		return
	end
	self.key = key
	if self.stop then
		self.stop()
		self.stop = nil
	end
	local Hud = self.ctx:Get("Hud")
	if row and Hud then
		self.stop = Hud:Offer("home.pocket", {
			icon = "bag",
			x = row.x,
			z = row.z,
			reach = Config.NEAR,
			order = 2,
			fn = function()
				task.spawn(function()
					self:Take(row)
				end)
			end,
		})
	end
end

-- It jumps into the bag before the server has answered; when he says no, it is still there.
function Pocket:Take(row: any): (boolean, any)
	if self.busy then
		return false, "Not just now."
	end
	self.busy = true
	local ctx = self.ctx
	local ok, why = ctx.Net:Request("Pocket", { key = row.key })
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(why), Icon = "bag", Kind = "bad" })
		return false, why
	end
	local thing = Things.get(row.recipe) :: any
	local scale = Things.scale(thing, 0)
	local from = Vector3.new(row.x, ctx:Get("Land"):Height(row.x, row.z), row.z)
	local body = ctx.World.Kit:Put(row.recipe, CFrame.new(from), { scale = scale, shadow = false })
	ctx.Stage.Sound:Play("home.pocket", { body = 0, at = from })
	ctx.Stage.Buzz("medium")
	local t, job = 0, nil
	job = ctx:OnStep(function(dt)
		t += dt / 0.55
		local character = ctx.Player.Character
		local root = character and character.PrimaryPart
		if t >= 1 or not root then
			ctx.World.Kit:Drop(body)
			if job then
				job.Disconnect()
			end
			ctx.Stage.Sound:Play("pop", { pitch = 1.3 })
			ctx.Stage.Fx:Burst("sparkle", if root then root.Position else from, { size = 0.6 })
			return
		end
		local place = from:Lerp(root.Position, t * t) + Vector3.new(0, 14 * t * (1 - t), 0)
		body:PivotTo(CFrame.new(place) * CFrame.Angles(0, t * 9, t * 5))
	end, { name = "Pocketed" })
	return true, why
end

return Pocket
