-- The evening her twelfth light comes: her three grow once by themselves, a hill, a house and a horse side by side (server/Abreast).
-- python tools/shot.py friends/abreast --strip 2 --size 568x320 --limit 900
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount" }, clients = { "big", "land", "friends" } },
		function() end
	)
	local h, c, p = s.h, s.c, s.player
	local Friends, Land, Big, Mount =
		h:System("Friends"), h:System("Land"), h:System("Big"), h:System("Mount")
	local Content = s.game:GetService("ReplicatedStorage").Content
	local Rules, Lands = require(Content.Big), require(Content.Lands)
	local Ground = require(s.game:GetService("ReplicatedStorage").Systems.Land.Ground)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((18 - Land:Hour()) % 24) * Lands.DAY / 24)
	local X, Z = 335, 330
	Mount:Put(p, X, Ground.Height(X, Z), Z, "toon", 0)
	Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	Friends:Join(p, { line = "mochibun", stuff = "ink", way = "giveBack", start = 2 })
	local grants = {}
	for id in Rules.GRANTS do
		table.insert(grants, id)
	end
	table.sort(grants)

	-- The one she rides, in the place of the one mount shows.
	local lead, size
	local place = CFrame.new(X, Ground.Height(X, Z), Z)
	local function ride()
		local id = Friends:Team(p)[1]
		local now = Big:Size(Friends:Key(p, id))
		if now ~= size then
			if lead then
				lead:Destroy()
			end
			size = now
			local line = h:Section(p, "Friends").monsters[id].line
			lead = s.Core.Critters.New({
				line = line,
				form = size + 1,
				stuff = "ink",
				size = Rules.SIZES[size + 1].studs,
				own = true,
			})
			lead:Place(place)
			print("she rides", line, size)
		end
	end
	ride()
	c.kernel._systems.Mount = {
		state = "ready",
		module = {
			Body = function()
				return lead
			end,
			Place = function()
				return place
			end,
			Lead = function()
				return nil
			end,
			Size = function()
				return size
			end,
			Busy = function()
				return nil
			end,
		},
	}

	s:PaintedSky()
	for x = 0, 512, 256 do
		for z = -256, 512, 256 do
			Far.tile(x, z, 256, 48).Parent = s.workspace
		end
	end
	-- From in front of them: they look to -z.
	local function look(back, up, high, fov)
		local mid = place.Position
		s:Camera(CFrame.lookAt(mid + Vector3.new(back * 0.25, up, -back), mid + Vector3.new(0, high, 0)), fov)
	end
	local function go(seconds)
		for _ = 1, math.round(seconds * 15) do
			s:Step(1 / 15)
			h.adapters._step()
			ride()
		end
	end
	look(14, 6, 2, 50)
	go(5)
	s:Shot("three kittens")
	for _, id in grants do
		if Big:Pool(p) < Rules.MOST then
			Big:Grant(p, id)
		end
	end
	look(175, 42, 34, 62)
	for shot = 1, 3 do
		go(if shot == 1 then 7 else 2)
		s:Shot("beat " .. shot)
	end
	go(8)
	s:Shot("side by side")
	for _, id in Friends:Team(p) do
		print("size", id, Big:Size(Friends:Key(p, id)))
	end
end
