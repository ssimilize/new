--!strict
--[[
	Warm: all numbers of the small cold kitten (design/wild/MORE.md 6).
]]
local Content = game:GetService("ReplicatedStorage").Content
local Lands, Wonders = require(Content.Lands), require(Content.Wonders)

return {
	EVERY = 2 * Wonders.HOUR, -- every sixth gong (114 minutes), on the clock of all servers: whoever always plays at the same time meets her, too
	LONG = 3600, -- so long she sits there

	-- Glows. Each of them is worth 1 / wanted of her warmth, counted when it is given: whoever joins or leaves never makes her colder.
	EACH = 12, -- for every player who is there
	LEAST = 40,
	MOST = 240,
	REST = 180, -- seconds until the same hand may again
	BACK = 90, -- seconds until the light is home again
	-- Lights that come flying out of the windows of the land: so much of her warmth in an hour, as long as somebody has given one in the
	-- last FOLLOW seconds. Whoever begins is followed; nobody does it for you.
	FOLK = 0.6,
	FOLLOW = 660,

	REACH = 40, -- studs from her, beside half the body: a hand on her
	CALL = 60, -- she has stood up and calls
	HANDS = 165, -- studs at the end of it: whoever has helped her and is so near goes up with her. So far she reaches herself when she is large
	RISE = 12,
	UP = 600,
	DOWN = 14, -- she yawns, gets small, and everybody is set down
	NAP = 90, -- afterwards she sleeps there, small and golden
	SLEEPY = 25, -- the hour is over and she was not warm: she curls up, and is gone
	TAIL = { 40, 50, 66, 92 }, -- studs a kitten, a horse, a house, a hill reaches for a star
	AGAIN = 45, -- seconds until a caught star swims there again
	WIDE = 620, -- studs from her: so far she sets somebody down
	STAR = Lands.DAY, -- so long her star stands over the land

	SMALL = 5.5, -- studs, from her paws to the tips of her ears
	TALL = 430, -- the clouds are at 130

	PAY = { glow = 43, glows = 6, trip = 433, star = 65, stars = 12 }, -- 130 a minute of play; in stars; glows and stars = so many of them a game day

	-- Where she sits: on the square, looking to where everybody comes from (r: her nose points to -z at 0), and with nothing but meadow behind her,
	-- because there she will sit when she is as large as the sky. A land that opens later gets a row here (labs/warm/map shows where room is).
	STANDS = {
		toon = { x = 0, z = -72, r = math.pi },
		plush = { x = -1330, z = -205, r = 0 },
		jelly = { x = 288, z = 1330, r = -math.pi / 2 },
	} :: { [string]: { x: number, z: number, r: number } },
}
