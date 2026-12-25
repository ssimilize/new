-- For the scenes of the ring: the real server on real land, one player on a monster, one wild one, and a thumb that plays.
--		local Fight = require("systems/ring/tools/Fight")   (loaded by path, see house.scene.luau)
--		local f = Fight.open(s, { mine = "staticat", stuff = "ink", lights = 4, wild = { line, stuff, size }, x, z })
--		options.weather = "shadow": the law of that sky counts (shared/Laws)      options.hour = 17.5: in the evening (10)
--		f.shuns = true: never the body the other one loves, so that it ends on the drum and not in each other's arms
--		options.friends = { line }: the other two of her team    wild.team = { { line, stuff } }: a champion, hidden, with these
--		wild.law = 11, wild.cup = 8: a turned rule of a cup, and its lights
--		options.rival = { line, stuff, cup = 8, sizes = { 2, 0, 3 } }: against another player, who becomes these by turns
--		f:Begin(raw?)             the bow, raw: without waiting for the bodies; wild.brain = "first": the fight on the bridge, by the word of the story
--		f:Play(seconds, every?)   plays, a picture every so many seconds
--		f:Until(seconds, fn(show) -> boolean, name?, idle?)     plays (idle: does nothing) until then, and takes that picture
local Fight = {}
Fight.__index = Fight

function Fight.open(s, options)
	s:Play({
		systems = options.systems or { "big", "land", "friends", "mount", "wild", "ring" },
		clients = options.clients or { "big", "land", "ring", "wild" },
		save = options.save,
	}, function() end)
	local h, c, p = s.h, s.c, s.player
	local self = setmetatable({ s = s, h = h, c = c, p = p, shots = 0, clock = 0 }, Fight)
	local Big, Friends, Mount, Wild =
		h:System("Big"), h:System("Friends"), h:System("Mount"), h:System("Wild")
	local Land = h:System("Land")
	h:Advance((((options.hour or 10) - Land:Hour()) % 24) * 60)
	local x, z = options.x or 300, options.z or 300
	self.hour = options.hour or 10
	local id = Friends:Lead(p)
	local monster = Friends:Get(p, id)
	monster.line, monster.stuff, monster.start = options.mine or monster.line, options.stuff or "ink", 3
	for _, line in options.friends or {} do
		Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 3 })
	end
	h.kernel.State:Dirty(p, { "profile", "Friends" })
	local grants = { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	for _, reason in grants do
		if Big:Pool(p) < (options.lights or 1) then
			Big:Grant(p, reason)
		end
	end
	Mount:Put(p, x, Land:Height(x, z), z, "scene", 0)
	-- One sky for the server and for the picture, or the wild one wears a weather nobody sees.
	self.weather = options.weather or "clear"
	Land:SetWeather(Land:At(x, z), self.weather, 9999)
	local wild = options.wild or {}
	self.wild = wild
	self.key = Wild:Spawn({
		line = wild.line or "budling",
		stuff = wild.stuff or "ink",
		size = wild.size or 2,
		x = x + 20,
		z = z - 20,
		life = 9999,
	})
	self.Ring = h:System("Ring")
	local rival = options.rival
	if rival then
		local q = h:Join()
		self.rival, self.sizes = q, rival.sizes or { 2, 0, 3, 1 }
		self.cup = rival.cup or 8
		local own = Friends:Get(q, Friends:Lead(q))
		own.line, own.stuff, own.start = rival.line or "budling", rival.stuff or "ink", 3
		h.kernel.State:Dirty(q, { "profile", "Friends" })
		Mount:Put(q, x + 20, Land:Height(x + 20, z - 20), z - 20, "scene", 0)
	end
	return self
end

-- The ground of the land as the server makes it: terrain is not drawn by the viewer, so tiles of it.
function Fight:Ground(x: number, z: number)
	local s = self.s
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	for tx = -1, 1 do
		for tz = -1, 1 do
			local ax, az = (math.floor(x / 256) + tx) * 256, (math.floor(z / 256) + tz) * 256
			local tile = Far.tile(ax, az, 256, if tx == 0 and tz == 0 then 64 else 32)
			tile.Parent = s.workspace
		end
	end
end

function Fight:Begin(raw: boolean?)
	-- On a phone all this is here before one has walked up to it; here it is baked one after the other.
	local stand = require(self.s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Stand)
	for _ = 1, 400 do
		if stand.Expect({ World = self.s.Core.World }, 300, 300) then
			break
		end
		self.s:Step(0.1)
	end
	self.c.kernel:Get("Land"):Ask(self.hour, self.weather)
	local wild = self.wild
	if self.rival then
		local id, why = self.Ring:Duel(self.p, self.rival, self.cup)
		assert(id, why)
	elseif wild.brain or wild.team then
		self.Ring:Start({ self.p }, {
			key = self.key,
			line = wild.line or "budling",
			stuff = wild.stuff or "ink",
			size = wild.size or 2,
			kind = if wild.team then "champion" else "wild",
			brain = wild.brain,
			team = wild.team,
			law = wild.law,
			cup = wild.cup,
			name = wild.name,
		})
	else
		self.h:Call(self.p, "Ring.Challenge", { key = self.key })
	end
	self.s:Step(0.1)
	local ring = self.c.kernel:Get("Ring")
	self.ring = ring
	for _ = 1, if raw then 2 else 200 do
		if ring:Show() and ring:Show():Ready() then
			break
		end
		self.s:Step(0.1)
	end
end

-- The other player: one tap a beat, and in a tie one that comes a little late.
function Fight:_other()
	local row = self.Ring:Of(self.p)
	if not row or row.over or row.beat == self.said then
		return
	end
	self.said = row.beat
	self.h:Invoke(self.rival, "Ring.Answer", {
		fight = row.id,
		beat = row.beat,
		size = self.sizes[(row.beat - 1) % #self.sizes + 1],
	})
end

-- What beats the foe; `silly` = sometimes the wrong one, by the number of the beat.
function Fight:_think(show)
	if self.rival then
		self:_other()
	end

	-- A tie: a tap when the ring touches.
	if show:Nosing() and show.now >= show.nose.event.at - 0.03 then
		self.c:Press("ButtonA")
		return
	end
	local Big = self.s.Content.Big
	local plan = show.plans[show.beat]
	if
		not (plan and (plan.turned or self.rival or self.wild.team))
		or show.answer
		or show.phase ~= "wait"
	then
		return
	end
	self.since = if self.seen == show.beat then self.since else self.clock
	self.seen = show.beat
	if self.clock - self.since < 0.35 then
		return
	end
	local best, value = nil, -9
	for size = 0, 3 do
		if show:May(size) and not (self.shuns and size == show:Side().love) then
			local v = Big.clash(size, show.its)
			if self.wrong and self.wrong[show.beat] then
				v = -v
			end
			if v > value then
				best, value = size, v
			end
		end
	end
	if best then
		self.c.world:Run(function()
			self.c.kernel:Get("Big"):Tap(best)
		end)
	end
end

function Fight:Until(seconds: number, fn, name: string?, idle: boolean?): boolean
	for _ = 1, seconds * 30 do
		local show = self.ring:Show()
		if show and fn(show) then
			if name then
				self.s:Shot(name)
			end
			return true
		elseif show and not idle then
			self:_think(show)
		end
		self.s:Step(1 / 30, 1 / 30)
		self.clock += 1 / 30
	end
	return false
end

function Fight:Play(seconds: number, every: number?)
	local left, wait = seconds, 0
	while left > 0 do
		local show = self.ring:Show()
		if show then
			self:_think(show)
		end
		self.s:Step(1 / 30, 1 / 30)
		self.clock += 1 / 30
		left -= 1 / 30
		wait -= 1 / 30
		if every and wait <= 1e-6 then
			wait += every
			self.shots += 1
			self.s:Shot(string.format("%03d", self.shots))
		end
		if not show and self.was then
			break
		end
		self.was = show
	end
end

return Fight
