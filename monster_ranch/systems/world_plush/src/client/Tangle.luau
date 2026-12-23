--[[
	Tangle: a ball of yarn that hit the flyer leaves its thread in the picture: loops of it hang on the glass, beside the
	middle so that the way stays in sight, sway, are pulled tight and jump off with a twang.
	Listens to Flight.Hit; without the flight it does nothing.
]]

type Any = any

local STAY = 1.8 -- seconds
local PULL = 1.45 -- when it is pulled tight
local MOST = 2 -- at once
local DEEP = 7 -- studs in front of the camera

local Tangle = {}

function Tangle.Start(ctx: any)
	local kit, stage = ctx.World.Kit, ctx.Stage
	local bits: { Any } = {}
	local count = 0

	local function play(name: string)
		if stage and stage.Sound then
			stage.Sound:Play(name)
		end
	end
	local function drop(index: number)
		kit:Drop(table.remove(bits, index).thing)
	end

	ctx.Cue:Subscribe("Flight.Hit", function(hit: Any)
		if hit.hazard ~= "yarn" then
			return
		end
		count += 1
		if #bits >= MOST then
			drop(1)
		end
		play("bounce")
		table.insert(bits, {
			thing = kit:Put("plush/tangle", CFrame.new(0, -4000, 0), { scale = 0.55, shadow = false }),
			at = 0,
			side = if (hit.x or 0) > 0 then 1 else -1,
			high = if count % 2 == 0 then 0.35 else -0.2,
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
			if bit.at >= PULL and not bit.pulled then
				bit.pulled = true
				play("plink")
			end
			local t = bit.at
			-- Half the height of the picture at this depth, whatever the camera's angle.
			local half = DEEP * math.tan(math.rad(camera.FieldOfView) / 2)
			local away = math.max(0, t - PULL) / (STAY - PULL)
			local swing = 0.35 * math.exp(-1.6 * t) * math.sin(t * 11)
			bit.thing:PivotTo(
				camera.CFrame
					* CFrame.new(
						bit.side * half * (1.08 + 2.4 * away * away),
						half * (bit.high + 0.1 * math.sin(t * 6)),
						-DEEP
					)
					* CFrame.Angles(0, if bit.side > 0 then 0 else math.pi, bit.side * (swing + away * 1.2))
			)
		end
	end, { name = "WorldPlush.Tangle" })

	ctx.Bin:Add(function()
		for index = #bits, 1, -1 do
			drop(index)
		end
	end)
	return bits
end

return Tangle
