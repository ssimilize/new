-- The page of this system in `yard preview`: the pictures its scenes drew last. It draws nothing itself, that takes minutes:
-- `python tools/shot.py hero_studio/studio_<scene> --size 568x320 --strip 4` first. A picture older than the code is an error.
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local HERE = "systems/hero_studio/"
local SCENES = {
	{ "first", "The first visit: three questions, then her" },
	{ "wait", "Before a portrait is drawn: a head in the shade" },
	{ "tour", "Outfit, paint, hair, wings, sets" },
	{ "back", "What is worn on the back, seen whole: wings, tails, capes, packs" },
	{ "unpack", "A parcel: it drops, Gulp cannot wait, out again, keep it?" },
	{
		"show",
		"On the stage: filmed from close, a heart flies to her, her awakening, somebody else up there",
	},
	{ "gulp", "Gulp, the wardrobe" },
	{ "try", "Trying on is a scene of its own: she looks at what is new, turns, is glad of it" },
	{ "motion", "How she stands, walks, runs and flies: every way tried out at once" },
	{ "film", "Her film: she dances, the camera goes round, one keeps the picture one likes" },
	{ "photo", "The photo studio: light, lens, frame, stickers, a pose at the shutter" },
	{ "friends", "A picture together: friends step into it" },
	{ "fabric", "Seventeen fabrics over colours of one's own" },
	{ "hand", "Things for her hand: she looks at it, holds it up, uses it when a finger asks" },
	{ "friend", "Companions: somebody small beside her shoulder, glad when she is" },
}

local function newest(folder: string): number
	local last = 0
	for _, name in fs.readDir(folder) do
		local path = folder .. "/" .. name
		last = math.max(
			last,
			if fs.isDir(path) then newest(path) else fs.metadata(path).modifiedAt.unixTimestamp
		)
	end
	return last
end

local code = math.max(newest(HERE .. "src/client"), newest(HERE .. "src/server"))
local items = {}
for _, scene in SCENES do
	local name = "hero_studio-studio_" .. scene[1]
	local from = `build/shots/{name}/{name}-strip.png`
	assert(fs.isFile(from), "not drawn yet: studio_" .. scene[1])
	assert(fs.metadata(from).modifiedAt.unixTimestamp >= code, "older than the code: studio_" .. scene[1])
	fs.writeFile(`{HERE}preview/{scene[1]}.png`, fs.readFile(from))
	table.insert(items, { file = scene[1] .. ".png", kind = "image", caption = scene[2] })
end
fs.writeFile(
	HERE .. "preview/preview.json",
	serde.encode("json", {
		title = "Hero studio",
		summary = "Where one makes, collects and shows a hero of one's own, on a phone of 568x320.",
		items = items,
	}, true)
)
