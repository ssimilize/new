-- Carried off: on the feet of the mother, the leap, the nest on the bear's head, and what the little one wants.
-- python tools/shot.py plush/mother --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local M = w.Config.MOTHER
	w.size(0)
	w.put(M.road[1][1], M.road[1][2])
	w.walk(0, 0, 0.5)
	w.h:System("Plush")._mother:Take({ [w.player] = 1 })
	w.walk(0, 0, 6)
	s:Shot("on her feet")
	w.walk(0, 0, M.walk - 6 + M.leap / 2)
	s:Shot("the leap")
	w.walk(0, 0, M.leap / 2 + 1.5)
	w.view(0, -1, -12)
	s:Shot("it wants to eat")
	w.beside(5, 9, 5, 60) -- near: what the little one shows over its head
	s:Shot("its wish, near")
	w.c:Request("Plush.Tend")
	w.walk(0, 0, 0.8)
	s:Shot("it wants to be washed")
	w.walk(0, 0, 2.5)
	w.view(0, -1, -12)
	s:Shot("it wants somebody big")
	w.view(1, 0.8) -- the game's own eye in the open air before his face, or he is glass for it
	local up = M.nest.up
	w.look({ 300, up * 0.7, 180 }, { M.nest.x, up * 0.8, M.nest.z }, 60)
	s:Shot("from below")
end
