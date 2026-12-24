--[[
	The whole client of dreams on stand-ins, in seconds: dreams of every trouble and place, floor after floor, with the names of effects, sounds
	and moves checked against the real lists, and everything counted that is not given back. The real run stays scripts/test.
		lune run labs/dreams/bench            24 dreams of three floors
]]
local fs, luau, roblox, task =
	require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/task")
local CFrame = require("../../scripts/runtime/FixedCFrame")

local function read(path)
	return fs.readFile(path)
end
local function names(path)
	local set = {}
	for line in string.gmatch(read(path), "[^\n]+") do
		local name = string.match(line, '^\t%["([%w_.]+)"%] = ')
			or string.match(line, "^\t([%w_]+) = ")
			or string.match(line, '^Make%["([%w_.]+)"%]')
			or string.match(line, "^Make%.([%w_]+)")
		if name then
			set[name] = true
		end
	end
	return set
end
local EFFECTS, SOUNDS = names("core/client/Stage/Effects.luau"), names("core/client/Stage/Sounds.luau")
for _, other in { "Jokes", "Awakes", "Sizes", "Wilds" } do
	for name in names("core/client/Stage/" .. other .. ".luau") do
		SOUNDS[name] = true
	end
end
local MOVES = {}
for word in
	string.gmatch(
		"jump fall land fly eat sleep doze lie sit yawn stretch cheer wave pet shy proud shake sneeze tumble bump shove peek shiver curl hop trick roll dance",
		"%a+"
	)
do
	MOVES[word] = true
end
local VOICES = {}
for word in
	string.gmatch("happy asks eats effort giggle snore proud surprised sad purr yawn sneeze squeak", "%a+")
do
	VOICES[word] = true
end
local PIECES = {}
for _, folder in fs.readDir("systems") do
	local kit = "systems/" .. folder .. "/src/shared"
	if string.sub(folder, 1, 6) == "world_" then
		local function walk(at)
			for _, name in fs.readDir(at) do
				local path = at .. "/" .. name
				if fs.isDir(path) then
					walk(path)
				else
					for piece in string.gmatch(read(path), '%["([a-z]+/[%w_]+)"%]') do
						PIECES[piece] = true
					end
				end
			end
		end
		walk(kit)
	end
end

-- ─── The engine, as much as is asked for ───
local alive = 0
local Methods = {}
function Methods:Destroy()
	if self.gone then
		return
	end
	self.gone = true
	alive -= 1
	for _, child in self.children do
		child:Destroy()
	end
end
function Methods:IsA(class)
	return class == self.ClassName
		or class == "BasePart" and (self.ClassName == "Part" or self.ClassName == "WedgePart")
end
function Methods:SetAttribute() end
function Methods:PivotTo(at)
	assert(typeof(at) == "CFrame")
	assert(at.X == at.X, "nan")
	self.at = at
end
function Methods:GetExtentsSize()
	return roblox.Vector3.new(4, 5, 4)
end
function Methods:GetScale()
	return self.scale or 1
end
function Methods:ScaleTo(s)
	assert(s == s and s > 0)
	self.scale = s
end
function Methods:FindFirstChild()
	return nil
end
function Methods:WaitForChild(name)
	return self.kids[name]
end
local TYPES = { Size = true, CFrame = "CFrame", Color = "Color3", Position = true }
local Instance = {}
function Instance.new(class, gui)
	alive += 1
	local data = { ClassName = class, children = {}, kids = gui or {} }
	return setmetatable({}, {
		__index = function(self, key)
			local value = data[key]
			if value == nil then
				value = Methods[key]
			end
			if value == nil and (key == "Size") then
				return roblox.Vector3.new(4, 5, 4)
			end
			return value
		end,
		__newindex = function(self, key, value)
			if type(TYPES[key]) == "string" then
				assert(typeof(value) == TYPES[key], key .. " is a " .. typeof(value))
			end
			if key == "Parent" and type(value) == "table" and value.children then
				table.insert(value.children, self)
			end
			data[key] = value
		end,
	})
end
local workspace = Instance.new("Workspace")
local Player = { UserId = 1, PlayerGui = Instance.new("PlayerGui") }
function Player:WaitForChild(name)
	return self[name]
end

local loaded = {}
local function node(path)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "Path" then
				return path
			end
			if key == "Parent" then
				return node(string.match(path, "^(.*)/[^/]+$"))
			end
			return node(path .. "/" .. key)
		end,
	})
end
local env
local function load(one)
	local path = one.Path
	if loaded[path] == nil then
		local file = string.gsub(path, "^RS/Content/", "content/")
		file = string.gsub(file, "^RS/Packages/", "packages/")
		file = string.gsub(file, "^RS/Systems/(%u)([%w_]*)", function(a, b)
			return "systems/" .. string.lower(a) .. b .. "/src/shared"
		end)
		file = string.gsub(file, "^CL", "systems/dreams/src/client")
		for _, tail in { ".luau", "/init.luau" } do
			if fs.isFile(file .. tail) then
				file ..= tail
				break
			end
		end
		local own = table.clone(env)
		own.script = node(path)
		loaded[path] = luau.load(read(file), { debugName = path, environment = own, codegenEnabled = true })()
	end
	return loaded[path]
end
env = {
	game = {
		GetService = function(_, name)
			return if name == "Players" then { LocalPlayer = Player } else node("RS")
		end,
	},
	require = load,
	workspace = workspace,
	Instance = Instance,
	CFrame = CFrame,
	task = task,
	Vector3 = roblox.Vector3,
	Vector2 = roblox.Vector2,
	Color3 = roblox.Color3,
	UDim2 = roblox.UDim2,
	UDim = roblox.UDim,
	Enum = roblox.Enum,
	typeof = typeof,
}

-- ─── The neighbours ───
local Stage, ctx, steps, watch, events, cues = {}, nil, {}, nil, {}, {}
local seen = { put = 0, pets = 0, bursts = {}, calls = {} }
Stage.Fx = {}
function Stage.Fx:Burst(name, at)
	assert(EFFECTS[name], "no effect " .. tostring(name))
	assert(typeof(at) == "Vector3", name .. " where?")
	seen.bursts[name] = true
end
function Stage.Fx:Wave(at)
	assert(typeof(at) == "Vector3")
end
function Stage.Fx:Confetti() end
Stage.Sound = {}
function Stage.Sound:Play(name)
	assert(SOUNDS[name], "no sound " .. tostring(name))
end
function Stage.Sound:Voice(line, what)
	assert(VOICES[what], "no voice " .. tostring(what))
end
function Stage.Sound:Note() end
Stage.Camera = { Shake = function() end }
function Stage.World(id)
	assert(type(id) == "string")
end
function Stage.Listen(who)
	assert(who.body, "Listen without a body")
end
local Critters = {}
local function pet(options)
	assert(options.line)
	seen.pets += 1
	local one = { place = CFrame.new(), line = options.line, form = 2 }
	function one:Place(at)
		assert(typeof(at) == "CFrame" and at.X == at.X, "pet placed nowhere")
		self.place = at
	end
	function one:Do(name)
		assert(MOVES[name], "no move " .. tostring(name))
	end
	function one:LookAt() end
	function one:Drive(v)
		assert(v == v)
	end
	function one:Resize(s)
		assert(s > 0)
	end
	function one:Destroy()
		assert(not self.gone)
		self.gone = true
		seen.pets -= 1
	end
	return one
end
Critters.New = pet
local Kit = {}
function Kit:Put(name, at, options)
	assert(PIECES[name], "no piece " .. tostring(name))
	assert(options.scale == options.scale and options.scale > 0)
	seen.put += 1
	local one = Instance.new("Model")
	one.at = at
	return one
end
function Kit:Expect(names)
	for _, name in names do
		assert(PIECES[name], "no piece " .. tostring(name))
	end
	return false
end
function Kit:Drop(one)
	assert(not one.gone, "dropped twice")
	seen.put -= 1
	one:Destroy()
end

local clock = 100
local calm = false
local me = { x = 0, y = 60, z = 0, size = 1 }
local body = pet({ line = "staticat" })
seen.pets = 0
local Mount = {}
function Mount:Place()
	return CFrame.new(me.x, me.y, me.z)
end
function Mount:Size()
	return me.size
end
function Mount:Body()
	return body
end
function Mount:Busy()
	return me.busy
end
function Mount:World(world)
	me.world = world
end
function Mount:Fling(up)
	seen.calls.fling = (seen.calls.fling or 0) + 1
end
local Hud = { offers = 0 }
function Hud:Put(id)
	assert(id == "dream" or id == "wake")
	return function() end
end
function Hud:Quiet() end
function Hud:Offer(_, offer)
	assert(offer.fn and offer.icon)
	Hud.offers += 1
	Hud.last = offer
	return function()
		Hud.offers -= 1
	end
end
local Friends = {}
function Friends:Team()
	return { "m1", "m2", "m3" }
end
function Friends:Key(id)
	return id
end
function Friends:Body()
	return nil
end
local Big = { sizes = {} }
function Big:Size(key, natural)
	return Big.sizes[key] or natural or 0
end
local others = { Mount = Mount, Hud = Hud, Friends = Friends, Big = Big }
local open = {}
local asked = {}
ctx = {
	Player = Player,
	Prefs = {
		Motion = function()
			return calm ~= true
		end,
	},
	Stage = Stage,
	Critters = Critters,
	World = { Kit = Kit },
	UI = {
		Toast = function(t)
			assert(t.Text)
		end,
	},
	Bin = { Add = function() end },
	Store = {
		Get = function()
			return open
		end,
		Watch = function(_, path, fn)
			watch = fn
			fn(open)
		end,
	},
	Net = {
		On = function(_, name, fn)
			events[name] = fn
		end,
		Request = function(_, name, args)
			asked[name] = args
			return true, {}
		end,
	},
	Cue = {
		Publish = function(_, name)
			cues[name] = (cues[name] or 0) + 1
		end,
		Subscribe = function() end,
	},
}
function ctx.Get(_, name)
	return others[name]
end
function ctx.Now()
	return clock
end
function ctx.OnStep(_, fn)
	table.insert(steps, fn)
	return function() end
end

local function frame(dt)
	clock += dt
	for _, fn in steps do
		fn(dt)
	end
end

-- ─── Dreaming ───
local Dreams = load(node("CL"))
local function shared(name)
	return load(node("RS/Systems/Dreams/" .. name))
end
local Config, Make, Places, Troubles, Wishes, Past =
	shared("Config"), shared("Make"), shared("Places"), shared("Troubles"), shared("Wishes"), shared("Past")
local Lines = load(node("RS/Content/Lines"))
Dreams.Init(ctx)
Dreams.Start()

for _ = 1, 100 do
	frame(0.05)
end
assert(Hud.offers == 1, "standing still among friends brings no moon")
Hud.last.fn()
task.wait()
assert(asked.Begin and #asked.Begin.ids == 3, "the moon does not ask to begin")

local worst, start, most = 0, os.clock(), 0
local quiet
for turn = 1, 24 do
	calm = turn % 6 == 0
	local lines = Lines.List
	local row = {
		id = "d" .. turn,
		slot = turn % Config.SLOTS + 1,
		seed = turn * 977,
		place = Places.List[turn].id,
		trouble = Troubles.List[(turn - 1) % 12 + 1].id,
		wish = Wishes.List[(turn * 5) % 12 + 1].id,
		first = if turn > 18 then 9 else 1,
		users = { 1 },
		power = false,
		found = 0,
		wished = false,
		guard = 1,
		bed = { x = 0, y = 5, z = 0 },
		kit = {
			lights = 12,
			team = {
				{ hold = 3, stuff = "ink" },
				{ hold = 2, stuff = "clay" },
				{ hold = 2, stuff = "plush" },
			},
		},
		sleepers = {},
	}
	for i = 1, 3 do
		row.sleepers[i] = {
			id = "m" .. i,
			user = 1,
			line = lines[(turn * 3 + i) % #lines + 1].id,
			stuff = "ink",
			coat = false,
			size = 1,
			calls = 6,
			past = { { kind = "swim", land = "pirate", size = 1 }, { kind = "nap", land = "toon", size = 0 } },
		}
	end
	assert(Make.last(row.first) >= row.first + 2)
	for floor = row.first, Make.last(row.first) do
		row.floor, row.door, row.allows =
			floor, if floor == row.first then false else floor % 4, Make.allows(floor)
		row.began, row.ends = clock, clock + 30
		local made = Make.floor(row, floor, row.door or nil)
		row.done, row.gate, row.grown, row.guard = {}, {}, {}, 1
		for i in made.rooms do
			row.done[i], row.gate[i], row.grown[i] = false, false, 0
		end
		open = { [row.id] = row }
		watch(open)
		local sx, sz = Config.slot(row.slot)
		me.x, me.y, me.z, me.busy = sx + made.start.x, Config.HIGH, sz + made.start.z, "dream"
		for _ = 1, 20 do
			frame(0.05)
		end
		assert(Dreams:Now() and Dreams:Now().floor == floor, "the floor did not open")
		assert(me.world, "riding got no world")
		for index, room in made.rooms do
			for ahead = -20, 180, 4 do
				local x, z = Make.point(
					room,
					if index == made.hide.room and ahead < 40 then made.hide.side * 62 else 0,
					ahead
				)
				me.x, me.z, me.size = sx + x, sz + z, (ahead // 40 + index) % 4
				local ok = me.world.ground(me.x, me.z)
				assert(type(ok) == "number")
				local began = os.clock()
				frame(0.1)
				worst = math.max(worst, os.clock() - began)
				if ahead == 80 then
					row.gate[index] = true
					if room.toy then
						Big.sizes[string.format("d_%d_%d_%d", row.slot, floor, index)] = room.toy.needs
					end
					row.power = if index < 3
						then { id = Troubles.List[(turn + floor) % 12 + 1].id, till = clock + 3 }
						else false
					for _, what in
						{
							"struck",
							"pressed",
							"bloomed",
							"echoed",
							"won",
							"lost",
							"woken",
							"found",
							"note",
							"remembered",
							"wish",
						}
					do
						events.Act({ what = what, room = index, user = 1, size = 1 })
					end
				end
			end
			row.done[index] = true
			row.found = floor - row.first + 1
			watch(open)
		end
		me.size = floor % 4
		local x, z = Make.point(made.doors, (me.size - 1.5) * 38, 72)
		me.x, me.z = sx + x, sz + z
		asked.Reach = nil
		for _ = 1, 40 do
			frame(0.1)
		end
		assert(
			asked.Reach and asked.Reach.door == me.size and asked.Reach.floor == floor + 1,
			"the door did not notice a body of size " .. me.size
		)
		most = math.max(most, alive)
		table.clear(Big.sizes)
	end
	row.wished = true
	open = {}
	watch(open)
	for _ = 1, 20 do
		frame(0.05)
	end
	events.Morning({ floors = 3, wish = true, stars = 100, gift = "x", depth = 3, record = true })
	me.busy, me.x, me.y, me.z = nil, 0, 5, 0
	assert(Dreams:Now() == nil and me.world == nil, "still dreaming")
	assert(seen.put == 0, seen.put .. " pieces were not given back in dream " .. turn)
	assert(seen.pets == 0, seen.pets .. " bodies were left behind in dream " .. turn)
	quiet = quiet or alive
	assert(alive <= quiet, "instances grow: " .. quiet .. " -> " .. alive .. " in dream " .. turn)
end
print(
	string.format(
		"ok: 24 dreams in %.1f s, at most %d instances, slowest frame %.1f ms, %d flings, Opened %d, Closed %d",
		os.clock() - start,
		most,
		worst * 1000,
		seen.calls.fling or 0,
		cues.Opened,
		cues.Closed
	)
)
local list = {}
for name in seen.bursts do
	table.insert(list, name)
end
print("effects seen: " .. table.concat(list, " "))
