-- Pulse tells nobody in the game anything: no action, event, topic or replicated state. It only listens.
return function()
	return {
		Actions = {},
		Events = {},
		Topics = {},
		State = { profile = false, session = false, global = false },
	}
end
