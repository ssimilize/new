--[[
	Real: one player in the real game on a phone, riding a real monster to a task: for client specs and for pictures.

		Real.ready(h, p)                                before the client starts: the first six minutes are over, one friend is with her
		local r = Real.new(h, c, p, lights)            h, c, p as a spec or a scene has started them, with Real.SERVER and Real.CLIENT
		r:Body(user)          r is somebody else on this phone: from now on one sees her there
		r:Go(x, z, turn?)     there at once            r:Size(size)      the monster she rides, as with the ladder
		r:Slide(key, size)    with a finger            r:Ask(task)       a tap on the prompt of that task
		r:Now(task) -> open[task].now                  r:View(task)      what stands there on this phone, or nil
		r:Stars() -> n                   r:Follow(task)    does the next thing its hint says; true once it is solved
	In a scene, give the seconds a player would need between two of them (s:Step), in a spec c:Advance.
]]
local RobloxMock = require("../../../scripts/runtime/RobloxMock")
local Solid = require("./Solid")

local Real = {}
Real.__index = Real

Real.SERVER = { "big", "land", "friends", "mount", "bag", "story", "tasks" }
Real.CLIENT = { "big", "land", "friends", "mount", "bag", "story", "hud", "tasks" }

function Real.ready(h: any, p: any)
	h:Advance(1)
	h:Call(p, "Story.Seen", { step = "mama" })
	h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	-- All her light has been in the new friend already (story, Pour): or it becomes a house in the middle of a picture.
	h:Section(p, "Story").poured = true
	h.kernel.State:Dirty(p, { "profile", "Story", "poured" })
	h:Advance(1)
end

function Real.new(h: any, c: any, p: any, lights: number?): any
	local self = setmetatable({ h = h, c = c, p = p }, Real) :: any
	Solid.on(c)
	self.Big, self.Mount = h:System("Big"), h:System("Mount")
	self.Tasks, self.Land = h:System("Tasks"), h:System("Land")
	self:Lights(lights or 1)
	return self
end

-- So many of her own at least.
function Real:Lights(lights: number)
	for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
		if self.Big:Pool(self.p) < lights then
			self.Big:Grant(self.p, why)
		end
	end
end

-- The Roblox body of somebody else, which the engine would bring to this phone: without it nobody is drawn there. Stand puts it where the
-- server has her.
function Real:Body(user: number)
	self:Run(function()
		local make, world = self.c.Instance.new, self.c.world
		local model, root = make("Model"), make("Part")
		root.Name, root.Size, root.Anchored = "HumanoidRootPart", self.c.globals.Vector3.new(2, 2, 1), true
		root.Transparency, root.Parent = 1, model
		make("Humanoid").Parent = model
		model.PrimaryPart, model.Parent = root, world.workspace
		local other = RobloxMock.newInstance(world, "Player")
		RobloxMock.rawSet(other, "Name", "Friend")
		RobloxMock.rawSet(other, "UserId", user)
		RobloxMock.rawSet(other, "Character", model)
		RobloxMock.rawSet(other, "Parent", world.game:GetService("Players"))
		self.root = root
	end)
	self:Stand()
end

function Real:Stand()
	if self.root then
		local at = self.Mount:Where(self.p)
		self:Run(function()
			self.root.CFrame = self.c.globals.CFrame.new(at.x, at.y + 3, at.z)
		end)
	end
end

function Real:Run(fn: () -> ())
	self.c.world:Run(fn)
end

function Real:Go(x: number, z: number, turn: number?)
	self.Mount:Put(self.p, x, self.Land:Height(x, z), z, "film", turn)
	self:Stand()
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

function Real:Follow(task: string): boolean
	if self.h.kernel.State:GlobalRoot("Tasks").open[task].till then
		return true
	end
	local hint = self.Tasks:Hint(self.p, task) or {}
	local at = self.Mount:Where(self.p)
	if hint.x and at and math.abs(at.x - hint.x) + math.abs(at.z - hint.z) > 1 then
		self:Go(hint.x, hint.z)
	end
	if hint.key and self.Big:Size(hint.key) ~= hint.to then
		self:Slide(hint.key, hint.to)
	end
	if hint.size and self.Big:Size(self.Mount:Lead(self.p)) ~= hint.size then
		self:Size(hint.size)
	end
	if hint.what then
		self.h:Invoke(self.p, "Tasks.Act", { task = task, what = hint.what, n = hint.n })
	end
	return false
end

function Real:Now(task: string): any
	return self.h.kernel.State:GlobalRoot("Tasks").open[task].now
end

function Real:Stars(): number
	return self.h:System("Bag"):Count(self.p, "star")
end

return Real
