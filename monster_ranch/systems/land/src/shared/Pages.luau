--[[
	Pages: what the design pages say about the ground of each land: { ground, roads, spots, herds } as text, from content/lands/<land>, which
	tools/pages.py writes. Here is only what the program must know besides.

	  wide = { [road] = studs, all = studs }   how wide a way is; 0 = a rail, nothing is laid on the ground
	A land whose page is not written yet is rolling country with its four seams.
]]
local Content = game:GetService("ReplicatedStorage").Content
local Lands = require(Content.Lands)

local WIDE: { [string]: { [string]: number } } = {
	toon = { all = 14, inner = 9, shore = 9, back = 10 },
	jelly = { all = 18, southwest = 11, southeast = 11 },
	clay = { all = 20, high = 12, spiral = 30, press = 12, hands = 14, spindle = 14 },
	plush = { all = 16 },
	foil = { all = 18 },
	painted = { all = 18, year = 13 },
	film = { all = 18, rail = 0 },
	fluff = { all = 14 },
	moon = { all = 16 },
}

-- Free places for games and tasks that the pages do not name (found with tools/flat, measured from bank to bank).
local MORE: { [string]: string } = {
	toon = [[
square street_east -210 -310 21; square street_west -424 -318 20; square cups -200 215 40
door brook_door 40 -490 23; door sun_door 210 -280 23; door west_door -400 50 23; door wave_door 460 50 23; door dent_door 230 390 23
clear c1 -190 480 30; clear c2 -20 -290 30; clear c3 70 430 30; clear c4 490 -40 30; clear c5 110 260 30; clear c6 -90 -420 30
clear c7 -450 -210 30; clear c8 -490 -40 30; clear c9 -140 160 30; clear c10 410 70 30; clear c11 340 -200 30; clear c12 310 220 30
clear c13 -400 160 30; clear c14 -360 0 30; clear c15 -470 470 30
gap west_brook -318 30 19 0; gap south_brook -36 430 19 0; gap toe_a 32 104 52 0; gap toe_b -88 72 52 45; gap heel 0 -10 120 90
]],
}

-- Where a quilt lies flat, besides the places its page names: x z r (design/wild/lands/TAKEN.md), and a strip along x: from, to, half.
local CALM: { [string]: any } = {
	plush = {
		rounds = {
			{ -200, -500, 76 },
			{ 325, 193, 36 },
			{ -276, -245, 36 },
			{ 407, -458, 36 },
			{ -30, -205, 16 },
			{ -70, 0, 62 },
			{ -440, -320, 52 },
			{ 300, 80, 16 },
			{ -400, 440, 22 },
			{ 200, 60, 24 },
		},
		strip = { -420, 744, 46 },
	},
}

local PLAIN = {
	ground = [[
base 22
mound -300 -260 220 34; mound 320 240 240 40; mound -260 330 200 26; mound 330 -330 200 30
table 0 0 120 -9 60
ridge -650,-650 650,-650 44 20 60; ridge -650,650 650,650 44 20 60; ridge -650,-650 -650,650 44 20 60; ridge 650,-650 650,650 44 20 60
]],
	roads = [[
ring ring 0 0 230
north 0,-650 0,-230
south 0,230 0,650
west -650,0 -230,0
east 230,0 650,0
]],
	spots = "",
	herds = "",
}

local Pages: { [string]: any } = {}
for _, land in Lands.List do
	local folder = Content:FindFirstChild("lands")
	local own = folder and folder:FindFirstChild(land.id)
	local page = table.clone(if own then require(own) :: any else PLAIN)
	page.wide, page.plain, page.more, page.calm = WIDE[land.id], own == nil, MORE[land.id], CALM[land.id]
	-- Beds for ranches that walk are in content/Lands, all of them; those the page does not level are levelled here.
	local level, beds = {}, {}
	for _, bed in Lands.BEDS do
		if bed.land == land.id then
			local x, z = bed.x - land.x, bed.z - land.z
			if bed.y then
				table.insert(level, string.format("square %d %d %d %g 14", x, z, Lands.BED / 2 + 6, bed.y))
			end
			table.insert(beds, string.format("bed %s %d %d", bed.id, x, z))
		end
	end
	page.ground ..= "\n" .. table.concat(level, "\n")
	page.more = (page.more or "") .. "\n" .. table.concat(beds, "\n")
	Pages[land.id] = page
end

return Pages
