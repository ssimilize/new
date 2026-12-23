-- For scenes and specs only: gives a player who has just joined small runners and giants to ride. See Cast.fill.
local LINES = { "budling", "pebblet", "cometkit", "silklet", "mochibun", "aurowl", "gravitoad" }
local WEIGHTS = {
	{ 26, 60, 140, 420, 90, 3400, 26000 },
	{ 40, 9000, 200 },
	{ 30, 2200 },
}

local Cast = { LINES = LINES }

Cast.SYSTEMS = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together", "rides" }
Cast.CLIENTS = { "pets", "flight", "ranch", "together", "rides" }

function Cast.fill(h: any, player: any, index: number, Laws: any)
	for place, kg in WEIGHTS[(index - 1) % #WEIGHTS + 1] do
		h:System("Pets"):Welcome(player, LINES[place])
		h:Section(player, "Pets").pets[LINES[place]].eaten = Laws.eatenFor(kg)
	end
	h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
end

return Cast
