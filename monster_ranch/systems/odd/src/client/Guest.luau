--[[
	Guest: a monster in the picture that is nobody's yet. It is not in the world before it has its body, so nobody sees an egg.

		local guest = Guest.new(ctx, { line, stuff, coat?, tall, form? })
		guest:Place(cframe)              its feet, every frame if you like       guest:Tall(studs, seconds?)
		guest:Act({ name, .. }, every)   one of these moves every so many seconds, by itself (call Step)
		guest:Do(name, options?)         guest.critter
		guest:Step(dt)                   guest:Destroy()
]]

local Guest = {}
Guest.__index = Guest

local LIMBO = Instance.new("Folder")

function Guest.new(ctx: any, row: any): any
	local critter = ctx.Critters.New({
		line = row.line,
		form = row.form or 1,
		stuff = row.stuff,
		coat = row.coat,
		size = row.tall,
		own = row.own or false,
		detail = row.detail,
		still = true,
		quiet = true,
	})
	local self = setmetatable({ critter = critter, home = critter.model.Parent, waits = true }, Guest) :: any
	critter.home, critter.model.Parent = LIMBO, LIMBO
	self.place, self.time, self.turn = CFrame.identity, 0, 0
	return self
end

function Guest:Place(at: CFrame)
	self.place = at
	self.critter:Place(at)
	if self.waits and self.critter.mesh and self.critter.level ~= "off" then
		self.waits = false
		self.critter.home, self.critter.model.Parent = nil, self.home
	end
end

function Guest:Tall(studs: number, seconds: number?)
	self.critter:Resize(studs, seconds or 0.3)
end

function Guest:Do(name: string, options: any?): any
	return self.critter:Do(name, options)
end

function Guest:Act(names: { string }?, every: number?)
	self.acts, self.every, self.time = names, every or 4, (every or 4) * 0.7
end

function Guest:Step(dt: number)
	if self.acts then
		self.time += dt
		if self.time >= self.every then
			self.time = 0
			self.turn = self.turn % #self.acts + 1
			self.critter:Do(self.acts[self.turn])
		end
	end
end

function Guest:Destroy()
	self.critter:Destroy()
end

return Guest
