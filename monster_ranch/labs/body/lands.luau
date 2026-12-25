--[[
	Lands: she stands at 150 places of a land in every size: does the eye look down at the ground (steep), is a thing before it (blind), is it in one?

		LAND=plush lune run labs/body/lands          toon, plush or jelly; the first six bad places with the reason
]]
local bench = require("./bench")
local Rules, solids, height, FRAME, Sight = bench.Rules, bench.solids, bench.height, bench.FRAME, bench.Sight
local V3 = bench.roblox.Vector3.new
local Seats = bench.Loader.get("Systems.Mount.Seats")
local Lands = bench.Loader.get("Content.Lands")
local cx, cz =
	({ toon = 0, plush = -1300, jelly = 0 })[bench.land], ({ toon = 0, plush = 0, jelly = 1300 })[bench.land]
print("land", bench.land, "middle", cx, cz)
local seed = 7
local function r()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end
for _, one in { { 0, 2, "kitten" }, { 1, 8, "horse" }, { 2, 26, "house" }, { 3, 96, "hill" } } do
	local steep, blind, inside, n, list, sum = 0, 0, 0, 0, {}, 0
	while n < 150 do
		local x, z = cx + (r() - 0.5) * 1300, cz + (r() - 0.5) * 1300
		local tall = one[2]
		local y = height(x, z)
		local px, pz = solids:Push(x, z, 0.27 * tall, y + tall * 0.3, y + tall * 0.92, tall)
		if (px - x) ^ 2 + (pz - z) ^ 2 > 1 then
			continue
		end -- she could not stand there
		n += 1
		local yaw = r() * 6.28
		local seats = if one[1] >= 2 then Seats.staticat else nil
		local ride = bench.start(
			{
				at = V3(x, y, z),
				yaw = yaw,
				size = one[1],
				tall = tall,
				speed = 0,
				moving = false,
				critter = {},
				seats = Seats.staticat,
				hull = Sight.hull("staticat", one[1] + 1),
				head = if one[1] >= 2 then V3(0, 0.95, -0.28) * tall else nil,
			},
			{},
			{}
		)
		local cframe, fov, focus
		for _ = 1, 200 do
			cframe, fov, focus = ride.step(FRAME)
		end
		local eye = cframe.Position
		local down = -math.deg(math.asin(cframe.LookVector.Y))
		sum += down
		local why = {}
		local wish = -math.deg(math.asin(ride.clean.LookVector.Y))
		if down > 28 then
			steep += 1
			table.insert(
				why,
				string.format(
					"down %.0f, before the guard %.0f, share %.2f lift %.0f, eye %.1f from her, before %.1f, ground there %.1f, eye %.1f, she %.1f",
					down,
					wish,
					ride.eye.share,
					ride.eye.lift,
					(eye - focus).Magnitude,
					(ride.clean.Position - focus).Magnitude,
					height(eye.X, eye.Z),
					eye.Y,
					y
				)
			)
		end
		-- a thing between the eye and her that is not glass
		local way = focus - eye
		local between
		solids:Cast(eye, way.Unit, way.Magnitude * 0.92, 0, function(thing, enter)
			if not thing.soft and not ride.eye.seeing[thing] then
				between = thing.recipe
				if enter <= 0 then
					inside += 1
					table.insert(why, "in " .. thing.recipe)
				end
			end
		end)
		if between then
			blind += 1
			table.insert(why, "behind " .. between)
		end
		if eye.Y < height(eye.X, eye.Z) + 0.3 then
			table.insert(why, "under the ground")
			inside += 1
		end
		if #why > 0 then
			table.insert(list, string.format("(%.0f, %.0f) yaw %.1f: %s", x, z, yaw, table.concat(why, ", ")))
		end
	end
	print(
		string.format(
			"%-7s steep %d, blind %d, inside %d of 150, mean down %.0f",
			one[3],
			steep,
			blind,
			inside,
			sum / n
		)
	)
	for i = 1, math.min(#list, 6) do
		print("    " .. list[i])
	end
end
