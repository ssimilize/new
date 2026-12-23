--!strict
-- Together, the numbers. Seconds unless it says something else.

return {
	-- A guest on somebody's ramp
	HELP_SHARE = 0.25, -- of the stars that were caught, in the value of the helper's own best world
	HELP_LASTS = 180, -- so long a pet waits beside a ramp
	HELP_LEFT = 40, -- stars counted for a helper who leaves before the flight is down
	HELP_QUEUE = 7, -- everybody else on the server
	HELP_AGAIN = 60, -- a guest that was sent home may ask the same ranch again after this
	HELP_PLACE = 2, -- the owner has seen the second world

	-- The Great Launch: at :00, :15, :30 and :45 by the server's clock
	GREAT_EVERY = 900,
	GREAT_JOIN = 20, -- the pad is open so long before it
	GREAT_PLACE = 2,
	GREAT_UP = 0.5, -- worlds above one's own best
	GREAT_STARS = 2, -- times
	GREAT_CLIMB = 20, -- the same for all, so they are side by side
	GREAT_WAIT = 12, -- after the last landing on the plank: who has not tapped stays here
	GREAT_LONGEST = 150,
	RING_NEAR = 0.5, -- two pass a ring together
	RING_SHARE = 0.02, -- more stars for both
	RINGS = 25, -- at most so many count

	-- The weekly course: from Saturday, 15:00 UTC
	WEEK = 604800,
	WEEK_FROM = 226800, -- Saturday 3 January 1970, 15:00 UTC
	WEEK_PLACE = 4,
	WEEK_CLIMB = 24,
	WEEK_TOP = 1.2,
	WEEK_DIVE = 5,
	WEEK_LOW = 2.3, -- between these heights (z): nothing above the fourth world is given away
	WEEK_HIGH = 3.8,
	MEDALS = { 0.6, 0.75, 0.9 }, -- share of its stars: bronze, silver, gold
	WAY_STEP = 0.5, -- between two places of a ghost
	FRIENDS = 5, -- ghosts, and names in the sky
	FRIEND_CARDS = 24, -- so many friends are looked up when somebody comes

	-- Visits
	STICKERS = { "star", "heart", "paw", "crown", "moon", "cloud", "leaf", "egg" },
	STICKERS_KEPT = 24,
	STICKERS_SHOWN = 12,
	HEARTS_A_DAY = 8, -- a ranch gets at most so many from visitors
	ALONG_LASTS = 180,

	-- For those who wait on the plaza
	TOWER_PAD = 7, -- studs
	TOWER_MOST = 10, -- pets; then everybody cheers and they climb down
	TOWER_HOLD = 0.8, -- of half the width: so far out the middle of all above may be
	TOWER_IDLE = 90,
	TOWER_KIND = 60, -- who knocked it over gets help so long
	TOWER_FELL = 3,
	TOWER_FULL = 7,
	TAG_LASTS = 50,
	TAG_AGAIN = 7, -- between two rounds
	TAG_REST = 0.8, -- before the bubble can be given on
	TAG_BACK = 2.5, -- to the one it came from
	TAG_FLOATS = 14, -- a bubble nobody gives on goes by itself
	TAG_TOUCH = 5.5, -- studs
	TAG_FAR = 120, -- from the plaza: who walks so far has stopped playing
	CUSHIONS = 7,

	FIVE_WITHIN = 5, -- both hold up a hand
	WALL = 8, -- rows of the week's best chains
	WALL_EVERY = 120,
	CARD_EVERY = 90, -- a changed card is saved so often at most
}
