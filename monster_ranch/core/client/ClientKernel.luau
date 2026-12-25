--[[
	ClientKernel: lifecycle for the client half of every system.

	A client module (systems/<id>/src/client/init.luau) returns:
	  { Name = "Seesaw", Dependencies = { "Pets" }?, Init = function(ctx) end, Start = function() end,
	    Screens = { "Team" }? }

	ctx (one per system; its screens get the same one):
	  ctx.Name, ctx.Player
	  ctx.Net:Request(action, payload) -> ok, dataOrErr     ctx.Net:RequestOnce(...)
	  ctx.Net:On(event, fn)
	  ctx.Store:Get(path) / Watch(path, fn) / WhenReady(fn)
	  ctx:Use(path)                the value at a path as a Live value; made inside a Live scope it
	                               ends with that scope, otherwise with ctx.Bin
	  ctx.Cue:Publish(cue, ...) / ctx.Cue:Subscribe(cue, fn)  (client systems tell each other)
	  ctx.Router:Open(screen, params) / Close(screen?) / Toggle / IsOpen / Current / Root / Has
	  ctx.Prefs                    what the player prefers, as Live values (core/client/Prefs)
	  ctx.UI, ctx.Stage, ctx.Critters, ctx.World   the modules Core.UI, Core.Stage, ... when they exist
	  ctx:Get(name)                another client system's module (nil when it is off or failed)
	  ctx:Now()                    server-synchronised unix time
	  ctx:OnStep(fn, { hz?, name })   the only way to run something every frame
	  ctx:StepCosts()              what every step job costs, for the performance page
	  ctx.Bin                      everything you create; what ctx.Net:On, Cue:Subscribe, Store:Watch
	                               and OnStep return is in it already

	Names of your own system are written without prefix, others with it ("Pets.Grown").

	Core.UI, Core.Stage, Core.Critters and Core.World may have an Attach(kernel): it runs once, before
	any system, and is where the interface kit sets kernel.Router.Layer and Presenter and listens to
	kernel.Net:On("Kernel.Notify", ...).
]]

local Players = game:GetService("Players")
local Packages = game:GetService("ReplicatedStorage").Packages

local Bin = require(Packages.Bin)
local Live = require(Packages.Live)
local Signal = require(Packages.Signal)
local Trace = require(Packages.Trace)

local Cover = require(script.Parent.Cover)
local NetClient = require(script.Parent.NetClient)
local Prefs = require(script.Parent.Prefs)
local Router = require(script.Parent.Router)
local Steps = require(script.Parent.Steps)
local Store = require(script.Parent.Store)

local ClientKernel = {}
ClientKernel.__index = ClientKernel

local CORE_MODULES = { "UI", "Stage", "Critters", "World" }

-- options = { contracts = Contracts }
function ClientKernel.new(options)
	local self = setmetatable({}, ClientKernel)
	self.Player = Players.LocalPlayer
	self.Contracts = options.contracts
	self.Store = Store.new()
	self.Net = NetClient.new(self.Store)
	self.Steps = Steps.new()
	self.Router = Router.new(self)
	self.Prefs = Prefs.new()
	self.Core = {}
	self._cues = {} -- [full name] = Signal
	self._systems = {} -- [name] = { module, folder, state = "added"|"ready"|"failed", ctx }
	self._order = {}
	self.Weights = {} -- [system or Core module] = KB of Lua it took while it was read, set up and started
	return self
end

function ClientKernel:_cue(full: string)
	local signal = self._cues[full]
	if not signal then
		signal = Signal.new()
		self._cues[full] = signal
	end
	return signal
end

-- folder: the module's own ModuleScript, for its Screens.
function ClientKernel:AddSystem(module, folder)
	assert(type(module) == "table" and type(module.Name) == "string", "client module must have a Name")
	assert(self._systems[module.Name] == nil, "client system added twice: " .. module.Name)
	self._systems[module.Name] = { module = module, folder = folder, state = "added" }
end

-- What this one has taken since `before` (gcinfo). A sweep in the middle makes it too little, never too much.
function ClientKernel:Weigh(name: string, before: number)
	self.Weights[name] = (self.Weights[name] or 0) + math.max(0, gcinfo() - before)
end

function ClientKernel:Get(name: string)
	local entry = self._systems[name]
	return entry and entry.state == "ready" and entry.module or nil
end

function ClientKernel:SystemState(name: string): string?
	local entry = self._systems[name]
	return entry and entry.state
end

function ClientKernel:Now(): number
	return workspace:GetServerTimeNow()
end

function ClientKernel:_context(name: string)
	local kernel, contracts = self, self.Contracts
	local bin = Bin.new()

	-- Puts a connection in the system's Bin, and takes it out again when it is disconnected early.
	local function own(conn)
		local handle = { Connected = true }
		function handle.Disconnect()
			if handle.Connected then
				handle.Connected = false
				bin:Remove(handle) -- gone already when the Bin itself is being emptied
				conn:Disconnect()
			end
		end
		return bin:Add(handle)
	end
	local function screen(target: string?): string?
		return if target == nil or string.find(target, ".", 1, true) then target else name .. "." .. target
	end
	local function request(method: string, action: string, payload: any?): (boolean, any)
		local full = contracts:Name("Actions", name, action)
		if not full then
			return false, "UnknownAction"
		end
		return kernel.Net[method](kernel.Net, full, payload)
	end

	local ctx = {
		Name = name,
		Player = self.Player,
		Bin = bin,
		Prefs = self.Prefs,
		UI = self.Core.UI,
		Stage = self.Core.Stage,
		Critters = self.Core.Critters,
		World = self.Core.World,
	}
	ctx.Net = {
		Request = function(_, action: string, payload: any?)
			return request("Request", action, payload)
		end,
		RequestOnce = function(_, action: string, payload: any?)
			return request("RequestOnce", action, payload)
		end,
		On = function(_, event: string, fn)
			return own(kernel.Net:On(contracts:Name("Events", name, event) or event, fn))
		end,
	}
	ctx.Store = {
		Get = function(_, path: string)
			return kernel.Store:Get(path)
		end,
		Watch = function(_, path: string, fn)
			return own(kernel.Store:Watch(path, fn))
		end,
		WhenReady = function(_, fn)
			kernel.Store:WhenReady(fn)
		end,
	}
	ctx.Cue = {
		Publish = function(_, cue: string, ...: any)
			local full = contracts:Name("Cues", name, cue, true)
			if full then
				kernel:_cue(full):Fire(...)
			end
		end,
		Subscribe = function(_, cue: string, fn)
			return own(kernel:_cue(contracts:Name("Cues", name, cue) or cue):Connect(fn))
		end,
	}
	ctx.Router = {
		Opened = self.Router.Opened,
		Closed = self.Router.Closed,
		Current = function(_)
			return kernel.Router:Current()
		end,
	}
	for _, method in { "Open", "Close", "Toggle", "IsOpen", "Root", "Has" } do
		ctx.Router[method] = function(_, target: string?, params: any?)
			return kernel.Router[method](kernel.Router, screen(target), params)
		end
	end
	function ctx.Use(_, path: string)
		local value, release = kernel.Store:Use(path)
		if Live.IsOwned() then
			Live.Cleanup(release)
		else
			bin:Add(release)
		end
		return value
	end
	function ctx.Get(_, other: string)
		return kernel:Get(other)
	end
	function ctx.Now(_): number
		return kernel:Now()
	end
	function ctx.OnStep(_, fn, options)
		assert(
			type(options) == "table" and type(options.name) == "string",
			'ctx:OnStep needs { name = "..." }'
		)
		return own(kernel.Steps:Add(fn, { name = name .. "." .. options.name, hz = options.hz }))
	end
	function ctx.StepCosts(_)
		return kernel.Steps:Costs()
	end
	return ctx
end

local function order(systems)
	local names = {}
	for name in systems do
		table.insert(names, name)
	end
	table.sort(names)
	local result, visiting, done = {}, {}, {}
	local function visit(name)
		if done[name] then
			return
		end
		assert(not visiting[name], "client dependency cycle at " .. name)
		visiting[name] = true
		for _, dep in systems[name].module.Dependencies or {} do
			if systems[dep] then
				visit(dep)
			end
		end
		visiting[name] = nil
		done[name] = true
		table.insert(result, name)
	end
	for _, name in names do
		visit(name)
	end
	return result
end

-- The modules the rest of the client is built with, as far as they exist.
function ClientKernel:_loadCore()
	for _, name in CORE_MODULES do
		local instance = script.Parent:FindFirstChild(name)
		if instance and instance:IsA("ModuleScript") then
			local before = gcinfo()
			local ok, err = xpcall(function()
				local module = (require :: any)(instance)
				self.Core[name] = module
				if type(module) == "table" and type(module.Attach) == "function" then
					module.Attach(self)
				end
			end, Trace)
			if not ok then
				warn(string.format("[ClientKernel] Core.%s failed: %s", name, tostring(err)))
			end
			self:Weigh("Core." .. name, before)
			Cover.Rest()
		end
	end
end

function ClientKernel:_registerScreens(entry)
	local folder = entry.folder and entry.folder:FindFirstChild("Screens")
	for _, screen in entry.module.Screens or {} do
		local instance = folder and folder:FindFirstChild(screen)
		if instance then
			self.Router:Register(entry.module.Name .. "." .. screen, function()
				return (require :: any)(instance)
			end, entry.ctx)
		else
			warn(
				string.format("[ClientKernel] %s: Screens/%s.luau does not exist", entry.module.Name, screen)
			)
		end
	end
end

function ClientKernel:_init(name: string)
	local entry = self._systems[name]
	local problem = self.Contracts.Failed[name]
	for _, dep in entry.module.Dependencies or {} do
		if not self:Get(dep) then
			problem = problem or "required dependency " .. dep .. " is missing or failed"
		end
	end
	if problem then
		entry.state = "failed"
		warn(string.format("[ClientKernel] %s disabled: %s", name, problem))
		return
	end
	entry.ctx = self:_context(name)
	if entry.module.Init then
		local ok, err = xpcall(entry.module.Init, Trace, entry.ctx)
		if not ok then
			entry.state = "failed"
			entry.ctx.Bin:Destroy()
			warn(string.format("[ClientKernel] %s.Init failed: %s", name, tostring(err)))
			return
		end
	end
	entry.state = "ready"
	self:_registerScreens(entry)
end

-- Behind the cover, over as many frames as it needs (Cover.Rest).
function ClientKernel:Start()
	self:_loadCore()
	self._order = order(self._systems)
	for _, name in self._order do
		local before = gcinfo()
		self:_init(name)
		self:Weigh(name, before)
		Cover.Rest()
	end
	for _, name in self._order do
		local entry = self._systems[name]
		if entry.state == "ready" and entry.module.Start then
			local before = gcinfo()
			task.spawn(function()
				local ok, err = xpcall(entry.module.Start, Trace)
				if not ok then
					warn(string.format("[ClientKernel] %s.Start failed: %s", name, tostring(err)))
				end
			end)
			self:Weigh(name, before)
			Cover.Rest()
		end
	end
	self.Net:Open()
end

return ClientKernel
