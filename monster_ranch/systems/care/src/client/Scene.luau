--[[
	Scene: what the three needs have in common on this side: things of the Kit in the stuff of the land, throws, the giant's head, the film.

		local s = Scene.new(ctx, see, site)          s.names = {} : filled by s:Name, asked of the Kit before anything stands
		s:Name("care/pan") -> name in the stuff of this land          s:Put(name, shadow?) -> thing (Folk:Thing), goes with the scene
		s:Drop(thing)
		s:At(x, y, z) -> CFrame                      a place in the frame of the pan          s:Floor(x, z) -> studs over its ground there
		s:Throw(name, from, to, seconds, { high, turns, scale, done })          from, to = Vector3 or fn() -> Vector3
		s:Mouth(x?, y?, out?) -> CFrame              before its lips, as it lies now, looking out          s:Head() -> CFrame
		s:Me() -> Vector3, size                      s:Who(user) -> CFrame | nil, height
		s:Look(x, z) -> degrees                      its nose towards that place of the site
		s:Film(name, step) , s:Cut()                 a written shot for whoever is in the ring
		s:Finger(size | nil)                         the silhouette that would help, for whoever does nothing
		s:Step(dt)   s:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Care.Config)
local Site = require(ReplicatedStorage.Systems.Care.Site)

local Scene = {}
Scene.__index = Scene

local STUFF = { plush = "@plush", jelly = "@jelly" }

function Scene.new(ctx: any, see: any, site: any): any
	return setmetatable({
		ctx = ctx,
		see = see,
		site = site,
		names = {},
		things = {},
		thrown = {},
		stuff = STUFF[site.row.land] or "",
	}, Scene) :: any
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
	table.insert(self.thrown, { thing = thing, from = place(from), to = to, long = seconds, t = 0, o = o })
end

function Scene:Head(): CFrame
	local form, bed = self.site.form, self.ctx:Get("Hills") and self.ctx:Get("Hills"):Bed(self.site.key)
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

function Scene:Step(dt: number)
	for n = #self.thrown, 1, -1 do
		local one = self.thrown[n]
		one.t += dt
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
	for _, thing in self.things do
		thing:Destroy()
	end
	table.clear(self.things)
	table.clear(self.thrown)
end

return Scene
