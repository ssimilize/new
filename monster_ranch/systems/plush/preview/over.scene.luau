-- The game is over: she sits up with the quilt in her paws, and everybody sledges down to Toon.
-- python tools/shot.py plush/over --size 568x320 --scale 1 --strip 2
-- Asked for by itself it shows hide and seek and the hands as well (all.scene): a place in the queue takes an hour and a half, a scene a minute.
return function(s, one: boolean?)
	if not one then
		return (require("./all.scene") :: any)(s, "over")
	end
	local w = require("../../../labs/plush/Setup")(s)
	local C = w.Config
	local SLOPE = C.SLOPE
	local Wonders = w.h:System("Plush")._Wonders -- the server's
	local clock = w.h.adapters.Clock
	w.size(1)
	w.put(200, 0)
	w.walk(0, 0, 0.3)
	Wonders.Force("plush", clock.Unix() - C.SEEK.rounds.week[1] - 1)
	w.walk(0, 0, SLOPE.rises * 0.5)
	w.look({ 250, 150, 330 }, { -330, 110, 0 }, 60)
	s:Shot("she sits up")
	w.walk(0, 0, SLOPE.rises * 0.5 + 0.5)
	w.look({ 620, 210, 420 }, { 60, 60, 0 }, 66)
	s:Shot("one slope down to Toon")
	-- On it, as a player sees it: up to her, round in her lap, and down.
	local function run()
		return w.h:Client(w.player).global.Plush.sledges["u" .. w.player.UserId]
	end
	for _ = 1, 40 do
		w.walk(0, 0, 0.1)
		if run() then
			break
		end
	end
	assert(run(), "nobody is pulled up")
	local Slope = require(s.game:GetService("ReplicatedStorage").Systems.Plush.Slope)
	local pulled = Slope.long(run())
	w.walk(0, 0, pulled * 0.7)
	s:Shot("up to her")
	local began = run().began
	local crest = began + pulled + SLOPE.sits + Slope.crest(1, 2)
	w.walk(0, 0, crest - 0.2 - clock.Unix())
	w.Client:Tap()
	w.walk(0, 0, 0.9)
	s:Shot("a seam throws her")
	w.walk(0, 0, 3)
	s:Shot("down")
	w.walk(0, 0, 12)
	w.view(-1, 0, 8)
	s:Shot("in the meadow of Toon")
	Wonders.Force(nil)
end
