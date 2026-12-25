--!strict
--[[
	Release: which systems are switched off in this build. Both boot scripts start every folder under
	systems/ except the names listed in Off (the system's Name in PascalCase), so an unfinished system
	can be merged without players seeing it.

	Two games live in this tree until the new one replaces the old: Set = "sky" (jump through nine worlds) or "wild"
	(the open world, design/wild). Off holds the systems of the other one. A folder in neither list runs in both.

		Release.choose("wild")      fills Off again, in place (specs; the game itself only reads Set)
]]

local Set = "wild" -- "sky" plays the old game; after a change: lune run scripts/project

local CLOSED = {
	"Shop", -- Robux: the owner decides when, and makes the products first (content/Shop.luau)
}

local ONLY: { [string]: { string } } = {
	-- The old game, and what still needs its Pets or Worlds. A system that is moved over leaves this list.
	sky = {
		"Band",
		"Decor",
		"Eggs",
		"Flight",
		"Milestones",
		"Opening",
		"Pets",
		"Postcards",
		"Ranch",
		"Rides",
		"Season",
		"Seesaw",
		"Shop",
		"Starbirth",
		"Together",
		"Toys",
		-- The tower of worlds in the sky and what stands in it. Their recipes (src/shared) are used by both games.
		"WorldAcademy",
		"WorldCastle",
		"WorldClay",
		"WorldComic",
		"WorldDeep",
		"WorldFilm",
		"WorldFluff",
		"WorldFoil",
		"WorldHalls",
		"WorldJelly",
		"WorldKaiju",
		"WorldMeadow",
		"WorldMecha",
		"WorldMoon",
		"WorldNeon",
		"WorldPainted",
		"WorldPirate",
		"WorldPixel",
		"WorldPlush",
		"WorldShrine",
		"WorldSugar",
		"WorldTemple",
		"WorldToon",
		"WorldToys",
		"Worlds",
	},
	-- The open world: every system that depends on one of these belongs here, too (core/tests/WildBoot.spec).
	wild = {
		"Bag",
		"Big",
		"Caps",
		"Care",
		"Chain",
		"Chords",
		"Clouds",
		"Crumbs",
		"Dew",
		"Dreams",
		"Dusk",
		"Folk",
		"Friends",
		"Hills",
		"Hold",
		"Home",
		"Hud",
		"Jelly",
		"Kites",
		"Land",
		"Leap",
		"Mount",
		"Nests",
		"Night",
		"Odd",
		"Plays",
		"Plush",
		"Powers",
		"Pulse",
		"Raft",
		"Ring",
		"Story",
		"Stowaway",
		"Tasks",
		"Toon",
		"Train",
		"Village",
		"Walk",
		"Warm",
		"Wild",
		"Work",
	},
}

local Off: { [string]: boolean } = {}
-- Title: the game's name wherever it is printed (the photo studio's covers and cards). It may still change.
local Release = { Set = Set, Only = ONLY, Off = Off, Title = "Monster Ranch" }

function Release.choose(set: string)
	assert(ONLY[set], "no such set: " .. set)
	Release.Set = set
	table.clear(Off)
	for _, name in CLOSED do
		Off[name] = true
	end
	for other, names in ONLY do
		if other ~= set then
			for _, name in names do
				Off[name] = true
			end
		end
	end
end

Release.choose(Set)

return Release
