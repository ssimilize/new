-- A test system (core/tests): a counter with everything a contract can declare.
return function(T, _Content)
	return {
		Actions = {
			Add = { args = T.struct({ amount = T.integer(1, 10) }), rate = 5 },
			Refuse = { args = T.none, rate = 5 },
			Crash = { args = T.none, rate = 5 },
		},
		Events = { "Added", "Moved" },
		Topics = { "Added" },
		Cues = { "Added" },
		State = { profile = true, session = true },
	}
end
