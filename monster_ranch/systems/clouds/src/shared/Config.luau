--!strict
-- All numbers of the clouds (design/wild/CLOUDS.md).
return {
	EACH = 3, -- over every open land
	HIGH = 130, -- the middle of one, over the zero of the land
	WIDE = 60,
	REACH = 70, -- from her head to its middle, flat
	SLACK = 24, -- so much further the server still believes her: she runs while her tap travels
	HEAD = 26, -- her head is so far in front of her feet
	ROLL = 220, -- studs a bat sends it, over FLIGHT seconds
	FLIGHT = 5,
	SPEED = 60, -- on the average, when it is sent to another one further away
	AIM = 0.88, -- cosine: whoever bats about there means that cloud
	SEES = 330, -- and it may be so far away
	TOUCH = 50, -- between two middles when they meet
	PUSH = 90, -- the one that was hit rolls on so far
	RIM = 70, -- it bounces so far inside the border of its land; more than the drift takes it (twice r)
	BAT = 1, -- seconds from one bat of a cloud to the next
	HOP = 24, -- each tap in the air throws it so much higher
	TAPS = 3,
	GRACE = 1, -- seconds after it has come to rest in which the next tap still counts on
	DRIFT = { r = 34, period = 96, bob = 4 },
	DRINK = 8, -- seconds until it is full
	DEEP = 3, -- water so deep counts
	NOSE = 200, -- studs: so far off it smells what it could drink, and looks there
	STILL = 7, -- studs a half second: she stands
	RAIN = 240,
	BOTH = 2, -- two hills on one: so many times as long
	REST = 240, -- after the rain, before the same land takes another
	STARS = 60, -- once a game day and land
	THANKS = { stars = 20, most = 10 },
	COMET = 2, -- lights the sky lends to everybody in the land
	WRING = 1.2,
	-- The cloud with two ears: a push sends it so far; at the third it lies down so high over a hilltop, which is looked for in a grid of
	-- so many studs, so far inside its land; whoever stands so near is under the shower.
	EARS = { push = 40, pushes = 3, high = 24, grid = 60, rim = 150, shower = 90 },
	FRONT = 8, -- seconds until it has run over the land
	TICK = 0.5,
}
