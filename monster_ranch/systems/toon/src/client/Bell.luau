--[[
	Bell: the gong stone. Whoever hits it sounds as large as he is, and everybody smaller within its reach hops. A minute before a Hill wakes it
	trembles by itself and leans to where that one lies: who looks at it knows first where to run.

	  Bell.new(ctx) -> bell      bell:Offer(at)      bell:Hit()      bell:Rings(user, size)      bell:Step(dt, at, near)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Toon.Config)
local Rows = require(ReplicatedStorage.Systems.Hills.Config)

local G = Config.GONG
local LEAN = math.rad(9)

local Bell = {}
Bell.__index = Bell

function Bell.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		swing = 0,
		rang = -math.huge,
		time = 0,
		hummed = 0,
		laid = false,
	}, Bell)
end

function Bell:Offer(at: Vector3): any
	local dx, dz = at.X - G.x, at.Z - G.z
	if dx * dx + dz * dz > G.reach * G.reach or self.Mount:Busy() or self.time - self.rang < G.rests then
		return nil
	end
	return {
		what = "gong",
		icon = "hand",
		x = G.x,
		z = G.z,
		y = self.Land:Height(G.x, G.z) + 30,
		up = 6,
		reach = G.reach + 20,
		fn = function()
			self:Hit()
		end,
	}
end

function Bell:Hit()
	local ok, said = self.ctx.Net:Request("Gong")
	if ok and said.ok then
		self:Rings(self.ctx.Player.UserId, self.Mount:Size())
	end
end

function Bell:Rings(user: number, size: number)
	if self.time - self.rang < 0.8 then
		return -- mine, told again by the server
	end
	self.rang, self.swing, self.size = self.time, 1, size
	local at = Vector3.new(G.x, self.Land:Height(G.x, G.z) + 28, G.z)
	local Stage = self.ctx.Stage
	Stage.Sound:Play(
		"bell",
		{ at = at, pitch = ({ 1.5, 1, 0.62, 0.36 })[size + 1], volume = 0.6 + size * 0.13 }
	)
	Stage.Fx:Burst("ring", at, { size = 5 + size * 5 })
	Stage.Camera:Shake(0.15 + size * 0.2, at)
	local Mount = self.Mount
	if user ~= self.ctx.Player.UserId and Mount:Size() < size and not Mount:Busy() then
		local far = (Mount:Place().Position - at) * Vector3.new(1, 0, 1)
		local reach = G.wide[size + 1]
		if far.Magnitude < reach then
			Mount:Fling(G.throws * (1 - 0.5 * far.Magnitude / reach) * (1 + 0.3 * (size - Mount:Size())))
		end
	end
end

-- Where the next Hill will wake, if that is less than a minute away.
function Bell:_coming(): (Vector3?, number)
	local store = self.ctx.Store
	local at, key = store:Get("global.Hills.next"), store:Get("global.Hills.coming")
	local left = if type(at) == "number" then at - self.ctx:Now() else math.huge
	local row = if type(key) == "string" and left > 0 and left < G.warns then Rows.ByKey[key] else nil
	local land = row and Lands.ById[row.land]
	if not land then
		return nil, 0
	end
	return Vector3.new(land.x + row.x, 0, land.z + row.z), 1 - left / G.warns
end

function Bell:Step(dt: number, at: Vector3, near: boolean)
	self.time += dt
	if not near then
		return
	end
	self.swing = math.max(0, self.swing - dt * 0.45)
	local to, share = self:_coming()
	local still = self.swing == 0 and not to
	if still and not self.laid then
		return
	end
	self.row = self.row or self:_row()
	if not self.row then
		return
	end
	if still then
		self.laid = false
		self.Land:Lay(self.row, nil)
		return
	end
	self.laid = true
	local base = Vector3.new(G.x, self.Land:Height(G.x, G.z), G.z)
	local lean = CFrame.identity
	if to then
		local way = (to - base) * Vector3.new(1, 0, 1)
		local axis = Vector3.new(way.Z, 0, -way.X).Unit -- it tips that way
		local shakes = 0.012 * (0.4 + share) * math.sin(self.time * 38)
		lean = CFrame.fromAxisAngle(axis, LEAN * math.min(1, share * 2.5) + shakes)
		if self.time - self.hummed > 2.6 - 1.8 * share and (at - base).Magnitude < 260 then
			self.hummed = self.time
			self.ctx.Stage.Sound:Play(
				"bell",
				{ at = base, pitch = 0.4 + 0.2 * share, volume = 0.25 + 0.3 * share }
			)
		end
	end
	local swing = 0.09 * self.swing ^ 2 * math.sin(self.time * 9)
	self.Land:Lay(
		self.row,
		CFrame.new(base)
			* lean
			* CFrame.fromAxisAngle(Vector3.new(0.7071, 0, 0.7071), swing)
			* CFrame.new(-base)
	)
end

function Bell:_row(): any
	for _, row in self.Land:All("toon") do
		if row.recipe == "toon/decor_gong" and not row.on and math.abs(row.x - G.x) < 5 then
			return row
		end
	end
	return nil
end

return Bell
