--[[
	Shore: today's five islets as one sees them. Each scene is made when one comes near and does its one thing: keys that ring, foam, a flame that
	turns into a lighthouse, a door that opens. What everybody has done of it is global.Raft.isles; the single step comes as a Fact.

		local shore = Shore.new(near)      shore:Step(dt, now)      shore:Fact(fact)      shore:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Config = require(Shared.Config)
local Isles = require(Shared.Isles)
local Scenes = require(script.Parent.Scenes)

local Shore = {}
Shore.__index = Shore

local SEES, HIDES = 330, 380 -- studs: the islet itself
local SCENE = 140 -- and what stands on it, of the two nearest: three at once would be too much to draw
local STAY = 1 -- seconds between two words of one who only stands there

function Shore.new(near: any): any
	return setmetatable(
		{ near = near, ctx = near.ctx, seen = {}, looks = 0, still = 0, air = false, side = nil },
		Shore
	)
end

local function gone(self: any, n: number)
	local one = self.seen[n]
	if one then
		self.seen[n] = nil
		one.base:Destroy()
		for _, thing in one.things do
			thing:Destroy()
		end
	end
end

function Shore:Clear()
	for n = 1, #Config.PLACES do
		gone(self, n)
	end
end

function Shore:_look(me: Vector3, day: number)
	if day ~= self.day then
		self:Clear()
		self.day, self.rows = day, Isles.today(day)
	end
	-- The two nearest have their scene; one that has it keeps it until another is clearly nearer.
	local best, next_ = math.huge, math.huge
	local near = {}
	for n in self.rows do
		local seen = self.seen[n]
		near[n] = (Isles.place(n).Position - me).Magnitude - (if seen and seen.full then 12 else 0) + n * 1e-3
		if near[n] < best then
			best, next_ = near[n], best
		elseif near[n] < next_ then
			next_ = near[n]
		end
	end
	for n, row in self.rows do
		local at = Isles.place(n)
		local far = (at.Position - me).Magnitude
		if far < SEES and not self.seen[n] then
			local one = {
				n = n,
				at = at,
				row = row,
				scene = Scenes[row.id],
				things = {},
				hit = -math.huge,
				key = 0,
				user = 0,
			}
			one.base = self.near:Thing("jelly/raft_isle", true)
			one.base:At(at)
			self.seen[n] = one
		elseif far > HIDES then
			gone(self, n)
		end
		local one = self.seen[n]
		if one and not one.full and far < SCENE and near[n] <= next_ then
			one.full = true
			for name, recipe in one.scene.things do
				one.things[name] = self.near:Thing("jelly/raft_" .. recipe, true)
			end
		elseif one and one.full and (far > SCENE + 30 or near[n] > next_) then
			one.full = false
			for _, thing in one.things do
				thing:Destroy()
			end
			table.clear(one.things)
		end
	end
end

function Shore:_say(n: number, key: number)
	local ctx = self.ctx
	task.spawn(function()
		ctx.Net:Request("Isle", { n = n, key = key })
	end)
end

-- What I do there.
function Shore:_mine(dt: number)
	local ctx = self.ctx
	local Mount = ctx:Get("Mount")
	local seen = Mount:Seen(ctx.Player.UserId)
	if not seen or Mount:Busy() then
		return
	end
	for n, one in self.seen do
		local spot = one.at:PointToObjectSpace(seen.at)
		if math.abs(spot.X) < Config.WIDE and math.abs(spot.Z) < Config.WIDE and spot.Y < 60 then
			local floor = (Isles.high(spot.X, spot.Z, one.row.id) or -99) - Config.TOP
			local air = spot.Y > floor + 0.7 + seen.tall * 0.04
			local does = one.row.does
			local landed = self.air and not air
			self.air = air
			if does == "hop" and landed then
				self:_say(n, 0)
			elseif does == "stay" then
				self.still = if seen.speed < 1.5 and not air then self.still + dt else 0
				if self.still > STAY then
					self.still = 0
					self:_say(n, 0)
				end
			elseif does == "step" and not air then
				local key = one.scene.key(spot)
				if key ~= one.on then
					one.on = key
					if key then
						self:_say(n, key)
					end
				end
			elseif does == "through" then
				local side = if spot.Z > 0 then 1 else -1
				if one.side and one.side ~= side and math.abs(spot.X) < 2.6 and spot.Y < 8 then
					self:_say(n, 0)
				end
				one.side = side
			end
			if landed and one.scene.landed then
				one.scene.landed(ctx, one, spot, Mount)
			end
			return
		end
		one.side, one.on = nil, nil
	end
	self.still = 0
end

function Shore:Fact(fact: any)
	local one = self.seen[fact.n]
	if not one then
		return
	end
	one.hit, one.key, one.user = self.ctx:Now(), fact.key, fact.user
	if one.scene.did and one.full then
		one.scene.did(self.ctx, one, fact)
	end
	if fact.done then
		self.ctx.Stage.Fx:Burst("confetti", one.at.Position + Vector3.new(0, 8, 0), { size = 3 })
		self.ctx.Stage.Sound:Play("fanfare", { at = one.at.Position, volume = 0.7 })
	end
end

function Shore:Step(dt: number, now: number)
	local ctx = self.ctx
	local isles = ctx.Store:Get("global.Raft.isles")
	if not isles or not isles.day then
		return
	end
	self.looks -= dt
	if self.looks <= 0 then
		self.looks = 0.4
		self:_look(ctx:Get("Mount"):Place().Position, isles.day)
	end
	self:_mine(dt)
	for n, one in self.seen do
		local state = isles.list[n]
		local since = state.at and now - state.at or nil
		-- how far it is, softly
		one.share = (one.share or 0) + (state.p / one.row.need - (one.share or 0)) * (1 - math.exp(-dt * 5))
		if one.full then
			one.scene.step(one, now, {
				p = state.p,
				since = since,
				share = one.share,
				dt = dt,
				ctx = ctx,
				dark = ctx:Get("Land"):Dark(),
			})
		end
	end
end

return Shore
