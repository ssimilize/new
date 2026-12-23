--[[
	Crew: the pets who play along. They come out of the herd by themselves, sit in a half circle, and go home afterwards.

		local crew = Crew.new(ctx, plot)
		crew:Step(dt, look)           look: the middle of the game, in the frame of the plot
		crew:Call(line, seconds)      this one too -> member | nil        crew:Giant(at) -> member | nil
		crew:Free() -> { member }     who has nothing to do, for a chase   crew:Near(at, free) -> member?, far
		crew:Watch(fn or nil)         all eyes on that place               crew:Clear()
	member: line, body, guest, busy (seconds of crew.time until it is free), giant
		member:Run(to, fn)  member:Do(act, options, fn)  member:Say(voice)     fn only when nothing came between
]]

local Config = require(game:GetService("ReplicatedStorage").Systems.Toys.Config)

local Crew = {}
Crew.__index = Crew
local Member = {}
Member.__index = Member

local FLAT = Vector3.new(1, 0, 1)
local STAYS = 14 -- seconds a pet is ours; as long as the game goes on she stays longer
local LOOK = 0.5

function Crew.new(ctx: any, plot: CFrame)
	return setmetatable({ ctx = ctx, plot = plot, all = {}, time = 0, next = 0, watched = nil }, Crew)
end

function Crew:_cast(): any
	local Decor = self.ctx:Get("Decor")
	return Decor and Decor.Cast and Decor:Cast()
end

function Crew:Call(line: string, seconds: number, giant: boolean?): any
	if self.all[line] then
		return self.all[line]
	end
	local cast = self:_cast()
	local guest = cast and cast:Take(line, seconds)
	if not guest then
		return nil
	end
	local member = setmetatable({
		crew = self,
		line = line,
		guest = guest,
		body = guest.Body,
		busy = 0,
		turn = 0,
		giant = giant == true,
	}, Member)
	self.all[line] = member
	if self.watched and not giant then
		member.body:LookAt(self.watched)
	end
	return member
end

function Crew:Giant(at: Vector3): any
	local cast = self:_cast()
	local line = cast and cast:Near(self.plot * at, 200, 1, true)[1]
	return line and self:Call(line, 7, true)
end

function Crew:Count(): number
	local count = 0
	for _, member in self.all do
		count += if member.giant then 0 else 1
	end
	return count
end

function Crew:Free(): { any }
	local list = {}
	for _, member in self.all do
		if not member.giant and self.time >= member.busy and not member:Gone() then
			table.insert(list, member)
		end
	end
	return list
end

function Crew:Near(at: Vector3, free: boolean?): (any, number)
	local best, far = nil, math.huge
	for _, member in if free then self:Free() else self.all do
		if not member:Gone() then
			local off = ((member:At() - at) * FLAT).Magnitude
			if off < far then
				best, far = member, off
			end
		end
	end
	return best, far
end

function Crew:Watch(fn: any)
	self.watched = fn
	for _, member in self.all do
		if not member:Gone() then
			member.body:LookAt(fn)
		end
	end
end

-- Where the n-th one sits: a half circle behind the middle, towards the far fence, faces to the player.
function Crew:Seat(index: number, look: Vector3): Vector3
	local angle = math.rad(90 + ({ -24, 24, -62, 62, 0, 90 })[(index - 1) % 6 + 1])
	local near = self:Near01()
	return look + Vector3.new(math.cos(angle) * 12, 0, math.sin(angle) * 8) * near
end

-- How close the lens may come, 0.42 to 1: kittens are shown big, a horse needs room.
function Crew:Near01(): number
	local tall, count = 0, 0
	for _, member in self.all do
		if not member.giant and not member:Gone() then
			tall += member.body.height
			count += 1
		end
	end
	return math.clamp(0.3 + tall / math.max(1, count) * 0.075, 0.4, 1)
end

function Crew:Step(dt: number, look: Vector3)
	self.time += dt
	for line, member in self.all do
		if member:Gone() then
			self.all[line] = nil
		end
	end
	self.next -= dt
	if self.next > 0 then
		return
	end
	self.next = LOOK
	local cast = self:_cast()
	if not cast then
		return
	end
	if self:Count() < Config.PETS + 1 then
		local line = cast:Near(self.plot * look, 90, 1)[1]
		if line then
			local member = self:Call(line, STAYS)
			if member then
				member.seat = self:Count()
				member:Say("happy")
			end
		end
	end
	for _, member in self.all do
		if member.giant then
			continue
		end
		member.guest.Till = cast.time + STAYS
		if self.time >= member.busy then
			local seat = self:Seat(member.seat or 1, look)
			local body = member.body
			if ((member:At() - seat) * FLAT).Magnitude > 4 then
				member.busy = self.time + 1.2
				member:Run(seat, function()
					body:Face(self.plot * (look + Vector3.new(0, 0, -20)))
				end)
			end
		end
	end
end

function Crew:Clear()
	local all = self.all
	self.all, self.watched = {}, nil
	for _, member in all do
		if not member:Gone() then
			member.body:LookAt(nil)
			member.body:Mood("happy")
			member.guest.Give()
		end
	end
end

-- ─── One of them ─────────────────────────────────────────────────────────────────────

function Member:Gone(): boolean
	return self.guest.gone == true or self.body.gone == true
end

function Member:At(): Vector3
	return self.crew.plot:PointToObjectSpace(self.body.place.Position)
end

function Member:Mouth(): Vector3
	return self.crew.plot:PointToObjectSpace(self.body:Anchor("mouth").WorldPosition)
end

-- What she does now counts; what she did before is over.
function Member:_then(handle: any, fn: (() -> ())?)
	self.turn += 1
	local turn = self.turn
	handle:Then(function()
		if fn and self.turn == turn and not handle.Cut and not self:Gone() then
			fn()
		end
	end)
end

function Member:Run(to: Vector3, fn: (() -> ())?)
	self:_then(self.body:WalkTo(self.crew.plot * (to * FLAT), { speed = Config.RUN }), fn)
end

function Member:Do(act: string, options: any?, fn: (() -> ())?)
	local o = table.clone(options or {})
	if o.to then
		o.to = self.crew.plot * o.to
	end
	self:_then(self.body:Do(act, o), fn)
end

function Member:Hold(seconds: number)
	self.busy = self.crew.time + seconds
end

function Member:Say(voice: string)
	self.crew.ctx.Stage.Sound:Voice(self.line, voice, {
		at = self.body.place.Position,
		kg = self.body.kg,
	})
end

return Crew
