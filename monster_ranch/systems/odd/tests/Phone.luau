--[[
	Phone: the real lands on a small phone, a real monster under her, and the ways of this folder: for the client spec and the pictures.
		local r = Phone.boot(t, { more?, client? })          r.h, r.p, r.c
		Phone.new(h, c, p) -> r                                    in a scene that has started them itself, with Phone.SERVER, Phone.CLIENT
		r:Go(x, z, turn?, player?)    there at once                r:Tap(size)      a thumb on the ladder
		r:Ranch() -> x, z             her ranch with four lamps
		r:Join(x, z) -> player        another one, whom this phone sees; r:Figure(player) after she has moved
		r:Offer()                     a thumb on the button that hangs over a thing
		r:Size(size, player)          somebody else                r:Begin(way, player?) -> boolean
		r:Lights(n, player?)          so many of her own           r:Friends() -> { [way] = line }
		r:Until(fn, seconds) -> boolean                            r:Water(x, z) -> x, z       the shore nearest to here
		r:Seen(name) -> string        that, and what went wrong until now: for a message that says why
		r:There(name) -> n            things of the kit with this name in the world
]]
local Phone = {}
Phone.__index = Phone

Phone.SERVER = { "big", "land", "friends", "mount", "bag", "wild", "odd" }
Phone.CLIENT = { "big", "land", "folk", "friends", "mount", "bag", "hud", "wild", "odd" }

local FRAME = 1 / 30

function Phone.ready(h: any, p: any)
	h:Advance(1)
	h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	h:Advance(1)
end

function Phone.new(h: any, c: any, p: any): any
	local r = setmetatable({ h = h, c = c, p = p }, Phone) :: any
	r.log = {} -- every size anybody was, for a message that says why
	h.kernel.Bus:Subscribe("Big.Sized", function(player, news)
		if player == p then
			table.insert(
				r.log,
				string.format(
					"%d>%d at %.0f",
					news.was,
					news.size,
					h.adapters.now and h.adapters.now() % 1000 or 0
				)
			)
		end
	end)
	r.Big, r.Mount, r.Land, r.Odd = h:System("Big"), h:System("Mount"), h:System("Land"), h:System("Odd")
	return r
end

function Phone.boot(t: any, options: any?): any
	local o = options or {}
	local server, client = table.clone(Phone.SERVER), table.clone(Phone.CLIENT)
	for _, id in o.more or {} do
		table.insert(server, #server, id)
		table.insert(client, #client, id)
	end
	local h = t.TestKernel.new({ systems = server })
	local p = h:Join()
	Phone.ready(h, p)
	local c = t.ClientHarness.new(h, p, { clients = client, viewport = t.Roblox.Vector2.new(568, 320) })
	c:Advance(1, FRAME)
	local r = Phone.new(h, c, p)
	r:Lights(12)
	return r
end

-- Another player, who rides as well.
function Phone:Join(x: number, z: number): any
	local q = self.h:Join()
	Phone.ready(self.h, q)
	self:Lights(12, q)
	self:Go(x, z, nil, q)
	self.h:Advance(1)
	self:Figure(q)
	return q
end

-- In the game the physics shows everybody to everybody; this phone knows nobody but its own player. So whoever else rides here gets a
-- figure in its world, where the server has her.
function Phone:Figure(player: any)
	local c, at = self.c, self.Mount:Where(player)
	self.figures = self.figures or {}
	c.world:Run(function()
		local root = self.figures[player]
		if not root then
			local figure, body, human =
				c.Instance.new("Player"), c.Instance.new("Model"), c.Instance.new("Humanoid")
			root = c.Instance.new("Part")
			figure.Name, figure.DisplayName, figure.UserId = player.Name, player.Name, player.UserId
			root.Name, root.Anchored, root.Transparency, root.Parent = "HumanoidRootPart", true, 1, body
			human.Parent = body
			body.Name, body.PrimaryPart, body.Parent = player.Name, root, c.world.workspace
			figure.Character, figure.Parent = body, c.localPlayer.Parent
			self.figures[player] = root
		end
		local human = root.Parent:FindFirstChildOfClass("Humanoid")
		local C = c.globals.CFrame
		root.CFrame = C.new(at.x, at.y + human.HipHeight + root.Size.Y / 2, at.z) * C.Angles(0, at.r or 0, 0)
	end)
end

function Phone:Lights(lights: number, player: any?)
	local who = player or self.p
	for _, why in
		{ "friend", "toon", "jelly", "clay", "plush", "foil", "ink", "sugar", "neon", "a", "b", "c" }
	do
		if self.Big:Pool(who) < lights then
			pcall(self.Big.Grant, self.Big, who, why)
		end
	end
end

function Phone:Go(x: number, z: number, turn: number?, player: any?)
	self.Mount:Put(player or self.p, x, math.max(0, self.Land:Height(x, z)), z, "film", turn)
end

function Phone:Tap(size: number)
	local root = self.c.kernel:Get("Hud"):Find("ladder")
	self.c:Click(root:FindFirstChild("Size" .. size, true))
end

-- Her ranch (needs `more = { "home" }`): four lamps and what else one has -> x, z of its middle.
function Phone:Ranch(): (number, number)
	local Home = self.h:System("Home")
	self.h:Section(self.p, "Home").step = 6
	for n = 1, 4 do
		Home:Add(self.p, "film_lamp", ({ -16, 16, -16, 16 })[n], ({ -14, -14, 14, 14 })[n], 0)
	end
	Home:Add(self.p, "jelly_pudding", 0, -30, 0)
	Home:Add(self.p, "toon_tree", 28, 2, 0)
	Home:Add(self.p, "toon_bouncer", -30, 2, 0)
	self.h:Advance(1)
	return Home:Spot(self.p, 0, 0)
end

function Phone:Offer()
	self.c:Click(self.c.playerGui:FindFirstChild("Offer", true))
end

function Phone:Size(size: number, player: any)
	return self.Big:SetSize(player, self.Mount:Lead(player), size)
end

function Phone:Begin(way: string, player: any?): boolean
	return self.Odd:Begin(player or self.p, way)
end

function Phone:Friends(player: any?): { [string]: string }
	local mine = {}
	local Friends, who = self.h:System("Friends"), player or self.p
	for _, id in Friends:List(who) do
		local friend = Friends:Get(who, id)
		mine[friend.way] = friend.line
	end
	return mine
end

function Phone:Until(fn: () -> boolean, seconds: number): boolean
	for _ = 1, math.ceil(seconds * 5) do
		if fn() then
			return true
		end
		self.c:Advance(0.2, FRAME)
	end
	return fn()
end

-- No water in which a house would see itself.
function Phone:Dry(x: number, z: number): boolean
	for step = 0, 15 do
		local a = step / 8 * math.pi
		if self.Land:Floor(x + 40 * math.sin(a), z + 40 * math.cos(a)) < 0 then
			return false
		end
	end
	return true
end

function Phone:Meadow(): (number, number)
	local Land = self.Land
	for far = 0, 900, 12 do
		for step = 0, 11 do
			local x, z = far * math.sin(step / 6 * math.pi), far * math.cos(step / 6 * math.pi)
			local y, good = Land:Height(x, z), true
			for _, off in { { 24, 0 }, { -24, 0 }, { 0, 24 }, { 0, -24 } } do
				good = good and math.abs(Land:Height(x + off[1], z + off[2]) - y) < 3
			end
			good = good and self:Dry(x, z)
			if good and y > 2 and Land:At(x, z) == "toon" and #Land:Things(x, z, 14) == 0 then
				return x, z
			end
		end
	end
	error("no meadow")
end

function Phone:Water(x: number, z: number): (number?, number?)
	for far = 10, 900, 8 do
		for step = 0, 23 do
			local a = step / 24 * 2 * math.pi
			local px, pz = x + far * math.sin(a), z + far * math.cos(a)
			if
				self.Land:Floor(px, pz) < -1.2
				and self.Land:Height(px - 9 * math.sin(a), pz - 9 * math.cos(a)) > 0.3
			then
				return px - 9 * math.sin(a), pz - 9 * math.cos(a)
			end
		end
	end
	return nil, nil
end

function Phone:There(name: string): number
	local n = 0
	for _, one in self.c.world.workspace:GetDescendants() do
		n += if one.Name == name then 1 else 0
	end
	return n
end

-- What other systems still owe the kit is their matter; core/tests/Kit.spec looks for it.
function Phone:Wrong(): { string }
	return self.c:Problems({
		"^%[Kit%] %w+/[%w_]+ is made twice",
	})
end

function Phone:Seen(name: string): string
	local Mount = self.c.kernel:Get("Mount")
	local body = Mount:Body()
	local at, own = self.Mount:Where(self.p) or {}, if body and body.place then body.place.Position else nil
	return string.format(
		"%d; on the server %.0f %.0f %.0f size %d busy %s; here %s; %s; sizes %s",
		self:There(name),
		at.x or 0,
		at.y or 0,
		at.z or 0,
		self.Big:Size(self.Mount:Lead(self.p)),
		tostring(self.Mount:Busy(self.p)),
		tostring(own),
		table.concat(self:Wrong(), " | "),
		table.concat(self.log, ", ")
	)
end

return Phone
