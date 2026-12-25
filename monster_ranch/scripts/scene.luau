--[[
	Runs a snapshot scene in the Roblox mock and writes down what it shows. tools/shot.py calls it and draws the
	result; tools/snapshot/README.md says how to write a scene.

		lune run scripts/scene -- <scene file> <out folder> <width> <height>

	Writes <out>/scene.json and the triangles and pixels as <out>/scene.dat.0, .1, ...: one file in pieces, which
	tools/snapshot/render.mjs puts together, so that never more than one of them is in memory here. Prints "#shots <n>"; what went wrong goes to "#warn" lines.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local task = require("@lune/task")

local Loader = require("./runtime/Loader")

local args = process.args
local FILE, OUT = args[#args - 3], args[#args - 2]
local WIDTH, HEIGHT = tonumber(args[#args - 1]) :: number, tonumber(args[#args]) :: number
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
Loader.Only(FILE)

local ClientHarness = require("./runtime/ClientHarness")
local Dump = require("./lib/scene_dump")
local Live = require("./lib/scene_live")
local MockAssets = require("./runtime/MockAssets")
local MockEncoding = require("./runtime/MockEncoding")
local RobloxMock = require("./runtime/RobloxMock")
local TestKernel = require("./runtime/TestKernel")

local Vector2, Vector3, Color3 = roblox.Vector2, roblox.Vector3, roblox.Color3
local CFrame = require("./runtime/FixedCFrame")

local FRAME = 1 / 60
local BEAT = 0.1 -- seconds: the longest step the server takes at once
local PIECE = 8 * 1048576 -- bytes of triangles and pixels that wait to be written
local LONGEST = 120 -- seconds of game time a scene may wait for something

local function say(kind: string, text: string)
	for line in string.gmatch(text, "[^\n]+") do
		print("#" .. kind .. " " .. line)
	end
end

Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	say("warn", "server: " .. table.concat(parts, " "))
end)
Loader.setGlobal("print", function() end)

local shots: { string } = {} -- each written as JSON at once: as tables a shot is ten times as large
local dumps = {} -- every world has one, with its own meshes and images; the viewer gets them as separate groups
local request: any = nil -- what the scene's thread waits for: { seconds, dt, thread }
local s: any = { size = Vector2.new(WIDTH, HEIGHT) }

-- Triangles and pixels of all shots, in the order they came. Only the thread of this file may wait for the disk, so a shot
-- that fills a piece hands over to it (`shooter`) and goes on when the piece is written.
local store = {
	length = 0,
	chunks = {} :: { buffer },
	waiting = 0,
	files = 0,
	scene = nil :: thread?,
	shooter = nil :: thread?,
}
function store:rest()
	if self.waiting > PIECE and coroutine.running() == self.scene then
		self.shooter = self.scene
		coroutine.yield()
	end
end
function store:put(data: buffer): number
	local at = self.length
	table.insert(self.chunks, data)
	self.length += buffer.len(data)
	self.waiting += buffer.len(data)
	return at
end
MockAssets.Store = store
-- Writes them down when there are more than `most` bytes.
function store:write(most: number)
	if self.waiting <= most and (most > 0 or self.files > 0) then
		return
	end
	local piece, at = buffer.create(math.max(self.waiting, if self.files == 0 then 4 else 0)), 0
	for _, chunk in self.chunks do
		buffer.copy(piece, at, chunk)
		at += buffer.len(chunk)
	end
	self.chunks, self.waiting = {}, 0
	fs.writeFile(OUT .. "/scene.dat." .. self.files, piece)
	self.files += 1
end

-- ─── The world of a scene ───────────────────────────────────────────────────────────

local function folder(harness, where, kind: string)
	return setmetatable({}, {
		__index = function(_, name: string)
			local module = where:FindFirstChild(name)
			if not module then
				error(string.format("there is no %s called %s", kind, name), 2)
			end
			return harness:require(module)
		end,
	})
end

local sceneEnvs: { any } = {} -- the globals of the scene file and of the files beside it; they follow the world

local function use(harness, server, player)
	local world = harness.world
	for _, own in sceneEnvs do
		for key, value in harness:_env(nil) do
			if key ~= "require" and key ~= "print" then
				own[key] = value
			end
		end
	end
	local replicated = world.game:GetService("ReplicatedStorage")
	s.c, s.h, s.player = harness, server, player
	local kernel = harness.kernel -- nil after s:Bare()
	s.kernel = kernel
	s.Core = setmetatable({}, {
		__index = function(_, name: string)
			local part = kernel and kernel.Core[name]
			if part == nil then
				error(string.format("Core.%s is not there (yet): core/client/%s", name, name), 2)
			end
			return part
		end,
	})
	s.Content = folder(harness, replicated.Content, "content table")
	s.Packages = folder(harness, replicated.Packages, "package")
	s.game, s.workspace, s.gui = world.game, world.workspace, harness.playerGui
	s._live = Live.new(world, RobloxMock.records)
	s._dump = Dump.new(world, RobloxMock.records, s._live, store)
	-- The best quality, and it stays there: pictures must not depend on how fast this PC ran the scene.
	if kernel and kernel.Prefs then
		kernel.Prefs.Auto(false)
		kernel.Prefs.Quality(3)
	end
	-- Soft shadows until Core.Stage puts on a look of its own.
	world.game:GetService("Lighting").ShadowSoftness = 0.3
	local stage = kernel and kernel.Core.Stage
	if stage and stage.World then
		stage.World("toon", 0)
	end
	-- The harness's player is one grey block; s:Avatar() shows a real figure instead.
	local root = harness.character and harness.character:FindFirstChild("HumanoidRootPart")
	if root then
		root.Transparency = 1
	end
end

local function boot(options)
	local server = TestKernel.new(options)
	local player = server:Join()
	if options.save then
		options.save(server, player)
		player = server:Rejoin(player, 1)
	end
	local harness = ClientHarness.new(server, player, {
		viewport = s.size,
		touch = options.touch,
		localeId = options.localeId,
		noBoot = options.noBoot,
		cover = options.cover,
		clients = options.clients,
	})
	use(harness, server, player)
	return harness, server, player
end

-- ─── What a scene can ask for ───────────────────────────────────────────────────────

function s:Camera(cframe, fov: number?)
	local camera = self.workspace.CurrentCamera
	camera.CameraType = roblox.Enum.CameraType.Scriptable
	camera.CFrame = cframe
	camera.FieldOfView = fov or 70
end

-- Lets the game run for so many seconds, frame by frame.
function s:Step(seconds: number, dt: number?)
	request = { seconds = seconds, dt = dt or FRAME, thread = coroutine.running() }
	coroutine.yield()
end

-- The viewer draws no skybox. After s:PaintedSky() the six painted faces of Stage/Sky hang around the camera of every shot.
function s:PaintedSky(on: boolean?)
	self._painted = on ~= false
	self:Step(0.1)
end

local FACES = {
	Front = { 0, 0 },
	Right = { 0, 90 },
	Back = { 0, 180 },
	Left = { 0, -90 },
	Up = { 90, 90 }, -- as the engine turns them, see Canvas:_cap
	Down = { -90, 90 },
}
local FAR = 1500 -- the viewer draws what is this large before everything else, so nothing hides behind it
local function hangSky()
	local make = s.c.Instance
	local box = s.game:GetService("Lighting"):FindFirstChildOfClass("Sky")
	local folder = s.workspace:FindFirstChild("PaintedSky")
	if not folder then
		folder = make.new("Folder")
		folder.Name = "PaintedSky"
		folder.Parent = s.workspace
	end
	for name, turn in FACES do
		local panel = folder:FindFirstChild(name)
		if not panel then
			panel = make.new("Part")
			panel.Name, panel.Anchored, panel.CastShadow, panel.CanQuery = name, true, false, false
			-- A little larger than its side of the box: edge to edge a bright hairline shows between two of them.
			panel.Size, panel.Color = Vector3.new(FAR * 2 + 24, FAR * 2 + 24, 1), Color3.new()
			panel.Transparency = 1 -- only its picture: a wall here hid the land around the meadow
			local gui = make.new("SurfaceGui")
			gui.Face, gui.LightInfluence = roblox.Enum.NormalId.Back, 0
			gui.SizingMode = roblox.Enum.SurfaceGuiSizingMode.FixedSize
			gui.CanvasSize = Vector2.new(512, 512)
			local image = make.new("ImageLabel")
			image.Size, image.BorderSizePixel = roblox.UDim2.fromScale(1, 1), 0
			image.Parent = gui
			gui.Parent = panel
			panel.Parent = folder
		end
		local gui = panel:FindFirstChildOfClass("SurfaceGui")
		gui:FindFirstChildOfClass("ImageLabel").ImageContent = box["Skybox" .. name .. "Content"]
		panel.CFrame = CFrame.new(s.workspace.CurrentCamera.CFrame.Position)
			* CFrame.Angles(0, math.rad(turn[2]), 0)
			* CFrame.Angles(math.rad(turn[1]), 0, 0)
			* CFrame.new(0, 0, -FAR)
	end
end

function s:Shot(label: string?)
	if self._painted then
		hangSky()
	end
	-- The things of the kit wear their surfaces, however short the scene has been going on.
	local world = self.kernel and self.kernel.Core.World
	if world and world.Kit then
		world.Kit:Coat()
	end
	local shot = self._dump:Shot()
	shot.label = label or tostring(#shots + 1)
	shot.group = table.find(dumps, self._dump)
	if not shot.group then
		table.insert(dumps, self._dump)
		shot.group = #dumps
	end
	shot.group -= 1
	table.insert(shots, serde.encode("json", shot))
end

-- The real server and client of some systems: fn(clientHarness, testKernel, player). options.clients = { ids }: only
-- the client halves of these. options.save = fn(testKernel, player): changes the save before the client starts.
function s:Play(options, fn)
	for _, problem in self.c:Problems() do
		say("warn", problem)
	end
	local harness, server, player = boot(options)
	if fn then
		fn(harness, server, player)
	end
	return harness, server, player
end

-- An empty world: none of the game's client code, only the engine with its own sky. For tests of the drawing itself.
function s:Bare()
	return boot({ systems = {}, noBoot = true })
end

-- A blocky player figure, 5 studs tall, feet at `cframe`. For scale, and to stand in for the player.
function s:Avatar(cframe, colors: any?)
	local c = colors or {}
	local skin = c.skin or Color3.fromRGB(255, 204, 153)
	local shirt = c.shirt or Color3.fromRGB(43, 126, 214)
	local trousers = c.trousers or Color3.fromRGB(52, 62, 84)
	local Instance = self.c.Instance
	local model = Instance.new("Model")
	model.Name = "Avatar"
	local function part(name: string, size, at, color, shape: string?)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Anchored = name, size, color, true
		p.Material = roblox.Enum.Material.SmoothPlastic
		p.CFrame = cframe * CFrame.new(at)
		if shape then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = roblox.Enum.MeshType.Head
			mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
			mesh.Parent = p
		end
		p.Parent = model
		return p
	end
	part("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), shirt)
	part("Head", Vector3.new(2, 1, 1), Vector3.new(0, 4.5, 0), skin, "Head")
	for side = -1, 1, 2 do
		part("Arm", Vector3.new(1, 2, 1), Vector3.new(1.5 * side, 3, 0), skin)
		part("Leg", Vector3.new(1, 2, 1), Vector3.new(0.5 * side, 1, 0), trousers)
	end
	model.Parent = self.workspace
	return model
end

-- ─── Run ────────────────────────────────────────────────────────────────────────────

local function frames(seconds: number, dt: number)
	local server, live = s.h, s._live
	local left = seconds
	while left > 1e-9 do
		local step = math.min(dt, left)
		left -= step
		-- The server steps in every frame, as in the game: its jobs (the sending of states is one) know when they are due. Once a second was too seldom for all that
		-- pulls, follows or hugs ten times a second. A long frame goes in tenths, or such a job would miss its turns in it.
		local ahead = step
		while ahead > 1e-9 do
			local beat = math.min(BEAT, ahead)
			ahead -= beat
			server.adapters.advance(beat)
			if server.adapters._step then
				server.adapters._step()
			end
		end
		s.c.world:Frame(step)
		store:write(PIECE)
		live:Step(step)
	end
end

local failed = false
local function main()
	if string.find(fs.readFile(FILE), "core/tests/fixtures", 1, true) then
		Loader.mount("core/tests/fixtures") -- a scene that names this folder gets the systems (and Kit recipes) in it
	end
	boot({ systems = {} })
	local env = s.c:_env(nil)
	-- luau.load copies this table; the scene hands us its own copy, so that s:Bare and s:Play can change it.
	env.__globals = function()
		table.insert(sceneEnvs, getfenv(2))
	end
	-- A file beside the scene, for what several scenes share: require("./name") or require("../tests/name"), in the scene's world.
	-- They are read before the scene starts: reading makes Lune wait, and a scene that waits is one that waits for the game.
	local texts: { [string]: string }, loaded: { [string]: any } = {}, {}
	local function pathOf(folder: string, target: string): string
		local path, up = string.gsub(`{folder}/{target}`, "/%./", "/"), 0
		repeat
			path, up = string.gsub(path, "[^/]+/%.%./", "", 1)
		until up == 0
		return path
	end
	local function folderOf(path: string): string
		return (string.gsub(path, "/[^/]*$", ""))
	end
	local function read(folder: string, text: string)
		for target in string.gmatch(text, 'require%("(%.[^"]+)"%)') do
			local path = pathOf(folder, target)
			if not texts[path] then
				texts[path] = fs.readFile(path .. ".luau")
				read(folderOf(path), texts[path])
			end
		end
	end
	-- What the picture stands on already is not loaded a second time: another copy would not know this world (and may load what a scene may not).
	loaded[pathOf("scripts", "./runtime/RobloxMock")] = RobloxMock
	local function requireFrom(folder: string)
		return function(target)
			if type(target) == "string" then
				local path = pathOf(folder, target)
				if loaded[path] == nil then
					local own = table.clone(env)
					own.require = requireFrom(folderOf(path))
					loaded[path] = luau.load(
						"__globals() " .. (texts[path] or error("the scene cannot require " .. path)),
						{ debugName = "@" .. path, environment = own }
					)()
				end
				return loaded[path]
			end
			return if type(target) == "table" and not RobloxMock.isInstance(target)
				then target
				else s.c:require(target)
		end
	end
	local home = folderOf((string.gsub(FILE, "\\", "/")))
	read(home, fs.readFile(FILE))
	env.require = requireFrom(home)
	env.print = function(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[i] = tostring((select(i, ...)))
		end
		say("print", table.concat(parts, " "))
	end
	local scene = luau.load("__globals() " .. fs.readFile(FILE), {
		debugName = "@" .. string.gsub(FILE, "%.luau$", ""),
		environment = env,
	})()
	assert(type(scene) == "function", "a scene file must return function(s) ... end")

	local thread = coroutine.create(scene)
	store.scene = thread
	local waited = 0
	local ok, err = coroutine.resume(thread, s)
	while ok and coroutine.status(thread) ~= "dead" do
		if store.waiting > PIECE then
			store:write(PIECE)
		end
		if store.shooter then
			store.shooter = nil
			ok, err = coroutine.resume(thread)
		elseif request then
			local now = request
			request = nil
			waited = 0
			frames(now.seconds, now.dt)
			ok, err = coroutine.resume(now.thread)
		elseif MockEncoding.Busy > 0 then
			task.wait() -- Lune unpacks a body and goes on with the scene by itself
		else
			-- The scene waits for the game itself (task.wait, a signal, ...).
			frames(FRAME, FRAME)
			waited += FRAME
			if waited > LONGEST then
				ok, err = false, "the scene still waits for something after " .. LONGEST .. " seconds"
			end
		end
	end
	if not ok then
		error(debug.traceback(thread, tostring(err)), 0)
	end
end
local ok, err = xpcall(main, function(message)
	return debug.traceback(tostring(message), 2)
end)
if not ok then
	failed = true
	say("error", tostring(err))
end
if s.c then
	for _, problem in s.c:Problems() do
		say("warn", problem)
	end
end

local groups, missing = {}, {}
for i, dump in dumps do
	groups[i] = serde.encode("json", { meshes = dump.meshes, images = dump.images, base = 0 })
	for name in dump.missing do
		missing[name] = true
	end
end
for name in missing do
	say("warn", "cannot be drawn: " .. name)
end
if #shots > 0 then
	store:write(0)
	local form = '{"size":[%d,%d],"shots":[%s],"groups":[%s]}'
	fs.writeFile(
		OUT .. "/scene.json",
		string.format(form, WIDTH, HEIGHT, table.concat(shots, ","), table.concat(groups, ","))
	)
elseif not failed then
	failed = true
	say("error", "the scene made no picture: call s:Shot()")
end
print("#shots " .. #shots)
process.exit(if failed then 1 else 0)
