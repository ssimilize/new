-- Toys: numbers of the corner and of the games.
return {
	START = "toon_ball", -- everybody has this one
	-- The first hat of a world comes when its page is full.
	PAGE = {
		toon = "toon_party",
		jelly = "jelly_duck",
		clay = "clay_pot",
		plush = "plush_bunny",
		foil = "foil_wizard",
		painted = "painted_nest",
		film = "film_top",
		fluff = "fluff_bobble",
		moon = "moon_antenna",
	},
	REACH = 60, -- studs a throw goes at most
	FIELD = 57, -- things stay inside this much of the middle of the plot
	RUN = 34, -- studs a second of a pet that wants the ball
	PETS = 3, -- so many run at a time
	GIANTS = 0.34, -- how often one of them joins in
}
