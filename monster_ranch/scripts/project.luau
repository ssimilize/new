--!strict
--[[
	Writes default.project.json from the folders that exist. From the game root:
		lune run scripts/project             write it
		lune run scripts/project -- --check  exit 1 when the file is out of date (writes nothing)

	The output depends only on the folder names and on the game that content/Release.luau plays, so two machines write the same bytes. After a merge
	never resolve the file by hand: run this again. `yard system new` writes an older form of the file
	without core/; run this after it too.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Layout = require("./lib/layout")
local Release = require("../content/Release")

local OUT = "default.project.json"

-- An object keeps the order it is written in: a list of { key, value }.
type Pair = { any }

local function quote(text: string): string
	return '"' .. string.gsub(text, '[\\"]', "\\%0") .. '"'
end

-- encode(value, indent): strings, numbers, booleans, number lists ({ list = {...} }) and pair lists.
local function encode(value: any, indent: string): string
	if type(value) == "string" then
		return quote(value)
	elseif type(value) ~= "table" then
		return tostring(value)
	elseif value.list then
		local parts = {}
		for _, item in value.list do
			table.insert(parts, encode(item, indent))
		end
		return "[" .. table.concat(parts, ", ") .. "]"
	elseif #value == 0 then
		return "{}"
	end
	local inner = indent .. "\t"
	local lines = {}
	for _, pair in value :: { Pair } do
		table.insert(lines, inner .. quote(pair[1]) .. ": " .. encode(pair[2], inner))
	end
	return "{\n" .. table.concat(lines, ",\n") .. "\n" .. indent .. "}"
end

local function path(source: string): { Pair }
	return { { "$path", source } }
end

local systems = Layout.systems(".")

-- Of a system that never starts in this game only the shared half is in the place. Except when one that does start uses its
-- parts, and says so in its system.json: Dusk takes the king of WorldSugar.
local used: { [string]: boolean } = {}
for _, system in systems do
	local about = system.dir .. "/system.json"
	if not Release.Off[system.name] and fs.isFile(about) then
		for _, id in (serde.decode("json", fs.readFile(about)) :: any).depends_on or {} do
			used[Layout.pascal(id)] = true
		end
	end
end

local function side(key: string): { Pair }
	local node: { Pair } = { { "$className", "Folder" } }
	for _, system in systems do
		local source = (system :: any)[key]
		if source and (key == "shared" or used[system.name] or not Release.Off[system.name]) then -- no player loads what never starts
			table.insert(node, { system.name, path(source) })
		end
	end
	return node
end

local ground = {
	{ "$className", "Part" },
	{
		"$properties",
		{
			{ "Anchored", true },
			{ "Size", { list = Layout.Ground.Size } },
			{
				"CFrame",
				{
					{
						"CFrame",
						{
							{ "position", { list = Layout.Ground.Position } },
							{
								"orientation",
								{
									list = {
										{ list = { 1, 0, 0 } },
										{ list = { 0, 1, 0 } },
										{ list = { 0, 0, 1 } },
									},
								},
							},
						},
					},
				},
			},
		},
	},
}

local place = (Layout.Places :: any)[Release.Set]
local space: { Pair } = { { "$properties", place.Workspace } }
if place.Ground then
	table.insert(space, { "Ground", ground })
end

local players: { Pair } = table.clone(Layout.Settings.Players)
table.move(place.Players, 1, #place.Players, #players + 1, players)

-- The looks of the ground: no script may make them, and systems/land/src/shared/Palette says what they are.
local looks: { Pair } = {}
if Release.Set == "wild" then
	local source = fs.readFile("systems/land/src/shared/Palette.luau")
	local Palette = luau.load(luau.compile(source), { environment = { Color3 = roblox.Color3 } :: any })()
	local names = {}
	for name in Palette.Variants do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local row = Palette.Variants[name]
		local props: { Pair } = { { "BaseMaterial", row.base }, { "StudsPerTile", row.StudsPerTile } }
		for _, map in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
			if row[map] then
				table.insert(props, { map, "rbxassetid://" .. row[map] })
			end
		end
		table.insert(looks, { name, { { "$className", "MaterialVariant" }, { "$properties", props } } })
	end
end

local project = {
	{ "name", "monster_ranch" },
	{ "globIgnorePaths", { list = { "**/*.spec.luau", "core/client/Critters/Bodies.luau" } } },
	{
		"tree",
		{
			{ "$className", "DataModel" },
			{ "ReplicatedFirst", path(Layout.BootFirst) },
			{
				"ReplicatedStorage",
				{
					{ "Packages", path(Layout.Packages) },
					{ "Content", path(Layout.Content) },
					{ "Systems", side("shared") },
				},
			},
			{
				"ServerScriptService",
				{
					{ "Core", path(Layout.CoreServer) },
					{ "Systems", side("server") },
					{ "Boot", path(Layout.BootServer) },
				},
			},
			{
				"StarterPlayer",
				{
					{ "$properties", Layout.Settings.StarterPlayer },
					{
						"StarterPlayerScripts",
						{
							{ "Core", path(Layout.CoreClient) },
							{ "Systems", side("client") },
							{ "Boot", path(Layout.BootClient) },
						},
					},
				},
			},
			{ "Workspace", space },
			{
				"Lighting",
				{
					{ "$properties", Layout.Settings.Lighting },
					{ "$attributes", Layout.Attributes.Lighting },
				},
			},
			{ "Players", { { "$properties", players } } },
			{ "MaterialService", looks },
			{ "StarterGui", { { "$properties", Layout.Settings.StarterGui } } },
			{ "HttpService", { { "$properties", { { "HttpEnabled", false } } } } },
		},
	},
}

local text = encode(project, "") .. "\n"
local current = if fs.isFile(OUT) then string.gsub(fs.readFile(OUT), "\r\n", "\n") else ""

if table.find(process.args, "--check") then
	if current == text then
		print(string.format("%s is up to date (%d systems)", OUT, #systems))
	else
		print(OUT .. " is out of date: run `lune run scripts/project`")
		process.exit(1)
	end
elseif current == text then
	print(string.format("%s unchanged (%d systems)", OUT, #systems))
else
	fs.writeFile(OUT, text)
	print(string.format("wrote %s (%d systems)", OUT, #systems))
end
