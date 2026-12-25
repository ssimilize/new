--[[
	QABridge (client): stages client states for checks in Studio. Studio only (boot/client
	attaches it when RunService:IsStudio()); see core/server/QABridge.

	execute_luau (Client) has its own module cache, so it cannot reach the running systems.
	Attach puts a BindableFunction at LocalPlayer.PlayerScripts.QABridge:

		PlayerScripts.QABridge:Invoke(command, args) -> { ok = boolean, result = any, err = string? }

	  store      { path }                      ctx.Store:Get(path), e.g. "global.Weather"
	  system     { system, method, args?, dot? }  a client module's public function; dot = true calls
	                                           module.method(...), else module:method(...)
	  layer      { layer, path, args?, dot? }  the same for UI, Stage, Critters and World: { layer = "Stage",
	                                           path = "Band.Bang" }; answers only with plain values
	  open       { screen, params? }           Router:Open, full name ("Seesaw.Team")
	  close      {}                            Router:Close
	  request    { action, payload? }          a Net request as this player, as the UI would send it
	  costs      {}                            what every step job costs
	  long       {}                            the long frames since the start, each with its dearest job (Steps:Long)
	  weights    {}                            KB of Lua each system took at the start (ClientKernel.Weights)
	  bodies     {}                            how many pets stand in which body, and what these weigh (Critters.Stats)
	  pref       { name, value }               sets a preference: { name = "Quality", value = 1 } (with Auto = false first)
	  content    { path, value }               sets a content value on this client only
	Every command but store, costs, long, weights and bodies needs the Workspace attribute QA_MemoryProfiles (the server then
	runs on in-memory stores, so nothing a check does reaches the real save).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QABridge = {}

local READS = { store = true, costs = true, long = true, bodies = true, weights = true }

local commands = {}

function commands.store(kernel, args)
	return kernel.Store:Get(args.path)
end

function commands.costs(kernel)
	return kernel.Steps:Costs()
end

-- KB of Lua each system took at the start, the heaviest first.
function commands.weights(kernel)
	local list = {}
	for name, kilobytes in kernel.Weights do
		table.insert(list, { name = name, kb = math.floor(kilobytes) })
	end
	table.sort(list, function(a, b)
		return a.kb > b.kb
	end)
	return list
end

function commands.bodies(kernel)
	return kernel.Core.Critters.Stats()
end

-- The film of the first minute ends at once. true: there was one.
function commands.skip(kernel)
	local story = kernel:Get("Story")
	local film = story and story.Reel and story:Reel()
	if film and film.Skip then
		film:Skip()
	end
	return film ~= nil
end

-- Does the picture show nothing (Stage/Guard)? -> { reason, whose picture }
function commands.blind(kernel)
	return table.pack(kernel.Core.Stage.Camera:Blind())
end

function commands.long(kernel)
	return kernel.Steps:Long()
end

function commands.system(kernel, args)
	local module = kernel:Get(args.system)
	assert(module, "no client system " .. tostring(args.system))
	local fn = module[args.method]
	assert(type(fn) == "function", tostring(args.system) .. " has no function " .. tostring(args.method))
	local list = args.args or {}
	if args.dot then
		return table.pack(fn(table.unpack(list)))
	end
	return table.pack(fn(module, table.unpack(list)))
end

function commands.layer(kernel, args)
	local holder, node = nil, kernel.Core[args.layer]
	assert(node, "no layer " .. tostring(args.layer))
	for name in string.gmatch(args.path, "[^.]+") do
		holder, node = node, node[name]
		assert(node ~= nil, string.format("%s has no %s", args.layer, args.path))
	end
	local list = args.args or {}
	local result = if args.dot then node(table.unpack(list)) else node(holder, table.unpack(list))
	local kind = typeof(result)
	return if kind == "table" or kind == "function" then kind else result
end

function commands.open(kernel, args)
	kernel.Router:Open(args.screen, args.params)
	return args.screen
end

function commands.close(kernel)
	kernel.Router:Close()
	return true
end

function commands.request(kernel, args)
	return table.pack(kernel.Net:Request(args.action, args.payload))
end

function commands.pref(kernel, args)
	kernel.Prefs[args.name](args.value)
	return kernel.Prefs[args.name]()
end

function commands.content(_kernel, args)
	local path = args.path
	assert(type(path) == "table" and #path >= 2, 'path = { "Pets", "Period" }')
	local module = ReplicatedStorage.Content:FindFirstChild(path[1])
	assert(module, "no content module " .. tostring(path[1]))
	local node = (require :: any)(module)
	for i = 2, #path - 1 do
		node = node[path[i]]
		assert(type(node) == "table", "no table at " .. table.concat(path, ".", 1, i))
	end
	node[path[#path]] = args.value
	return args.value
end

-- Runs one command; never throws.
function QABridge.Run(kernel, command: string, args: any?): { ok: boolean, result: any, err: string? }
	local fn = commands[command]
	if not fn then
		return { ok = false, err = "unknown command " .. tostring(command) }
	end
	if not READS[command] and workspace:GetAttribute("QA_MemoryProfiles") ~= true then
		return {
			ok = false,
			err = command .. " needs QA_MemoryProfiles (set the Workspace attribute in Edit, then Play)",
		}
	end
	local ok, result = pcall(fn, kernel, args or {})
	if ok then
		return { ok = true, result = result }
	end
	return { ok = false, err = tostring(result) }
end

function QABridge.Attach(kernel)
	local holder = Players.LocalPlayer:WaitForChild("PlayerScripts")
	local old = holder:FindFirstChild("QABridge")
	if old then
		old:Destroy()
	end
	local bridge = Instance.new("BindableFunction")
	bridge.Name = "QABridge"
	bridge.OnInvoke = function(command, args)
		return QABridge.Run(kernel, command, args)
	end
	bridge.Parent = holder
	return bridge
end

return QABridge
