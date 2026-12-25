--[[
	Context: the only object a system receives from the kernel (passed to Init).

	It is scoped to one system, which is how the kernel keeps systems built side by side apart:
	  • own names are written without prefix ("Launch"), other systems' names with it ("Pets.Grown"),
	    and only names a Contract.luau declares work.
	  • ctx:Section(player) returns only this system's save section.
	  • ctx:Dirty / DirtySession / DirtyGlobal can only write under this system's name, and only for
	    the roots its contract replicates.
	  • ctx:GetSystem only returns systems listed in Dependencies / OptionalDependencies.
]]

local Failure = require(script.Parent.Failure)

local Context = {}
Context.__index = Context

function Context.new(kernel, entry)
	local module = entry.module
	local self = setmetatable({
		Name = module.Name,
		Clock = kernel.Clock,
		Rng = kernel.Rng,
		Services = kernel.Adapters,
		Analytics = kernel.Analytics,
		_kernel = kernel,
		_entry = entry,
		_allowed = {},
		_begun = {}, -- what Init subscribed and scheduled, for _drop
	}, Context)
	for _, dep in module.Dependencies or {} do
		self._allowed[dep] = "required"
	end
	for _, dep in module.OptionalDependencies or {} do
		self._allowed[dep] = "optional"
	end

	local name = module.Name
	local contracts = kernel.Contracts
	self.Net = {
		Handle = function(_, action: string, handler)
			local full = contracts:Name("Actions", name, action, true)
			if full then
				kernel.Net:Handle(full, handler)
			end
		end,
		Fire = function(_, player, event: string, payload)
			local full = contracts:Name("Events", name, event, true)
			if full then
				kernel.Net:Fire(player, full, payload)
			end
		end,
		FireAll = function(_, event: string, payload)
			local full = contracts:Name("Events", name, event, true)
			if full then
				kernel.Net:FireAll(full, payload)
			end
		end,
		-- A declared event as a buffer that may get lost, many times a second. row: bytes that belong together (Net)
		Stream = function(_, player, event: string, data: buffer, row: number?)
			local full = contracts:Name("Events", name, event, true)
			if full then
				kernel.Net:Stream(player, full, data, row)
			end
		end,
	}
	self.Bus = {
		Publish = function(_, topic: string, player, detail)
			local full = contracts:Name("Topics", name, topic, true)
			if full then
				kernel.Bus:Publish(full, player, detail)
			end
		end,
		-- Always returns a connection; for a name no contract declares it never fires.
		Subscribe = function(_, topic: string, fn)
			local conn = kernel.Bus:Subscribe(contracts:Name("Topics", name, topic) or topic, fn)
			return self:_note(conn, function()
				conn:Disconnect()
			end)
		end,
	}
	-- What passes from one player to another, once and whole: see Handover
	self.Handover = {
		Kind = function(_, kind: string, fns)
			self:_note(nil, kernel.Handover:Kind(name .. "." .. kind, fns))
		end,
		Give = function(_, kind: string, from, ref, to): (any, string?)
			local got, _, why = kernel.Handover:Pass(name .. "." .. kind, from, ref, to, nil)
			return got, why
		end,
		Swap = function(_, kind: string, a, refA, b, refB): (any, any, string?)
			return kernel.Handover:Pass(name .. "." .. kind, a, refA, b, refB)
		end,
	}
	return self
end

-- While Init runs, remembers how to undo what it began; the kernel calls _drop when Init fails, so
-- half a system never keeps running.
function Context:_note(item, undo: () -> ())
	if self._entry.state == "added" then
		table.insert(self._begun, undo)
	end
	return item
end

function Context:_drop()
	for _, undo in self._begun do
		undo()
	end
	table.clear(self._begun)
end

function Context:Log(fmt: string, ...: any)
	self._kernel.Log(self.Name, fmt, ...)
end

-- Systems -----------------------------------------------------------------------------

function Context:GetSystem(name: string)
	local kind = self._allowed[name]
	if not kind then
		error(
			string.format(
				"[%s] GetSystem('%s') is not declared in Dependencies or OptionalDependencies",
				self.Name,
				name
			),
			2
		)
	end
	local api = self._kernel:_systemApi(name)
	if api == nil and kind == "required" then
		error(string.format("[%s] required dependency '%s' is not available", self.Name, name), 2)
	end
	return api
end

function Context:HasSystem(name: string): boolean
	return self._kernel:_systemApi(name) ~= nil
end

-- Players -----------------------------------------------------------------------------

function Context:Players(): { any }
	return self._kernel:ReadyPlayers()
end

function Context:IsReady(player: any): boolean
	return self._kernel:IsReady(player)
end

function Context:PlayerByUserId(userId: number): any?
	return self._kernel:PlayerByUserId(userId)
end

-- Data --------------------------------------------------------------------------------

-- This system's save section for a player (nil if the profile is not loaded).
function Context:Section(player: any)
	assert(
		self._entry.module.Profile,
		string.format("[%s] has no Profile spec; it cannot own save data", self.Name)
	)
	local data = self._kernel.Data:Get(player)
	return data and data[self.Name]
end

-- Meta info: { created, lastSeen, joins, playSeconds }. Read-only for systems.
function Context:Meta(player: any)
	local data = self._kernel.Data:Get(player)
	return data and data._meta
end

function Context:Session(player: any)
	local record = self._kernel._players[player]
	if not record then
		return nil
	end
	local section = record.session[self.Name]
	if not section then
		section = {}
		record.session[self.Name] = section
	end
	return section
end

function Context:Global()
	return self._kernel.State:GlobalRoot(self.Name)
end

function Context:Dirty(player: any, ...: any)
	self._kernel.State:Dirty(player, { "profile", self.Name, ... })
end

function Context:DirtySession(player: any, ...: any)
	self._kernel.State:Dirty(player, { "session", self.Name, ... })
end

function Context:DirtyGlobal(...: any)
	self._kernel.State:DirtyGlobal({ self.Name, ... })
end

-- Saves the player's profile now and waits for the result. Use it before a cross-server
-- write that must never get ahead of the profile (purchases, gifts): if the server dies
-- after the external write, the saved profile already records what was intended.
-- Returns false when the save failed or the player is gone.
function Context:SaveNow(player: any): boolean
	return self._kernel:SaveNow(player)
end

-- Saves the player's profile soon (use after purchases and trades, never every frame).
function Context:RequestSave(player: any)
	local kernel = self._kernel
	kernel.Adapters.Spawn(function()
		if kernel:IsReady(player) then
			kernel:_beforeSave(player)
			kernel.Data:Save(player, false)
		end
	end)
end

-- Errors & messages -------------------------------------------------------------------

-- Ends the current action with a refusal the player reads. Never blame the player in it.
function Context:Fail(message: string): never
	error(Failure.new(message), 2)
end

function Context:Notify(player: any, text: string, kind: string?)
	self._kernel.Net:Fire(player, "Kernel.Notify", { text = text, kind = kind or "info" })
end

-- Time --------------------------------------------------------------------------------

function Context:Now(): number
	return self.Clock.Now()
end

-- The same with fractions: what `ctx:Now()` says on every client at this moment.
function Context:Exact(): number
	return self.Clock.Unix()
end

function Context:Every(interval: number, fn: (number) -> ())
	local job = self._kernel.Scheduler:Every(interval, fn, self.Name)
	return self:_note(job, job.Cancel)
end

function Context:After(delay: number, fn: () -> ())
	local job = self._kernel.Scheduler:After(delay, fn, self.Name)
	return self:_note(job, job.Cancel)
end

-- UTC day number, used for daily resets.
function Context:Day(): number
	return math.floor(self.Clock.Now() / 86400)
end

return Context
