-- Writes the nights of systems/night Waves as JSON, for played.py:   lune run labs/night/waves 1 2 3 > build/nights.json
local fs, luau, process, serde =
	require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/serde")
local FILES = {
	Big = "content/Big.luau",
	Rng = "packages/Rng.luau",
	Rules = "systems/night/src/shared/Rules.luau",
	Waves = "systems/night/src/shared/Waves.luau",
}
local loaded = {}
local function node(name)
	return setmetatable({}, {
		__index = function(_, key)
			return if key == "Name" then name else node(key)
		end,
	})
end
local function load(one)
	local name = one.Name
	loaded[name] = loaded[name]
		or luau.load(fs.readFile(FILES[name]), {
			debugName = name,
			environment = {
				script = node("script"),
				require = load,
				game = {
					GetService = function()
						return node("RS")
					end,
				},
			},
		})()
	return loaded[name]
end
local Waves, out = load(node("Waves")), {}
for _, night in process.args do
	out[night] = Waves.of(tonumber(night) :: number)
end
print(serde.encode("json", out))
