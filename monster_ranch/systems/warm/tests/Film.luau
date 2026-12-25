--[[
	Film: the real game with the small cold kitten on the square.
		local w = require("../tests/Film")(s, { land?, hour?, warm?, lights?, others? })
		w.c, w.h, w.p, w.Mount, w.Big, w.Warm     w.see() -> see     w.Go(dx, dz)  studs beside her, before her nose +z, looking at her
		w.Live(seconds)     w.Fast(seconds)  nobody looks     w.Until(phase)     w.Look(from, to, fov)     w.Shot(label)     w.Eye(label)  as the player sees it
]]
return function(s, options)
	local o = options or {}
	local server = {
		"big",
		"land",
		"friends",
		"mount",
		"bag",
		"wild",
		"hold",
		"story",
		"home",
		"nests",
		"hills",
		"warm",
	}
	local client = { "big", "land", "friends", "mount", "bag", "hud", "folk", "clouds", "warm" }
	table.insert(server, "clouds")
	local w = {}
	local land = o.land or "toon"
	local others = {}
	local c, h, p = s:Play({ systems = server, clients = client }, function(_, h, p)
		local Big = h:System("Big")
		h:System("Friends")
			:Join(p, { line = o.line or "budling", stuff = "ink", way = "giveBack", start = 1 })
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			if Big:Pool(p) < (o.lights or 3) then
				Big:Grant(p, why)
			end
		end
		h:Advance(200) -- the story has told its first minute
		h:Advance((((o.hour or 14) - h:System("Land"):Hour()) % 24) * 60)
		h:System("Warm"):Come(land, o.warm or 0)
		for i = 1, o.others or 0 do
			local q = h:Join()
			h:System("Friends"):Join(q, {
				line = ({ "staticat", "cindlet", "budling" })[i % 3 + 1],
				stuff = "ink",
				way = "giveBack",
				start = 1,
			})
			others[i] = q
		end
		h:Advance(1)
	end)
	w.c, w.h, w.p = c, h, p
	w.Mount, w.Big, w.Warm = h:System("Mount"), h:System("Big"), h:System("Warm")
	w.Land = c.kernel:Get("Land")
	w.Client = c.kernel:Get("Warm")
	local Kit = s.Core.World.Kit
	function w.see()
		return w.Warm:Now()
	end
	function w.at()
		local see = w.see()
		return CFrame.new(see.x, w.Land:Height(see.x, see.z), see.z) * CFrame.Angles(0, see.r + math.pi, 0)
	end
	function w.Put(who, dx, dz)
		local at = w.at() * Vector3.new(dx, 0, dz)
		local see = w.see()
		w.Mount:Put(
			who,
			at.X,
			w.Land:Height(at.X, at.Z),
			at.Z,
			"scene",
			math.atan2(at.X - see.x, at.Z - see.z)
		)
	end
	function w.Go(dx, dz)
		w.Put(p, dx, dz)
	end
	function w.Live(seconds)
		s:Step(seconds)
	end
	function w.Fast(seconds)
		s:Step(seconds, 0.1)
	end
	local laid = false
	function w.Until(phase)
		for _ = 1, 4000 do
			if not laid and w.see() and w.see().phase == "call" then -- all lay a hand on her: else nobody goes up
				laid = true
				h:Advance(1)
				h:Invoke(p, "Warm.Glow", {})
				for _, q in others do
					h:Invoke(q, "Warm.Glow", {})
				end
			end
			local see, soon = w.see(), h.kernel.Clock.Unix() + 3
			if see and see.phase == "soon" and see.call and see.call > soon then
				see.call = soon -- a film does not wait until the giants have gone to sleep
			end
			if w.see() and w.see().phase == phase then
				return true
			end
			s:Step(0.1, 0.1)
		end
		return false
	end
	function w.Look(from, to, fov)
		local at = w.at()
		s:Camera(CFrame.lookAt(at * from, at * to), fov or 60)
	end
	function w.Shot(label, from, to, fov)
		w.Look(from, to, fov)
		s:Shot(label)
	end
	function w.Eye(label)
		s:Shot(label)
	end
	for i, q in others do
		local a = i * 0.9 - 1.5
		w.Put(q, math.sin(a) * 17, math.cos(a) * 17)
	end
	w.Go(3, 15)
	s:Step(1)
	Kit:Ready(Kit:Names("warm"), 60)
	s:Step(1)
	return w
end
