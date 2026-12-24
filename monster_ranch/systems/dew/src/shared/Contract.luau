--[[
	Dew: the first go of every kind of thing each real day warms the egg on the back. Nothing is asked and nothing is
	sent but the save.
]]
return function()
	return {
		-- { day, kinds = { [kind] = true } }: what is dry already on that day (content/Calendar)
		State = { profile = true },
		Topics = { "Shaken" }, -- (player, { kind })
	}
end
