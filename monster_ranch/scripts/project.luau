--!strict
--[[
	Writes default.project.json from the folders that exist. From the game root:
		lune run scripts/project             write it
		lune run scripts/project -- --check  exit 1 when the file is out of date (writes nothing)

	The output depends only on the folder names, so two machines write the same bytes. After a merge
	never resolve the file by hand: run this again. `yard system new` writes an older form of the file
	without core/; run this after it too.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Layout = require("./lib/layout")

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

local function side(key: string): { Pair }
	local node: { Pair } = { { "$className", "Folder" } }
	for _, system in systems do
		local source = (system :: any)[key]
		if source then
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

local project = {
	{ "name", "monster_ranch" },
	{ "globIgnorePaths", { list = { "**/*.spec.luau" } } },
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
			{
				"Workspace",
				{
					{ "$properties", { { "StreamingEnabled", false }, { "SignalBehavior", "Deferred" } } },
					{ "Ground", ground },
				},
			},
			{
				"Lighting",
				{
					{ "$properties", Layout.Settings.Lighting },
					{ "$attributes", Layout.Attributes.Lighting },
				},
			},
			{ "Players", { { "$properties", Layout.Settings.Players } } },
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
