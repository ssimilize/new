--[[
	Body: a wild monster near enough to be a critter. It knows how to do each act of shared/Herd.

		Body.new(ctx, row, marks) -> body    unseen until its mesh is there: `body.shown`; marks: client/Mark, says that it is wild
		body:Step(now, x, y, z, r, act, speed, turn, slope, aloft?)
		body:Size(size)                      it is another size now: it swells or shrinks, and gets the body of that size as soon as there is one
		body:Coat(id | nil)                  the look of a weather, or its own again
		body:Hide(on)                        out of the world, but kept ready
		body:Take() / body:Back()            another system moves the critter now (a fight, somebody's hands), or not any more
		body:Destroy(joined?)                joined: it is somebody's friend now, its mark flies off
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Herd = require(ReplicatedStorage.Systems.Wild.Herd)

local ACTS = Herd.ACTS
local SWELL = 0.35
local LIMBO = Instance.new("Folder") -- never in the world: who has no body yet waits here

local Body = {}
Body.__index = Body

-- Five families still have the body of the old game, without the moves of the workshop.
local PLAIN = {
	nibble = "eat",
	drink = "eat",
	headTilt = "peek",
	scratch = "shake",
	stretch = "stretch",
	bigyawn = "yawn",
	boing = "hop",
	happy = "hop",
	play = "cheer",
	boop = "peek",
	call = "cheer",
	hideface = "shy",
	strut = "proud",
	scared = "shiver",
	tailspin = "trick",
	awe = "peek",
	wow = "cheer",
	beg = "cheer",
	petted = "pet",
	surprised = "shiver",
	shake = "shake",
	eat = "eat",
}

-- What a guest still has on its head from creeping out under the hem, as long as one has none of its family: a small heap of cloud,
-- a little askew. The wardrobe of the critters gets it from here; nobody can buy it.
local function cloud(ctx)
	local hats = (require(ctx.Player.PlayerScripts.Core.Critters.Wear) :: any).HATS
	if hats.cloud then
		return
	end
	local white, shade = Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 226, 255)
	local function ball(size: number, x: number, y: number, z: number, colour: Color3)
		return { "ball", Vector3.new(size, size * 0.82, size), CFrame.new(x, y, z), colour }
	end
	hats.cloud = {
		ball(0.52, 0.04, 0.12, 0.02, white),
		ball(0.4, -0.25, 0.05, 0.05, shade),
		ball(0.36, 0.32, 0.06, 0, white),
		ball(0.3, 0.12, 0.08, -0.24, shade),
		ball(0.22, 0.48, 0.0, 0.08, shade),
	}
end

local function critter(ctx, row, size: number, marks: any): any
	if row.cloud then
		cloud(ctx)
	end
	local one = ctx.Critters.New({
		line = row.line,
		form = row.size + 1,
		stuff = row.stuff,
		coat = row.coat or row.sky or nil,
		outfit = if row.cloud then { hat = "cloud" } else nil,
		size = size,
		own = false,
		still = true,
	})
	-- Nobody sees an egg in the meadow: it is out of the world until it has its body.
	one.wildHome, one.wildWaits = one.model.Parent, true
	one.home = LIMBO
	one.model.Parent = LIMBO
	if not row.cloud then
		one.wildMark = marks:Put(one, row.stuff) -- a guest with cloud on its head says it already
	end
	return one
end

-- Gives its mark back first: the Kit keeps it for the next one.
local function gone(one)
	if one.wildMark then
		one.wildMark()
	end
	one:Destroy()
end

function Body.new(ctx, row, marks): any
	local self = setmetatable({
		ctx = ctx,
		row = row,
		marks = marks,
		critter = critter(ctx, row, row.studs, marks),
		shown = false,
		act = 0,
		again = 0,
		handle = nil :: any,
		next = nil :: any, -- the critter of its new size, until that has its mesh
		held = false,
		gone = false,
	}, Body)
	return self
end

function Body:Size()
	if self.gone then
		return
	end
	self.critter:Resize(self.row.studs, SWELL)
	self.critter:Squash(-0.2)
	if self.next then
		gone(self.next)
		self.next = nil
	end
	if self.critter.form ~= self.row.size + 1 then
		self.next = critter(self.ctx, self.row, self.row.studs, self.marks)
	end
end

-- A weather dresses it, or is over (nil).
function Body:Coat(coat: string?)
	self.critter:Coat(coat, self.shown)
	if self.next then
		self.next:Coat(coat)
	end
end

function Body:_arrived(one): boolean
	if one.wildWaits and one.mesh and one.level ~= "off" then
		one.wildWaits, one.home = nil, nil
		one.model.Parent = one.wildHome
	end
	return not one.wildWaits
end

function Body:_do(def)
	local one = self.critter
	local handle
	if def.act then
		handle = one:Do(def.act)
	elseif def.own or def.trick then
		if one.puppet then
			local name = def.own
			if def.trick then
				local tricks = one:Tricks()
				name = tricks[(def.trick - 1) % math.max(1, #tricks) + 1]
			end
			handle = one:Own(name)
		else
			handle = one:Do(if def.own then PLAIN[def.own] or "shake" else "trick")
		end
	end
	self.handle = handle
	self.again = 0
end

function Body:_begin(code: number)
	local def = ACTS[code]
	local one = self.critter
	self.act = code
	if self.handle then
		self.handle:Stop()
		self.handle = nil
	end
	one:Mood(def.mood or "calm")
	local look = def.look
	if look == "player" then
		one:LookAt(function()
			return self.row.sees()
		end)
	elseif look == "sky" then
		one:LookAt(one.place * CFrame.new(0, 6 * one.height, -4 * one.height).Position)
	else
		one:LookAt(nil)
	end
	if not def.moves then
		self:_do(def)
	end
end

function Body:Hide(on: boolean)
	if on ~= (self.hidden or false) then
		self.hidden = on
		local one = self.critter
		if on and not one.wildWaits then
			one.home = LIMBO
			one.model.Parent = LIMBO
		elseif not one.wildWaits then
			one.home = nil
			one.model.Parent = one.wildHome
		end
	end
end

function Body:Take()
	if not self.held then
		self.held = true
		self.critter:Drive(nil)
		self.critter:LookAt(nil)
		if self.handle then
			self.handle:Stop()
			self.handle = nil
		end
		self.act = 0
	end
end

function Body:Back()
	if self.held then
		self.held = false
		self.critter:Stop()
	end
end

function Body:Step(
	now: number,
	x: number,
	y: number,
	z: number,
	r: number,
	act: number,
	speed: number,
	turn: number,
	slope: number,
	aloft: CFrame? -- not on the ground: exactly here (Perch)
)
	local one = self.critter
	if self.next then
		self.next:Place(one.place)
		if self:_arrived(self.next) then
			-- The new body takes over in the middle of the swelling, so that nobody sees the seam.
			self.next.height = one.height
			self.next:Resize(self.row.studs, SWELL)
			self.next:Squash(-0.25)
			gone(one)
			one = self.next
			self.critter, self.next, self.handle, self.act = one, nil, nil, 0
			self.shown = true
		end
	end
	if not self.shown then
		self.shown = self:_arrived(one)
	end
	if self.held then
		return
	end
	local place = CFrame.new(x, y, z) * CFrame.Angles(0, r, 0) * CFrame.Angles(slope, 0, 0)
	if aloft then
		self.x = nil
		one:Place(aloft)
	elseif speed > 0 or turn ~= 0 or self.x ~= x or self.z ~= z or self.r ~= r or self.y ~= y then
		self.x, self.y, self.z, self.r = x, y, z, r
		one:Place(place)
	end
	if act ~= self.act then
		self:_begin(act)
	end
	one:Drive(speed, turn)
	local def = ACTS[act]
	local handle = self.handle
	if def.again and handle and handle.Done then
		if self.again == 0 then
			self.again = now + def.again * (0.6 + 0.8 * ((self.row.id * 0.37 + now) % 1))
		elseif now >= self.again then
			self:_do(def)
		end
	end
end

function Body:Destroy(joined: boolean?)
	self.gone = true
	if joined and self.critter.wildMark and self.shown then
		self.marks:Free(self.critter)
	end
	gone(self.critter)
	if self.next then
		gone(self.next)
	end
end

return Body
