--[[
	Toss: how hard to throw a body so that it comes down there. The same sums as Mount's Motion, coarser: how long it is in the air, and how much
	of its speed the air takes meanwhile. From a stand; whoever has a speed already takes it off before Mount:Fling.

		Toss(size, dx, dz, up, vy, most) -> vx, vz, seconds       over dx, dz, and up studs higher; most = studs a second at most
]]

local Feel = require(game:GetService("ReplicatedStorage").Systems.Mount.Config)

return function(
	size: number,
	dx: number,
	dz: number,
	up: number,
	vy: number,
	most: number
): (number, number, number)
	local feel = Feel.FEEL[size + 1]
	local y, t, v = 0, 0, vy
	while t < 3 and (v > 0 or y > up) do
		local g = Feel.GRAVITY * (if v < 0 then Feel.DROP elseif v < feel.jump * 1.02 then Feel.CUT else 1)
		v = math.max(v - g / 60, -feel.fall)
		y += v / 60
		t += 1 / 60
	end
	local far = math.sqrt(dx * dx + dz * dz)
	if far < 1e-3 then
		return 0, 0, t
	end
	local speed = math.min(far / t + feel.stop * 0.12 * t / 2, most)
	return dx / far * speed, dz / far * speed, t
end
