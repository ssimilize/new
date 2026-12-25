--!strict
--[[
	Odd, numbers. WAYS: with how many friends a way opens, after how many hours of play it comes in any case (design/wild/WAYS.md 5 and two hours
	more), and who comes: the first of the families she lacks (Friends:Wish).
]]
return {
	WAYS = {
		shadow = { friends = 37, hours = 14, lines = { "nullkit", "inklet", "eclipsette" } },
		extraLamp = { friends = 43, hours = 16, lines = { "lanternling", "brassling", "mochibun" } },
		extraPlayer = { friends = 46, hours = 17, lines = { "inklet", "aurowl", "dawnling" } },
		photo = { friends = 55, hours = 20, lines = { "boolet", "eclipsette", "wyrmlet" } },
		onYourBack = { friends = 58, hours = 21, lines = { "boolet", "silklet", "frostfly" } },
	} :: { [string]: { friends: number, hours: number, lines: { string } } },
	EGG = 0, -- size of whoever jumps into her hands: a kitten, whatever it was before

	-- 17 On your back
	BACK = {
		first = 45, -- seconds after she has come before anybody climbs on
		drop = 2, -- so many sizes at once, and it hangs in the air
		falls = 2.4, -- seconds: it hangs, falls, lies there laughing; then it is hers
		wet = -0.8, -- so low lies the ground where water is a mirror
		reach = { 14, 20, 34, 80 }, -- studs around her body in which water still shows her, by her size
		point = 45, -- studs, and half of both bodies: near enough to point at it
		thanks = 40, -- so many backs a day one is thanked for: a limit for the save, nobody meets it
		look = 420, -- studs around her in which the cap looks for water
	},

	-- 16 One player too many
	COPY = {
		delays = { 1.5, 2.6, 4.2, 7 }, -- seconds it is behind her, by how often it has caught up
		different = 3, -- so many sizes it has not done yet, all different: it is tangled
		waves = 0.5, -- seconds after the last one it waves
		near = 70, -- studs, and half of both bodies: it does what somebody there does
		from = { 48, 78 }, -- studs from her it stands at first
		leaves = 90, -- seconds without anybody near
		falls = 3.2, -- seconds: tangled, over, a cloud, there it sits and laughs
		size = 1,
	},

	-- 9 The shadow without an owner
	SHADOW = {
		hours = { 16.8, 20.8 }, -- o'clock: four minutes of the 24
		first = 5.6, -- from here on for whoever has its cap: the sun is as low in the morning
		holds = 3, -- seconds two shadows are one
		waits = 2.6, -- seconds somebody of the wrong size stands at its feet; then it shrugs
		slides = 10, -- studs
		steps = 3,
		lies = 4, -- after so many shrugs it stays where it is
		long = 1.7, -- its length, by the height of whoever would throw it
		reach = { 4.5, 6.5, 13 }, -- studs from its feet, by its size
		near = 110, -- studs: somebody is there for whom it lies
		stands = 3, -- seconds: it stands up, shakes itself, comes
	},

	-- 28 The stranger in your photo
	PHOTO = {
		third = 3, -- with this many pictures of one land it comes in any case
		place = 12, -- studs from where it was taken, and a third of her body
		friend = 16, -- the same for a friend who was set down
		hour = 2, -- o'clock more or less
		outlines = 2, -- so many wrong pictures, then the outlines stand in the grass
		around = 60, -- studs: who is in the picture
		stands = { 46, 26, 14 }, -- studs from her, by how much was right: 0, 1, more
		comes = 2.6,
		rate = 2, -- seconds between two pictures that count
	},

	-- 14 One lamp too many
	LAMP = {
		pieces = 20,
		same = 3, -- with fewer pieces than this its cap does not hang
		shake = 2, -- as large as this in the middle of the yard: the ground shakes
		middle = 26, -- studs
		clings = 7, -- seconds it holds on after a shake
		reach = 16, -- studs, and half of her body
		giggles = 3, -- after so many shakes one hears it
		comes = 2.6,
	},
}
