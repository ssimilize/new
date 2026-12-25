-- Machine doctor: asleep, a kitten in the hoop, a house on both plates, the trick, the cough, and how it goes on.
-- python tools/shot.py tasks/machine --strip 4 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "still_machine", at = { 6, 46 }, size = 1, lights = 4 })
	local r, Friends, Bus = f.real, f.real.h:System("Friends"), f.real.h.kernel.Bus
	s:Step(1.5)
	s:Shot("from the saddle: it sleeps")
	f:Look({ 16, 26, 56 }, { 0, 8, -4 }, 55)
	s:Step(0.4)
	s:Shot("two plates and a small hoop")
	if #Friends:Team(s.player) < 2 then
		r:Run(function()
			Friends:Join(s.player, { line = "mossbun", stuff = "toon", start = 3 })
		end)
		s:Step(1)
	end
	local seen = {}
	local function shot(id: string, caption: string)
		if not seen[id] then
			seen[id] = true
			s:Shot(caption)
		end
	end
	for _ = 1, 50 do
		if f:View().done then
			break
		end
		local hint = r.Tasks:Hint(s.player, "still_machine")
		if hint.cast then
			shot("ready", "all three right: sparks, it waits for a trick")
			Bus:Publish(
				"Powers.Cast",
				s.player,
				{ tx = f.place.x, tz = f.place.z, power = "comet", reach = 20, shape = "one" }
			)
			s:Step(0.55)
			shot("awake", "it jumps, the cobweb flies")
			s:Step(1.2)
			shot("cough", "it coughs: now the other way round")
		else
			r:Go(hint.x, hint.z)
			if hint.set then
				r.Big:SetSize(s.player, r.Mount:Lead(s.player), 0)
				s:Step(0.4)
				local pal = Friends:Team(s.player)[2]
				r.h:Invoke(s.player, "Friends.Set", { id = pal })
				s:Step(0.6)
				shot("hoop", "a kitten runs in the hoop")
			else
				r.Big:SetSize(s.player, r.Mount:Lead(s.player), hint.size)
				s:Step(0.7)
			end
		end
	end
	s:Step(1)
	s:Shot("it goes")
	r.Big:SetSize(s.player, r.Mount:Lead(s.player), 1)
	r:Go(f.place.x + 40, f.place.z + 40)
	s:Step(3)
	s:Shot("all day long")
end
