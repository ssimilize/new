--[[
	Phone: one player on a small phone in the real game, her thumb on the glass, before a giant in need.
		local w = require("./Phone")(t, { key?, kind?, hour? })
		w.c, w.h, w.p, w.Care, w.Mount, w.Big, w.site, w.land        w.See() -> global.Care[land] as the server has it
		w.Follow(seconds, stop?) -> seconds | nil     does with thumb, ladder and jump what the hint says, until it is done or stop() is true
		w.View() -> what the client has built for it          w.Live(seconds)
]]
local RobloxMock = require("../../../scripts/runtime/RobloxMock")
local FRAME = 1 / 20

return function(t, options)
	local o = options or {}
	local Kinds, Site = t.Shared("Care", "Kinds"), t.Shared("Care", "Site")
	local Hills = t.Shared("Hills", "Config")
	local server = {
		"big",
		"bag",
		"land",
		"friends",
		"mount",
		"wild",
		"hold",
		"story",
		"home",
		"nests",
		"hills",
		"care",
	}
	local h = t.TestKernel.new({
		systems = server,
		startTime = 1_800_000_720,
		-- They sleep; the client half is the real one.
		stubs = {
			Hills = {
				Awake = function()
					return nil
				end,
				Next = function()
					return nil
				end,
				Keep = function()
					return true
				end,
			},
		},
	})
	local p = h:Join()
	local w = { h = h, p = p, Care = h:System("Care"), Mount = h:System("Mount"), Big = h:System("Big") }
	h:Advance(1)
	h:Invoke(p, "Story.Seen", { step = "mama" })
	h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	h:Advance(1)
	w.key, w.kind = o.key or "g_toon_1", o.kind or "breakfast"
	w.land, w.site = Hills.ByKey[w.key].land, Site.of(w.key)
	w.Care:Need(w.land, w.key, w.kind)
	local Land = h:System("Land")
	local x, z = Site.out(w.site, o.x or -20, o.z or 84)
	w.Mount:Put(p, x, Land:Height(x, z), z, "spec")
	local c = t.ClientHarness.new(h, p, {
		clients = { "big", "land", "friends", "mount", "bag", "hud", "folk", "hills", "care" },
		viewport = t.Roblox.Vector2.new(568, 320),
	})
	w.c = c
	c:Advance(1, FRAME)
	w.client = c.kernel:Get("Mount")
	local V3 = c.globals.Vector3
	local human =
		c.globals.game:GetService("Players").LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
	function w.See()
		return w.Care:Now(w.land)
	end
	function w.View()
		return c.kernel:Get("Care"):View(w.land)
	end
	function w.Live(seconds)
		c:Advance(seconds, FRAME)
	end
	function w.Thumb(wx, wz, jump)
		RobloxMock.rawSet(human, "MoveDirection", V3.new(wx, 0, wz))
		RobloxMock.rawSet(human, "Jump", jump == true)
	end
	for _ = 1, 90 do -- on a full PC the budgets of building stretch: whoever plays wants to see it
		local view = w.View()
		if view and view.built then
			break
		end
		w.Live(1)
	end
	local M = Kinds[w.kind]
	function w.Follow(most, stop)
		local passed, wait, down = 0, 0, 0
		while passed < most do
			local see, now = w.See(), h.adapters.Clock.Unix()
			if see.stage == "shines" or stop and stop() then
				w.Thumb(0, 0)
				return passed
			end
			local place = w.client:Place()
			local at, size = place.Position, w.client:Size()
			local lx, lz = Site.into(w.site, at.X, at.Z)
			local me = {
				x = lx,
				z = lz,
				size = size,
				y = at.Y,
				carry = see.play.carry and see.play.carry["u" .. p.UserId],
				n = 1,
				user = p.UserId,
			}
			me.hx, me.hz = Site.hill(w.site, at.X, at.Z)
			local hint = M.hint(see.play, me, now, w.site)
			local tx, tz, jump = 0, 0, false
			if hint then
				if size ~= hint.size then
					wait += 0.1
					if wait > (if hint.now then 0.25 else 0.5) then
						wait = 0
						c.world:Run(function()
							c.kernel:Get("Big"):Wish(w.client:Lead(), hint.size)
						end)
					end
				end
				local gx, gz = Site.out(w.site, hint.x, hint.z)
				local dx, dz = gx - at.X, gz - at.Z
				local d = math.sqrt(dx * dx + dz * dz)
				local near = hint.near or ({ 1, 2.5, 4, 8 })[size + 1]
				if d > near then
					local k = math.min(1, d / (near * 3 + 2))
					tx, tz = dx / d * k, dz / d * k
				end
				if hint.push then
					local ex, ez = M.egg(see.play, now)
					ex, ez = Site.out(w.site, ex, ez)
					if d < 8 then
						local l = math.max(math.sqrt((ex - at.X) ^ 2 + (ez - at.Z) ^ 2), 0.1)
						tx, tz = (ex - at.X) / l * 0.8, (ez - at.Z) / l * 0.8
					end
				end
				if size == hint.size and d < near + 5 then
					jump = hint.jump and down <= 0
					if hint.beat and now > see.play.drum - M.BEAT and down <= 0 then
						local _, share = M.beat(see.play, now)
						local air = 2 * 80 / 140
						jump = math.abs((1 - share) * M.BEAT - air) < 0.12
					end
				end
			end
			down -= 0.1
			if jump then
				down = 0.35
			end
			w.Thumb(tx, tz, jump)
			c:Advance(0.1, FRAME)
			passed += 0.1
		end
		w.Thumb(0, 0)
		return nil
	end
	return w
end
