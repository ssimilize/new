--[[
	Stub: just enough of the engine to play an effect of the hero without it: the real Hero, Kit and Awaken with real poses,
	hair and cameras; meshes stay numbers, particles are counted and moved here. film.luau draws it, a spec may measure it.

		local world = require("./stub")(root, ready?)      ready: the loader knows the root already, as in a spec
		world.scene                what a preview/*.scene.luau gets as s: Step, Camera, Shot, Core.Stage
		world.run(file)            plays such a scene; world.onShot(label) is called for every picture
		world.parts() world.sprays() world.trails() world.lights()      what is there now
		world.get(path) world.hero()      a module of the game; the real Hero
		world.sounds               { { time, name } }
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local task = require("@lune/task")
local Loader = require("../../../scripts/runtime/Loader")
local CFrame = require("../../../scripts/runtime/FixedCFrame")

local V3 = roblox.Vector3

-- Which pictures and sounds there are: a name that does not exist would let an effect fail in the game.
local function names(file: string, from: string, to: string?): { [string]: boolean }
	local text = fs.readFile(file)
	local a = string.find(text, from, 1, true) or 1
	local b = to and string.find(text, to, a, true) or #text
	local found = {}
	for name in string.gmatch(string.sub(text, a, b), "\n\t(%w+) = ") do
		found[name] = true
	end
	return found
end
local SPRITES = names("core/client/Stage/Sprites.luau", "local LIST", "Sprites.List")
local SOUNDS = names("core/client/Stage/Sounds.luau", "\n\ttap = ")
-- The sound lane's own rise and hit for every awakening: rise.<id>, awake.<id>.
if fs.isFile("core/client/Stage/Awakes.luau") then
	for name in string.gmatch(fs.readFile("core/client/Stage/Awakes.luau"), '\nAwakes%["([%w%.]+)"%] = ') do
		SOUNDS[name] = true
	end
end
type Any = any

-- ─── Instances ───────────────────────────────────────────────────────────────────────

local Thing: Any = {}
local FIRST: { [string]: Any } = {
	Part = { Size = V3.new(4, 1, 2), CFrame = CFrame.new(), Transparency = 0 },
	MeshPart = { Size = V3.one, CFrame = CFrame.new(), Transparency = 0 },
	Bone = { CFrame = CFrame.new(), Transform = CFrame.new() },
	ParticleEmitter = { Enabled = true, Rate = 20, _alive = {}, _due = 0, ZOffset = 0, Drag = 0 },
	Trail = { Enabled = true, _points = {} },
}

local function new(class: string): Any
	local own = { ClassName = class, Name = class, _children = {} }
	for key, value in FIRST[class] or {} do
		own[key] = if type(value) == "table" then {} else value
	end
	return setmetatable({ _ = own }, Thing)
end

function Thing.__index(self, key)
	local method = rawget(Thing, key)
	if method then
		return method
	end
	local own = rawget(self, "_")
	local value = own[key]
	if value == nil then
		for _, child in own._children do
			if child.Name == key then
				return child
			end
		end
	end
	return value
end

function Thing.__newindex(self, key, value)
	local own = rawget(self, "_")
	if key == "Parent" then
		if own.Parent and type(own.Parent) == "table" and rawget(own.Parent, "_") then
			local row = own.Parent._children
			local at = table.find(row, self)
			if at then
				table.remove(row, at)
			end
		end
		if value and type(value) == "table" and rawget(value, "_") then
			table.insert(value._children, self)
		end
	end
	own[key] = value
end

function Thing.Clone(self)
	local copy = new(self.ClassName)
	for key, value in rawget(self, "_") do
		if key ~= "_children" and key ~= "Parent" then
			copy._[key] = value
		end
	end
	for _, child in self._children do
		child:Clone().Parent = copy
	end
	return copy
end

function Thing.Destroy(self)
	self.Parent = nil
	rawget(self, "_").Gone = true
end

function Thing.IsA(self, class)
	return self.ClassName == class or (class == "BasePart" and self.Size ~= nil)
end

function Thing.FindFirstChild(self, name)
	for _, child in self._children do
		if child.Name == name then
			return child
		end
	end
	return nil
end

function Thing.FindFirstChildOfClass(self, name)
	for _, child in self._children do
		if child.ClassName == name then
			return child
		end
	end
	return nil
end

function Thing.GetChildren(self)
	return table.clone(self._children)
end

function Thing.GetDescendants(self)
	local list = {}
	local function walk(one)
		for _, child in one._children do
			table.insert(list, child)
			walk(child)
		end
	end
	walk(self)
	return list
end

-- ─── Particles ───────────────────────────────────────────────────────────────────────

local seed = 7
local function dice(low: number, high: number): number
	seed = (seed * 16807) % 2147483647
	return low + (high - low) * (seed / 2147483647)
end

local function born(emitter: Any)
	local part = emitter.Parent
	local place, size = part.CFrame, part.Size
	local way, from = V3.new(0, 1, 0), V3.zero
	local kind = emitter.Shape and emitter.Shape.Name or "Box"
	if kind == "Sphere" then
		local a, z = dice(0, 6.283), dice(-1, 1)
		local r = math.sqrt(1 - z * z)
		way = V3.new(r * math.cos(a), z, r * math.sin(a))
		local edge = emitter.ShapeStyle and emitter.ShapeStyle.Name == "Surface"
		from = way * size / 2 * (if edge then 1 else dice(0, 1) ^ 0.33)
		if emitter.ShapeInOut and emitter.ShapeInOut.Name == "Inward" then
			way = -way
		end
	elseif kind == "Cylinder" then
		local a = dice(0, 6.283)
		way = V3.new(math.cos(a), 0, math.sin(a))
		from = V3.new(way.X * size.X / 2, dice(-0.5, 0.5) * size.Y, way.Z * size.Z / 2)
	else
		from = V3.new(dice(-0.5, 0.5) * size.X, dice(-0.5, 0.5) * size.Y, dice(-0.5, 0.5) * size.Z)
		local spread = emitter.SpreadAngle or { X = 0, Y = 0 }
		way = (CFrame.Angles(math.rad(dice(-spread.X, spread.X)), 0, math.rad(dice(-spread.Y, spread.Y)))):VectorToWorldSpace(
			way
		)
	end
	local life, speed, rotation, spin = emitter.Lifetime, emitter.Speed, emitter.Rotation, emitter.RotSpeed
	table.insert(emitter._alive, {
		at = place:PointToWorldSpace(from),
		way = place:VectorToWorldSpace(way) * dice(speed.Min, speed.Max),
		age = 0,
		life = dice(life.Min, life.Max),
		turn = if rotation then dice(rotation.Min, rotation.Max) else 0,
		spin = if spin then dice(spin.Min, spin.Max) else 0,
	})
end

function Thing.Emit(self, count)
	for _ = 1, count do
		born(self)
	end
end

local function particles(emitter: Any, dt: number)
	if emitter.Enabled and emitter.Rate > 0 then
		emitter._due += emitter.Rate * dt
		while emitter._due >= 1 do
			emitter._due -= 1
			born(emitter)
		end
	end
	local alive = emitter._alive
	local part = emitter.Parent
	local ride = emitter.LockedToPart and emitter._was and part.CFrame.Position - emitter._was
	emitter._was = part.CFrame.Position
	for i = #alive, 1, -1 do
		local one = alive[i]
		one.age += dt
		if one.age >= one.life then
			table.remove(alive, i)
		else
			one.way = (one.way + (emitter.Acceleration or V3.zero) * dt) * math.exp(-(emitter.Drag or 0) * dt)
			one.at += one.way * dt + (ride or V3.zero)
			one.turn += one.spin * dt
		end
	end
end

-- ─── The engine ──────────────────────────────────────────────────────────────────────

return function(root: string, ready: boolean?): Any
	local world: Any = { sounds = {}, time = 0, flash = 0, slow = 1, slowFor = 0 }
	local workspace = new("Workspace")
	local camera = new("Camera")
	camera.CFrame, camera.FieldOfView = CFrame.new(0, 3, 12), 50
	camera.ViewportSize = roblox.Vector2.new(1136, 640)
	workspace.CurrentCamera = camera
	workspace._.BulkMoveTo = function(_, parts, frames)
		for i, part in parts do
			part.CFrame = frames[i]
		end
	end
	world.workspace, world.camera = workspace, camera

	if not ready then
		Loader.init(root)
	end
	local real = Loader.game
	local lighting = new("Lighting")
	lighting.OutdoorAmbient, lighting.Brightness = roblox.Color3.fromRGB(150, 150, 160), 2
	local core = {}
	local players: Any = { LocalPlayer = { PlayerScripts = { Core = core } } }
	setmetatable(core, {
		__index = function(_, name)
			return real:GetService("StarterPlayer").StarterPlayerScripts.Core[name]
		end,
	})
	local OWN = {
		Workspace = workspace,
		Players = players,
		Lighting = lighting,
		AssetService = {},
		-- (The curtain of the loading screen: it is open here. core/client/Cover.)
		ReplicatedFirst = {
			GetAttribute = function()
				return nil
			end,
			GetAttributeChangedSignal = function()
				return {
					Connect = function()
						return { Disconnect = function() end }
					end,
				}
			end,
		},
		RunService = {
			Heartbeat = {
				Wait = function()
					return task.wait()
				end,
			},
			IsStudio = function()
				return false
			end,
		},
	}
	local game = {
		GetService = function(_, name)
			return OWN[name] or real:GetService(name)
		end,
	}
	local Instance = { new = new }
	Loader.setGlobal("game", game)
	Loader.setGlobal("workspace", workspace)
	Loader.setGlobal("Instance", Instance)
	local still =
		"local M={} function M.new() return setmetatable({}, { __index = function() return function() end end }) end return M"
	for _, name in { "Shade", "Lamp" } do
		Loader.setSource(root .. "/core/client/Hero/" .. name .. ".luau", still)
	end

	local Fill = Loader.get("Packages.Wear.Fill")
	function Fill.part(group)
		local part = new("MeshPart")
		-- (A copy: Make lets go of the numbers once the meshes are made, and these tools draw from them.)
		part.Size, part._group, part._first = group.size, table.clone(group), group.size
		for _, id in group.bones do
			local bone = new("Bone")
			bone.Name = "b" .. id
			bone.Parent = part
		end
		return part
	end
	function Fill.picture(pixels, side)
		return { pixels = pixels, side = side }
	end
	function Fill.tone(value)
		return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
	end

	-- ─── The stage ───
	local taken = nil
	local pushed = {}
	local stage: Any = {
		World = function(name)
			world.name = name
		end,
		Light = {
			Look = function(_, name)
				world.name = if type(name) == "table" then name.id else name
			end,
			deep = function(id)
				return { id = id .. " night", rule = "night" }
			end,
			Push = function(_, name, row)
				pushed[name] = row
				return {
					Release = function()
						pushed[name] = nil
					end,
				}
			end,
		},
		Camera = {
			Take = function(_, row)
				-- The real one needs 0.35 seconds to take it: up to the room it would fly through 3600 studs.
				local first = row.step(0)
				assert(
					math.abs(first.Position.Y - camera.CFrame.Position.Y) < 200,
					"the camera is taken too late: Away.here(s) at 0"
				)
				taken = row
				return {
					Release = function()
						taken = nil
					end,
				}
			end,
			Shake = function() end,
			_prefs = {
				Motion = function()
					return not world.calm
				end,
			},
		},
		Fx = {
			Sprite = function(_, emitter, name)
				assert(SPRITES[name], "there is no picture called " .. tostring(name))
				emitter.Sprite = name
			end,
			Flash = function(_, colour, seconds, much)
				world.flash, world.flashColour, world.flashFor = much, colour, seconds
				table.insert(world.sounds, { world.time, "FLASH" })
			end,
			Burst = function(_, name)
				table.insert(world.sounds, { world.time, "burst " .. tostring(name) })
			end,
		},
		Sound = {
			Play = function(_, name)
				assert(SOUNDS[name], "there is no sound called " .. tostring(name))
				table.insert(world.sounds, { world.time, name })
			end,
		},
		Band = { Duck = function() end },
		Slow = function(factor, seconds)
			world.slow, world.slowFor = factor, seconds
		end,
	}
	world.stage, world.pushed = stage, pushed

	local function each(class: string): { Any }
		local list = {}
		for _, one in workspace:GetDescendants() do
			if one.ClassName == class then
				table.insert(list, one)
			end
		end
		return list
	end
	function world.parts()
		return each("MeshPart")
	end
	function world.sprays()
		return each("ParticleEmitter")
	end
	function world.trails()
		return each("Trail")
	end
	function world.lights()
		return each("PointLight")
	end
	world.each = each

	local scene: Any = { Core = { Stage = stage }, player = players.LocalPlayer }
	world.scene = scene
	function scene:Step(seconds)
		-- What is made in the background goes on.
		task.wait()
		if world.slowFor > 0 then
			world.slowFor -= seconds
			if world.slowFor <= 0 then
				world.slow = 1
			end
		end
		world.time += seconds
		world.flash = math.max(0, world.flash - seconds / (world.flashFor or 1))
		for _, emitter in world.sprays() do
			particles(emitter, seconds)
		end
		for _, trail in world.trails() do
			local a, b = trail.Attachment0, trail.Attachment1
			local frame = trail.Parent.CFrame
			table.insert(
				trail._points,
				1,
				{ time = world.time, a = frame * a.Position, b = frame * b.Position }
			)
			while
				#trail._points > 0
				and world.time - trail._points[#trail._points].time > (trail.Lifetime or 1)
			do
				table.remove(trail._points)
			end
		end
		if taken then
			local frame, lens = taken.step(seconds)
			camera.CFrame, camera.FieldOfView = frame, lens
		end
	end
	function scene:Camera(frame, lens)
		camera.CFrame, camera.FieldOfView = frame, lens or 70
	end
	function scene:Shot(label)
		if world.onShot then
			world.onShot(label or "")
		end
	end

	function world.run(file: string)
		local env: Any =
			{ game = game, workspace = workspace, Instance = Instance, task = task, require = Loader.require }
		for _, name in
			{
				"Color3",
				"Enum",
				"Vector2",
				"Vector3",
				"UDim2",
				"NumberRange",
				"NumberSequence",
				"ColorSequence",
			}
		do
			env[name] = (roblox :: any)[name]
		end
		env.CFrame = CFrame
		luau.load(fs.readFile(file), { debugName = file, environment = env })()(scene)
	end
	world.get = Loader.get
	function world.hero()
		return Loader.require(core.Hero)
	end
	return world
end
