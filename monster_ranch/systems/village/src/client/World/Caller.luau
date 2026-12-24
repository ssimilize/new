--[[
	Caller: somebody at a ranch with a wish. One of the folk is drawn here: comes in through the gate, waits beside it, shows with the
	eyes and a trail of light which thing it is about, runs there when it fits, and goes home happy. A guest of home has its body
	already (home, World/Folk): then this is only the thought over its head.

		local caller = Caller.new(ctx, site, user, name, row)      row = global.Village.wishes[u<user>][name]
		caller:Row(row | nil)       the server says it has changed; nil = it goes
		caller:Step(dt, me) -> boolean       false: it is gone, forget it
		caller:Wish() -> its row
		caller:Target() -> Vector3 | nil     the wished thing, when a light is what is missing
		caller:At() -> Vector3               caller:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HomeRules = require(ReplicatedStorage.Systems.Home.Rules)
local Callers = require(ReplicatedStorage.Systems.Village.Callers)
local Config = require(ReplicatedStorage.Systems.Village.Config)
local Shown = require(ReplicatedStorage.Systems.Village.Shown)
local Wishes = require(ReplicatedStorage.Systems.Village.Wishes)

local Thought = require(script.Parent.Thought)

type Any = any

local Caller = {}
Caller.__index = Caller

local FLAT = Vector3.new(1, 0, 1)
local COMES = 92 -- studs from the middle: there it steps into the picture
local WALK, RUN = 9, 21
local NEAR = 26 -- studs: it has seen me
local TELLS = 6 -- seconds between two trails of light
local LOOKS = { washer = "honk", porter = "whoosh", uncle = "giggle" }

function Caller.new(ctx: Any, site: Any, user: number, name: string, row: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Village_" .. user .. "_" .. name
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Size, host.Transparency = Vector3.one, 1
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch = true, false, false, false
	host.Parent = folder
	local self: Any = setmetatable({
		User = user,
		Name = name,
		Host = host,
		_ctx = ctx,
		_site = site,
		_folder = folder,
		_time = 0,
		_tell = 2,
		_next = 0,
		_seen = false,
		_state = "comes",
	}, Caller)
	if row.who then
		local caller = Callers.ById[row.who] or Callers.List[1]
		self._look = caller.look
		self._body = ctx:Get("Folk"):Body(folder, caller.look)
	end
	self:Row(row)
	return self
end

-- She has just come home and looks over the yard.
function Caller:Wave()
	if self._body and self._state == "waits" then
		self._body:Mood("wave")
		self._calm = self._time + 2.4
	end
end

-- The ranch, wherever it is just now: the giant under it may be on his feet.
function Caller:_plot(): CFrame
	local yard = self:_yard()
	return yard and yard.plot or HomeRules.frame(self._site)
end

function Caller:_yard(): Any
	local Home = self._ctx:Get("Home")
	return Home and Home:Yard(self.User)
end

function Caller:_point(x: number, z: number): Vector3
	local at = (self:_plot() * CFrame.new(x, 0, z)).Position
	local Land = self._ctx:Get("Land")
	local yard = self:_yard()
	if Land and not (yard and yard.walks) then -- on his back the floor is the ranch itself
		at = Vector3.new(at.X, Land:Height(at.X, at.Z), at.Z)
	end
	return at
end

-- Middle and half width of the thing it means.
function Caller:_thing(): (Vector3?, number, number)
	local row = self._row
	local yard = self:_yard()
	local piece = yard and row and row.slot and yard.pieces[row.slot]
	if piece then
		local wide = piece.Size * piece.Scale
		return piece.At.Position, wide, wide
	end
	local spot = yard and row and row.slot and yard.want[row.slot]
	if spot then
		return self:_point(spot.x, spot.z), 5, 5
	end
	return nil, 0, 0
end

function Caller:Wish(): Any
	return self._row
end

function Caller:Target(): Vector3?
	local row = self._row
	if self._state == "goes" or not row or row.met or row.since or not row.slot or not row.size then
		return nil
	end
	local at, _, high = self:_thing()
	return at and at + Vector3.new(0, math.clamp(high, 2, 14), 0)
end

function Caller:_think(row: Any)
	local wish = Wishes.ById[row.wish]
	local size = row.size or Wishes.size(wish, row.g)
	local thing, body = Shown.pair(size, row.g)
	local recipe = row.thing or Shown.recipe(wish, row.wants)
	local mark = table.concat({ row.wish, tostring(recipe), tostring(size) }, "|")
	if mark == self._mark then
		return
	end
	self._mark = mark
	if self._thought then
		self._thought:Destroy()
	end
	local pal
	if wish.pal then
		local yard = self:_yard()
		local one = yard and yard.pals and yard.pals[row.pal]
		pal = if one then { line = one.line, stuff = one.stuff, coat = one.coat } else { line = "budling" }
	end
	self._thought = Thought.new(self._ctx, self._folder, {
		recipe = if pal then nil else recipe,
		pal = pal,
		thing = thing,
		body = body,
		doll = if row.line then { line = row.line, stuff = row.stuff } else self._look,
	})
end

function Caller:_hush()
	if self._thought then
		self._thought:Destroy()
		self._thought, self._mark = nil, nil
	end
end

function Caller:Row(row: Any)
	if not row then
		if self._state ~= "goes" then
			self._state, self._until = "goes", self._time + 14
			self:_hush()
			if self._body then
				self._body:Mood("wave")
			end
		end
		return
	end
	local was = self._row
	self._row = row
	if row.met then
		if self._state ~= "glad" and self._state ~= "goes" then
			self:_glad()
		end
		return
	end
	if self._state == "glad" or self._state == "goes" then
		self._state = "waits" -- another one of the same name, with a new wish
	end
	self:_think(row)
	if row.since and not (was and was.since) then
		self._note = 0 -- it fits: it holds its breath
		if self._body then
			self._body:Hop(1.4)
		end
	end
end

function Caller:_glad()
	self._state, self._until = "glad", self._time + Config.JOY - 1
	self:_hush()
	local ctx, at = self._ctx, self:At() + Vector3.new(0, 4, 0)
	ctx.Stage.Fx:Burst("hearts", at, { size = 1.4 })
	ctx.Stage.Sound:Play("duet", { at = at })
	local critter = self:_critter()
	if self._body then
		self._body:Hop(2.2)
	elseif critter then
		critter:Do("cheer", { seconds = 2.5 })
	end
end

function Caller:_critter(): Any
	if self._body then
		return nil
	end
	local yard = self:_yard()
	local folk = yard and yard.extras and yard.extras.folk
	local one = folk and folk.all[self.Name]
	return one and one.critter
end

function Caller:At(): Vector3
	if self._at then
		return self._at
	end
	local critter = self:_critter()
	return if critter then critter.place.Position else self:_point(Config.STAND.x, Config.STAND.z)
end

-- One of the folk, on his own feet.
function Caller:_walk(dt: number, me: Vector3?)
	local body, state = self._body, self._state
	local goal, pace = self:_point(Config.STAND.x, Config.STAND.z), WALK
	local thing, wide = self:_thing()
	local middle = self:_point(0, 0)
	if state == "glad" and thing then
		local out = (middle - thing) * FLAT
		out = if out.Magnitude > 0.5 then out.Unit else Vector3.new(0, 0, 1)
		local a = self._time * 1.1 -- round and round it, for joy
		goal = thing + CFrame.Angles(0, a, 0):VectorToWorldSpace(out) * (wide + 2.6)
		pace = RUN
	elseif state == "goes" then
		goal, pace = self:_point(Config.STAND.x * 0.4, COMES), RUN * 0.7
	end
	local was = self._at or self:_point(Config.STAND.x * 0.4, COMES)
	local gap = (goal - was) * FLAT
	local far = gap.Magnitude
	local speed = if far > 0.1 then math.min(far / math.max(dt, 1e-3), math.min(pace, far * 4 + 1)) else 0
	local at = if far > 0.01 then was + gap.Unit * math.min(far, speed * dt) else was
	local Land = self._ctx:Get("Land")
	local yard = self:_yard()
	if yard and yard.walks then
		at = goal -- it is carried along
	else
		at = Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else at.Y, at.Z)
	end
	self._at = at
	local eye = if me and ((me - at) * FLAT).Magnitude < NEAR then me + Vector3.new(0, 3, 0) else nil
	if state == "comes" and far < 1 then
		self._state = "waits"
		body:Mood("wave")
		self._calm = self._time + 1.8
	end
	if self._calm and self._time > self._calm then
		self._calm = nil
		body:Mood("calm")
	end
	local way = if far > 0.6 then gap.Unit elseif eye then (eye - at) * FLAT else (middle - at) * FLAT
	-- From me to the thing and back: that is how one says it without words.
	if self._state == "waits" and thing and self._tell > TELLS - 2.6 then
		eye, way = thing + Vector3.new(0, 2, 0), (thing - at) * FLAT
		body:Mood("point")
		self._calm = self._time + 0.2
	end
	if state == "glad" then
		body:Mood("cheer")
	elseif state == "goes" and far < 1.5 then
		self._until = 0
	end
	if self._state == "waits" and self._row.since then
		body:Mood("puff") -- holds its breath
		self._calm = self._time + 0.2
	end
	if way.Magnitude > 0.05 then
		local yaw = math.atan2(-way.X, -way.Z)
		local turn = (yaw - (self._yaw or yaw) + math.pi) % (2 * math.pi) - math.pi
		self._yaw = (self._yaw or yaw) + turn * (1 - math.exp(-dt * 8))
	end
	body:Go(speed)
	body:Look(eye)
	body:Place(CFrame.new(at) * CFrame.Angles(0, self._yaw or 0, 0))
	body:Step(dt)
end

function Caller:Step(dt: number, me: Vector3?): boolean
	local ctx = self._ctx
	self._time += dt
	if self._until and self._time > self._until then
		if self._state == "goes" then
			if self._body then
				ctx.Stage.Fx:Burst("poof", self:At() + Vector3.new(0, 2, 0), { size = 0.8 })
			end
			return false
		elseif self._state == "glad" and not self._body then
			return false
		end
	end
	if self._body then
		self:_walk(dt, me)
	elseif not self:_critter() then
		if self._state == "goes" then
			return false
		end
		if self._thought then -- it has no body to hang over
			self:_hush()
		end
		return true
	elseif not self._thought and self._state ~= "glad" and self._state ~= "goes" then
		self:_think(self._row)
	end
	local at = self:At()
	local critter = self:_critter()
	local head = at
		+ Vector3.new(0, if self._body then self._body:Tall() else critter and critter.height or 3, 0)
	self.Host.CFrame = CFrame.new(head)
	local row = self._row
	local share = 0
	if row.since and not row.met then
		share = math.clamp((ctx:Now() - row.since) / Config.SECONDS, 0, 1)
		-- Every second one note higher, until it happens.
		local note = math.floor(share * Config.SECONDS)
		if note > (self._note or 0) then
			self._note = note
			ctx.Stage.Sound:Play("count", { at = self.Host, pitch = 0.9 + 0.08 * note, volume = 0.6 })
		end
	end
	if self._thought then
		self._thought:Step(dt, head, share)
	end

	local close = me and ((me - at) * FLAT).Magnitude < NEAR
	if self._state == "waits" and close then
		if not self._seen then
			self._seen = true
			self._tell = TELLS - 0.8
			ctx.Stage.Sound:Play(if self._look then LOOKS[self._look] else "asks", { at = self.Host })
			if self._body then
				self._body:Hop(1.2)
			end
		end
		self._tell += dt
		local to = self:Target()
		if to and self._tell > TELLS then
			self._tell = 0
			ctx.Stage.Fx:Fly({
				from = if self._thought then self._thought.At else head,
				to = to,
				count = 5,
				kind = "star",
				seconds = 0.9,
			})
		end
	elseif not close then
		self._seen = false
	end
	return true
end

function Caller:Destroy()
	self:_hush()
	if self._body then
		self._body:Destroy()
	end
	self._folder:Destroy()
end

return Caller
