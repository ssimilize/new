--[[
	Eared, client: a pin at the cloud with ears, the puddle under the one that fell out of it, and the scrap of cloud on its head.
	Cloud, ears and shadow are drawn by systems/clouds.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Systems.Chords.Eared)

local Eared = {}
Eared.__index = Eared

local MINE = 420 -- studs: so near to it her pin shows
local BARE = 9 -- studs round the puddle without tall grass
local PUDDLE = 1.1 -- times its 6 studs
local V3 = Vector3.new

function Eared.new(ctx: any): any
	return setmetatable({ ctx = ctx, seen = {}, wait = 0 }, Eared)
end

local function gone(self: any, id: string)
	local view = self.seen[id]
	self.seen[id] = nil
	view.puddle:Destroy()
	view.cap:Destroy()
	self.ctx:Get("Land"):Roof("chords_puddle" .. id, nil)
end

function Eared:_unpin()
	if self.pin then
		self.pin()
		self.pin, self.pinned = nil, nil
	end
end

function Eared:Clear()
	for id in table.clone(self.seen) do
		gone(self, id)
	end
	self:_unpin()
end

function Eared:_look()
	local ctx = self.ctx
	local Clouds, Hud = ctx:Get("Clouds"), ctx:Get("Hud")
	local me = ctx:Get("Mount"):Place().Position
	local id = nil
	if Clouds and Clouds.Eared and Hud and ctx.Store:Get("session.Chords.open.earedCloud") == true then
		id = Clouds:Eared(Lands.at(me.X, me.Z))
	end
	local at = id and Clouds:Where(id)
	local near = at and (at.X - me.X) ^ 2 + (at.Z - me.Z) ^ 2 < MINE * MINE and Clouds:Held() ~= id
	if not near or self.pinned ~= id then
		self:_unpin()
	end
	if near and not self.pin then
		self.pinned = id
		self.pin = Hud:Mark("chords_eared", {
			icon = "cloud",
			x = at.X,
			z = at.Z,
			at = function()
				return Clouds:Where(id)
			end,
			up = 16,
			order = 5,
		})
	end
end

function Eared:Step(dt: number)
	local ctx = self.ctx
	self.wait -= dt
	if self.wait <= 0 then
		self.wait = 0.5
		self:_look()
	end
	local rows = ctx.Store:Get("global.Chords.soaked") or {}
	for id in table.clone(self.seen) do
		if not rows[id] then
			gone(self, id)
		end
	end
	for id, row in rows do
		local view = self.seen[id]
		local ground = ctx:Get("Land"):Height(row.x, row.z)
		if not view then
			local Folk = ctx:Get("Folk")
			view = {
				puddle = Folk:Thing("chords/puddle", Workspace, { shadow = false }),
				cap = Folk:Thing("chords/cloudcap", Workspace, { shadow = true }),
				act = 0,
			}
			self.seen[id] = view
			ctx:Get("Land")
				:Roof(
					"chords_puddle" .. id,
					{ x = row.x, z = row.z, r = BARE, low = ground, high = ground - 2 }
				)
			ctx.Stage.Fx:Burst("splash", V3(row.x, ground + 0.5, row.z), { size = 3 })
			ctx.Stage.Sound:Play("splash", { at = V3(row.x, ground, row.z) })
		end
		local since = ctx:Now() - row.at
		local critter = row.key and ctx:Get("Wild"):Body(row.key)
		local step = Rules.ACTS[view.act + 1]
		if step and since >= step[1] then
			view.act += 1
			local head = V3(row.x, ground + 2, row.z)
			if step[2] == "shake" then
				ctx.Stage.Fx:Burst("splash", head, { size = 2 })
			elseif step[2] == "sneeze" then
				ctx.Stage.Sound:Play("sneeze", { at = head, pitch = 1.4 })
			end
		end
		local grown = math.clamp(since * 3, 0.05, 1)
		view.puddle:At(CFrame.new(row.x, ground + 0.06, row.z), PUDDLE * grown)
		local on = critter ~= nil and critter.place ~= nil
		view.cap:Show(on)
		if on then
			-- it slides over one eye when it sneezes
			local tilt = if since > 3 and since < 4 then 0.5 * math.sin((since - 3) * math.pi) else 0
			local head = critter:Local("head").Position
			view.cap:At(
				critter.place
					* CFrame.new(head + V3(0, 0.2 * critter.height, 0))
					* CFrame.Angles(0, math.pi, 0)
					* CFrame.Angles(tilt, 0, 0.12),
				critter.height * 0.42
			)
		end
	end
end

return Eared
