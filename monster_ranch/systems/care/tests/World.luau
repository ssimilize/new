--[[
	World: the real server, one of the giants in need, and players who walk, jump and change by the actions a phone sends.
		local w = require("./World")(t, { key?, kind?, n? })
		w.h, w.Care, w.Big, w.Bag, w.Mount, w.site, w.land, w.players
		w.See() -> global.Care[land]
		w.Play(seconds, does?) -> seconds until it was done | nil      everybody follows the hint; does(n, hint, me, now) -> hint | nil
		w.facts = { [what] = n }
]]
return function(t, options)
	local o = options or {}
	local Kinds, Site = t.Shared("Care", "Kinds"), t.Shared("Care", "Site")
	local Hills = t.Shared("Hills", "Config")
	local SPEED, JUMP =
		{ [0] = 20, [1] = 60, [2] = 36, [3] = 44 }, { [0] = 40, [1] = 62, [2] = 80, [3] = 140 }
	local w = { facts = {}, players = {}, me = {} }
	local h = t.TestKernel.new({
		systems = {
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
		},
		startTime = 1_800_000_720,
	})
	w.h, w.Care, w.Big, w.Bag, w.Mount =
		h, h:System("Care"), h:System("Big"), h:System("Bag"), h:System("Mount")
	w.Land, w.Friends = h:System("Land"), h:System("Friends")
	w.key = o.key or "g_toon_1"
	w.land, w.site = Hills.ByKey[w.key].land, Site.of(w.key)
	function w.Join(n)
		local p = h:Join()
		h:Advance(0.5)
		h:Invoke(p, "Story.Seen", { step = "mama" })
		w.Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		w.players[n], w.me[n] =
			p, {
				x = (n - 1) % 7 * 6 - 20,
				z = 84 + n // 7 * 6,
				up = 0,
				vy = 0,
				size = 0,
				wait = 0,
				user = p.UserId,
			}
		local x, z = Site.out(w.site, w.me[n].x, w.me[n].z)
		w.Mount:Put(p, x, w.Land:Height(x, z), z, "spec")
		return p
	end
	function w.See()
		return w.Care:Now(w.land)
	end
	for n = 1, o.n or 1 do
		w.Join(n)
	end
	h:Advance(1)
	w.Care:Need(w.land, w.key, o.kind or "breakfast")
	local M = Kinds[o.kind or "breakfast"]
	function w.Play(most, does)
		for n, p in w.players do
			if n > 1 then -- the first one gets her lights by a deed, the others press E
				h:Invoke(p, "Care.Hand", {})
			end
		end
		local dt, walked, passed = 0.1, 0, 0
		while passed < most do
			passed += dt
			walked += dt
			local see, now = w.See(), h.adapters.Clock.Unix()
			if see.stage == "shines" then
				return passed
			end
			for n, p in w.players do
				local me = w.me[n]
				me.size = w.Big:Size(w.Mount:Lead(p))
				me.carry = see.play.carry and see.play.carry["u" .. me.user]
				me.n = n
				local at = w.Mount:Where(p)
				local ax, az = Site.into(w.site, at.x, at.z)
				if (ax - me.x) ^ 2 + (az - me.z) ^ 2 > 14 ^ 2 then
					me.x, me.z, me.up, me.vy = ax, az, 0, 0 -- put down somewhere else, or pushed aside by a hill: a phone is told
				end
				local wx, wz = Site.out(w.site, me.x, me.z)
				me.hx, me.hz = Site.hill(w.site, wx, wz)
				local hint = M.hint(see.play, me, now, w.site)
				if does then
					hint = does(n, hint, me, now)
				end
				if me.up > 0 or me.vy > 0 then
					me.up += me.vy * dt
					me.vy -= 140 * dt
					if me.up <= 0 then
						me.up, me.vy = 0, 0
					end
				end
				if hint then
					if me.size ~= hint.size then
						me.wait += dt
						if me.wait > 0.5 then
							me.wait = 0
							h:Invoke(p, "Big.Size", { key = w.Mount:Lead(p), size = hint.size })
						end
					end
					local dx, dz = hint.x - me.x, hint.z - me.z
					local d = math.sqrt(dx * dx + dz * dz)
					local step = math.min(SPEED[me.size] * 0.8 * dt, d)
					if d > 0.5 then
						me.x += dx / d * step
						me.z += dz / d * step
					end
					local goes = hint.jump and d < 8 and me.size == hint.size
					if hint.beat and d < 14 and me.size == hint.size then
						local _, share = M.beat(see.play, now)
						goes = math.abs((1 - share) * M.BEAT - 2 * JUMP[me.size] / 140) < 0.06
							and now > see.play.drum - M.BEAT
					end
					if goes and me.up <= 0 then
						me.vy, me.up = JUMP[me.size], 0.1
					end
				end
				if walked > 0.19 then
					local x, z = Site.out(w.site, me.x, me.z)
					h:Invoke(p, "Mount.Walk", { x = x, y = w.Land:Height(x, z) + me.up, z = z, r = 0 })
				end
			end
			walked = if walked > 0.19 then 0 else walked
			h:Advance(dt)
		end
		return nil
	end
	return w
end
