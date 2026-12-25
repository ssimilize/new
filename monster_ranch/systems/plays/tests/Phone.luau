--[[
	Phone: the real game on a small phone, and a thumb that plays: for the client specs and the pictures.
		local g = require("./Phone")(t, { systems?, clients?, players? })
		g.w (World), g.c (ClientHarness), g.p, g.Plays (client), g.Mount (client)
		g.Thumb(x, z)                 runs in this direction of the world (0, 0 = stands)
		g.Play()                      moves the thumb once as a child would in Hot Big
		g.Live(seconds, fn?)          frames, with fn before each
		g.Until(phase, most, fn?) -> seconds
]]
local FRAME = 1 / 20

return function(t, options)
	local o = options or {}
	local w = o.world or require("./World")(t, o)
	local g = { w = w }
	local p = o.player or w.Join(o.x or 14, o.z or 10)
	local c = o.client
	if not c then
		local clients = { "big", "land", "friends", "mount", "bag", "story", "hud" }
		for _, id in o.clients or {} do
			table.insert(clients, id)
		end
		table.insert(clients, "plays")
		c = t.ClientHarness.new(w.h, p, { clients = clients, viewport = t.Roblox.Vector2.new(568, 320) })
	end
	g.c, g.p = c, p
	g.Plays, g.Mount = c.kernel:Get("Plays"), c.kernel:Get("Mount")
	local V3 = c.globals.Vector3
	local key = "u" .. p.UserId
	local function human()
		local char = c.kernel.Player and c.kernel.Player.Character
			or c.globals.game:GetService("Players").LocalPlayer.Character
		return char:FindFirstChildOfClass("Humanoid")
	end
	local steer = o.steer -- a scene has its own: it cannot read the mock of the engine
	if not steer then
		local RobloxMock = require("../../../scripts/runtime/RobloxMock")
		steer = function(one, way)
			RobloxMock.rawSet(one, "MoveDirection", way)
		end
	end
	function g.Thumb(x, z)
		local d = math.sqrt(x * x + z * z)
		steer(human(), if d < 0.01 then V3.new() else V3.new(x / d, 0, z / d))
	end
	function g.Row()
		return w.Row()
	end
	function g.Play()
		local state, now = w.Row().now, w.h.kernel.Clock.Unix()
		local lawn = w.Plays:_lawn(w.land)
		if w.Row().phase ~= "play" or not state or not state.hold then
			return g.Thumb(0, 0)
		end
		local me = g.Mount:Place().Position
		local mx, mz = me.X - w.at.x, me.Z - w.at.z
		local x, z
		if state.hold.key == key then
			local best, far = nil, 1e9
			for other, body in lawn.bodies do
				local d = (body.x - me.X) ^ 2 + (body.z - me.Z) ^ 2
				if other ~= key and d < far then
					best, far = body, d
				end
			end
			x, z = me.X - best.x, me.Z - best.z
			local d = math.max(math.sqrt(x * x + z * z), 0.1)
			x, z = x / d - mx / 40, z / d - mz / 40
			if now - state.born > 15 then
				x, z = best.x - me.X, best.z - me.Z
			end
		else
			local body = lawn.bodies[state.hold.key]
			x, z = body.x - me.X, body.z - me.Z
			if now - state.born > 15 then
				x, z = -x - mx, -z - mz
			end
		end
		g.Thumb(x, z)
	end
	function g.Live(seconds, fn)
		for _ = 1, math.ceil(seconds / FRAME - 0.001) do
			if fn then
				fn()
			end
			c:Advance(FRAME, FRAME)
		end
	end
	function g.Until(phase, most, fn)
		local n = 0
		while w.Row().phase ~= phase do
			g.Live(FRAME, fn)
			n += FRAME
			if n > most then
				error(string.format("no %s in %d s: it is %s", phase, most, w.Row().phase))
			end
		end
		return n
	end
	return g
end
