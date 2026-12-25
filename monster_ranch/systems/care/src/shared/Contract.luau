--[[
	Care: one sleeping giant in each open land needs a bath, a thorn out of its paw, or breakfast; another one every game day (design/wild/MORE.md 3).
	Nobody sends anything: where somebody is and how large the server knows.
]]
return function(_T, _Content)
	return {
		Events = {
			"Fact", -- { land, what, user?, x?, z?, n? }: what a step of shared/<Kind> says has happened, for the eyes and ears of who is there
			"Thanks", -- { land, kind, stars, treats, thing = recipe | nil }: for each who has helped
		},
		Topics = {
			"Began", -- nil, { land, key, kind }: the first one has laid a hand on it
			"Done", -- player, { land, key, kind }: once for everybody who has helped
		},
		State = { global = true, profile = true },
	}
end
