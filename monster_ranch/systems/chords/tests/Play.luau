--[[
	Play: one player in the real game on a small phone, with the real thumb on ladder and prompt.
		local w = require("./Play")(t, { server?, client?, lights?, x?, z? })
		w.c, w.h, w.p, w.Mount, w.Big, w.Chords       w.Live(seconds)       w.Until(seconds, fn) -> boolean
		w.Go(x, z, turn?)       w.Size(size)  a tap on that silhouette of the ladder       w.Tap()  a tap on the prompt, false: there is none
		w.Rows(name) -> global.Chords[name] as the phone has it       w.Hour(hour)
]]
local FRAME = 1 / 30

return function(t, options)
	local o = options or {}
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
	local h = t.TestKernel.new({ systems = server, startTime = 1_800_000_720 })
	local w = { h = h }
	local p = h:Join()
	w.p, w.Mount, w.Big, w.Chords = p, h:System("Mount"), h:System("Big"), h:System("Chords")
	local Land = h:System("Land")
	h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
		if w.Big:Pool(p) < (o.lights or 3) then
			w.Big:Grant(p, why)
		end
	end
	if o.hour then
		h:Advance(((o.hour - Land:Hour()) % 24) * t.Content("Lands").DAY / 24)
	end
	h:Advance(1)
	local c = t.ClientHarness.new(h, p, {
		clients = client,
		viewport = t.Roblox.Vector2.new(568, 320),
	})
	w.c = c
	c:Advance(1, FRAME)
	function w.Live(seconds)
		c:Advance(seconds, FRAME)
	end
	function w.Until(seconds, fn)
		for _ = 1, math.ceil(seconds * 5) do
			if fn() then
				return true
			end
			c:Advance(0.2, FRAME)
		end
		return fn()
	end
	function w.Go(x, z, turn)
		w.Mount:Put(p, x, Land:Height(x, z), z, "film", turn)
		w.Live(1)
	end
	function w.Size(size)
		local ladder = c.kernel:Get("Hud"):Find("ladder")
		c:Click(assert(ladder and ladder:FindFirstChild("Size" .. size, true), "no silhouette"))
		c:Settle()
	end
	function w.Prompt()
		return c.playerGui.Hud.Layer:FindFirstChild("Prompt", true)
	end
	function w.Tap()
		local root = w.Prompt()
		local button = root
			and (if root:IsA("GuiButton") then root else root:FindFirstChildWhichIsA("GuiButton", true))
		if button then
			c:Click(button)
		end
		return button ~= nil
	end
	function w.Rows(name)
		return c:Store("global.Chords." .. name) or {}
	end
	function w.Things(name)
		local n = 0
		for _, child in c.world.workspace:GetDescendants() do
			n += if child.Name == name then 1 else 0
		end
		return n
	end
	w.Go(o.x or 150, o.z or 150)
	return w
end
