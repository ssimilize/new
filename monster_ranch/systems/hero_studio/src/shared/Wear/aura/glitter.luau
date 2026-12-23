--[[
	Glitter: what three pieces of one set bring. Small stars in her own colours that wink about her and trail behind her in the
	air. Nobody owns or chooses it, so it is `hidden`: Look.dress puts it on whoever wears three of a set and no aura.
]]
local V = Vector3.new

return {
	id = "glitter",
	slot = "aura",
	name = "Glitter",
	hidden = true,
	tier = 1,
	channels = { "glow", "accent", "tip" },
	budget = { particles = 16, parts = 1, lights = 0 },
	start = function(kit)
		local state: any = { spot = kit:Point() }
		state.spot.Size = V(3, 4.4, 3)
		state.stars = kit:Spray(state.spot, {
			sprite = "spark",
			rate = if kit.own then 9 else 5,
			life = { 0.7, 1.4 },
			speed = { 0.2, 0.8 },
			size = { { 0, 0 }, { 0.25, 0.42 }, { 0.5, 0.16 }, { 0.75, 0.34 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.accent, kit.colours.tip },
			from = "up",
			spread = 60,
			gravity = 0.4,
			glow = 0.7,
		})
		return state
	end,
	step = function(state)
		local kit = state.kit
		kit:Put(state.spot, kit.hero:At("chest"))
	end,
}
