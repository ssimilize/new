--[[
	The whole game as it ships, with one new player on a phone, waiting for somebody who plays it by eye. eyes.py starts it and talks to it:

		lune run labs/eyes/game -- <folder> <width> <height> <seed> <save | "-"> <frames a second>

	It waits for <folder>/ask.json { n, acts = { { keep = boolean, act = { "wait", 1.5 } | { "tap", x, y } | { "hold", x, y, s } |
	{ "drag", x1, y1, x2, y2, s } | { "stick", dx, dy, s } } } }, plays them, and writes scene.json and scene.dat (as scripts/scene does)
	and then answer.json.
	{ n, stop = true } or a quarter of an hour without a word ends it.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local task = require("@lune/task")

local Layout = require("../../scripts/lib/layout")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))

local CFrame = require("../../scripts/runtime/FixedCFrame")
local ClientHarness = require("../../scripts/runtime/ClientHarness")
local Dump = require("../../scripts/lib/scene_dump")
local Live = require("../../scripts/lib/scene_live")
local Meter = require("./meter")
local MockAdapters = require("../../scripts/runtime/MockAdapters")
local MockEncoding = require("../../scripts/runtime/MockEncoding")
local RobloxMock = require("../../scripts/runtime/RobloxMock")
local TestKernel = require("../../scripts/runtime/TestKernel")
local Color3, Enum, UDim2, Vector2, Vector3 =
	roblox.Color3, roblox.Enum, roblox.UDim2, roblox.Vector2, roblox.Vector3

local args = process.args
local first = if args[1] == "--" then 2 else 1
local OUT, SAVE = args[first], args[first + 4]
local SIZE = Vector2.new(tonumber(args[first + 1]) :: number, tonumber(args[first + 2]) :: number)
local SEED, FRAME = tonumber(args[first + 3]) :: number, 1 / (tonumber(args[first + 5]) :: number)
local BAR = 58 -- the engine counts the glass from below its own bar
local SHARE = 0.5 -- of this PC's time counts as time inside a frame: Lune is slower than Roblox, and the PC is full
local ALONE = 900 -- seconds without a word
local SMALL = 5 -- pictures from the time in between
local THUMB = Vector2.new(SIZE.X * 0.2, SIZE.Y * 0.7) -- where the left thumb comes down; Roblox's stick appears under it

local warnings: { string } = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(warnings, "server: " .. table.concat(parts, " "))
end)
Loader.setGlobal("print", function() end)

-- ─── Both sides, as boot/ starts them (core/tests/WildBoot.spec) ────────────────────

local Release = Loader.get("Content.Release")
Release.choose("wild")
local function names(side: string): { string }
	local list = {}
	for _, system in Layout.systems(Loader.root) do
		if (system :: any)[side] and not Release.Off[system.name] then
			table.insert(list, system.name)
		end
	end
	return list
end

local saved: any = if SAVE ~= "-" then serde.decode("json", fs.readFile(SAVE)) else nil -- of the bot, see evening/Bot.new
local start = if saved then saved.unix else 86400 * 20000 + 17 * 3600 + SEED * 977
local adapters = MockAdapters.new({ startTime = start })
if saved then
	for _, one in saved.store do
		one.lock = nil
		if saved.played and type(one.data) == "table" and one.data._meta then
			one.data._meta.playSeconds = saved.played -- as if she had left properly
		end
	end
	adapters.store = saved.store
end
local h = TestKernel.new({ systems = names("server"), mayFail = true, adapters = adapters })
for _, name in names("server") do
	if h.kernel:SystemState(name) ~= "ready" then
		table.insert(warnings, `server: {name} did not start: {h.kernel._systems[name].error}`)
	end
end
local p = h:Join(1001)
local c = ClientHarness.new(h, p, {
	clients = names("client"),
	viewport = SIZE,
	ground = false,
	cover = true,
	set = "wild",
	noBoot = true,
})
-- What the game paints and builds it does in slices, a few milliseconds of os.clock a frame. In the mock that clock stands still inside a
-- frame, so everything would be made in one: minutes. Here it goes on by a share of the real time, until the next frame begins.
local since = os.clock()
c.globals.os.clock = function(): number
	return c.world.elapsed + (os.clock() - since) * SHARE
end
-- And who waits is woken in the next frame, as in Roblox; the mock would wake him again and again in the same one.
local sched = c.world.sched
local wait = sched.wait
sched.wait = function(self, seconds: number?)
	return wait(self, math.max(seconds or 0, FRAME / 2))
end
local paint = c.world.Frame
c.world.Frame = function(self, dt: number)
	since = os.clock()
	paint(self, dt)
end
c:Boot()
local world, kernel = c.world, c.kernel
local make = c.Instance
kernel.Prefs.Auto(false)
kernel.Prefs.Quality(3)
c.character.HumanoidRootPart.Transparency = 1
local human = c.character:FindFirstChildOfClass("Humanoid")
local live = Live.new(world, RobloxMock.records)
local uis = world.game:GetService("UserInputService")

-- ─── What Roblox itself puts there: its stick, its jump button, terrain, sky ────────

local function build(class: string, props: any, parent: any): any
	local made = make.new(class)
	for key, value in props do
		made[key] = value
	end
	made.Parent = parent
	return made
end
local controls = build("ScreenGui", { Name = "TouchGui", ResetOnSpawn = false }, c.playerGui)
local function control(class: string, name: string, x: number, y: number, size: number, rect: Vector2): any
	return build(class, {
		Name = name,
		Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png",
		ImageRectOffset = rect,
		ImageRectSize = Vector2.new(144, 144),
		ImageTransparency = 0.5,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		Position = UDim2.fromOffset(x, y - BAR),
	}, controls)
end
local jump = control("ImageButton", "JumpButton", SIZE.X - 60, SIZE.Y - 55, 70, Vector2.new(1, 146))
local ring = control("ImageLabel", "ThumbstickStart", 66, SIZE.Y - 56, 74, Vector2.new(1, 1))
local knob = control("ImageLabel", "ThumbstickEnd", 66, SIZE.Y - 56, 36, Vector2.new(1, 1))

local stageOnly = build("Folder", { Name = "DrawnByTheEngine" }, world.workspace)
local Far = c:require(c.systems.Land.Far)
build("Part", {
	Anchored = true,
	CanQuery = false,
	CastShadow = false,
	Size = Vector3.new(4096, 0.4, 4096),
	Position = Vector3.new(0, -0.2, 0),
	Color = Color3.fromRGB(38, 176, 224),
	Transparency = 0.25,
	Material = Enum.Material.SmoothPlastic,
}, stageOnly)

-- The ground around the eye from the numbers the terrain is made of, as systems/story/tests/Ground does it for its pictures.
local tiles: { [string]: any } = {}
local function ground()
	local frame = world.workspace.CurrentCamera.CFrame
	local eye, look = frame.Position, frame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis
	local wanted: { [string]: { number } } = {}
	for x = -2048, 1792, 256 do
		for z = -2048, 1792, 256 do
			local way = Vector3.new(x + 128 - eye.X, 0, z + 128 - eye.Z)
			local far = way.Magnitude
			if far < 260 or way.Unit:Dot(look) > 0.35 and far < 1500 then
				local cells = if far < 330 then 48 elseif far < 800 then 24 else 10
				wanted[`{x} {z} {cells}`] = { x, z, cells }
			end
		end
	end
	for key, part in tiles do
		if not wanted[key] then
			part:Destroy()
			tiles[key] = nil
		end
	end
	for key, row in wanted do
		if not tiles[key] then
			tiles[key] = Far.tile(row[1], row[2], 256, row[3])
			tiles[key].CanQuery = false
			tiles[key].Parent = stageOnly
		end
	end
end

-- The six painted faces of the sky around the eye, as scripts/scene hangs them (s:PaintedSky).
local TURNS = {
	Front = { 0, 0 },
	Right = { 0, 90 },
	Back = { 0, 180 },
	Left = { 0, -90 },
	Up = { 90, 90 },
	Down = { -90, 90 },
}
local panels: { [string]: any } = {}
local function sky()
	local box = world.game:GetService("Lighting"):FindFirstChildOfClass("Sky")
	for name, turn in TURNS do
		if not panels[name] then
			local part = build("Part", {
				Anchored = true,
				CastShadow = false,
				CanQuery = false,
				Transparency = 1,
				Size = Vector3.new(3024, 3024, 1),
			}, stageOnly)
			local gui = build("SurfaceGui", {
				Face = Enum.NormalId.Back,
				LightInfluence = 0,
				SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
				CanvasSize = Vector2.new(512, 512),
			}, part)
			build("ImageLabel", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, gui)
			panels[name] = part
		end
		local part = panels[name]
		part.SurfaceGui.Enabled = box ~= nil
		if box then
			part.SurfaceGui.ImageLabel.ImageContent = box[`Skybox{name}Content`]
		end
		part.CFrame = CFrame.new(world.workspace.CurrentCamera.CFrame.Position)
			* CFrame.Angles(0, math.rad(turn[2]), 0)
			* CFrame.Angles(math.rad(turn[1]), 0, 0)
			* CFrame.new(0, 0, -1500)
	end
end

-- ─── Ears ───────────────────────────────────────────────────────────────────────────

local heard: { string } = {}
local function hear(what: string)
	if not table.find(heard, what) then
		table.insert(heard, what)
	end
end
local Sound = c:require(c.core.Stage.Sound)
for _, method in { "Play", "Voice" } do
	local real = Sound[method]
	Sound[method] = function(self, name, what, ...)
		local before = #(world.log.notes or {})
		local result = real(self, name, what, ...)
		if #(world.log.notes or {}) > before then -- near enough, and a voice was free
			hear(
				if method == "Voice"
					then `a voice ({what})`
					else string.lower(
						(string.gsub(string.gsub(name, "[%._]", " "), "(%l)(%u)", "%1 %2"))
					)
			)
		end
		return result
	end
end
local FELT = { UIClick = "light", GameplayCollision = "medium", GameplayExplosion = "heavy" }

-- ─── Hands, and time ────────────────────────────────────────────────────────────────

local played, sinceShot, every = if saved then saved.played or 0 else 0, 0, math.huge
local shots: { any } = {}
local dump: any = nil
local thumb: any = nil -- the thumb on the stick: { dx, dy, finger? }
local last: any = { 0, -1 }
local Mount = h:System("Mount")
local still, moved, place = 0, 0, nil

local function shoot()
	ground()
	sky()
	local kit = kernel.Core.World and kernel.Core.World.Kit
	if kit then
		kit:Coat()
	end
	local shot = dump:Shot()
	shot.group, shot.label = 0, string.format("%.1f", played)
	table.insert(shots, shot)
end

local function frame()
	local way = Vector3.zero
	if thumb and not thumb.finger then -- as the control module of Roblox turns the stick: seen from the camera
		local look = world.workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
		way = look * -thumb.dy + Vector3.new(-look.Z, 0, look.X) * thumb.dx
	end
	RobloxMock.rawSet(human, "MoveDirection", way)
	h.adapters.advance(FRAME)
	h.adapters._step()
	world:Frame(FRAME)
	live:Step(FRAME)
	while MockEncoding.Busy > 0 do
		task.wait()
	end
	local before = math.floor(played)
	played += FRAME
	if math.floor(played) > before then
		h:_syncClient(p) -- folds the log of what was sent, or it grows for ever
		local ok, now = pcall(Mount.Where, Mount, p)
		if ok and now then
			local far = if place then math.sqrt((now.x - place.x) ^ 2 + (now.z - place.z) ^ 2) else 0
			moved += far
			still += if far < 1 then 1 else 0
			place = { x = now.x, z = now.z, land = now.land }
		end
	end
	sinceShot += FRAME
	if sinceShot >= every and #shots < SMALL then
		sinceShot = 0
		shoot()
	end
end
local function pass(seconds: number, fn: ((number) -> ())?)
	local count = math.max(1, math.round(seconds / FRAME))
	for i = 1, count do
		if fn then
			fn(i / count)
		end
		frame()
	end
end

local function lay(dx: number, dy: number)
	local x, y = THUMB.X, THUMB.Y - BAR
	ring.Position = UDim2.fromOffset(x, y)
	knob.Position = UDim2.fromOffset(x + dx * 20, y + dy * 20)
	local to = Vector2.new(x + dx * 40, y + dy * 40)
	if thumb.finger then
		thumb.finger:Move(to)
	else
		RobloxMock.rawSet(thumb.input, "Position", Vector3.new(to.X, to.Y, 0))
		RobloxMock.fire(uis, "InputChanged", thumb.input, true)
	end
	thumb.dx, thumb.dy = dx, dy
end
local function press(dx: number, dy: number)
	local long = math.max(1, math.sqrt(dx * dx + dy * dy))
	dx, dy = dx / long, dy / long
	last = { dx, dy }
	if not thumb then
		local at = Vector2.new(THUMB.X, THUMB.Y - BAR)
		thumb = { dx = 0, dy = 0 }
		if c:HitAt(at) then -- a button of the game lies there and takes the finger
			thumb.finger = c:Finger(at)
		else
			c:_setLastInput(Enum.UserInputType.Touch)
			thumb.input = RobloxMock.newInput(world, {
				UserInputType = Enum.UserInputType.Touch,
				UserInputState = Enum.UserInputState.Begin,
				Position = Vector3.new(at.X, at.Y, 0),
			})
			RobloxMock.fire(uis, "InputBegan", thumb.input, true) -- Roblox's stick takes it
		end
	end
	lay(dx, dy)
end
local function lift()
	if thumb and thumb.finger then
		thumb.finger:Up()
	elseif thumb then
		RobloxMock.rawSet(thumb.input, "UserInputState", Enum.UserInputState.End)
		RobloxMock.fire(uis, "InputEnded", thumb.input, true)
	end
	thumb = nil
	ring.Position, knob.Position =
		UDim2.fromOffset(66, SIZE.Y - 56 - BAR), UDim2.fromOffset(66, SIZE.Y - 56 - BAR)
end

local taps: { any } = {}
local function touch(act: any, seconds: number, x2: number?, y2: number?)
	local from = Vector2.new(act[2], act[3] - BAR)
	local function answers(): number
		return #(c.requests or {}) + #(world.log.buzzes or {})
	end
	local asked = answers()
	local finger = c:Finger(from)
	if finger.Button == jump then
		RobloxMock.rawSet(human, "Jump", true)
		RobloxMock.fire(uis, "JumpRequest")
	end
	pass(seconds, x2 and function(share: number)
		finger:Move(from:Lerp(Vector2.new(x2, y2 :: number - BAR), share))
	end or nil)
	finger:Up()
	RobloxMock.rawSet(human, "Jump", false)
	pass(0.1)
	table.insert(taps, {
		at = played,
		x = act[2],
		y = act[3],
		what = act[1],
		button = finger.Button and finger.Button:GetFullName(),
		answered = answers() > asked,
	})
end

-- For whoever looks after the game, not for the player: who holds what right now, into owners-<n>.json.
local function measure(n: number)
	local roots: { { any } } = {}
	for path, module in c._modules do
		local short = string.sub(path, #Loader.root + 2)
		local who = string.match(short, "^systems/[^/]+/src/[^/]+")
			or string.match(short, "^core/client/[^/.]+")
			or string.match(short, "^[^/]+/[^/.]+")
		table.insert(roots, { who or short, module })
	end
	table.sort(roots, function(a, b)
		return a[1] < b[1]
	end)
	for _, child in world.workspace:GetChildren() do
		table.insert(roots, { "workspace." .. child.Name, child })
	end
	for _, child in c.playerGui:GetChildren() do
		table.insert(roots, { "gui." .. child.Name, child })
	end
	for _, row in
		{
			{ "server", h },
			{ "eyes", { live, tiles, panels, shots, dump } },
			{ "mock.scheduler", world.sched },
			{ "mock.log", world.log },
			{ "mock.world", world },
			{ "mock.harness", c },
		}
	do
		table.insert(roots, row)
	end
	fs.writeFile(
		`{OUT}/owners-{n}.json`,
		serde.encode("json", { played = played, step = Meter.step(world), owners = Meter.owners(roots) })
	)
end

local TIMES: { [string]: (any) -> number } = {
	measure = function()
		return 0
	end,
	wait = function(a)
		return a[2]
	end,
	tap = function()
		return 0.2
	end,
	hold = function(a)
		return a[4] + 0.1
	end,
	drag = function(a)
		return a[6] + 0.1
	end,
	stick = function(a)
		return a[4]
	end,
}
local ACTS: { [string]: (any) -> () } = {
	measure = function(a)
		measure(a[2])
	end,
	wait = function(a)
		pass(a[2])
	end,
	tap = function(a)
		touch(a, 0.1)
	end,
	hold = function(a)
		touch(a, a[4])
	end,
	drag = function(a)
		touch(a, a[6], a[4], a[5])
	end,
	stick = function(a)
		press(a[2], a[3])
		pass(a[4])
	end,
}

-- ─── The diary: what changed in the save, for whoever watches, never for the player ─

local function flat(value: any, path: string, into: { [string]: any })
	if type(value) == "table" then
		for key, inner in value do
			if key ~= "_meta" then
				flat(inner, if path == "" then tostring(key) else `{path}.{key}`, into)
			end
		end
	else
		into[path] = value
	end
end
local before: { [string]: any } = {}
local function changes(): { string }
	local now, list = {}, {}
	flat(h.kernel.Data:Get(p) or {}, "", now)
	for path, value in now do
		if before[path] ~= value then
			table.insert(list, `{path} = {value}`)
		end
	end
	for path in before do
		if now[path] == nil then
			table.insert(list, `{path} gone`)
		end
	end
	before = now
	table.sort(list)
	return list
end

local told: { [string]: boolean } = {}
local function problems(): { string }
	local list = {}
	for _, group in { c:Problems(), warnings } do
		for _, text in group do
			local short = string.sub(text, 1, 400)
			if not told[short] then
				told[short] = true
				table.insert(list, short)
			end
		end
	end
	c:ClearProblems()
	table.clear(warnings)
	return list
end

-- Windows does not let a file be replaced while somebody reads it: again, a moment later.
local function put(name: string)
	local till = os.clock() + 5
	while not pcall(fs.move, `{OUT}/{name}.part`, `{OUT}/{name}.json`, true) do
		assert(os.clock() < till, name .. ".json stays locked")
		task.wait(0.02)
	end
end

local function play(ask: any)
	local clock, whole = os.clock(), 0
	dump = Dump.new(world, RobloxMock.records, live)
	shots, taps, heard, still, moved = {}, {}, {}, 0, 0
	for _, one in ask.acts do
		whole += TIMES[one.act[1]](one.act)
	end
	sinceShot, every = 0, math.max(0.3, whole / (SMALL + 1))
	local trouble = nil
	for _, one in ask.acts do
		local act = one.act
		local fine, err = xpcall(function()
			if not one.keep then
				lift()
			elseif not thumb then
				press(last[1], last[2])
			end
			ACTS[act[1]](act)
		end, debug.traceback)
		trouble = trouble or not fine and tostring(err) or nil
	end
	if thumb then
		lift()
	end
	local ran = os.clock() - clock
	shoot()
	local group, blob = dump:Finish()
	group.base = 0
	fs.writeFile(OUT .. "/scene.dat", blob)
	fs.writeFile(
		OUT .. "/scene.json",
		serde.encode("json", { size = { SIZE.X, SIZE.Y }, shots = shots, groups = { group } })
	)
	local felt = {}
	for _, kind in world.log.buzzes or {} do
		table.insert(felt, FELT[kind] or kind)
	end
	local missed = problems()
	if trouble then
		table.insert(missed, "the hands of eyes: " .. trouble)
	end
	fs.writeFile(
		OUT .. "/answer.part",
		serde.encode("json", {
			n = ask.n,
			played = played,
			heard = heard,
			felt = felt,
			changed = changes(),
			taps = taps,
			still = still,
			moved = moved,
			place = place,
			problems = missed,
			asked = c.failedRequests or {},
			memory = Meter.step(world),
			kept = buffer.len(blob) / 1048576,
			ran = ran,
			dumped = os.clock() - clock - ran,
		})
	)
	h.kernel:SaveAll(false) -- so that a game which the queue had to end can go on: start <name> --on
	fs.writeFile(
		OUT .. "/keep.part",
		serde.encode("json", {
			store = h.adapters.store,
			unix = h.adapters.Clock.Unix(),
			played = played,
			n = ask.n,
		})
	)
	put("keep")
	put("answer")
	c.requests, c.failedRequests, c.events, dump = {}, {}, {}, nil
	table.clear(h.adapters.log.events[p] or {})
	for _, kind in { "notes", "buzzes", "sounds" } do
		table.clear(world.log[kind] or {})
	end
end

changes()
local done = if saved and saved.n then saved.n + 1 else 0
play({ n = done, acts = { { keep = false, act = { "wait", 1 } } } })
local quiet = os.clock()
while os.clock() - quiet < ALONE do
	local ok, ask = pcall(function()
		return serde.decode("json", fs.readFile(OUT .. "/ask.json")) :: any
	end)
	if ok and ask.n > done then
		if ask.stop then
			break
		end
		done = ask.n
		play(ask)
		quiet = os.clock()
	end
	task.wait(0.05)
end
process.exit(0)
