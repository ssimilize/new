--!strict
--[[
	Contracts: one registry of everything that crosses a border, built from every system's
	src/shared/Contract.luau. Both kernels ask it before anything is sent, so what no contract
	declares does not travel.

		return function(T, Content) -- Contract.luau; T = Packages.T, Content.Worlds = content/Worlds.luau
			return {
				Actions = { Launch = { args = T.struct({ grade = T.integer(0, 3) }), rate = 2 } },
				Events = { "Landed" }, Topics = { "Landed" }, Cues = { "FlightStarted" },
				State = { profile = true, session = true, global = false },
			}
		end

		local contracts = Contracts.fromFolder(ReplicatedStorage.Systems, ReplicatedStorage.Content)
		contracts.Actions["Seesaw.Launch"]    { args, rate, owner }
		contracts.Events["Seesaw.Landed"]     the owner's Name; the same for Topics and Cues
		contracts.State.Seesaw                { profile, session, global }
		contracts.Failed.Seesaw               why its contract was refused, or nil
		contracts:Name("Events", "Seesaw", "Landed", true)   "Seesaw.Landed" (see below)

	Names are PascalCase and get the system's prefix here, so two systems can never clash. The kernel
	itself owns the event Kernel.Notify and the topics Kernel.PlayerReady and Kernel.PlayerLeaving.
]]

local T = require(script.Parent.T)

export type Kind = "Actions" | "Events" | "Topics" | "Cues"
export type Roots = { profile: boolean, session: boolean, global: boolean }
export type Action = { args: T.Validator, rate: number, owner: string }

local Contracts = {}
Contracts.__index = Contracts

local WORD = { Actions = "action", Events = "event", Topics = "topic", Cues = "cue" }
local MAX_RATE = 60 -- calls a second; more than one a frame is never meant

local function refuse(fmt: string, ...: any): never
	error(string.format(fmt, ...), 0)
end

local function checkName(system: string, kind: string, name: any)
	if type(name) ~= "string" or not string.match(name, "^%u%w*$") then
		refuse("%s: the %s name %q must be PascalCase, like Launch", system, WORD[kind], tostring(name))
	end
end

local function checkKeys(system: string, where: string, t: { [any]: any }, allowed: { string })
	for key in t do
		if not table.find(allowed, key) then
			refuse(
				"%s: unknown key %q in %s (allowed: %s)",
				system,
				tostring(key),
				where,
				table.concat(allowed, ", ")
			)
		end
	end
end

local function checkTable(system: string, where: string, value: any): { [any]: any }
	if value ~= nil and type(value) ~= "table" then
		refuse("%s: %s must be a table, not a %s", system, where, type(value))
	end
	return value or {}
end

-- content: what contracts receive as `Content`.
function Contracts.new(content: any?)
	return setmetatable({
		Actions = {} :: { [string]: Action },
		Events = { ["Kernel.Notify"] = "Kernel" } :: { [string]: string },
		Topics = { ["Kernel.PlayerReady"] = "Kernel", ["Kernel.PlayerLeaving"] = "Kernel" } :: { [string]: string },
		Cues = {} :: { [string]: string },
		State = {} :: { [string]: Roots },
		Failed = {} :: { [string]: string },
		-- Tests set this: a name no contract declares is then an error. On a live server it is a
		-- warning, because one typo must not take a feature from everybody.
		Strict = false,
		_content = content or {},
		_warned = {} :: { [string]: boolean },
	}, Contracts)
end

-- Adds one system's contract, all of it or (with an error that says why) nothing.
function Contracts:Add(system: string, contract: any)
	if type(system) ~= "string" or not string.match(system, "^%u%w*$") then
		refuse("the system name %q must be PascalCase", tostring(system))
	elseif system == "Kernel" then
		refuse("Kernel is the engine's own name; no system can have it")
	elseif self.State[system] then
		refuse("%s: its contract is added twice", system)
	elseif type(contract) ~= "function" then
		refuse("%s: Contract.luau must return function(T, Content) ... end", system)
	end
	local def = contract(T, self._content)
	if type(def) ~= "table" then
		refuse("%s: the contract function must return a table", system)
	end
	checkKeys(system, "the contract", def, { "Actions", "Events", "Topics", "Cues", "State" })

	local actions: { [string]: Action } = {}
	for name, action in checkTable(system, "Actions", def.Actions) do
		checkName(system, "Actions", name)
		if type(action) ~= "table" then
			refuse("%s: the action %s must be { args = validator, rate = calls a second }", system, name)
		end
		checkKeys(system, "the action " .. name, action, { "args", "rate" })
		if type(action.args) ~= "function" then
			refuse(
				"%s: the action %s has no validator: give it args = T.struct({...}) or T.none",
				system,
				name
			)
		end
		local rate = action.rate
		if type(rate) ~= "number" or not (rate > 0 and rate <= MAX_RATE) then
			refuse(
				"%s: the action %s needs a rate above 0 and at most %d calls a second, not %s",
				system,
				name,
				MAX_RATE,
				tostring(rate)
			)
		end
		actions[system .. "." .. name] = { args = action.args, rate = rate, owner = system }
	end

	local lists: { [string]: { string } } = {}
	for _, kind in { "Events", "Topics", "Cues" } do
		local seen: { [string]: boolean } = {}
		local count, list = 0, checkTable(system, kind, def[kind])
		for _ in list do
			count += 1
		end
		if count ~= #list then
			refuse("%s: %s must be a plain list of names", system, kind)
		end
		for _, name in list do
			checkName(system, kind, name)
			if seen[name] then
				refuse("%s: the %s %s is declared twice", system, WORD[kind], name)
			end
			seen[name] = true
		end
		lists[kind] = list :: any
	end

	local state = checkTable(system, "State", def.State)
	checkKeys(system, "State", state, { "profile", "session", "global" })
	for root, on in state do
		if type(on) ~= "boolean" then
			refuse("%s: State.%s must be true or false", system, tostring(root))
		end
	end

	for name, action in actions do
		self.Actions[name] = action
	end
	for kind, list in lists do
		for _, name in list do
			(self :: any)[kind][system .. "." .. name] = system
		end
	end
	self.State[system] = {
		profile = state.profile == true,
		session = state.session == true,
		global = state.global == true,
	}
end

-- Says that a system used something no contract declares: an error in tests, one warning live.
function Contracts:Undeclared(message: string)
	if self.Strict then
		error(message, 0)
	elseif not self._warned[message] then
		self._warned[message] = true
		warn("[Contracts] " .. message)
	end
end

--[[
	The full name of what `system` calls `name`: its own names without prefix, other systems' names
	with it ("Seesaw.Landed"). `own` refuses names of other systems, for sending and handling. Returns
	nil after a warning when nothing declares the name (an error when Strict).
]]
function Contracts:Name(kind: Kind, system: string, name: string, own: boolean?): string?
	local full = if string.find(name, ".", 1, true) then name else system .. "." .. name
	local prefix = string.match(full, "^([^%.]*)")
	if own and prefix ~= system then
		error(string.format("%s: the %s %s belongs to %s", system, WORD[kind], full, tostring(prefix)), 0)
	end
	if prefix == "Kernel" and kind == "Events" then
		return full -- what the kernel itself tells a client (Kernel.Notify, Kernel.Saves): anybody may listen
	end
	if (self :: any)[kind][full] == nil then
		self:Undeclared(
			string.format("%s: the %s %s is not declared in a Contract.luau", system, WORD[kind], full)
		)
		return nil
	end
	return full
end

-- True when the contract lets this root ("profile", "session", "global") of the system replicate.
function Contracts:Replicates(system: string, root: string): boolean
	local roots = self.State[system]
	return roots ~= nil and (roots :: any)[root] == true
end

--[[
	The registry of a whole game: `systems` holds one folder per system with its Contract module,
	`content` the content modules, which are loaded when a contract first names them. A contract that
	is refused is reported and listed in Failed; the kernels then skip that system.
]]
function Contracts.fromFolder(systems: any, content: any)
	local contentModules = setmetatable({}, {
		__index = function(_, name)
			local module = content:FindFirstChild(name)
			if not module then
				refuse("content/%s.luau does not exist", tostring(name))
			end
			return (require :: any)(module)
		end,
	})
	local self = Contracts.new(contentModules)
	local folders = systems:GetChildren()
	table.sort(folders, function(a: any, b: any)
		return a.Name < b.Name
	end)
	for _, folder in folders do
		local module = folder:FindFirstChild("Contract")
		if module then
			local ok, err = pcall(function()
				self:Add(folder.Name, (require :: any)(module))
			end)
			if not ok then
				self.Failed[folder.Name] = tostring(err)
				warn("[Contracts] refused " .. tostring(err))
			end
		end
	end
	return self
end

return Contracts
