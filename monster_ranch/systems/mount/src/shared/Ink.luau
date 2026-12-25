--!strict
--!native
--[[
	Ink: how near an eye may come to the large things that lie on the ground of Toon Meadows. Around each is a black line: its skin once
	more, inside out and larger (packages/Shape Hull); an eye between the two sees nothing but black. What the kit has measured (Shapes)
	holds its line already, the ground has none; the dog and what else lies there (Ground.Top) is meant here.

		Ink(x, z, more?) -> lowest y an eye may have there, or nil: nothing near. As if a ball as thick as the line rolled over the skin,
			beside it as well; more = studs thicker: what will be near soon
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)

local DOG, REST = 1.5 * 1.35, 0.6 * 1.35 -- the thickest line of Kit/hound* and of everything else (Craft.toon), where it is thickest
local AIR = 0.45

local RING: { { number } } = { { 0, 0, 1 } } -- places in the ball: across, and how high it is there
for i = 0, 7 do
	local a = i / 8 * 2 * math.pi
	local far = if i % 2 == 0 then 0.94 else 0.6
	table.insert(RING, { math.cos(a) * far, math.sin(a) * far, math.sqrt(1 - far * far) })
end

return function(x: number, z: number, more: number?): number?
	local best: number? = nil
	for i = 1, 2 do
		local fn: any, r =
			if i == 1 then Dog.top else Ground.Top, (if i == 1 then DOG else REST) + AIR + (more or 0)
		for _, at in RING do
			local top = fn(x + at[1] * r, z + at[2] * r)
			if top then
				local low = top + at[3] * r
				if not best or low > best then
					best = low
				end
			end
		end
	end
	return best
end
