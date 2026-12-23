--[[
	Glitter: the weather on a sticker. Whoever wears a coat brings it along into the book: every few seconds it goes over
	her card, each coat in its own way: lightning blinks, snow falls and sways, sprinkles drop and bounce, a comet crosses.

		Glitter(ctx, coat, size, phase?) -> Frame      fills its parent; at the edge a piece shrinks to nothing, because a frame that
		                                               leans (a sticker does) cuts nothing off

	With reduced motion one still picture in the corner.
]]

local Sight = require(script.Parent.Sight)

type Any = any

local sin, cos, pi = math.sin, math.cos, math.pi
local RUN, REST = 1.7, 2.6

local function hill(u: number): number
	return sin(math.clamp(u, 0, 1) * pi)
end

-- path(i, u, k) -> x, y (0 to 1 of the card), scale (0 = away), degrees; k = share of the piece in the row
local WAYS: { [string]: Any } = {
	thunder = function(i, u)
		local on = (u * 3.2 - i * 0.55) % 1.6
		return 0.12 + 0.27 * (i * 2 % 4),
			0.2 + 0.18 * (i % 3),
			if on > 0 and on < 0.32 then 1.25 else 0,
			12 * (i % 3 - 1)
	end,
	frost = function(i, u, k)
		return 0.15 + 0.7 * k + 0.07 * sin(u * 8 + i),
			-0.15 + 1.3 * ((u * 0.9 + i * 0.37) % 1),
			0.8 * hill(u),
			u * 200 + i * 40
	end,
	rainbow = function(i, u)
		local s = u * 1.4 - i * 0.1
		return 0.5 - 0.62 * cos(math.clamp(s, 0, 1) * pi), 0.85 - 0.72 * hill(s), hill(s), 90 * s - 45
	end,
	golden = function(i, u, k)
		return 0.12 + 0.26 * (i * 3 % 4), 0.14 + 0.72 * k, 0.95 * hill(u * 2 - k), 0
	end,
	shadow = function(i, u, k)
		return 0.15 + 0.7 * k, 1.1 - 1 * u - 0.1 * (i % 2), 1.1 * hill(u), 20 * sin(u * 6 + i)
	end,
	candy = function(i, u, k)
		local s = math.clamp(u * 1.5 - 0.4 * k, 0, 1)
		local y = if s < 0.5 then 4 * s * s else 1 - 0.8 * hill((s - 0.5) * 2) * 0.35
		return 0.14 + 0.24 * (i * 2 % 4), -0.15 + 1.02 * y, if u >= 0.98 then 0 else 0.85, s * 260 + i * 30
	end,
	comet = function(i, u)
		local s = u * 1.8 - i * 0.24
		return 1.15 - 1.3 * s, -0.1 + 0.32 * (i - 1) * 0.6 + 0.7 * s, if s > 0 and s < 1 then 1.2 else 0, 0
	end,
	aurora = function(i, u, k)
		return -0.1 + 1.2 * ((u + k) % 1),
			0.2 + 0.1 * sin(u * 9 + i * 1.7),
			1.1 * hill(u),
			10 * sin(u * 9 + i)
	end,
	ember = function(i, u, k)
		local s = (u * 1.3 + k) % 1
		return 0.15 + 0.7 * k + 0.05 * sin(u * 14 + i),
			1.1 - 1.2 * s,
			0.8 * (1 - s) * hill(u) * (1 + 0.3 * sin(u * 40 + i)),
			0
	end,
	prism = function(_, u, k)
		local a = k * 2 * pi + 0.6
		local r = if u < 0.5 then 0.42 + 0.5 * (1 - u * 2) else 0.42
		return 0.5 + r * cos(a),
			0.5 + r * sin(a),
			if u < 0.86 then 0.9 * math.min(1, u * 5) else 0,
			360 * u * (1 - u)
	end,
}

return function(ctx: Any, coat: string, size: number, phase: number?): Any
	local UI = ctx.UI
	local way = WAYS[coat]
	local pieces: { Any } = {}
	local children: { Any } = {}
	local still = not ctx.Prefs.Motion()
	local count = if still then 1 else 4
	for i = 1, count do
		local scale = UI.Make("UIScale", { Scale = if still then 0.9 else 0 })
		local icon = UI.Icon(Sight.ICONS[coat], {
			Name = "Bit",
			Size = 22,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(16, 16),
			Children = scale,
		})
		pieces[i] = { icon, scale }
		children[i] = icon
	end
	if not still then
		local time = -(phase or 0) - 0.5
		local resting = false
		UI.Motion.run(function(dt)
			time += dt
			local u = time % (RUN + REST) / RUN
			if time < 0 or u > 1 then
				if not resting then
					resting = true
					for _, piece in pieces do
						piece[1].Visible = false
					end
				end
				return true
			end
			resting = false
			for i, piece in pieces do
				local x, y, scale, turn = way(i, u, (i - 0.5) / count)
				scale *= math.clamp(math.min(x, 1 - x, y, 1 - y) / 0.13, 0, 1)
				local seen = scale > 0.05
				piece[1].Visible = seen
				if seen then
					piece[1].Position = UDim2.fromOffset(x * size, y * size)
					piece[1].Rotation = turn
					piece[2].Scale = scale
				end
			end
			return true
		end)
	end
	return UI.Make("Frame", {
		Name = "Weather_" .. coat,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
		Children = children,
	})
end
