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

-- Every folder that ends up in the game: what the test loader reads.
Layout.Tops = { "packages", "content", "core/server", "core/client", "boot", "systems" }

-- The only geometry the server of the old game has: the client builds the world, a character still needs to stand on
-- something. Its top is at height 0. The open world has none: systems/land makes terrain when the server starts, and nobody
-- arrives before it carries (core/server/Arrival).
Layout.Ground = { Size = { 2048, 4, 2048 }, Position = { 0, -2, 0 } }

-- What is different in the places of the two games (content/Release.Set), as lists of { property, value }.
Layout.Places = {
	sky = {
		Ground = true,
		Workspace = { { "StreamingEnabled", false }, { "SignalBehavior", "Deferred" } },
		Players = {},
	},
	wild = {
		Ground = false,
		Workspace = {
			-- No script can set any of these, and there is one value for all devices: the engine itself sends a weak phone less
			-- than TargetRadius when its memory is short. Measured with these: design/research/wild/10-openland-measured.md.
			{ "StreamingEnabled", true },
			{ "StreamingMinRadius", 64 },
			{ "StreamingTargetRadius", 1024 },
			{ "StreamOutBehavior", "Opportunistic" },
			{ "StreamingIntegrityMode", "PauseOutsideLoadedArea" },
			{ "ModelStreamingBehavior", "Improved" },
			{ "SignalBehavior", "Deferred" },
			{ "FallenPartsDestroyHeight", -2000 }, -- under the deepest crater
		},
		Players = { { "CharacterAutoLoads", false } },
	},
}

-- What both places are set to, as lists of { property, value }. The number of players (8, the open world 20) is set on the website.
Layout.Settings = {
	StarterPlayer = {
		{ "CharacterWalkSpeed", 22 },
		{ "CameraMinZoomDistance", 8 }, -- never through the player's own eyes: there is a back to look at
		{ "CameraMaxZoomDistance", 60 },
		{ "AutoJumpEnabled", false },
		{ "EnableMouseLockOption", false },
		{ "HealthDisplayDistance", 0 },
		{ "NameDisplayDistance", 0 },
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

export type Disk = { isDir: (string) -> boolean, readDir: (string) -> { string } }

local function holdsCode(disk: Disk, path: string): boolean
	if not disk.isDir(path) then
		return false
	end
	for _, entry in disk.readDir(path) do
		local full = path .. "/" .. entry
		if disk.isDir(full) then
			if holdsCode(disk, full) then
				return true
			end
		elseif string.match(entry, "%.luau$") and not string.match(entry, "%.spec%.luau$") then
			return true
		end
	end
	return false
end

-- `from`: who has read the folders already (the test loader); the disk itself when it is left out.
function Layout.systems(root: string, folder: string?, from: Disk?): { System }
	local base = folder or "systems"
	local disk: Disk = from or fs :: any
	local list: { System } = {}
	if not disk.isDir(root .. "/" .. base) then
		return list -- a game with no system yet
	end
	local ids = disk.readDir(root .. "/" .. base)
	table.sort(ids)
	local owner: { [string]: string } = {}
	for _, id in ids do
		local dir = base .. "/" .. id
		if disk.isDir(root .. "/" .. dir) then
			local name = Layout.pascal(id)
			assert(
				owner[name] == nil,
				string.format("systems %s and %s are both named %s: rename one", owner[name] or "", id, name)
			)
			owner[name] = id
			local function part(side: string): string?
				local path = dir .. "/src/" .. side
				return if holdsCode(disk, root .. "/" .. path) then path else nil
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
