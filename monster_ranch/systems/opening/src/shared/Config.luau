--!strict
--[[
	Opening, the numbers. Seconds are counted from the first picture; what the seesaw and the flight do in between is
	their own clock (design/fathom/verbs.json, minute one).
]]

return {
	-- The throw: right to the floor of the Moon. The rings carry the player through it.
	BASE = 400000, -- metres
	PAY = 240, -- stars, whatever was caught: they turn a newborn into 40 kg
	LINE = "staticat", -- Big Mama's own kitten is in the egg
	SIZE = 1,
	BODY = "bigmama",
	FALL = 1.4, -- seconds she is in the air
	SECONDS = { climb = 22, top = 2, dive = 8 },
	SCRIPT = "opening",
	QUIET = 1.4, -- seconds the one egg waits at the Moon: the player is shown who flies there (client/Shot)

	-- The first picture
	WAIT = 2.5, -- seconds a player who comes back waits behind the cover for the last pieces of the ranch, at most
	BODILY = 6, -- seconds behind the cover for her body to come; then she shows herself as she is
	LID = 0.9, -- seconds nothing but a sleeping face: the ranch behind it is still being built
	TILT = 3.2, -- seconds until the camera has gone back behind the player
	READY = 2.6, -- from here on the button is there
	SLEEPY = 9, -- so long nobody touched anything: she wakes by herself

	-- The ghost thumb, and help for hands that do nothing
	GHOST = 1.5, -- seconds without a finger: it shows how
	HELP = 8, -- seconds the thumb has shown it and nobody did it: it does it itself
	LATE = 18, -- seconds in one step with fingers everywhere but there: it does it itself as well
	ENOUGH = 60, -- stars that may be left in the jar when the thumb goes up: she has eaten, the jump is there
	BORN = 4.6, -- until she stands on her feet and has seen the player
	WHO = 45, -- seconds nobody answers "Who are you?": the hero that stands there is a good one, and home it goes
	POUR = 4, -- seconds it holds the food
	-- Where the kitten lives until her own flight, on the plot: 13 studs before the landing flower. From there the camera of her
	-- meal looks over the petals, nothing stands between, and Big Mama is behind her.
	BESIDE = Vector3.new(25, 0, 1),

	-- The steps after it
	GLANCE = 5, -- seconds the camera stays on a pet that shows something, if nobody walks
	SIT = 9, -- seconds the second pet asks for the seat; then she takes it
	TEEN_NEAR = 0.8, -- share of the kilograms to the next form: she shivers
	SHIVER = 3.2, -- seconds between two shivers
	RAIN = 20, -- seconds of jelly drops over the ranch after the first time in the Lagoon
}
