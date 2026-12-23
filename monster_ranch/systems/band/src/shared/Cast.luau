-- For scenes and specs only. Cast.server(TestKernel, h?) fills a server with players and pets for the band: see Cast.fill.
local LINES = {
	{ "budling", "pebblet", "aurowl", "gravitoad", "silklet", "tinselkit", "mochibun", "brassling" },
	{ "cometkit", "yetikit" },
	{ "bubblin" },
}
local WEIGHTS = { 900, 5200, 60, 21000, 300, 24, 2400, 110 }

local Cast = {}

Cast.SYSTEMS = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together", "band" }

-- Pets for a player who has just joined: the first has eight, the others fewer.
function Cast.fill(h: any, player: any, index: number, Laws: any)
	for place, line in LINES[index] do
		h:System("Pets"):Welcome(player, line)
		h:Section(player, "Pets").pets[line].eaten = Laws.eatenFor(WEIGHTS[(place + index * 3) % 8 + 1])
	end
	h:Section(player, "Worlds").open = 5
	h:Section(player, "Worlds").best = 900
	for _, path in { { "Pets", "pets" }, { "Worlds", "open" }, { "Worlds", "best" } } do
		h.kernel.State:Dirty(player, { "profile", path[1], path[2] })
	end
end

Cast.LINES = LINES

return Cast
