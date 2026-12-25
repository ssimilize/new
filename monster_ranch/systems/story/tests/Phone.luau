--[[
	Phone: one player on a phone in the real game around the story (real rider, lights, friends, screen), for specs and pictures.

		local phone = Phone.new(h, c, p)      h, c, p as a spec or a scene has started them with Phone.SERVER and Phone.CLIENT
		phone:Go(x, z)       there at once         phone:Be(size)       a tap on the ladder
		phone:Tap()          the prompt that is shown now, with E
		phone.story, .mount, .big                  the systems of this machine
	Phone.seen(h, p): she has had the first minute already.
	Phone.start(t, { x, z, friend?, fresh?, all?, unfold?, also?, poured?, pour? }) -> phone        for specs: a new phone, there; fresh = the first minute is still to
	                     come; friend = the one from the bridge is with her; all = with ring, hold and home as well;
	                     pour = the one on the bridge has just come along: all her light goes into the friend (server/Pour)
	                     poured = her light went into that friend long ago (server/Pour): else it takes the lead in the middle of a spec;
	                     also = { id } more systems, on both sides;
	                     unfold = also the lands that are still folded up in this build
	phone:Until(seconds, fn) -> seconds | nil
]]
local Phone = {}
Phone.__index = Phone

Phone.SERVER = { "big", "land", "friends", "mount", "bag", "wild", "story" }
Phone.CLIENT = { "big", "land", "friends", "mount", "bag", "hud", "story" }

local FRAME = 1 / 30

function Phone.seen(h: any, p: any)
	h:Call(p, "Story.Seen", { step = "mama" })
end

function Phone.new(h: any, c: any, p: any): any
	local self = setmetatable({ h = h, c = c, p = p }, Phone) :: any
	self.story, self.mount, self.big = c.kernel:Get("Story"), c.kernel:Get("Mount"), c.kernel:Get("Big")
	return self
end

function Phone.start(t: any, options: any): any
	local o = options
	if o.unfold then
		t.Content("Lands").choose()
		t.Shared("Land", "Ground").Forget()
	end
	local server, client = table.clone(Phone.SERVER), table.clone(Phone.CLIENT)
	if o.all then
		for _, id in { "powers", "ring", "hold", "nests", "work", "home" } do
			table.insert(server, id)
			table.insert(client, id)
		end
		table.insert(client, "wild")
	end
	for _, id in o.also or {} do
		table.insert(server, id)
		table.insert(client, id)
	end
	local h = t.TestKernel.new({ systems = server })
	local p = h:Join()
	h:Advance(1)
	if not o.fresh then
		Phone.seen(h, p)
	end
	if o.pour then
		h:Session(p, "Story").pour = true
		h.kernel.State:Dirty(p, { "session", "Story", "pour" })
	end
	if o.poured then
		h:Section(p, "Story").poured = true
	end
	if o.friend then
		h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		h:Advance(1)
	end
	local c = require("./Mine")(t.ClientHarness.new(h, p, {
		clients = client,
		viewport = t.Roblox.Vector2.new(568, 320),
		noBoot = true,
	}))
	if o.unfold then -- a client has a list of its own
		c:require(c.world.game:GetService("ReplicatedStorage").Content.Lands).choose()
	end
	c:Boot()
	c:Advance(1, FRAME)
	local phone = Phone.new(h, c, p)
	if o.x then
		phone:Go(o.x, o.z)
		c:Advance(1.2, FRAME)
	end
	return phone
end

function Phone:Until(seconds: number, fn: () -> any): number?
	local time = 0
	while time < seconds do
		if fn() then
			return time
		end
		self.c:Advance(FRAME, FRAME)
		time += FRAME
	end
	return nil
end

function Phone:Go(x: number, z: number, turn: number?)
	self.h:System("Mount"):Put(self.p, x, self.h:System("Land"):Height(x, z), z, "story", turn)
end

function Phone:Be(size: number)
	self.c.world:Run(function()
		self.big:Tap(size)
	end)
end

-- Nobody presses before there is something to press: up to two seconds for the prompt of the hud.
function Phone:Tap()
	self:Until(2, function()
		for _, thing in self.c.globals.game:GetService("Players").LocalPlayer.PlayerGui:GetDescendants() do
			if thing.Name == "Prompt" and thing.Visible then
				return true
			end
		end
		return false
	end)
	self.c:Press("E")
end

return Phone
