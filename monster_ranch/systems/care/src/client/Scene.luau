--[[
	Scene: what the three needs have in common on this side: things of the Kit in the stuff of the land, throws, the giant's head, the film.

		local s = Scene.new(ctx, see, site)          s.names = {} : filled by s:Name, asked of the Kit before anything stands
		s:Name("care/pan") -> name in the stuff of this land          s:Put(name, shadow?) -> thing (Folk:Thing), goes with the scene
		s:Drop(thing)
		s:At(x, y, z) -> CFrame                      a place in the frame of the pan          s:Floor(x, z) -> studs over its ground there
		s:Throw(name, from, to, seconds, { high, turns, scale, wait, done })          from, to = Vector3 or fn() -> Vector3
		s:Mouth(x?, y?, out?) -> CFrame              before its lips, as it lies now, looking out          s:Head() -> CFrame
		s:Back(x, z, up?) -> CFrame, down            a place on its skin (frame of the giant), upright on the slope; down = where water runs, in the world
		s:Mine() -> { x, z, hx, hz, size, at, user, on = I stand on it }          s:Voice(mood) its voice
		s:Me() -> Vector3, size                      s:Who(user) -> CFrame | nil, height
		s:Look(x, z) -> degrees                      its nose towards that place of the site
		s:Film(name, step) , s:Cut()                 a written shot for whoever is in the ring
		s:Finger(size | nil)                         the silhouette that would help, for whoever does nothing
		s:Help(kind, play, now)                      that, by the hint of the kind, for whoever is in the ring or just before it, and a button over the place where
		                                             something is to be done, with the body it takes in it
		s:Ask()                                      the button: an answer at once, whoever she is. It opens an eye, puffs fly there, the ladder is tapped
		s:Answer(pose, paw?) -> pose                 what the giant does meanwhile, over its mood; paw = the one that trembles
		s:Step(dt)   s:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Form = require(ReplicatedStorage.Systems.Hills.Form)
local Config = require(ReplicatedStorage.Systems.Care.Config)
local Site = require(ReplicatedStorage.Systems.Care.Site)

local Scene = {}
Scene.__index = Scene

local BODIES = { "Kitten", "Horse", "House", "Hill" } -- who is needed
local ANSWER = 1.9 -- seconds it looks at whoever has asked
local STUFF = { plush = "@plush", jelly = "@jelly" }

function Scene.new(ctx: any, see: any, site: any): any
	local self = setmetatable({
		clock = 0,
		ctx = ctx,
		see = see,
		site = site,
		names = {},
		things = {},
		thrown = {},
		stuff = STUFF[site.row.land] or "",
	}, Scene) :: any
	self:Name("care/puff")
	return self
end

function Scene:Name(name: string): string
	local full = name .. self.stuff
	if not table.find(self.names, full) then
		table.insert(self.names, full)
	end
	return full
end

function Scene:Put(name: string, shadow: boolean?): any
	local thing = self.ctx:Get("Folk"):Thing(name .. self.stuff, workspace, { shadow = shadow ~= false })
	table.insert(self.things, thing)
	return thing
end

function Scene:Drop(thing: any)
	local n = table.find(self.things, thing)
	if n then
		table.remove(self.things, n)
		thing:Destroy()
	end
end

function Scene:At(x: number, y: number, z: number): CFrame
	return self.site.cf * CFrame.new(x, y, z)
end

function Scene:Floor(x: number, z: number): number
	local wx, wz = Site.out(self.site, x, z)
	return Site.ground(wx, wz) - self.site.y
end

local function place(what: any): Vector3
	return if type(what) == "function" then what() else what
end

function Scene:Throw(name: string, from: any, to: any, seconds: number, options: any?)
	local o = options or {}
	local thing = self:Put(name)
	thing:Show(not o.wait)
	table.insert(self.thrown, {
		thing = thing,
		from = if o.wait then from else place(from),
		to = to,
		long = seconds,
		t = -(o.wait or 0),
		o = o,
	})
end

function Scene:Bed(): any
	local Hills = self.ctx:Get("Hills")
	return Hills and Hills:Bed(self.site.key)
end

-- As it is drawn just now; the formula only as long as it is not.
function Scene:Head(): CFrame
	local form, bed = self.site.form, self:Bed()
	for _, piece in if bed and bed.on then bed.pieces else {} do
		if piece.part == "head" then
			return piece.thing:GetPivot()
		end
	end
	local root = if bed then bed.root * bed.body else self.site.cf
	local h = form.head
	return root
		* CFrame.new(h[1], h[2], h[3])
		* CFrame.Angles(math.rad(h[4] + (self.nod or 0)), math.rad(h[5] + (self.look or 0)), 0)
end

function Scene:Mouth(x: number?, y: number?, out: number?): CFrame
	local at = Config.MOUTH[self.site.row.form]
	return self:Head() * CFrame.new(x or 0, at[1] + (y or 0), at[2] + (out or 0))
end

function Scene:Back(x: number, z: number, up: number?): (CFrame, Vector3)
	local form, bed = self.site.form, self:Bed()
	local at = if bed
		then bed.At(x, z, up)
		else Form.place(self.site.row) * CFrame.new(
			x,
			Form.feet(form, x, z) + (up or 0) + (self.site.row.y or 0),
			z
		)
	local dx = (Form.feet(form, x + 5, z) - Form.feet(form, x - 5, z)) / 10
	local dz = (Form.feet(form, x, z + 5) - Form.feet(form, x, z - 5)) / 10
	local steep = math.sqrt(dx * dx + dz * dz)
	if steep < 0.02 then
		return at, Vector3.zero
	end
	local tilted = at * CFrame.fromAxisAngle(Vector3.new(-dz / steep, 0, dx / steep), math.atan(steep))
	return tilted, at:VectorToWorldSpace(Vector3.new(-dx, -steep * steep, -dz) / steep)
end

function Scene:Mine(): any
	local at, size = self:Me()
	local x, z = Site.into(self.site, at.X, at.Z)
	local hx, hz = Site.hill(self.site, at.X, at.Z)
	local y = Form.feet(self.site.form, hx, hz)
	return {
		x = x,
		z = z,
		hx = hx,
		hz = hz,
		size = size,
		at = at,
		on = y > 0 and at.Y < y + (self.site.row.y or 0) + 14,
		user = Players.LocalPlayer and Players.LocalPlayer.UserId or 0,
	}
end

function Scene:Voice(mood: string)
	self.ctx.Stage.Sound:Voice(self.site.row.line, mood, { kg = 5000, volume = 1, at = self:Head().Position })
end

function Scene:Me(): (Vector3, number)
	local Mount = self.ctx:Get("Mount")
	return Mount:Place().Position, Mount:Size()
end

function Scene:Who(user: number): (CFrame?, number)
	local critter = self.ctx:Get("Mount"):Body(user)
	if critter and critter.place then
		return critter.place, critter.height
	end
	return nil, 2
end

function Scene:Look(x: number, z: number): number
	local wx, wz = Site.out(self.site, x, z)
	local hx, hz = Site.hill(self.site, wx, wz)
	local head = self.site.form.head
	return math.clamp(math.deg(math.atan2(hx - head[1], hz - head[3])), -24, 24)
end

function Scene:Film(name: string, step: (number) -> (CFrame, number, Vector3?))
	self:Cut()
	self.camera =
		self.ctx.Stage.Camera:Take({ name = name, priority = 45, blend = 0.7, film = true, step = step })
end

function Scene:Cut()
	if self.camera then
		self.camera:Release(0.8)
		self.camera = nil
	end
end

function Scene:Finger(size: number?)
	if size == self.pointed then
		return
	end
	self.pointed = size
	if self.finger then
		self.finger()
		self.finger = nil
	end
	local Hud = self.ctx:Get("Hud")
	if size and Hud then
		self.finger = Hud:Finger("tap", size, 2)
	end
end

function Scene:Help(kind: any, play: any, now: number)
	local me = self:Mine()
	me.n, me.carry = 1, play.carry and play.carry["u" .. me.user]
	local close = me.on or kind.inside(self.site, me.x, me.z, me.hx, me.hz, 20) -- the ring as the server has it
	local hint = if close then kind.hint(play, me, now, self.site) else nil
	self:Finger(if hint and hint.size ~= me.size then hint.size else nil)
	self.hint = hint
	if hint then
		local x, z = Site.out(self.site, hint.x, hint.z)
		self.goal = Vector3.new(x, self.ctx:Get("Land"):Height(x, z), z)
	end
	self:_button(hint and hint.size)
end

function Scene:_button(size: number?)
	if size == self.offered then
		return
	end
	self.offered = size
	if self.unoffer then
		self.unoffer()
		self.unoffer = nil
	end
	local Hud = self.ctx:Get("Hud")
	if not size or not Hud then
		return
	end
	local lead = Hud:Lead()
	self.unoffer = Hud:Offer("care", {
		icon = "paw",
		picture = lead and { line = lead.line, form = size + 1, coat = lead.coat, stuff = lead.stuff },
		text = BODIES[size + 1],
		at = function()
			return self.goal
		end,
		up = 7,
		reach = 450, -- from everywhere in the ring
		order = -1, -- whatever else lies there goes first
		fn = function()
			self:Ask()
		end,
	})
end

function Scene:Ask()
	local hint = self.hint
	if not hint or self.asked and self.clock - self.asked < 0.4 then
		return
	end
	self.asked = self.clock
	task.spawn(function()
		self.ctx.Net:Request("Hand", {}) -- the equal lights, before there is anything a kitten could do
	end)
	local at, size = self:Me()
	local from = at + Vector3.new(0, 2 + size * 7, 0)
	for n = 1, 4 do
		self:Throw("care/puff", from, function()
			return self.goal + Vector3.new(0, 4, 0)
		end, 0.35 + n * 0.16, { high = 6 + n * 3, scale = 0.1 + n * 0.04 })
	end
	self.ctx.Stage.Sound:Play("asks", { at = self:Head().Position, volume = 1 })
	self.pointed = nil
	self:Finger(if hint.size ~= size then hint.size else nil)
end

function Scene:Answer(pose: any, paw: string?): any
	local since = if self.asked then self.clock - self.asked else ANSWER
	if not pose or since >= ANSWER then
		return pose
	end
	local k = math.min(since * 8, 1) * math.min((ANSWER - since) * 3, 1)
	local me = self:Mine()
	local ear = pose.ear or { 0, 0 }
	pose.face = if pose.face == "awake" then "awake" else "peek"
	pose.look = (pose.look or 0) * (1 - k) + self:Look(me.x, me.z) * k
	pose.nod = (pose.nod or 0) - 5 * k + 2 * k * math.sin(since * 9)
	pose.ear = { ear[1] + 18 * k, ear[2] + 18 * k }
	if paw then
		pose[paw] = math.max(pose[paw] or 0, k * (6 + 2.5 * math.sin(since * 26)))
	end
	return pose
end

function Scene:Step(dt: number)
	self.clock += dt
	for n = #self.thrown, 1, -1 do
		local one = self.thrown[n]
		one.t += dt
		if one.t < 0 then
			continue
		elseif one.o.wait then
			one.from = place(one.from)
			one.thing:Show(true)
		end
		local share = math.min(one.t / one.long, 1)
		local o = one.o
		local at = one.from:Lerp(place(one.to), share)
			+ Vector3.new(0, 4 * (o.high or 12) * share * (1 - share), 0)
		one.thing:At(
			CFrame.new(at) * CFrame.Angles((o.turns or 1) * 2 * math.pi * share, share * 2, 0),
			o.scale or 1
		)
		if share >= 1 then
			table.remove(self.thrown, n)
			self:Drop(one.thing)
			if o.done then
				o.done(at)
			end
		end
	end
end

function Scene:Destroy()
	self:Cut()
	self:Finger(nil)
	self:_button(nil)
	for _, thing in self.things do
		thing:Destroy()
	end
	table.clear(self.things)
	table.clear(self.thrown)
end

return Scene
