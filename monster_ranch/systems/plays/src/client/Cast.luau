--[[
	Cast: the folk of a lawn as one sees them. The server says five times a second where they run; in between they run on.
		cast:Told(all, now)      { { index, x, z, vx, vz, act } } of the event Go
		cast:Step(dt, row, now, floor)      cast:Body(key) -> { critter, at, tall, yaw } | nil
		cast:Hold(key, cframe | nil)        somebody else moves him now (a flight, the picture)
		cast:Size(key, studs)               cast:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)

local Cast = {}
Cast.__index = Cast

local ORDER = { "f_greedy", "f_timid", "f_fan", "f_sleepy", "f_proud" }

function Cast.new(ctx: any): any
	return setmetatable({ ctx = ctx, all = {} }, Cast)
end

function Cast:Told(all: { any }, now: number)
	for _, told in all do
		local one = self.all[ORDER[told[1]]]
		if one then
			one.told = { x = told[2], z = told[3], vx = told[4], vz = told[5], t = now }
			if told[6] ~= one.act then
				one.act = told[6]
				self:_act(one, told[6])
			end
		end
	end
end

function Cast:_act(one: any, act: any)
	local critter = one.critter
	if act == "pop" then
		one.popped = self.ctx:Now()
		critter:Do("fly", { seconds = 1.1 })
		critter:Mood("happy")
	elseif act == "hop" then
		one.popped, one.low = self.ctx:Now(), true
	elseif act == "tumble" then
		critter:Do("tumble")
		self.ctx.Stage.Sound:Play("squeak", { at = critter.place.Position, line = one.line, volume = 0.6 })
	elseif act == "panic" then
		critter:Mood("scared")
	elseif act == "proud" then
		critter:Mood("proud")
	else
		critter:Mood("excited")
	end
end

function Cast:Step(dt: number, row: any, now: number, floor: (number, number) -> number)
	for key, who in row.who do
		if not who.user and not self.all[key] then
			local critter = self.ctx.Critters.New({
				line = who.line,
				form = 1,
				size = Big.SIZES[1].studs,
				stuff = who.stuff or nil,
				outfit = { hat = who.hat or nil, scarf = true },
				own = false,
				still = true,
			})
			local one = {
				critter = critter,
				line = who.line,
				x = who.x or 0,
				z = who.z or 0,
				yaw = 0,
				tall = Big.SIZES[1].studs,
				act = false,
			}
			critter:Mood("excited")
			self.all[key] = one
			local at = Vector3.new(one.x, floor(one.x, one.z), one.z)
			critter:Place(CFrame.new(at))
			self.ctx.Stage.Fx:Burst("poof", at + Vector3.new(0, 1, 0), { size = 1.6 })
		end
	end
	for key, one in self.all do
		if not row.who[key] then
			self.ctx.Stage.Fx:Burst("poof", one.critter.place.Position + Vector3.new(0, 1, 0), { size = 1.6 })
			one.critter:Destroy()
			self.all[key] = nil
			continue
		elseif one.held then
			one.critter:Place(one.held)
			one.at = one.held
			one.x, one.z, one.told = one.held.X, one.held.Z, one.told
			continue
		end
		local told, vx, vz = one.told, 0, 0
		if told then
			local age = math.clamp(now - told.t, 0, 0.4)
			local x, z = told.x + told.vx * age, told.z + told.vz * age
			local far = math.abs(x - one.x) + math.abs(z - one.z)
			local s = if far > 30 then 1 else 1 - math.exp(-dt * 12)
			local ox, oz = one.x, one.z
			one.x += (x - one.x) * s
			one.z += (z - one.z) * s
			vx, vz = (one.x - ox) / math.max(dt, 1e-3), (one.z - oz) / math.max(dt, 1e-3)
		end
		local v = math.sqrt(vx * vx + vz * vz)
		local turn = 0
		if v > 1.5 and v < 200 then
			local want = math.atan2(-vx, -vz)
			local off = (want - one.yaw + math.pi) % (2 * math.pi) - math.pi
			turn = off * (1 - math.exp(-dt * 10))
			one.yaw += turn
		end
		local up = 0
		if one.popped then -- a bubble has thrown him
			local age = (now - one.popped) / (if one.low then 0.75 else 1.2)
			up = if age < 1 then (if one.low then 5 + one.tall * 1.1 else 64) * age * (1 - age) else 0
			if age >= 1 then
				one.popped, one.low = nil, nil
			end
		end
		one.at = CFrame.new(one.x, floor(one.x, one.z) + up, one.z) * CFrame.Angles(0, one.yaw, 0)
		one.critter:Place(one.at)
		one.speed = if one.speed then one.speed + (v - one.speed) * math.min(dt * 10, 1) else v
		one.critter:Drive(if one.speed > 0.8 then math.min(one.speed, 60) else 0, turn / math.max(dt, 1e-3))
	end
end

function Cast:Body(key: string): any
	return self.all[key]
end

function Cast:Hold(key: string, at: CFrame?)
	local one = self.all[key]
	if one then
		if one.held and not at then
			one.told = nil
			local _, yaw = one.held:ToOrientation()
			one.yaw = yaw
		end
		one.held = at
	end
end

function Cast:Size(key: string, studs: number)
	local one = self.all[key]
	if one and one.tall ~= studs then
		one.tall = studs
		one.critter:Resize(studs, 0.35)
	end
end

function Cast:Destroy()
	for _, one in self.all do
		one.critter:Destroy()
	end
	table.clear(self.all)
end

return Cast
