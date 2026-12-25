--[[
	Plays: short rounds on a lawn, with equal lights for everybody (design/wild/MORE.md 2). Who steps in is in, who walks away is out:
	nothing is asked, so there is no action.
]]
return function(_T, _Content)
	return {
		Actions = {},
		Events = {
			"Go", -- { land, { n, x, z, vx, vz, act } ... in one flat list, more = what the game adds (the ball) }: where the folk on that lawn run; five times a second
			"Paid", -- { land, game, stars, best = boolean, ribbon = boolean }: it is over, for you
		},
		Topics = {
			"Began", -- player, { land, game }: she is in
			"Done", -- player, { land, game, place = 1 is the best, of = how many, paid = boolean }: she has stayed to the end
		},
		-- profile: paid = { [land] = game day }, ribbons = { [game] = n }
		-- global: lawns = { [land] = row }, ribbons = { [u<id>] = { game, till } }; the rows: server/Lawn.luau
		State = { profile = true, global = true },
	}
end
