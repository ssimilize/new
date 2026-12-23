--[[
	Eggs: nests, odds, the promise, weather and the book. What each payload means: README.md beside this
	folder; who talks to whom in which order: design/CORE_LOOP.md. The nest itself is picked with
	Flight.Pick, because it is a step of the running flight.
]]
return function(T, _Content)
	return {
		Actions = {
			-- The shell on the pad was cracked and seen -> nothing; she moved in when the flight landed
			Open = { args = T.none, rate = 2 },
		},
		Topics = {
			"Drawn", -- Shell { line, rarity, new, twins, family, up, coat, newCoat, size, nest, prints, called, gift }
		},
		Cues = {
			"Wobbling", -- shell: an egg lies on the pad or in the nest at home
			"Cracked", -- taps, 1 to 3
			"Hatched", -- shell: she is out; the show is over when HatchOver comes
			"HatchOver", -- shell
			"WeatherChanged", -- { place = coat id }
		},
		State = { profile = true },
	}
end
