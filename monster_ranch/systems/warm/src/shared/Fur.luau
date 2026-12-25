--!strict
--[[
	Fur: which colour she has when she is how warm. Grey as rain, rose, gold; and at night her fur gives light of its own.

		Fur.colour(warm 0..1, shine 0..1) -> Color3          what her pale fur is multiplied with
		Fur.stage(warm) -> 1 grey | 2 rose | 3 gold | 4 light
		Fur.light(warm, dark 0..1) -> 0..1                    how much she shines
]]
local Fur = {}

local STEPS: { { any } } = {
	{ 0, Color3.fromRGB(166, 172, 194) },
	{ 0.2, Color3.fromRGB(190, 178, 206) },
	{ 0.42, Color3.fromRGB(255, 168, 190) },
	{ 0.62, Color3.fromRGB(255, 190, 140) },
	{ 0.8, Color3.fromRGB(255, 203, 92) },
	{ 1, Color3.fromRGB(255, 211, 108) },
}
local BRIGHT = Color3.fromRGB(255, 244, 190)

function Fur.colour(warm: number, shine: number?): Color3
	local out = STEPS[#STEPS][2]
	for i = 2, #STEPS do
		local a, b = STEPS[i - 1], STEPS[i]
		if warm <= b[1] then
			out = a[2]:Lerp(b[2], math.clamp((warm - a[1]) / (b[1] - a[1]), 0, 1))
			break
		end
	end
	return out:Lerp(BRIGHT, (shine or 0) * 0.6)
end

function Fur.stage(warm: number): number
	return if warm < 0.3 then 1 elseif warm < 0.66 then 2 elseif warm < 0.9 then 3 else 4
end

function Fur.light(warm: number, dark: number): number
	return math.clamp((warm - 0.55) / 0.45, 0, 1) * (0.25 + 0.75 * dark)
end

return Fur
