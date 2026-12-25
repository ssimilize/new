--!strict
-- Suction Night: the numbers around a night. Those of the play itself are in Rules.
return {
	REACH = 12, -- studs from the bell to ring it
	IN = 64, -- so near to the middle of a ranch one is in its night
	OUT = 84, -- and so far away one has left it; between the two one stays what one is
	PUT = 72, -- the same for a guest: whoever is walked out stands 80 studs away, before the gate, and is out of the night as well
	GONE = 3, -- seconds out there until the light goes with her
	SEES = 280, -- studs: so far one hears of everything
	BUMP = 14, -- studs to somebody one rides into
	CAP = 9, -- studs beside the bell: where the sleeper with the cap of the first night lies
	TABLE = 14, -- seconds until the first wave: the quilt, the light, move it as you like
	DAWN = 12, -- seconds of morning
	STEP = 0.1, -- seconds between two steps of the play
	CROWD = 0.2, -- and between two pictures of who is where
	AHEAD = 5, -- nights further on, with the great bell
	OPEN = 8, -- nights on one server at most
	STUFFS = 6, -- of the land it lies in, for a night won for the first time; for a guest once a game day
	-- At somebody else's bell (NUMBERS.md 21.8)
	CALLED = 3, -- so many nights she must have won at home
	STRANGERS = 42, -- from this day of her own on also where no friend lives
	ASK = 20, -- seconds the owner has to answer
	QUIET = 600, -- and so long the same one may not ask again after a no, or after nothing
	NOES = 3, -- after so many no to the same one the bell is quiet from her for this day
	HOMES = 200, -- so many homes are remembered
	WALL = 12, -- pictures of the last nights with somebody else
	PARCEL = 2, -- stuffs in a parcel, while waves still pay
}
