--[[
	ClientHarness: runs the REAL client (boot/client, core/client and the client halves of the
	TestKernel's systems) inside RobloxMock, connected to a REAL server kernel from TestKernel.

		local h = TestKernel.new({ systems = { "seesaw" } })
		local player = h:Join()
		local c = ClientHarness.new(h, player)     -- boots the client
		c:Advance(2)                               -- server and client move together
		c:Open("Seesaw.Team")                      -- Router:Open in a game thread
		c:Click(c:Button("Buy", c:Screen("Seesaw.Team")))
		c:UseGamepad(true)                         -- plug a pad in (false: back to touch)
		c:Press("ButtonB")  c:Stick(-1, 0)         -- pad or keyboard keys; left stick
		c:KeyDown("D")  c:KeyUp("D")               -- a key that is held
		local finger = c:Finger(point)             -- a finger on the glass: finger:Move(point)  finger:Up()
		c:Selected()                               -- GuiService.SelectedObject
		expect(c:Problems()).toEqual({})

	Transport follows Roblox's remote rules: payloads are copied, and tables are checked
	for shapes Roblox would mangle (mixed keys, sparse arrays, non-string keys), which are
	reported in c.transportIssues.

	The world holds what the server gives a player: a character and the flat Workspace.Ground.
	Everything else the client builds itself. Only the client halves of the TestKernel's systems are
	there (every system's shared files are), and content/Release.luau switches nothing off, so a
	system that is not released yet is tested too. With a system of the old game Release.Set is "sky".
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Layout = require("../lib/layout")
local Loader = require("./Loader")
local Quiet = require("./Quiet")
local RobloxMock = require("./RobloxMock")

local ClientHarness = {}
ClientHarness.__index = ClientHarness

-- Every client paints its skies, a second or two of work each, and no spec looks at them: the worker sets this. The bodies of
-- another stuff (Critters/Stuffs) are drafts then, too: 25 seconds of painting each, all in one frame, since no clock runs in it.
ClientHarness.SmallSkies = false

local DIRS = Loader.dirs

-- ─── Source tree → ModuleScript instances ───────────────────────────────────────────

local function stripName(file: string): (string?, string?)
	local base = string.match(file, "^(.+)%.server%.luau$")
	if base then
		return base, "Script"
	end
	base = string.match(file, "^(.+)%.client%.luau$")
	if base then
		return base, "LocalScript"
	end
	base = string.match(file, "^(.+)%.luau$")
	if base then
		return base, "ModuleScript"
	end
	base = string.match(file, "^(.+)%.txt$")
	if base then
		return base, "StringValue"
	end
	return nil, nil
end

local function mountTree(world, path: string, name: string, parent)
	local Instance = world:InstanceLibrary()
	local isModuleFolder = Loader.has(path .. "/init.luau")
	local node = Instance.new(if isModuleFolder then "ModuleScript" else "Folder")
	node.Name = name
	if isModuleFolder then
		RobloxMock.records[node].extra.source = path .. "/init.luau"
	end
	for _, entry in DIRS[path] or {} do
		local full = path .. "/" .. entry
		if DIRS[full] then
			mountTree(world, full, entry, node)
		else
			local childName, className = stripName(entry)
			if childName and childName ~= "init" and className then
				local child = Instance.new(className)
				child.Name = childName
				if className == "StringValue" then
					RobloxMock.records[child].extra.text = Loader.text(full)
				else
					RobloxMock.records[child].extra.source = full
				end
				child.Parent = node
			end
		end
	end
	node.Parent = parent
	return node
end

-- ─── Remote copy (Roblox argument rules) ────────────────────────────────────────────

local function remoteCopy(value, path: string, issues)
	local t = typeof(value)
	if t == "function" or t == "thread" then
		table.insert(issues, path .. ": " .. t .. " cannot be sent over a remote")
		return nil
	end
	if t ~= "table" then
		if t == "number" and (value ~= value or value == math.huge or value == -math.huge) then
			table.insert(issues, path .. ": non-finite number " .. tostring(value))
		end
		return value
	end
	if RobloxMock.isInstance(value) then
		return value
	end
	if getmetatable(value) ~= nil then
		table.insert(issues, path .. ": metatables are dropped by remotes")
	end
	local count, stringKeys, numberKeys, maxIndex = 0, 0, 0, 0
	for k in value do
		count += 1
		if type(k) == "string" then
			stringKeys += 1
		elseif type(k) == "number" then
			numberKeys += 1
			if k == math.floor(k) and k > 0 then
				maxIndex = math.max(maxIndex, k)
			end
		else
			table.insert(issues, path .. ": key of type " .. typeof(k) .. " is not allowed")
		end
	end
	local out = {}
	if numberKeys > 0 and stringKeys > 0 then
		table.insert(issues, path .. ": mixed table (number and string keys); Roblox drops part of it")
	elseif numberKeys > 0 and maxIndex ~= numberKeys then
		table.insert(
			issues,
			path .. ": sparse array (holes or non-integer keys); Roblox truncates it at the first nil"
		)
	end
	for k, v in value do
		out[k] = remoteCopy(v, path .. "." .. tostring(k), issues)
	end
	return out
end
ClientHarness.remoteCopy = remoteCopy

-- ─── Harness ────────────────────────────────────────────────────────────────────────

local LOST_SECONDS = 1 -- how long a lost call hangs before it fails

-- A stream of numbers in [0, 1) that is the same in every run.
local function luck(seed: number?): () -> number
	local state = seed or 7
	return function()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

--[[
	options = {
	  viewport = Vector2?,        -- default 1280×720 (use 568×320 for a small phone)
	  touch = boolean?,           -- TouchEnabled (default true)
	  quality = 1 | 2 | 3 | false?,  -- what it begins with (default 2); false: what the device chooses, a phone 1
	  set = "sky" | "wild"?,      -- which game the client plays; default content/Release, or "sky" with a client of the old game
	  clients = { string }?,      -- only the client halves of these systems (ids); default: all of the TestKernel's.
	                              -- For the spec of one client half: nobody else's unfinished code gets in its way
	  noBoot = boolean?,          -- build the world but do not run boot/client/Main.client.luau
	  cover = boolean?,           -- run boot/first too, before everything else, as the engine does: the cover over the
	                              -- first seconds. Default no: it would lie over every picture
	  localeId = string?,         -- Player.LocaleId (default "en-us"), e.g. "es-mx", "pt-br"
	  network = { lag = number?, loss = number?, seed = number?, order = { "fine" | "call" | "answer" }? }?,
	                              -- seconds for the way there and back, and the share of calls that get lost: half
	                              -- of those never arrive, half are done but their answer is lost (default none).
	                              -- `order`: what gets lost of the next calls, one after the other; then `loss` again
	                              -- streams = { "fine" | "late" | "lost" }: what happens to the next packets of Net:Stream
	                              -- c.network can be changed while the test runs
	}
]]
function ClientHarness.new(testKernel, player, options)
	options = options or {}
	local self = setmetatable({}, ClientHarness)
	self.server = testKernel
	self.player = player
	self.options = options
	self.network = options.network or {}
	self.transportIssues = {}
	self.events = {}
	self._modules = {}
	self._loading = {}

	local adapters = testKernel.adapters
	local issues = self.transportIssues
	local world
	world = RobloxMock.newWorld({
		clock = adapters.Clock.Unix,
		viewport = options.viewport,
		bridge = {
			invokeServer = function(name, ...)
				if name ~= "Request" then
					error("unknown RemoteFunction " .. tostring(name))
				end
				local action, payload = ...
				action = remoteCopy(action, "InvokeServer#1", issues)
				payload = remoteCopy(payload, "InvokeServer(" .. tostring(action) .. ")", issues)
				self.requests = self.requests or {}
				table.insert(self.requests, action)
				local network = self.network
				local lag, sent = network.lag or 0, world:Clock()
				local lost = network.order and table.remove(network.order, 1)
				if not lost and (network.loss or 0) > 0 then
					self._luck = self._luck or luck(network.seed)
					if self._luck() < network.loss then
						lost = if self._luck() < 0.5 then "call" else "answer"
					end
				end
				if lag > 0 then
					world.sched:wait(lag / 2)
				end
				if lost == "call" then
					world.sched:wait(LOST_SECONDS)
					error("the call was lost")
				end
				local response = testKernel.kernel.Net:Invoke(player, action, payload)
				if not response.ok then
					self.failedRequests = self.failedRequests or {}
					table.insert(self.failedRequests, tostring(action) .. ": " .. tostring(response.err))
				end
				response = remoteCopy(response, "response(" .. tostring(action) .. ")", issues)
				if lag > 0 then
					world.sched:wait(math.max(0, sent + lag - world:Clock()))
				end
				if lost == "answer" then
					world.sched:wait(LOST_SECONDS)
					error("the answer was lost")
				end
				return response
			end,
			fireServer = function(name)
				error(
					"client fired RemoteEvent "
						.. tostring(name)
						.. "; the kernel only uses the Request function"
				)
			end,
		},
	})
	self.world = world
	self.globals = world:Globals()
	self.Instance = self.globals.Instance

	local game = world.game
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	RobloxMock.rawSet(UserInputService, "TouchEnabled", options.touch ~= false)
	RobloxMock.rawSet(UserInputService, "KeyboardEnabled", options.touch == false)
	RobloxMock.rawSet(UserInputService, "MouseEnabled", options.touch == false)
	if options.quality ~= false then
		game:GetService("Workspace"):SetAttribute("Quality", options.quality or 2)
	end

	-- Shared code and remotes
	Loader.texts()
	local root = Loader.root .. "/"
	mountTree(world, root .. Layout.Packages, "Packages", ReplicatedStorage)
	mountTree(world, root .. Layout.Content, "Content", ReplicatedStorage)
	self:_mountSystems("shared", ReplicatedStorage)
	local remotes = self.Instance.new("Folder")
	remotes.Name = "KernelRemotes"
	local request = self.Instance.new("RemoteFunction")
	request.Name = "Request"
	request.Parent = remotes
	for _, name in { "Event", "State", "Stream" } do
		local remote = self.Instance.new(if name == "Stream" then "UnreliableRemoteEvent" else "RemoteEvent")
		remote.Name = name
		RobloxMock.records[remote].queueEvents = { OnClientEvent = true }
		remote.Parent = remotes
	end
	remotes.Parent = ReplicatedStorage
	self.remotes = remotes

	-- Local player
	local lp = RobloxMock.newInstance(world, "Player")
	RobloxMock.rawSet(lp, "Name", player.Name)
	RobloxMock.rawSet(lp, "DisplayName", player.DisplayName or player.Name)
	RobloxMock.rawSet(lp, "UserId", player.UserId)
	RobloxMock.rawSet(lp, "LocaleId", options.localeId or "en-us")
	world.localPlayer = lp
	local playerGui = RobloxMock.newInstance(world, "PlayerGui")
	RobloxMock.rawSet(playerGui, "Name", "PlayerGui")
	RobloxMock.rawSet(playerGui, "Parent", lp)
	local playerScripts = RobloxMock.newInstance(world, "PlayerScripts")
	RobloxMock.rawSet(playerScripts, "Name", "PlayerScripts")
	RobloxMock.rawSet(playerScripts, "Parent", lp)
	RobloxMock.rawSet(lp, "Parent", Players)
	self.localPlayer = lp
	self.playerGui = playerGui

	if options.cover then
		local first = game:GetService("ReplicatedFirst")
		for _, child in mountTree(world, root .. Layout.BootFirst, "First", first):GetChildren() do
			child.Parent = first
			world:Run(function()
				self:_run(child, RobloxMock.records[child].extra.source)
			end)
		end
		first.First:Destroy()
	end

	if options.ground ~= false then -- the open world has no flat one
		self:_buildGround()
	end
	self:_spawnCharacter()

	-- Client scripts
	self.core = mountTree(world, root .. Layout.CoreClient, "Core", playerScripts)
	local clients = testKernel.names
	if options.clients then
		clients = {}
		for _, id in options.clients do
			table.insert(clients, Layout.pascal(id))
		end
	end
	self.systems = self:_mountSystems("client", playerScripts, clients)
	self.boot = mountTree(world, root .. Layout.BootClient, "Boot", playerScripts)

	-- Server → client delivery (async, in order), including anything sent before we attached.
	local function deliver(kind: string, a, b)
		local remote = remotes:FindFirstChild(if kind == "state" then "State" else "Event")
		if kind == "stream" then
			local order = self.network.streams and table.remove(self.network.streams, 1)
			if buffer.len(b) + #a > 990 then
				table.insert(
					issues,
					"stream(" .. a .. "): " .. buffer.len(b) .. " bytes, the engine drops it"
				)
			end
			if order ~= "lost" then
				world.sched:delay(if order == "late" then 0.25 else 0, function()
					RobloxMock.fire(remotes.Stream, "OnClientEvent", a, b)
				end)
			end
		elseif kind == "state" then
			local message = remoteCopy(a, "state", issues)
			world.sched:defer(function()
				RobloxMock.fire(remote, "OnClientEvent", message)
			end)
		else
			table.insert(self.events, { name = a, payload = b })
			local payload = remoteCopy(b, "event(" .. tostring(a) .. ")", issues)
			world.sched:defer(function()
				RobloxMock.fire(remote, "OnClientEvent", a, payload)
			end)
		end
	end
	local folded = adapters.log.folded[player] -- a long Advance folds early messages (TestKernel)
	if folded then
		deliver("state", folded.snapshot)
	end
	for _, message in adapters.log.states[player] or {} do
		deliver("state", message)
	end
	for _, e in adapters.log.events[player] or {} do
		deliver("event", e.name, e.payload)
	end
	adapters.clients = adapters.clients or {}
	adapters.clients[player] = deliver

	testKernel._clientHarnesses = testKernel._clientHarnesses or {}
	table.insert(testKernel._clientHarnesses, self)

	self:_release()
	if not options.noBoot then
		self:Boot()
	end
	return self
end

-- One side ("shared" or "client") of the systems, or of those in `names`, in a folder "Systems".
function ClientHarness:_mountSystems(side: string, parent, names: { string }?)
	local folder = self.Instance.new("Folder")
	folder.Name = "Systems"
	for _, system in Loader.systems() do
		local path = (system :: any)[side]
		if path and (names == nil or table.find(names, system.name)) then
			mountTree(self.world, Loader.root .. "/" .. path, system.name, folder)
		end
	end
	folder.Parent = parent
	return folder
end

function ClientHarness:require(moduleScript)
	local rec = RobloxMock.records[moduleScript]
	if not rec or rec.class.Name ~= "ModuleScript" then
		error("Attempted to call require with invalid argument(s).", 2)
	end
	local path = rec.extra.source
	assert(path, "ModuleScript has no source: " .. moduleScript:GetFullName())
	if self._modules[path] ~= nil then
		return self._modules[path]
	end
	if self._loading[path] then
		error("Requested module was required recursively: " .. path, 2)
	end
	self._loading[path] = true
	local ok, result = xpcall(function()
		return self:_run(moduleScript, path)
	end, function(err)
		return err
	end)
	self._loading[path] = nil
	if not ok then
		error(result, 0)
	end
	if result == nil then
		error("Module code did not return exactly one value: " .. path, 2)
	end
	self._modules[path] = result
	return result
end

-- Substitute(moduleScript, file): run `file` (a path under the game root, read now) as that
-- ModuleScript's source from the next require on, with `script.Parent` as it was. Before Boot.
function ClientHarness:Substitute(moduleScript, file: string)
	local path = Loader.root .. "/" .. file
	if not Loader.has(path) then
		Loader.setSource(path, fs.readFile(path))
	end
	RobloxMock.records[moduleScript].extra.source = path
	self._modules[path] = nil
end

function ClientHarness:_env(scriptInstance)
	local env = table.clone(self.globals)
	env.script = scriptInstance
	env.require = function(target)
		return self:require(target)
	end
	return env
end

function ClientHarness:_run(scriptInstance, path: string)
	return Loader.chunk(path, self:_env(scriptInstance))()
end

-- The same part default.project.json gives the server.
function ClientHarness:_buildGround()
	local ground = self.Instance.new("Part")
	ground.Name = "Ground"
	ground.Anchored = true
	ground.Size = roblox.Vector3.new(table.unpack(Layout.Ground.Size))
	ground.CFrame = roblox.CFrame.new(table.unpack(Layout.Ground.Position))
	ground.Parent = self.world.workspace
end

function ClientHarness:_spawnCharacter()
	local Instance = self.Instance
	local character = Instance.new("Model")
	character.Name = self.player.Name
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = roblox.Vector3.new(2, 2, 1)
	root.Anchored = true
	root.CFrame = roblox.CFrame.new(0, 3, 0)
	root.Parent = character
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = character
	character.PrimaryPart = root
	character.Parent = self.world.workspace
	RobloxMock.rawSet(self.localPlayer, "Character", character)
	self.character = character
	RobloxMock.fire(self.localPlayer, "CharacterAdded", character)
end

-- The game this client plays (options.set), before anything of it runs.
function ClientHarness:_release(): any
	local Release = self:require(self.world.game:GetService("ReplicatedStorage").Content.Release)
	for _, name in Release.Only.sky do -- a system of the old game brings its game: how many pets, how much memory
		if self.systems:FindFirstChild(name) then
			Release.Set = "sky"
		end
	end
	Release.Set = self.options.set or Release.Set
	return Release
end

-- Runs boot/client/Main.client.luau, capturing the client kernel it creates.
function ClientHarness:Boot()
	local Release = self:_release()
	table.clear(Release.Off)
	local kernelModule = self:require(self.core.ClientKernel)
	self:require(self.core.Steps).Clock = os.clock
	if ClientHarness.SmallSkies then
		local Sky = self:require(self.core.Stage.Sky)
		Sky.SIDES, Sky.DRAFT = { 32, 32, 32 }, 16
		self:require(self.core.Critters.Stuffs).Draft = true
	end
	local originalNew = kernelModule.new
	kernelModule.new = function(...)
		local k = originalNew(...)
		k.Contracts.Strict = true -- a name no contract declares is an error in tests
		self.kernel = k
		return k
	end
	local main = self.boot:FindFirstChild("Main")
	assert(main and main:IsA("LocalScript"), "Main.client.luau not found")
	self.world:Run(function()
		self:_run(main, RobloxMock.records[main].extra.source)
	end)
	kernelModule.new = originalNew
	self:Settle()
end

-- Runs deferred work and one short frame, without moving the server clock.
function ClientHarness:Settle()
	self.world.sched:runDeferred()
	self.world:Frame(0)
end

-- Moves server and client time together in frames of `dt` seconds (default 0.1).
function ClientHarness:Advance(seconds: number, dt: number?)
	local server = self.server
	local adapters = server.adapters
	local worlds = server._clientHarnesses
	local frame = dt or 0.1
	local remaining = seconds
	local sinceServerStep = 0
	while remaining > 1e-9 do
		local step = math.min(frame, remaining)
		adapters.advance(step)
		sinceServerStep += step
		remaining -= step
		if sinceServerStep >= 1 - 1e-9 or remaining <= 1e-9 then
			sinceServerStep = 0
			if adapters._step then
				adapters._step()
			end
		end
		for _, harness in worlds do
			harness.world:Frame(step)
		end
		if self._between then
			self._between()
		end
	end
	server.kernel.State:FlushAll()
	for _, harness in worlds do
		harness:Settle()
	end
end

-- What the step jobs cost while `seconds` go by, in milliseconds a frame of this PC when it is quiet (see Quiet):
-- { [name] = { average, peak } } and the sum of all averages. The engine is several times faster at most of it.
function ClientHarness:Costs(
	seconds: number,
	dt: number?
): ({ [string]: { average: number, peak: number } }, number)
	local steps = self.kernel.Steps
	steps:Reset()
	local meter = Quiet.Meter()
	local seen: { [any]: { total: number, calls: number, samples: { number } } } = {}
	meter:Look()
	self._between = function()
		for _, job in steps._jobs do
			local past = seen[job] or { total = 0, calls = 0, samples = {} }
			seen[job] = past
			local calls = job.calls - past.calls
			if calls > 0 then
				local ms = (job.total - past.total) * 1000 / calls
				for _ = 1, calls do
					table.insert(past.samples, ms)
				end
				past.total, past.calls = job.total, job.calls
			end
		end
		meter:Look()
	end
	self:Advance(seconds, dt or 1 / 60)
	self._between = nil
	local frames = math.max(1, math.floor(seconds / (dt or 1 / 60) + 0.5))
	local jobs = {}
	for _, job in steps._jobs do
		if job.active then
			local past = seen[job]
			local each = if past then meter:Average(past.samples) else 0
			table.insert(jobs, {
				name = job.name,
				average = each * job.calls / frames,
				peak = job.peak * 1000 / meter:Speed(),
				each = each,
			})
		end
	end
	table.sort(
		jobs,
		function(a, b) -- as Steps:Costs does it, dearest first: of two with one name the last stays
			return a.each > b.each
		end
	)
	local list, sum = {}, 0
	for _, job in jobs do
		list[job.name] = { average = job.average, peak = job.peak }
		sum += job.average
	end
	return list, sum
end

-- ─── Queries and input ──────────────────────────────────────────────────────────────

function ClientHarness:Descendants(root)
	return (root or self.playerGui):GetDescendants()
end

-- True when the GuiObject and every GuiObject/LayerCollector ancestor is visible/enabled.
function ClientHarness:IsShown(gui): boolean
	local cursor = gui
	while cursor and cursor ~= self.playerGui do
		if cursor:IsA("GuiObject") and not cursor.Visible then
			return false
		end
		if cursor:IsA("LayerCollector") and not cursor.Enabled then
			return false
		end
		cursor = cursor.Parent
	end
	return cursor == self.playerGui
end

function ClientHarness:Buttons(root, shownOnly: boolean?)
	local list = {}
	for _, d in self:Descendants(root) do
		if d:IsA("GuiButton") and (shownOnly == false or self:IsShown(d)) then
			table.insert(list, d)
		end
	end
	return list
end

local function buttonText(button): string
	if button:IsA("TextButton") and button.Text ~= "" then
		return button.Text
	end
	for _, d in button:GetDescendants() do
		if d:IsA("TextLabel") and d.Text ~= "" then
			return d.Text
		end
	end
	return ""
end
ClientHarness.buttonText = buttonText

-- Finds a shown button whose text contains `text` (plain match).
function ClientHarness:Button(text: string, root)
	for _, b in self:Buttons(root) do
		if string.find(buttonText(b), text, 1, true) then
			return b
		end
	end
	return nil
end

function ClientHarness:Texts(root): { string }
	local list = {}
	for _, d in self:Descendants(root) do
		if
			(d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
			and d.Text ~= ""
			and self:IsShown(d)
		then
			table.insert(list, d.Text)
		end
	end
	return list
end

function ClientHarness:HasText(text: string, root): boolean
	for _, t in self:Texts(root) do
		if string.find(t, text, 1, true) then
			return true
		end
	end
	return false
end

function ClientHarness:Click(button)
	assert(button ~= nil, "Click: no button")
	RobloxMock.fire(button, "MouseButton1Down")
	RobloxMock.fire(button, "MouseButton1Up")
	RobloxMock.fire(button, "Activated", nil, 1)
	RobloxMock.fire(button, "MouseButton1Click")
	self:Settle()
end

-- The GuiButton a mouse press at `point` (screen pixels) lands on, the way the engine routes
-- it: the topmost shown, Active, Interactable button under the point takes the click, and
-- Frames and labels let it through. Draw order is DisplayOrder across ScreenGuis, then Sibling
-- ZIndex (ties by tree order), later on top; a ClipsDescendants ancestor cuts off what lies
-- outside it. Rounded corners are ignored, and so are list and grid layouts (see RobloxMock's
-- layout pass), so pick points whose owner does not depend on one.
function ClientHarness:HitAt(point: Vector2)
	local function inside(gui): boolean
		local pos, size = gui.AbsolutePosition, gui.AbsoluteSize
		return point.X >= pos.X and point.X < pos.X + size.X and point.Y >= pos.Y and point.Y < pos.Y + size.Y
	end
	local function sorted(children, key)
		local list = {}
		for i, child in children do
			table.insert(list, { child = child, key = key(child), i = i })
		end
		table.sort(list, function(a, b)
			if a.key ~= b.key then
				return a.key < b.key
			end
			return a.i < b.i
		end)
		return list
	end
	local function zIndex(child): number
		return if child:IsA("GuiObject") then child.ZIndex else 0
	end
	local function displayOrder(child): number
		return if child:IsA("ScreenGui") then child.DisplayOrder else -math.huge
	end
	local hit = nil
	local function visit(node)
		for _, entry in sorted(node:GetChildren(), zIndex) do
			local child = entry.child
			if child:IsA("GuiObject") and child.Visible then
				local over = inside(child)
				if over and child:IsA("GuiButton") and child.Active and child.Interactable then
					hit = child
				end
				if over or not child.ClipsDescendants then
					visit(child)
				end
			end
		end
	end
	for _, entry in sorted(self.playerGui:GetChildren(), displayOrder) do
		if entry.child:IsA("ScreenGui") and entry.child.Enabled then
			visit(entry.child)
		end
	end
	return hit
end

-- Presses the mouse at `point` and clicks whatever HitAt finds there; returns that button.
function ClientHarness:ClickAt(point: Vector2)
	local button = self:HitAt(point)
	if button then
		self:Click(button)
	end
	return button
end

function ClientHarness:Type(box, text: string, enter: boolean?)
	box.Text = text
	RobloxMock.fire(box, "FocusLost", enter == true, nil)
	self:Settle()
end

function ClientHarness:Trigger(prompt)
	RobloxMock.fire(prompt, "Triggered", self.localPlayer)
	self:Settle()
end

-- ─── Gamepad ───────────────────────────────────────────────────────────
-- A small stand-in for the engine's pad handling: the device state in world.input, the
-- ContextActionService bindings, and GUI navigation (A presses GuiService.SelectedObject, the
-- D-pad moves it). Navigation follows tree order rather than on-screen geometry, because the
-- mock's layout pass ignores list and grid layouts; it honours Selectable, visibility and
-- SelectionGroup + SelectionBehavior* = Stop, which is what scoping relies on.

local Enum = roblox.Enum
local NAV = { DPadUp = -1, DPadLeft = -1, DPadDown = 1, DPadRight = 1 }
local NAV_SIDE = { DPadUp = "Up", DPadLeft = "Left", DPadDown = "Down", DPadRight = "Right" }

function ClientHarness:_setLastInput(kind)
	local state = self.world.input
	if state.lastType ~= kind then
		state.lastType = kind
		RobloxMock.fire(self.world.game:GetService("UserInputService"), "LastInputTypeChanged", kind)
	end
end

-- Plugs a pad in and makes it the last input (on), or unplugs it and touches the screen (off).
function ClientHarness:UseGamepad(on: boolean)
	local state = self.world.input
	local uis = self.world.game:GetService("UserInputService")
	local pad = Enum.UserInputType.Gamepad1
	local plugged = #state.gamepads > 0 -- the harness only ever plugs in Gamepad1
	if on and not plugged then
		table.insert(state.gamepads, pad)
		RobloxMock.fire(uis, "GamepadConnected", pad)
	elseif not on and plugged then
		table.clear(state.gamepads)
		RobloxMock.fire(uis, "GamepadDisconnected", pad)
	end
	self:_setLastInput(if on then pad else Enum.UserInputType.Touch)
	self:Settle()
end

function ClientHarness:Selected()
	return self.world.game:GetService("GuiService").SelectedObject
end

function ClientHarness:_navigate(side: string, step: number)
	local gs = self.world.game:GetService("GuiService")
	local from = gs.SelectedObject
	local scope = self.playerGui
	local cursor = from.Parent
	while cursor and cursor ~= self.playerGui do
		if
			cursor:IsA("GuiBase2d")
			and cursor.SelectionGroup
			and cursor["SelectionBehavior" .. side] == Enum.SelectionBehavior.Stop
		then
			scope = cursor
			break
		end
		cursor = cursor.Parent
	end
	local list = {}
	for _, d in scope:GetDescendants() do
		if d:IsA("GuiObject") and d.Selectable and self:IsShown(d) then
			table.insert(list, d)
		end
	end
	local at = table.find(list, from)
	local target = if at then list[at + step] else list[1]
	if target then
		gs.SelectedObject = target
	end
end

--[[
	One finger on the glass, or the mouse with its left button when the harness was made with touch = false:

		local finger = c:Finger(Vector2.new(900, 500))     down
		finger:Move(Vector2.new(850, 480))
		finger:Up()

	The topmost button under it hears the engine's events (and is clicked when the finger lifts over it), Frames let
	it through; UserInputService hears everything, `processed` when a button took it.
]]
function ClientHarness:Finger(point: Vector2)
	local harness = self
	local touch = self.options.touch ~= false
	local uis = self.world.game:GetService("UserInputService")
	local kind = if touch then Enum.UserInputType.Touch else Enum.UserInputType.MouseButton1
	local function at(p: Vector2): any
		return roblox.Vector3.new(p.X, p.Y, 0)
	end
	local input = RobloxMock.newInput(self.world, {
		UserInputType = kind,
		UserInputState = Enum.UserInputState.Begin,
		Position = at(point),
	})
	self.world.input.mouse = point
	self:_setLastInput(kind)
	local button = self:HitAt(point)
	local over = button ~= nil
	local finger = { Button = button, Input = input }

	RobloxMock.fire(uis, "InputBegan", input, button ~= nil)
	if touch then
		RobloxMock.fire(uis, "TouchStarted", input, button ~= nil)
	end
	if button then
		RobloxMock.fire(button, "InputBegan", input)
		RobloxMock.fire(button, "MouseButton1Down", point.X, point.Y)
	end
	self:Settle()

	function finger.Move(_, to: Vector2)
		harness.world.input.mouse = to
		RobloxMock.rawSet(input, "Position", at(to))
		RobloxMock.rawSet(input, "UserInputState", Enum.UserInputState.Change)
		local moved = input
		if not touch then
			moved = RobloxMock.newInput(harness.world, {
				UserInputType = Enum.UserInputType.MouseMovement,
				UserInputState = Enum.UserInputState.Change,
				Position = at(to),
			})
		end
		if button and over and harness:HitAt(to) ~= button then
			over = false
			RobloxMock.fire(button, "InputEnded", input)
			RobloxMock.fire(button, "MouseLeave", to.X, to.Y)
		end
		RobloxMock.fire(uis, "InputChanged", moved, button ~= nil)
		if touch then
			RobloxMock.fire(uis, "TouchMoved", input, button ~= nil)
		end
		harness:Settle()
	end

	function finger.Up(_)
		RobloxMock.rawSet(input, "UserInputState", Enum.UserInputState.End)
		if button and over then
			RobloxMock.fire(button, "MouseButton1Up", input.Position.X, input.Position.Y)
			RobloxMock.fire(button, "InputEnded", input)
			RobloxMock.fire(button, "Activated", input, 1)
			RobloxMock.fire(button, "MouseButton1Click")
		end
		RobloxMock.fire(uis, "InputEnded", input, button ~= nil)
		if touch then
			RobloxMock.fire(uis, "TouchEnded", input, button ~= nil)
		end
		harness:Settle()
	end
	return finger
end

-- Moves the mouse without a button pressed (a harness made with touch = false).
function ClientHarness:Mouse(point: Vector2)
	self.world.input.mouse = point
	self:_setLastInput(Enum.UserInputType.MouseMovement)
	local input = RobloxMock.newInput(self.world, {
		UserInputType = Enum.UserInputType.MouseMovement,
		UserInputState = Enum.UserInputState.Change,
		Position = roblox.Vector3.new(point.X, point.Y, 0),
	})
	RobloxMock.fire(self.world.game:GetService("UserInputService"), "InputChanged", input, false)
	self:Settle()
end

-- One engine input phase: ContextActionService first, then GUI navigation, then
-- UserInputService (which always sees the input; `processed` tells it someone used it).
function ClientHarness:_input(keyCode, state, kind)
	local world = self.world
	local input =
		RobloxMock.newInput(world, { KeyCode = keyCode, UserInputType = kind, UserInputState = state })
	local bound = {}
	for _, action in world.input.actions do
		for _, item in action.inputs do
			if item == keyCode or item == kind then -- EnumItems compare by ==, not identity
				table.insert(bound, action)
				break
			end
		end
	end
	table.sort(bound, function(a, b)
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.order > b.order
	end)
	local processed = false
	for _, action in bound do
		local result
		world:Run(function()
			result = action.fn(action.name, state, input)
		end)
		if result == nil or result == Enum.ContextActionResult.Sink then
			processed = true
			break
		end
	end
	local gs = world.game:GetService("GuiService")
	local selected = gs.SelectedObject
	if not processed and selected and gs.GuiNavigationEnabled then
		if keyCode == Enum.KeyCode.ButtonA then
			processed = true
			if state == Enum.UserInputState.Begin and selected:IsA("GuiButton") then
				RobloxMock.fire(selected, "Activated", input, 1)
				RobloxMock.fire(selected, "MouseButton1Click")
			end
		elseif NAV[keyCode.Name] then
			processed = true
			if state == Enum.UserInputState.Begin then
				self:_navigate(NAV_SIDE[keyCode.Name], NAV[keyCode.Name])
			end
		end
	end
	RobloxMock.fire(
		world.game:GetService("UserInputService"),
		if state == Enum.UserInputState.Begin then "InputBegan" else "InputEnded",
		input,
		processed
	)
	world.sched:runDeferred()
end

local function keyOf(key): any
	return if type(key) == "string" then Enum.KeyCode[key] else key
end

local function deviceOf(keyCode): any
	local name = keyCode.Name
	return if string.sub(name, 1, 6) == "Button" or string.sub(name, 1, 4) == "DPad"
		then Enum.UserInputType.Gamepad1
		else Enum.UserInputType.Keyboard
end

-- A key goes down and stays down until c:KeyUp: a pad button ("ButtonB", Enum.KeyCode.DPadDown) or a keyboard key.
function ClientHarness:KeyDown(key)
	local keyCode = keyOf(key)
	local kind = deviceOf(keyCode)
	self:_setLastInput(kind)
	self.world.input.keys[keyCode.Name] = true
	self:_input(keyCode, Enum.UserInputState.Begin, kind)
	self:Settle()
end

function ClientHarness:KeyUp(key)
	local keyCode = keyOf(key)
	self.world.input.keys[keyCode.Name] = nil
	self:_input(keyCode, Enum.UserInputState.End, deviceOf(keyCode))
	self:Settle()
end

-- Presses and releases a key.
function ClientHarness:Press(key)
	self:KeyDown(key)
	self:KeyUp(key)
end

-- Moves the left stick to (x, y), each -1..1 (InputChanged, as the engine reports it).
function ClientHarness:Stick(x: number, y: number)
	local pad = Enum.UserInputType.Gamepad1
	self:_setLastInput(pad)
	local input = RobloxMock.newInput(self.world, {
		KeyCode = Enum.KeyCode.Thumbstick1,
		UserInputType = pad,
		UserInputState = Enum.UserInputState.Change,
		Position = roblox.Vector3.new(x, y, 0),
	})
	RobloxMock.fire(self.world.game:GetService("UserInputService"), "InputChanged", input, false)
	self:Settle()
end

function ClientHarness:Screen(name: string)
	local router = self.kernel.Router
	local screen = router._screens[name]
	return screen and screen.Root
end

function ClientHarness:Open(name: string, params: any?)
	self.world:Run(function()
		self.kernel.Router:Open(name, params)
	end)
	self:Settle()
	return self:Screen(name)
end

function ClientHarness:Close(name: string?)
	self.world:Run(function()
		self.kernel.Router:Close(name)
	end)
	self:Settle()
end

-- Calls ctx.Net:Request from a game thread (as a screen would) and returns ok, data.
function ClientHarness:Request(action: string, payload: any?)
	local ok, result
	self.world:Run(function()
		ok, result = self.kernel.Net:Request(action, payload)
	end)
	self:Settle()
	return ok, result
end

function ClientHarness:Store(path: string)
	return self.kernel.Store:Get(path)
end

-- Errors and warnings that indicate bugs (ignores warnings listed in `allow` patterns).
--[[
	Boxes on the screen that take their width (or height) from their content while nothing in them has one: a child whose
	size is a share of the box adds nothing, so the engine draws both with no width at all, and scaled text in there shrinks
	to its smallest size. The mock measures no text, so this is found by the numbers.
]]
function ClientHarness:Hollow(): { string }
	local list = {}
	local function gives(child: any, axis: string): boolean
		local auto = child.AutomaticSize.Name
		return child.Visible and (child.Size[axis].Offset > 0 or auto == axis or auto == "XY")
	end
	local function look(thing: any)
		if thing:IsA("GuiObject") then
			if not thing.Visible then
				return
			end
			local auto = thing.AutomaticSize.Name
			for _, axis in { "X", "Y" } do
				local own = thing.Size[axis]
				if
					(auto == axis or auto == "XY")
					and own.Scale == 0
					and own.Offset == 0
					and not thing:IsA("TextLabel")
				then
					local children, wide = 0, thing:IsA("TextButton") and thing.Text ~= ""
					for _, child in thing:GetChildren() do
						if child:IsA("GuiObject") and child.Visible then
							children += 1
							wide = wide or gives(child, axis)
						end
					end
					if children > 0 and not wide then
						table.insert(
							list,
							string.format(
								"%s has no %s",
								thing:GetFullName(),
								if axis == "X" then "width" else "height"
							)
						)
					end
				end
			end
		elseif thing:IsA("LayerCollector") and not thing.Enabled then
			return
		end
		for _, child in thing:GetChildren() do
			look(child)
		end
	end
	if self.playerGui then
		for _, gui in self.playerGui:GetChildren() do
			look(gui)
		end
	end
	return list
end

function ClientHarness:Problems(allow: { string }?)
	local list = {}
	for _, box in self:Hollow() do
		table.insert(list, "layout: " .. box)
	end
	for _, e in self.world.errors do
		table.insert(list, "error: " .. e)
	end
	for _, w in self.world.warnings do
		local allowed = false
		for _, pattern in allow or {} do
			if string.find(w, pattern) then
				allowed = true
			end
		end
		if not allowed then
			table.insert(list, "warn: " .. w)
		end
	end
	for _, issue in self.transportIssues do
		table.insert(list, "transport: " .. issue)
	end
	return list
end

function ClientHarness:ClearProblems()
	table.clear(self.world.errors)
	table.clear(self.world.warnings)
	table.clear(self.transportIssues)
end

return ClientHarness
