-- Everything of the ring one has to look at again after a change, in one run: one wait in the queue instead of four.
--   python tools/line.py ring + shot ring/evening --size 568x320 --scale 1 --strip 6
return function(s)
	local shot = s.Shot
	for _, name in { "first", "three", "clashes", "../../hold/preview/first" } do
		local short = string.match(name, "%w+$") or name
		if string.find(name, "hold") then
			short = "hold"
		end
		s.Shot = function(self, what, ...)
			return shot(self, short .. "_" .. (what or ""), ...)
		end
		require("./" .. name .. ".scene")(s)
	end
	s.Shot = shot
end
