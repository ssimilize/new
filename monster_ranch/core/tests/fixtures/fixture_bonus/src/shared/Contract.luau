-- A test system (core/tests): changes the counter through a provider and listens to it.
return function(_T, _Content)
	return {
		State = { session = true, global = true },
	}
end
