-- Everything of the ring one has to look at again after a change, in one run: one wait in the queue instead of four.
--   python tools/line.py ring + shot ring/evening --size 568x320 --scale 1 --strip 6
return function(s)
	local scenes = {
		{ "pairs", require("./sixteen.scene") },
		{ "first", require("./first.scene") },
		{ "three", require("./three.scene") },
		{ "hold", require("../../hold/preview/first.scene") },
	}
	local shot = s.Shot
	for _, scene in scenes do
		s.Shot = function(self, what, ...)
			return shot(self, scene[1] .. "_" .. (what or ""), ...)
		end
		scene[2](s)
	end
	s.Shot = shot
end
