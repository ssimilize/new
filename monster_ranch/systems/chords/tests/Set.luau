--[[
	Set: the real game for a picture of a way. 
		local w = require("../tests/Set")(s, { lights?, hour?, friends?, server?, client?, keep? })
		w.c, w.h, w.p, w.Mount, w.Big, w.Chords     w.Go(x, z, turn?)     w.Size(size)     w.Row(name) -> row, id     w.Until(seconds, fn)
		w.Look(from, to, fov?)      studs from w.at, which is on the ground          w.Stand(x, z)  puts w.at there       w.Shot(label)
]]
return function(s, options)
	local o = options or {}
	local hour = require(s.game:GetService("ReplicatedStorage").Content.Lands).DAY / 24 -- seconds
	local function lights(Big: any, p: any)
		for _, why in
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		do
			if Big:Pool(p) < (o.lights or 3) then
				Big:Grant(p, why)
			end
		end
	end
	if s.chords then -- all.scene: the next way in the same world
		local w = s.chords
		lights(w.Big, w.p)
		if o.hour then
			local more = (o.hour - w.h:System("Land"):Hour()) % 24
			if more < 23 then -- else it is that hour just now
				w.h:Advance(more * hour)
				s:Step(1, 0.1)
			end
		end
		return w
	end
	local server = { "big", "land", "friends", "mount", "bag", "wild" }
	local client = { "big", "land", "friends", "mount", "bag", "hud", "folk", "wild" }
	for _, id in o.server or {} do
		table.insert(server, id)
	end
	for _, id in o.client or {} do
		table.insert(client, id)
	end
	table.insert(server, "chords")
	table.insert(client, "chords")
	local w = {}
	local c, h, p = s:Play({ systems = server, clients = client }, function(_, h, p)
		local Big = h:System("Big")
		for _, one in o.friends or { { "budling", "ink", 1 } } do
			h:System("Friends"):Join(p, { line = one[1], stuff = one[2], way = "giveBack", start = one[3] })
		end
		lights(Big, p)
		if o.hour then
			h:Advance(((o.hour - h:System("Land"):Hour()) % 24) * hour)
		end
		h:Advance(1)
	end)
	w.c, w.h, w.p = c, h, p
	w.Mount, w.Big, w.Chords = h:System("Mount"), h:System("Big"), h:System("Chords")
	w.Land = c.kernel:Get("Land")
	local Kit = s.Core.World.Kit
	local view: any
	function w.Go(x, z, turn)
		w.Mount:Put(p, x, w.Land:Height(x, z), z, "scene", turn)
	end
	function w.Size(size)
		w.Big:SetSize(p, w.Mount:Lead(p), size)
	end
	function w.Row(name)
		local id, row = next(h.kernel.State:GlobalRoot("Chords")[name])
		return row, id
	end
	function w.Until(seconds, fn)
		for _ = 1, seconds * 10 do
			if fn() then
				return true
			end
			s:Step(0.1, 0.1) -- nobody looks: one frame is enough
		end
		return false
	end
	-- What stands there and is large enough to swallow the camera: { x, z, r, low, high }.
	local function large(): { any }
		local list = {}
		for _, row in w.Land:Rows(w.Land:At(w.at.X, w.at.Z)) do
			local r = math.max(row.r or 0, (row.wide or 0) / 2)
			if r > 1.5 and (row.x - w.at.X) ^ 2 + (row.z - w.at.Z) ^ 2 < (90 + r) ^ 2 then
				local low = w.Land:Place(row).Position.Y
				table.insert(list, { row.x, row.z, r + 1.5, low - 2, low + (row.tall or 20) + 2 })
			end
		end
		return list
	end
	local function free(eye: Vector3, to: Vector3, things: { any }): boolean
		for k = 0, 0.8, 0.05 do
			local at = eye:Lerp(to, k)
			if at.Y < w.Land:Height(at.X, at.Z) + 2 * (1 - k) then
				return false
			end
			for _, one in things do
				if
					at.Y > one[4]
					and at.Y < one[5]
					and (at.X - one[1]) ^ 2 + (at.Z - one[2]) ^ 2 < one[3] * one[3]
				then
					return false
				end
			end
		end
		return true
	end
	-- From where the scene wants to look, or else from as near to it as nothing is in between: round first, then higher.
	local function find(): Vector3
		local to, things = w.at + view.to, large()
		for up = 0, 24, 4 do
			for _, turn in { 0, 0.3, -0.3, 0.6, -0.6, 0.9, -0.9, 1.3, -1.3 } do
				local eye = w.at + CFrame.Angles(0, turn, 0) * view.from + Vector3.new(0, up, 0)
				if free(eye, to, things) then
					return eye
				end
			end
		end
		return w.at + view.from + Vector3.new(0, 30, 0)
	end
	local function aim()
		if not view.eye then
			view.eye = find()
			-- no blade as large as a tree right before the glass
			w.Land:Roof("scene", { x = view.eye.X, z = view.eye.Z, r = 11, low = -900, high = -901 })
		end
		s:Camera(CFrame.lookAt(view.eye, w.at + view.to), view.fov)
	end
	function w.Look(from, to, fov)
		view = { from = from, to = to, fov = fov or 60 }
		aim()
	end
	function w.Shot(label) -- the camera of the game has moved it since
		aim()
		s:Shot(label)
	end
	function w.Stand(x, z)
		w.at = Vector3.new(x, w.Land:Height(x, z), z)
		if view then
			view.eye = nil
		end
	end
	function w.Ready()
		s:Step(0.3)
		Kit:Ready(Kit:Names("chords"), 60) -- all of the land would take longer than a scene may
		s:Step(0.3)
	end
	w.Go(150, 150)
	s:Step(1)
	s.chords = o.keep and w or nil
	return w
end
