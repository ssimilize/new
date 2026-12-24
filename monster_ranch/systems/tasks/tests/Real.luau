--[[
	Real: one player in the real game on a phone, riding a real monster to a task: for client specs and for pictures.

		local r = Real.new(h, c, p, lights)            h, c, p as a spec or a scene has started them, with Real.SERVER and Real.CLIENT
		r:Go(x, z, turn?)     there at once            r:Size(size)      the monster she rides, as with the ladder
		r:Slide(key, size)    with a finger            r:Ask(task)       a tap on the prompt of that task
		r:Now(task) -> open[task].now                  r:View(task)      what stands there on this phone, or nil
		r:Stars() -> n
	In a scene, give the seconds a player would need between two of them (s:Step), in a spec c:Advance.
]]
local Real = {}
Real.__index = Real

Real.SERVER = { "big", "land", "friends", "mount", "bag", "story", "tasks" }
Real.CLIENT = { "big", "land", "friends", "mount", "bag", "story", "hud", "tasks" }

function Real.new(h: any, c: any, p: any, lights: number?): any
	local self = setmetatable({ h = h, c = c, p = p }, Real) :: any
	self.Big, self.Mount = h:System("Big"), h:System("Mount")
	self.Tasks, self.Land = h:System("Tasks"), h:System("Land")
	for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
		if self.Big:Pool(p) < (lights or 1) then
			self.Big:Grant(p, why)
		end
	end
	return self
end

function Real:Run(fn: () -> ())
	self.c.world:Run(fn)
end

function Real:Go(x: number, z: number, turn: number?)
	self.Mount:Put(self.p, x, self.Land:Height(x, z), z, "film", turn)
end

function Real:Size(size: number)
	self:Run(function()
		self.c.kernel:Get("Big"):Wish(self.c.kernel:Get("Mount"):Lead(), size)
	end)
end

function Real:Slide(key: string, size: number)
	self:Run(function()
		self.c.kernel:Get("Big"):Wish(key, size)
	end)
end

function Real:View(task: string): any
	return self.c.kernel:Get("Tasks"):View(task)
end

function Real:Ask(task: string)
	self:Run(function()
		self.c.kernel:Get("Tasks"):Ask(task)
	end)
end

function Real:Now(task: string): any
	return self.h.kernel.State:GlobalRoot("Tasks").open[task].now
end

function Real:Stars(): number
	return self.h:System("Bag"):Count(self.p, "star")
end

return Real
