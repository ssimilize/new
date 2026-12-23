--[[
	Lens: a lump that hit the flyer also hits the picture. A bit of it sticks to the glass, beside the middle so that the way
	stays in sight, leaves its colour, slides down in twelve pictures a second and drops off.
	Listens to Flight.Hit; without the flight it does nothing.
]]

type Any = any

local STAY = 1.9 -- seconds
local MOST = 2 -- at once
local DEEP = 7 -- studs in front of the camera

local Lens = {}

function Lens.Start(ctx: any)
	local kit, stage = ctx.World.Kit, ctx.Stage
	local bits: { Any } = {}
	local count = 0

	local function drop(index: number)
		kit:Drop(table.remove(bits, index).thing)
	end

	ctx.Cue:Subscribe("Flight.Hit", function(hit: Any)
		if hit.hazard ~= "lump" then
			return
		end
		count += 1
		if #bits >= MOST then
			drop(1)
		end
		if stage and stage.Sound then
			stage.Sound:Play("splat")
		end
		table.insert(bits, {
			thing = kit:Put("clay/splat", CFrame.new(0, -4000, 0), { scale = 0.3, shadow = false }),
			at = 0,
			-- From the side on which it touched him; two never cover each other.
			side = if (hit.x or 0) > 0 then 1 else -1,
			high = 1.6 + 1.5 * (count % 2),
			turn = count * 2.1,
		})
	end)

	ctx:OnStep(function(dt: number)
		local camera = workspace.CurrentCamera
		for index = #bits, 1, -1 do
			local bit = bits[index]
			bit.at += dt
			if bit.at >= STAY then
				drop(index)
				continue
			end
			local t = math.floor(bit.at * 12) / 12
			local slide = 9 * math.max(0, t - 0.5) ^ 2
			-- Half the height of the picture at this depth, whatever the camera's angle.
			local half = DEEP * math.tan(math.rad(camera.FieldOfView) / 2)
			bit.thing:PivotTo(
				camera.CFrame
					* CFrame.new(bit.side * half * 1.05, half * 0.18 * bit.high - slide, -DEEP)
					* CFrame.Angles(0, 0, bit.turn + 0.3 * t)
			)
		end
	end, { name = "WorldClay.Lens" })

	ctx.Bin:Add(function()
		for index = #bits, 1, -1 do
			drop(index)
		end
	end)
	return bits
end

return Lens
