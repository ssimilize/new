--!strict
--[[
	Static census of a built place. From the game root:
		lune run scripts/census -- build/game.rbxl
	Prints ONE JSON object to stdout (errors go to stderr, exit 1). Counts:
	  place_mb        the size of the file as it is published: every block in zstd (scripts/pack), in MiB
	  parts           every BasePart (Part, MeshPart, Union, Wedge, ...)
	  mesh_parts      MeshPart        unions  UnionOperation
	  unique_meshes   distinct MeshPart/SpecialMesh/FileMesh mesh ids
	  texture_refs    non-empty image content ids; unique_textures  distinct ones
	  scripts         every LuaSourceContainer; script_bytes  their Source lengths as they are published, without comments and indentation
	                  (scripts/strip); script_bytes_written  as they were typed
	  script_bytes_client  the part of script_bytes the client receives: sources under ReplicatedStorage,
	                  ReplicatedFirst, StarterPlayer, StarterGui, StarterPack (script_bytes counts a shared
	                  module once per mirror it is in, so script_bytes minus this is mostly the server mirror)
	  script_bytes_joining  of that what a player gets at joining; the rest lies on shelves until she needs it (packages/Shelf).
	                  shelves_built false: this very place sends all; the number is that of a release build (scripts/shelves)
	  script_bytes_closed  what is in this file but not in script_bytes, because the place for players goes out without it: things of closed
	                  lands and of what opens later (scripts/closed). closed_built true: they are gone from this file already
	  gui_objects     GuiObject       lights  Light   sounds  Sound (unique_sounds: distinct SoundId)
	  post_effects    Bloom, Blur, ColorCorrection, DepthOfField and SunRays effects
	  atmospheres  clouds  skies       shadow_lights  Lights with Shadows on
	  scripts_client  scripts_server  Scripts by RunContext (LocalScript counts as client)
	  engine_script_bytes  source bytes under a `Game.engine` folder (both mirrors of a game on Summit)
	  remote_events   RemoteEvent and UnreliableRemoteEvent placed statically
	  init_modules    ModuleScripts with ModuleScript children (an init module: must be 0 on Summit)
	A property Lune cannot read is skipped, never fatal.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local stdio = require("@lune/stdio")

local Json = require("./lib/json")
local strip = require("./lib/strip")

local args = table.clone(process.args)
if args[1] == "--" then
	table.remove(args, 1)
end
local placePath = args[1]
if placePath == nil or not fs.isFile(placePath) then
	stdio.ewrite("usage: lune run scripts/census -- <place.rbxl>\n")
	process.exit(1)
end

-- Image content-id properties, matched with IsA so subclasses count too.
local IMAGE_PROPS: { { string | { string } } } = {
	{ "Decal", { "Texture" } }, -- Texture inherits from Decal
	{ "ImageLabel", { "Image", "HoverImage", "PressedImage" } },
	{ "ImageButton", { "Image", "HoverImage", "PressedImage" } },
	{ "ImageHandleAdornment", { "Image" } },
	{ "ScrollingFrame", { "TopImage", "MidImage", "BottomImage" } },
	{ "MeshPart", { "TextureID" } },
	{ "SpecialMesh", { "TextureId" } },
	{ "FileMesh", { "TextureId" } },
	{
		"SurfaceAppearance",
		{ "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap", "EmissiveMaskContent" },
	},
	{ "MaterialVariant", { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap" } },
	{ "ParticleEmitter", { "Texture" } },
	{ "Beam", { "Texture" } },
	{ "Trail", { "Texture" } },
	{
		"Sky",
		{
			"SkyboxBk",
			"SkyboxDn",
			"SkyboxFt",
			"SkyboxLf",
			"SkyboxRt",
			"SkyboxUp",
			"SunTextureId",
			"MoonTextureId",
		},
	},
	{ "Shirt", { "ShirtTemplate" } },
	{ "Pants", { "PantsTemplate" } },
	{ "ShirtGraphic", { "Graphic" } },
	{ "Tool", { "TextureId" } },
	{ "BackpackItem", { "TextureId" } },
}
local MESH_PROPS = { MeshPart = "MeshId", SpecialMesh = "MeshId", FileMesh = "MeshId" }
local POST_EFFECTS = {
	BloomEffect = true,
	BlurEffect = true,
	ColorCorrectionEffect = true,
	DepthOfFieldEffect = true,
	SunRaysEffect = true,
}

-- read(inst, prop): a non-empty content id string, or nil (unreadable, empty or not an id).
local function read(inst: any, prop: string): string?
	local ok, value = pcall(function()
		return inst[prop]
	end)
	if not ok or value == nil then
		return nil
	end
	if type(value) ~= "string" then
		local okUri, uri = pcall(function()
			return value.Uri -- Content values
		end)
		value = if okUri and type(uri) == "string" then uri else nil
	end
	if value == nil or value == "" then
		return nil
	end
	return value
end

local bytes = fs.readFile(placePath)
local place = roblox.deserializePlace(bytes)
local absent, closedBuilt = require("./lib/absent")(place)
local shelved, shelvesBuilt = require("./lib/shelved")(place)

local byClass: { [string]: number } = {}
local textures, meshes, sounds = {}, {}, {}
local function countUnique(set: { [string]: boolean }): number
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end

local c = {
	instances = 0,
	parts = 0,
	mesh_parts = 0,
	unions = 0,
	texture_refs = 0,
	scripts = 0,
	script_bytes = 0,
	script_bytes_written = 0,
	script_bytes_closed = 0,
	script_bytes_client = 0,
	script_bytes_joining = 0,
	gui_objects = 0,
	lights = 0,
	particle_emitters = 0,
	sounds = 0,
	animations = 0,
	humanoids = 0,
	post_effects = 0,
	atmospheres = 0,
	clouds = 0,
	skies = 0,
	shadow_lights = 0,
	scripts_client = 0,
	scripts_server = 0,
	engine_script_bytes = 0,
	remote_events = 0,
	init_modules = 0,
}

-- prop(inst, name): the property's value, or nil when Lune cannot read it.
local function prop(inst: any, name: string): any
	local ok, value = pcall(function()
		return inst[name]
	end)
	return if ok then value else nil
end

-- underEngine(inst): inside a folder named "engine" whose parent is named "Game" (a Summit mirror).
local function underEngine(inst: any): boolean
	local node = inst.Parent
	while node ~= nil do
		if node.Name == "engine" and node.Parent ~= nil and node.Parent.Name == "Game" then
			return true
		end
		node = node.Parent
	end
	return false
end

-- clientSees(inst): under a service whose scripts the client receives.
local CLIENT_SERVICES = {
	ReplicatedStorage = true,
	ReplicatedFirst = true,
	StarterPlayer = true,
	StarterGui = true,
	StarterPack = true,
}
local function clientSees(inst: any): boolean
	local node = inst.Parent
	while node ~= nil do
		if node.Parent == place then
			return CLIENT_SERVICES[node.Name] == true
		end
		node = node.Parent
	end
	return false
end

local function isA(inst: any, class: string): boolean
	local ok, yes = pcall(inst.IsA, inst, class)
	return ok and yes == true
end

for _, inst: any in place:GetDescendants() do
	local class = inst.ClassName
	c.instances += 1
	byClass[class] = (byClass[class] or 0) + 1
	if isA(inst, "BasePart") then
		c.parts += 1
	end
	if class == "MeshPart" then
		c.mesh_parts += 1
	elseif class == "UnionOperation" then
		c.unions += 1
	elseif class == "ParticleEmitter" then
		c.particle_emitters += 1
	elseif class == "Animation" then
		c.animations += 1
	elseif class == "Humanoid" then
		c.humanoids += 1
	elseif POST_EFFECTS[class] then
		c.post_effects += 1
	elseif class == "Atmosphere" then
		c.atmospheres += 1
	elseif class == "Clouds" then
		c.clouds += 1
	elseif class == "Sky" then
		c.skies += 1
	elseif class == "RemoteEvent" or class == "UnreliableRemoteEvent" then
		c.remote_events += 1
	end
	if isA(inst, "LuaSourceContainer") then
		c.scripts += 1
		local ok, source = pcall(function()
			return inst.Source
		end)
		if ok and type(source) == "string" then
			c.script_bytes_written += #source
			source = strip.text(source)
			if absent(inst:GetFullName()) then
				c.script_bytes_closed += #source
				continue
			end
			c.script_bytes += #source
			if clientSees(inst) then
				c.script_bytes_client += #source
				c.script_bytes_joining += if shelved(inst:GetFullName()) then 0 else #source
			end
			if underEngine(inst) then
				c.engine_script_bytes += #source
			end
		end
		if class == "LocalScript" then
			c.scripts_client += 1
		elseif class == "Script" then
			local context = tostring(prop(inst, "RunContext") or "")
			if string.find(context, "Client") then
				c.scripts_client += 1
			else
				c.scripts_server += 1
			end
		elseif class == "ModuleScript" then
			for _, child in inst:GetChildren() do
				if child.ClassName == "ModuleScript" then
					c.init_modules += 1
					break
				end
			end
		end
	elseif isA(inst, "GuiObject") then
		c.gui_objects += 1
	elseif isA(inst, "Light") then
		c.lights += 1
		if prop(inst, "Shadows") == true then
			c.shadow_lights += 1
		end
	elseif isA(inst, "Sound") then
		c.sounds += 1
		local id = read(inst, "SoundId")
		if id then
			sounds[id] = true
		end
	end
	local meshProp = MESH_PROPS[class]
	if meshProp then
		local id = read(inst, meshProp)
		if id then
			meshes[id] = true
		end
	end
	for _, row in IMAGE_PROPS do
		if isA(inst, row[1] :: string) then
			for _, prop in row[2] :: { string } do
				local id = read(inst, prop)
				if id then
					c.texture_refs += 1
					textures[id] = true
				end
			end
			break
		end
	end
end

local top = {}
for class, n in byClass do
	table.insert(top, { class, n })
end
table.sort(top, function(a, b)
	if a[2] ~= b[2] then
		return a[2] > b[2]
	end
	return a[1] < b[1]
end)
local topClasses = {}
for i = 1, math.min(15, #top) do
	topClasses[i] = top[i]
end

local result = Json.object({
	place = placePath,
	bytes = #bytes,
	place_mb = math.round(#require("./lib/packed")(bytes) / 2 ^ 20 * 100) / 100,
	instances = c.instances,
	by_class = Json.object(byClass),
	parts = c.parts,
	mesh_parts = c.mesh_parts,
	unions = c.unions,
	unique_meshes = countUnique(meshes),
	unique_textures = countUnique(textures),
	texture_refs = c.texture_refs,
	scripts = c.scripts,
	script_bytes = c.script_bytes,
	script_bytes_client = c.script_bytes_client,
	script_bytes_joining = c.script_bytes_joining,
	script_bytes_closed = c.script_bytes_closed,
	closed_built = closedBuilt,
	shelves_built = shelvesBuilt,
	gui_objects = c.gui_objects,
	lights = c.lights,
	particle_emitters = c.particle_emitters,
	sounds = c.sounds,
	unique_sounds = countUnique(sounds),
	animations = c.animations,
	humanoids = c.humanoids,
	post_effects = c.post_effects,
	atmospheres = c.atmospheres,
	clouds = c.clouds,
	skies = c.skies,
	shadow_lights = c.shadow_lights,
	scripts_client = c.scripts_client,
	scripts_server = c.scripts_server,
	engine_script_bytes = c.engine_script_bytes,
	remote_events = c.remote_events,
	init_modules = c.init_modules,
	top_classes = Json.array(topClasses),
}, {
	"place",
	"bytes",
	"place_mb",
	"instances",
	"by_class",
	"parts",
	"mesh_parts",
	"unions",
	"unique_meshes",
	"unique_textures",
	"texture_refs",
	"scripts",
	"script_bytes",
	"script_bytes_client",
	"gui_objects",
	"lights",
	"particle_emitters",
	"sounds",
	"unique_sounds",
	"animations",
	"humanoids",
	"post_effects",
	"atmospheres",
	"clouds",
	"skies",
	"shadow_lights",
	"scripts_client",
	"scripts_server",
	"engine_script_bytes",
	"remote_events",
	"init_modules",
	"top_classes",
})
print(Json.encode(result))
