--!strict
--[[
	Layout: where every source folder lands in Roblox. The one place that knows it: the project file
	writer (scripts/project.luau), the test loader (scripts/runtime/Loader.luau) and the test runner
	all read it from here, so the tests can never run a different tree than the game ships.

		Layout.pascal("great_launch")        "GreatLaunch"
		Layout.systems(root)                 { { id, name, dir, shared?, server?, client? } } by id
		Layout.systems(root, "some/folder")  the same for test systems in another folder
]]

local fs = require("@lune/fs")

export type System = {
	id: string,
	name: string,
	dir: string, -- "systems/<id>", relative to the root
	shared: string?, -- "systems/<id>/src/shared" when it holds code; the same for server and client
	server: string?,
	client: string?,
}

local Layout = {}

-- Folders that are not systems but land in the game: Roblox path -> source folder.
Layout.Packages = "packages"
Layout.Content = "content"
Layout.CoreServer = "core/server"
Layout.CoreClient = "core/client"
Layout.BootServer = "boot/server"
Layout.BootClient = "boot/client"
Layout.BootFirst = "boot/first" -- ReplicatedFirst: what runs before anything else has arrived

-- The only geometry a server has: the client builds the world, a character still needs to stand on
-- something. Its top is at height 0.
Layout.Ground = { Size = { 2048, 4, 2048 }, Position = { 0, -2, 0 } }

-- What the place itself is set to, as lists of { property, value }. The number of players (8) is set on the website.
Layout.Settings = {
	StarterPlayer = {
		{ "CharacterWalkSpeed", 22 },
		{ "CameraMinZoomDistance", 8 }, -- never through the player's own eyes: there is a back to look at
		{ "CameraMaxZoomDistance", 60 },
		{ "AutoJumpEnabled", false },
		{ "EnableMouseLockOption", false },
		{ "HealthDisplayDistance", 0 },
		{ "NameDisplayDistance", 60 },
	},
	Lighting = {
		-- Only the place file can set the style, no script may. A file without the old Technology field and the mark
		-- below is "migrated" when it is opened: to the Soft style, with another Brightness.
		{ "LightingStyle", "Realistic" },
		{ "Technology", "Future" },
		{ "GlobalShadows", true },
		{ "PrioritizeLightingQuality", false }, -- a weak phone gives up shadows before it gives up the tower
	},
	Players = { { "RespawnTime", 1 } },
	StarterGui = { { "ScreenOrientation", "LandscapeSensor" } },
}

Layout.Attributes = {
	Lighting = { { "RBX_LightingTechnologyUnifiedMigration", true } },
}

function Layout.pascal(id: string): string
	local name = string.gsub("_" .. id, "[_%-]+(%w)", string.upper)
	return (string.gsub(name, "[^%w]", ""))
end

local function holdsCode(path: string): boolean
	if not fs.isDir(path) then
		return false
	end
	for _, entry in fs.readDir(path) do
		local full = path .. "/" .. entry
		if fs.isDir(full) then
			if holdsCode(full) then
				return true
			end
		elseif string.match(entry, "%.luau$") and not string.match(entry, "%.spec%.luau$") then
			return true
		end
	end
	return false
end

function Layout.systems(root: string, folder: string?): { System }
	local base = folder or "systems"
	local list: { System } = {}
	if not fs.isDir(root .. "/" .. base) then
		return list -- a game with no system yet
	end
	local ids = fs.readDir(root .. "/" .. base)
	table.sort(ids)
	local owner: { [string]: string } = {}
	for _, id in ids do
		local dir = base .. "/" .. id
		if fs.isDir(root .. "/" .. dir) then
			local name = Layout.pascal(id)
			assert(
				owner[name] == nil,
				string.format("systems %s and %s are both named %s: rename one", owner[name] or "", id, name)
			)
			owner[name] = id
			local function part(side: string): string?
				local path = dir .. "/src/" .. side
				return if holdsCode(root .. "/" .. path) then path else nil
			end
			table.insert(list, {
				id = id,
				name = name,
				dir = dir,
				shared = part("shared"),
				server = part("server"),
				client = part("client"),
			})
		end
	end
	return list
end

return Layout
