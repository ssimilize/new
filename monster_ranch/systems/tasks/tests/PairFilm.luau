-- The film of a place for two bodies: she sets a friend down, rides into the other print, and small and large change places.
return function(task: string, at: { number })
	return function(s: any)
		local Film = require("./Film")
		local f = Film.new(s, { task = task, at = at, size = 1, lights = 4 })
		local r, Friends = f.real, f.real.h:System("Friends")
		s:Step(1.5)
		s:Shot("from the saddle")
		f:Look({ 14, 26, 58 }, { 4, 4, 0 }, 55)
		s:Step(0.3)
		s:Shot("nobody yet")
		if #Friends:Team(s.player) < 2 then
			r:Run(function()
				Friends:Join(s.player, { line = "mossbun", stuff = "toon", start = 3 })
			end)
			s:Step(1)
		end
		local pal, shown
		for _ = 1, 40 do
			if f:View().done then
				break
			end
			local hint = r.Tasks:Hint(s.player, task)
			if hint.set then
				r:Go(hint.x, hint.z)
				s:Step(0.4)
				pal = Friends:Team(s.player)[2]
				r.h:Invoke(s.player, "Friends.Set", { id = pal })
				r.Big:SetSize(s.player, Friends:Key(s.player, pal), hint.size)
			else
				r:Go(hint.x, hint.z)
				if hint.key then
					r.Big:SetSize(s.player, hint.key, hint.to)
				end
				r.Big:SetSize(s.player, r.Mount:Lead(s.player), hint.size)
			end
			local n = f:Now().n
			s:Step(0.6)
			if f:Now().at and shown ~= n then
				shown = n
				s:Shot("step " .. n)
			end
		end
		s:Step(1.2)
		s:Shot("done")
	end
end
