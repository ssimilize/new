--[[
	Sparks: the drawn effects of the workshop (Kit/Fx.luau): bolts, puffs of cloud, rain, notes, stars with ink around
	them. They belong to a line's own moves and to her evolution; steps, landings, hearts and snoring are the stage's.

		Sparks.new(folder) -> sparks          one for all critters
		sparks:Pet(puppet) -> pet             how the workshop's effects see this body
		sparks:Mark(pet, name, ...)           a moment: "bolt", "poof", "shock" ...
		sparks:Alive(pet, pose, face, dt)     what lasts: rain, crackle, notes round a tail
		sparks:Ready(line?)                   makes the usual drawings ahead of time, one after the other
		sparks:Step(dt)   sparks:Quality(1..3)   sparks:Destroy()

	A drawing is a small mesh made on the device. It is made when it is wanted for the first time, one at a time. A short
	spark is left out until then; what lasts (a bowl, the blot a whole pet has turned into) comes as soon as it is there.
	Unused pieces are thrown away after eight seconds.
]]

local Forms = require(script.Parent.Kit.Forms)
local Fx = require(script.Parent.Kit.Fx)

local Sparks = {}
Sparks.__index = Sparks

local MOST = { 24, 60, 110 } -- pieces in the air at once, by quality
local IDLE = 8
local STAYS = 1e6 -- seconds: a piece that is there until somebody ends it
local LASTS = 0.9 -- seconds: who is seen that long is worth waiting for
local LEAST = 0.4 -- of them left when the drawing is ready, or it does not come at all
local USUAL =
	{ "spark", "star", "puff", "burst", "wave", "dust", "zap", "bolt1", "bolt2", "bolt3", "drop", "smoke" }

local OVER = 0.1 -- a puddle lies on the grass: what is painted on that ends here, above what one stands on

local ZERO = Vector3.zero

-- One set of drawings, its making spread over time. Everything else is the workshop's own code.
local Lazy = setmetatable({}, { __index = Fx })
Lazy.__index = Lazy

function Lazy:_make(name: string, shape, cells, image)
	self.recipes[name] = { shape, cells, image }
end

function Lazy:_want(name: string)
	if self.asked[name] or not self.recipes[name] then
		return
	end
	self.asked[name] = true
	table.insert(self.queue, name)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		while #self.queue > 0 and not self.dead do
			local next = table.remove(self.queue, 1)
			local recipe = self.recipes[next]
			local ok, problem = pcall(Fx._make, self, next, recipe[1], recipe[2], recipe[3])
			if not ok and not self.told then
				self.told = true
				warn("[Critters] a drawing could not be made: " .. tostring(problem))
			end
			self.tried[next] = true
			local late = self.late[next] or {}
			self.late[next] = nil
			if self.made[next] and not self.dead then
				for _, o in late do
					o.life -= if o.life > STAYS then 0 else self.clock - o.asked
					if o.life > LEAST and #self.live < self.most then
						Fx.Add(self, next, o)
					end
				end
			end
			task.wait(0.05)
		end
		self.busy = false
	end)
end

function Lazy:Add(name: string, o)
	o.owner = self.owner
	if not self.made[name] then
		o.t = o.t or 0
		if (o.life or 0) > LASTS and self.recipes[name] and not self.tried[name] then
			-- It comes as soon as it is made, or her first meal is one without a bowl. Noted before it is wanted: it may be made at once.
			o.asked = self.clock
			self.late[name] = self.late[name] or {}
			table.insert(self.late[name], o)
		end
		self:_want(name)
	elseif #self.live < self.most then
		return Fx.Add(self, name, o)
	end
	return o -- not there yet, or enough in the air: nobody sees this one
end

-- The cloud that held her flies apart: to the sides and away, never over her face.
function Fx.Marks.storms(fx, pet)
	local size, at = pet.size, pet.Point("chest", Vector3.new(0, 0.1, 0))
	local look = workspace.CurrentCamera.CFrame.LookVector
	fx:Many(20, function(i, n)
		local a, h = i / n * 2 * math.pi, ((i * 7) % 10) / 10
		local d = Vector3.new(math.sin(a), h * 1.3 - 0.3, math.cos(a))
		if d:Dot(look) < 0.1 then
			d -= look * (d:Dot(look) - 0.35)
		end
		fx:Add(if i % 3 == 0 then "smoke" else "puff", {
			at = at + d * 0.45 * size,
			v = d * size * 3.4,
			drag = 3,
			size = size * (0.10 + 0.08 * h),
			life = 0.75 + 0.3 * h,
			spin = 1.4,
			hold = 12,
		})
	end)
end

function Sparks.new(folder: Instance)
	local home = Instance.new("Folder")
	home.Name = "Sparks" -- hangs in the world only while something is in the air
	return setmetatable({ home = home, folder = folder, idle = 0, most = MOST[3], light = false }, Sparks)
end

-- The set is made when the first effect is wanted; its one small picture takes a moment.
function Sparks:_open()
	if self.fx or self.opening or self.dead then
		return self.fx
	end
	self.opening = true
	task.spawn(function()
		local make = Fx._make
		local recipes = {}
		-- Fx.new makes all drawings at once: here it only says what there is.
		Fx._make = function(_, name, shape, cells, image)
			recipes[name] = { shape, cells, image }
		end
		local ok, fx = pcall(Fx.new, nil)
		Fx._make = make
		self.opening = false
		if not ok or self.dead then
			return
		end
		fx.folder:Destroy()
		fx.folder = self.home
		fx.recipes, fx.asked, fx.queue, fx.late, fx.tried = recipes, {}, {}, {}, {}
		fx.clock = 0
		fx.over = OVER
		fx.most, fx.light = self.most, self.light
		self.fx = setmetatable(fx, Lazy)
		for _, name in USUAL do
			fx:_want(name)
		end
	end)
	return self.fx
end

function Sparks:Ready(line: string?)
	local fx = self:_open()
	if fx and line then
		fx:Want(line)
	end
end

function Sparks:Quality(quality: number)
	self.most, self.light = MOST[quality], quality < 3
	if self.fx then
		self.fx.most, self.fx.light = self.most, self.light
	end
end

function Sparks:Mark(pet, name: string, ...)
	self:Ready(pet.style)
	local fx = self.fx
	if fx then
		fx.owner = pet
		fx:Mark(pet, name, ...)
		fx.owner = nil
	end
end

function Sparks:Alive(pet, pose, face, dt: number)
	local fx = self.fx
	if fx then
		fx.owner = pet
		fx:Alive(pet, pose, face, dt)
		fx.owner = nil
	end
end

-- She is taken away, perhaps in the middle of a trick: what holds on to her goes with her. A jet of water asks its pet how high
-- it lifts her, and would ask for ever. What only flies through the air may finish.
function Sparks:Gone(pet)
	local fx = self.fx
	if not fx then
		return
	end
	for _, o in fx.live do
		if o.owner == pet and (o.follow or o.life > STAYS) then
			o.follow, o.life = nil, o.t + 0.25
		end
	end
	for _, late in fx.late do
		for i = #late, 1, -1 do
			if late[i].owner == pet then
				table.remove(late, i)
			end
		end
	end
end

function Sparks:Step(dt: number)
	local fx = self.fx
	if not fx then
		return
	end
	fx.flash = 0 -- the light of the world belongs to the stage
	fx.clock += dt
	if #fx.live > 0 then
		if self.home.Parent ~= self.folder then
			self.home.Parent = self.folder
		end
		self.idle = 0
		fx:Step(dt)
		return
	end
	self.idle += dt
	if self.idle > IDLE and self.idle - dt <= IDLE then
		for _, pool in fx.pool do
			for _, part in pool do
				part:Destroy()
			end
			table.clear(pool)
		end
		self.home.Parent = nil
	end
end

function Sparks:Destroy()
	self.dead = true
	local fx = self.fx
	if fx then
		fx.dead = true
		fx:Clear()
		for name, pool in fx.pool do
			for _, part in pool do
				part:Destroy()
			end
			fx.made[name]:Destroy()
		end
		self.fx = nil
	end
	self.home:Destroy()
end

-- What the workshop's effects ask a body. Points are given in body heights from a bone, answers are places in the world.
function Sparks:Pet(puppet)
	local critter, solver, player = puppet.critter, puppet.solver, puppet.player
	local form = critter.rig.kit.form
	local headsize = critter.rig.kit.data.size or 1
	local place = critter.place
	local function world(q: Vector3): Vector3
		if puppet.critter then
			place = critter.place
		end
		return place * ((puppet.back or CFrame.identity) * q * critter.body.k)
	end
	local pet: any = { size = critter.body.k, style = Forms.style(form), solid = Forms.solid(form) }
	pet.meal, pet.headsize = solver.meal or Forms.meal(form), headsize -- the bowl stands where her mouth arrives
	function pet.Point(bone: string, offset: Vector3): Vector3
		local M = solver.M
		local w = M[bone] or M.hole or M.chest or CFrame.identity
		if bone == "head" then
			offset *= headsize
		end
		local way = if bone == "root" then w else (puppet.back or CFrame.identity):Inverse()
		return world(w.Position + way:VectorToWorldSpace(offset))
	end
	function pet.Forward(): Vector3
		return critter.place.LookVector
	end
	function pet.Tip(bone: string): Vector3?
		local w = solver.M[bone]
		return w and world(w * (solver.tip[bone] - solver.at[bone]))
	end
	local lips = if solver.at.mOpen then solver.at.mOpen - solver.at.head else ZERO
	function pet.Mouth(): Vector3
		return world(solver.M.head * lips)
	end
	function pet.Mark(name: string)
		self:Mark(pet, name, 0)
	end
	function pet.busy(): boolean
		return #player.acts > 0
	end
	function pet.hit(side: string): Vector3? -- the drum under this paw gives way
		local paw = solver.M["arm" .. side .. "3"]
		local best, far = nil, math.huge
		for i = 1, 8 do
			local m = solver.M["drum" .. i]
			local away = if m and paw then (m.Position - paw.Position).Magnitude else math.huge
			if away < far then
				best, far = i, away
			end
		end
		if not best then
			return nil
		end
		solver.kick[best] = { x = 0, v = -9 }
		return world(solver.M["drum" .. best].Position)
	end
	function pet.beat()
		player.pulse = 1
		for i = 1, 8 do
			solver.kick[i] = { x = 0, v = 7 }
		end
	end
	function pet.pose()
		return player.pose or {}
	end
	function pet.drum(): Vector3?
		return player.hit and pet.Tip("drum" .. player.hit)
	end
	function pet.lift(): number
		return ((player.pose and player.pose.ry or 0) * solver.leg) * critter.body.k
	end
	function pet.Fly(): Vector3
		local p = player.pose or {}
		return world(solver.M.root * (Vector3.new(p.flyX or 0, p.flyY or 0, -(p.flyZ or 0)) * solver.leg))
	end
	function pet.Tongue(): Vector3?
		return solver.M.tongue4 and world(solver.M.tongue4.Position)
	end
	if solver.at.hole then
		function pet.hole(): Vector3
			return world(solver.M.hole.Position)
		end
	end
	function pet.quiet(): boolean
		return player.extra ~= nil
	end
	return pet
end

return Sparks
