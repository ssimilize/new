--[[
	Glow: how strong things of light may be. The engine's Neon shines about twice as bright as its colour in our light
	(LightingStyle Realistic): what was painted gold comes out lemon yellow, and its shape is gone in its own shine.
	Measured in Studio with one star in six strengths: at 0.56 it has the colour it was painted in, at 0.64 there is a
	soft shine around it, at 0.8 it burns out.

		Glow.of("Neon", lamp?) -> number          what the colour of such a part is multiplied with; 1 for other materials
		Glow.colour(colour, lamp?) -> Color3      for a Neon part made by hand: part.Color = Glow.colour(GOLD, true)

	Things of the kit get it by themselves (Bake). lamp = it is a light, not a coloured thing. A thing whose shape has to
	be read (a star, a letter) is better of SmoothPlastic with a thin rim or a small core of Neon.
]]

local Glow = { PAINT = 0.56, LAMP = 0.64 }

function Glow.of(material: string, lamp: boolean?): number
	return if material ~= "Neon" then 1 elseif lamp then Glow.LAMP else Glow.PAINT
end

function Glow.colour(colour: Color3, lamp: boolean?): Color3
	local share = Glow.of("Neon", lamp)
	return Color3.new(colour.R * share, colour.G * share, colour.B * share)
end

return Glow
