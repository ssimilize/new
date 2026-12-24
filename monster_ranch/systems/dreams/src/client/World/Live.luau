--[[
	Live: what moves on a floor: those who march, boats, gates, paper that tears, the guard, sleepers that breathe, everything that hops when
	the great sleeper snores. It only draws; what is true says the server (row) and shared/Ground.

	  Live.new(ctx, floor, ground, made) -> live
	  live:Step(dt, seconds, row, me)       me = { x, y, z, size } in studs of the slot, or nil
	  live:Snore(power)                     the great one breathes out
	  live:Act(act)                         what the server says has happened (event Act)
	  live:Tears(me) -> { { room, row } }   paper that this body runs through now
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Dreams
local Config = require(Shared.Config)
local Ground = require(Shared.Ground)
local Judge = require(Shared.Judge)
local Make = require(Shared.Make)

local Live = {}
Live.__index = Live

local GATE = 0.45 -- seconds a gate takes to open
local HOP = 0.7

function Live.new(ctx: any, floor: any, ground: any, made: any): any
	return setmetatable({
		_ctx = ctx,
		_floor = floor,
		_ground = ground,
		_made = made,
		_gates = {},
		_torn = {},
		_hop = 0,
		_guard = {},
		_doors = 0,
	}, Live)
end

local function ease(from: number, to: number, dt: number, seconds: number): number
	local step = dt / seconds
	return if from < to then math.min(to, from + step) else math.max(to, from - step)
end

function Live:Snore(power: number)
	self._hop, self._power = HOP, power
end

function Live:_folk(seconds: number)
	local eaten = self._ground.Eaten == true
	for _, thing in self._floor:Of("folk") do
		if thing.up >= 1 then
			local item, room = thing.item, self._made.rooms[thing.room]
			local right = Ground.folk(item, room, seconds)
			local step = seconds * room.pace / 6 + item.phase * 7
			local hop = math.abs(math.sin(step * math.pi)) * 1.6
			local base = self._floor:Frame(room)
			if eaten then -- round and round in the button hole, a little dizzy
				local round = seconds * 7 + item.phase * 20
				thing.set(
					base
						* CFrame.new(
							math.cos(round) * 15,
							30 + math.sin(round) * 6,
							-85 + math.sin(round) * 15
						)
						* CFrame.Angles(round, round, 0)
				)
				continue
			end
			thing.set(
				base
					* CFrame.new(right, hop, -item.ahead)
					* CFrame.Angles(0, -item.way * math.pi / 2, math.sin(step * math.pi) * 0.12)
			)
		end
	end
	for _, thing in self._floor:Of("boat") do
		if thing.up >= 1 then
			local item, room = thing.item, self._made.rooms[thing.room]
			local ahead = Ground.boat(item, room, seconds)
			thing.set(
				self._floor:Frame(room)
					* CFrame.new(0, item.up + math.sin(seconds * 2 + item.phase * 6) * 0.3, -ahead)
					* CFrame.Angles(math.sin(seconds * 1.3) * 0.05, 0, math.sin(seconds * 1.7) * 0.06)
			)
		end
	end
end

function Live:_open(dt: number, row: any)
	for _, thing in self._floor:Of("gate") do
		local want = if row.gate[thing.room] then 1 else 0
		local now = ease(self._gates[thing] or 0, want, dt, GATE)
		if thing.up >= 1 and now ~= self._gates[thing] then
			self._gates[thing] = now
			-- It lifts its skirt, a little too high, like everything here.
			local s = 1 - (1 - now) * (1 - now)
			thing.set(thing.home * CFrame.new(0, s * (thing.item.high - 1.5), 0))
		end
		self._ground:Gate(thing.room, want == 1)
	end
	for _, thing in self._floor:Of("toy") do
		local look = self._ctx:Get("Big")
		local key = string.format("d_%d_%d_%d", row.slot, row.floor, thing.room)
		local natural = math.max(thing.item.natural, row.grown and row.grown[thing.room] or 0)
		local size = if look then look:Size(key, natural) else natural
		if thing.body and size ~= thing.size then
			self._floor:Toy(thing, size)
			thing.pop = 0
		end
		self._ground:Toy(thing.room, size)
		if thing.pop and thing.pop < 1 then
			thing.pop = math.min(1, thing.pop + dt / 0.35)
			local swing = math.sin(thing.pop * math.pi * 3) * (1 - thing.pop) * 0.14
			thing.set(thing.cframe * CFrame.Angles(0, 0, 0))
			thing.body:PivotTo(thing.cframe * CFrame.Angles(swing, math.pi, 0))
		end
	end
	-- All doors wake when the last room is done: their leaf goes to sleep on the ground.
	local all = #row.done > 0
	for _, done in row.done do
		all = all and done
	end
	local wide = ease(self._doors, if all then 1 else 0, dt, 0.6)
	if wide ~= self._doors then
		self._doors = wide
		for _, thing in self._floor:Of("door") do
			if thing.parts and thing.up >= 1 then
				local leaf, knob = thing.parts[1], thing.parts[#thing.parts]
				local hinge = CFrame.new(-thing.item.wide / 2, 0, 0)
				local turn = hinge * CFrame.Angles(0, wide * 1.9, 0) * hinge:Inverse()
				leaf[1].CFrame = thing.cframe * turn * leaf[2]
				knob[1].CFrame = thing.cframe * turn * knob[2]
			end
		end
	end
end

-- The guard shows with his whole body what one has to beat, and looks at whoever comes.
function Live:_watch(dt: number, row: any, me: any)
	for _, thing in self._floor:Of("guard") do
		local room = self._made.rooms[thing.room]
		if not thing.body or thing.up < 1 or not room.bodies then
			continue
		end
		local over = row.gate[thing.room] == true
		local first = 1
		for index = 1, #self._made.rooms do
			if self._made.rooms[index].bodies and not row.done[index] then
				first = index
				break
			end
		end
		local turn = if thing.room == first then math.min(row.guard, #room.bodies) else 1
		local size = room.bodies[turn]
		local want = Config.BODY.high[size + 1]
		local now = self._guard[thing] or thing.item.size
		if math.abs(now - want) > 0.05 then
			now += (want - now) * math.min(1, dt * 11)
			if math.abs(now - want) < want * 0.01 then
				now = want
			end
		end
		self._guard[thing] = now
		local scale = now / thing.item.size
		thing.big = scale
		if thing.body:IsA("Model") then
			thing.body:ScaleTo(thing.scale0 * scale)
		else
			thing.body.Size = thing.size0 * scale
		end
		local aside = if over then 58 else 0
		thing.aside = (thing.aside or 0) + (aside - (thing.aside or 0)) * math.min(1, dt * 3)
		local at = thing.home * CFrame.new(thing.aside, 0, 0)
		local face = 0
		if me then
			local p = at:PointToObjectSpace(Vector3.new(me.x, at.Position.Y, me.z))
			face = math.atan2(-p.X, -p.Z)
		end
		thing.set(at * CFrame.Angles(0, face, 0))
	end
end

function Live:Tears(me: any): { any }
	local list = {}
	if me.size < 2 then
		return list
	end
	for _, one in self._ground:Of("paper") do
		local r = Config.BODY.wide[me.size + 1] / 2 + 1.5
		if
			not one.off
			and me.x > one.x0 - r
			and me.x < one.x1 + r
			and me.z > one.z0 - r
			and me.z < one.z1 + r
		then
			table.insert(list, { room = one.room, row = one.item.row })
			self._ground:Tear(one.room, one.item.row)
			self._torn[one.room * 10 + one.item.row] = 0
		end
	end
	return list
end

-- The wall with the crack: what riding no longer feels sinks away.
function Live:_wall(dt: number)
	local boxes = self._ground:Of("crackwall")
	for index, thing in self._floor:Of("crackwall") do
		if boxes[index] and boxes[index].off and thing.up >= 1 and (thing.gone or 0) < 1 then
			thing.gone = math.min(1, (thing.gone or 0) + dt / 0.6)
			thing.set(
				thing.home
					* CFrame.new(0, -thing.gone * thing.gone * (thing.item.up + thing.item.high + 12), 0)
			)
		end
	end
end

function Live:_paper(dt: number)
	for key, since in self._torn do
		if since < 1 then
			since = math.min(1, since + dt / 0.5)
			self._torn[key] = since
			for _, thing in self._floor:Of("paper") do
				if thing.room * 10 + thing.item.row == key and thing.up >= 1 then
					local side = if thing.item.right < 0 then 1 else -1
					thing.set(
						thing.home * CFrame.Angles(-since * 1.5, 0, 0) * CFrame.new(0, -since * 1.2, side * 0)
					)
				end
			end
		end
	end
end

-- When the great one snores, whatever stands about jumps: the near things high, the tall ones a little.
function Live:_jump(dt: number)
	if self._hop <= 0 then
		return
	end
	self._hop = math.max(0, self._hop - dt)
	local share = 1 - self._hop / HOP
	local high = math.sin(share * math.pi) * (self._power or 1)
	for role, much in { near = 2.4, tall = 1.2, nap = 0.5 } do
		for index, thing in self._floor:Of(role) do
			if thing.up >= 1 then
				local tilt = math.sin(share * math.pi * 2) * 0.09 * (if index % 2 == 0 then 1 else -1)
				local at = thing.home * CFrame.new(0, high * much, 0) * CFrame.Angles(0, 0, tilt)
				thing.set(if self._hop == 0 then thing.home else at)
			end
		end
	end
end

function Live:_drift(seconds: number)
	local Prefs = self._ctx.Prefs
	if Prefs and not Prefs.Motion() then
		return
	end
	for _, thing in self._floor:Of("drift") do
		if thing.up >= 1 then
			local slow = seconds * 0.35 + thing.item.phase * 6.28
			thing.set(
				CFrame.new(0, math.sin(slow) * 7, 0)
					* thing.home
					* CFrame.Angles(math.sin(slow * 0.7) * 0.07, slow * 0.12, 0)
			)
		end
	end
end

-- Little sleepers breathe; one that was woken sits up.
function Live:_nap(seconds: number)
	if self._hop > 0 then
		return
	end
	for _, thing in self._floor:Of("nap") do
		if thing.up >= 1 then
			local breath = math.sin(seconds * 2 + thing.item.phase * 6.28)
			thing.set(
				thing.home * CFrame.new(0, breath * 0.16, 0) * CFrame.Angles(0.35 + breath * 0.04, 0, 0)
			)
		end
	end
end

-- The plate sinks under whoever stands on it.
function Live:_plate(dt: number, row: any)
	for _, role in { "plate", "pan" } do
		for _, thing in self._floor:Of(role) do
			if thing.up >= 1 and thing.parts and thing.item.mine ~= false then
				local down = ease(thing.down or 0, if row.gate[thing.room] then 1 else 0, dt, 0.2)
				if down ~= thing.down then
					thing.down = down
					thing.set(thing.home * CFrame.new(0, -down * 0.9, 0))
				end
			end
		end
	end
end

function Live:Act(act: any)
	local at
	if act.room then
		local room = self._made.rooms[act.room]
		if room then
			at = (self._floor:Frame(room) * CFrame.new(0, 4, -Judge.AT.guard.ahead)).Position
		end
	end
	local Stage = self._ctx.Stage
	if act.what == "won" and at then
		Stage.Fx:Burst("stars", at, { size = 4 })
		Stage.Sound:Play("clash", { body = act.size or 1, other = 1 })
	elseif (act.what == "lost" or act.what == "woken") and at then
		Stage.Fx:Burst("feathers", at, { size = 4 })
		Stage.Sound:Play("squeak", { at = at })
	end
end

function Live:Step(dt: number, seconds: number, row: any, me: any)
	for _, thing in self._floor:Of("guard") do
		if thing.body and not thing.scale0 then
			thing.scale0 = if thing.body:IsA("Model") then thing.body:GetScale() else 1
			thing.size0 = if thing.body:IsA("Model") then nil else thing.body.Size
		end
	end
	self._ground:At(seconds)
	self:_folk(seconds)
	self:_open(dt, row)
	self:_watch(dt, row, me)
	self:_paper(dt)
	self:_wall(dt)
	self:_jump(dt)
	self:_nap(seconds)
	self:_drift(seconds)
	self:_plate(dt, row)
end

-- Where the small thing of the wish lies, in studs of the slot.
function Live.hide(made: any): (number, number)
	return Make.point(made.rooms[made.hide.room], made.hide.side * 62, 20)
end

return Live
