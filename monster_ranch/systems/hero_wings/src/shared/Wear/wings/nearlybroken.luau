--!native
--[[
	Nearly Broken: seven shards of one crystal a side. They keep the shape of a wing and never touch; when she lands they are
	shaken, and find their places again.
]]
local Build = script.Parent.Parent.Parent.Build
local Crystal = require(Build.Crystal)
local Flock = require(Build.Flock)

local V = Vector3.new

-- Middle, way, length, half width
local SHARDS = {
	{ V(1.02, 3.42, 0.95), V(0.8, 1.1, 0.25), 1.25, 0.23 },
	{ V(1.86, 3.98, 1.22), V(1, 0.78, 0.35), 1.7, 0.27 },
	{ V(2.0, 3.12, 1.3), V(1, 0.24, 0.35), 1.6, 0.26 },
	{ V(1.7, 2.4, 1.16), V(1, -0.3, 0.3), 1.2, 0.22 },
	{ V(1.12, 1.86, 0.98), V(0.75, -0.72, 0.2), 0.86, 0.18 },
	{ V(2.86, 3.5, 1.72), V(1, 0.5, 0.35), 0.62, 0.13 },
	{ V(2.58, 2.5, 1.56), V(1, -0.05, 0.35), 0.48, 0.11 },
}

return {
	id = "nearlybroken",
	slot = "wings",
	name = "Nearly Broken",
	tier = 4,
	channels = { "glow", "accent" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local items = {}
		for n, one in SHARDS do
			items[n] = { at = one[1] }
		end
		local _, on = Flock.chain(w, { name = "shard", items = items, bob = 0.06, sway = 5, lag = 0.4 })
		for n, one in SHARDS do
			if not w.far or n < 6 then
				local way = one[2].Unit * one[3]
				-- Each shard one clean colour: two hues mixed half and half are mud.
				local own = if n % 3 == 1
					then c.glow
					elseif n % 3 == 2 then c.accent
					else mix(c.glow, 0xFFFFFF, 0.45)
				w:Put(
					Crystal.make({
						from = one[1] - way * 0.5,
						to = one[1] + way * 0.5,
						wide = one[4],
						sides = if w.far then 4 else 6,
						high = 0.62,
						low = 0.24,
						flat = 0.75,
						light = mix(own, 0xFFFFFF, 0.82),
						colour = mix(own, 0xFFFFFF, 0.22),
						dark = mix(own, w.Cut.shade(own, 1), 0.55),
					}),
					{
						name = "shard",
						pair = true,
						finish = "night",
						sheet = false,
						far = true,
						thin = if w.far then false else nil,
						line = if w.far then 0.02 else 0.032,
						bind = on(n),
					}
				)
			end
		end
	end,
}
