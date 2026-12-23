--!strict
--[[
	Numbers: the place of every piece inside its slot, so that a short code can name it with a few bits. Only ever add at the
	end of a list: a place that changes turns the codes children have shared into something else.
	`lune run systems/hero_studio/tools/numbers` adds what is new. A piece without a number works too; its code is longer.
]]
return {
	hair = { "spark", "starfall" },
	top = { "nova" },
	bottom = { "drift" },
	shoes = { "strider" },
	gloves = { "spark" },
	neck = { "comettail" },
	halo = { "starcrown" },
	wings = { "starfeather" },
	eyes = { "star" },
	brows = { "soft" },
	aura = { "starstorm" },
	awakening = { "starstorm" },
	pose = { "star", "cheer", "wave", "power", "float", "gather" },
	idle = { "stand" },
} :: { [string]: { string } }
