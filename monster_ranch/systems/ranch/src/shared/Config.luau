-- Numbers of the Ranch. A wish is a row here: kind, the sentence in her bubble, and its rule in Rules.luau.
return {
	-- The pile
	GRAZE = 0.009, -- of a star's worth, each second, times the root of the points
	GRAZE_SECONDS = 8 * 3600, -- a night: then the pile rests until the next landing

	-- Big Mama
	MAMA = { body = "bigmama", fall = 1.4, eggs = 1 }, -- eggs = sizes above the own
	-- Once in the life of a ranch she wakes a second time on the same day: after so many own jumps that landed.
	-- A usual thumb is there after 28 to 32 minutes (scripts/play --minutes 34).
	MAMA_AGAIN = 42,

	-- Morning wind
	WIND = 6, -- landed flights of a day
	WIND_STARS = 2, -- times
	WIND_FOR = { jump = true, mama = true, great = true } :: { [string]: boolean },

	-- Wishes
	WISHES_FROM = 8, -- eggs
	WISHES_OPEN = 3,
	WISHES_PAID = 6, -- a day
	WISH_HEARTS = 1,
	RUN = 15,
	FEVERS = 2,
	GLOW = 7,
	ALONE = 0.9, -- of the best height
	PATS = 8,
	PAT_SECONDS = 60,

	-- What neighbours see
	VIEW_EVERY = 3, -- seconds

	Wishes = {
		{ kind = "fly", text = "I want to fly along!" },
		{ kind = "home", text = "Bring an egg from my nest!" },
		{ kind = "beat", text = "Tap a Full Beat with me!" },
		{ kind = "chain", text = "Catch 15 rings in a row with me!" },
		{ kind = "fevers", text = "Two Fevers in one flight!" },
		{ kind = "glow", text = "Dive through 7 glow rings with me!" },
		{ kind = "bullseye", text = "Land a Bullseye with me!" },
		{ kind = "duet", text = "Let me do a duet in the sky!" },
		{ kind = "pat", text = "Pet me, pet me!" },
		{ kind = "first", text = "Let me jump first!" },
		{ kind = "storm", text = "Fly me through a storm cloud!" },
		{ kind = "alone", text = "Just you and me, really high!" },
	},
}
