--!strict
--[[
	Tint: colours that stay apart whatever the owner picks.

		Tint.bright(colour) -> 0..1        how light it looks
		Tint.seen(colour, ground, least?) -> colour      the same colour, made darker or lighter until it stands out against
		                                   `ground` by `least` (0.3) of brightness: a pale eye on a white cat
]]
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)
local mix = Shape.Colour.mix

local Tint = {}

function Tint.bright(colour: number): number
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	return (0.3 * r + 0.59 * g + 0.11 * b) / 255
end

function Tint.seen(colour: number, ground: number, least: number?): number
	local goal, under = least or 0.3, Tint.bright(ground)
	-- Away from the ground: over a light one darker, over a dark one lighter.
	local to = if under > 0.5 then 0x2A1230 else 0xFFFFFF
	for step = 0, 10 do
		local new = mix(colour, to, step / 10)
		if math.abs(Tint.bright(new) - under) >= goal then
			return new
		end
	end
	return to
end

return Tint
