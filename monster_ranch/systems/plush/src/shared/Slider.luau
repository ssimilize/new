--!strict
--[[
	Slider: the mouse on the slider of the zip, as numbers. He is certain that it is he who pulls. Alone he moves nothing; somebody large takes the
	cord, and he never looks round. Nobody holds it: it takes him home again, and he digs his heels in.

	  Slider.what(out, speed, held) -> "tries" | "pulls" | "proud" | "slides"      speed = of `out`, a second; held = has somebody the cord
	  Slider.pose(what, t) -> { lean, up, along, squash }      lean in radians, + is the way he pulls; up, along in his own heights
	  Slider.TRY       seconds from one try to the next when he is alone
]]

local Slider = {}

Slider.TRY = 5

function Slider.what(out: number, speed: number, held: boolean): string
	if held then
		return if out > 0.97 or (out > 0.45 and math.abs(speed) < 0.002) then "proud" else "pulls"
	end
	return if out > 0.02 then "slides" else "tries"
end

function Slider.pose(what: string, t: number): { lean: number, up: number, along: number, squash: number }
	if what == "pulls" then
		-- Heave, and heave: two a second, he rises on his toes before each.
		local beat = math.sin(t * 2 * math.pi * 2)
		return {
			lean = 0.42 + 0.2 * beat,
			up = 0.05 * math.max(0, -beat),
			along = 0.05 * beat,
			squash = 1 - 0.07 * beat,
		}
	elseif what == "proud" then
		local hop = math.abs(math.sin(t * math.pi * 2.2))
		return { lean = -0.12, up = 0.24 * hop, along = 0, squash = 0.9 + 0.18 * hop }
	elseif what == "slides" then
		-- Leans against it with all he has. It does not notice.
		return { lean = 0.62 + 0.03 * math.sin(t * 23), up = 0, along = 0, squash = 0.94 }
	end
	-- Alone: spits into his hands, pulls until he trembles, sinks together, looks whether anybody saw.
	local u = t % Slider.TRY
	if u < 0.5 then
		return { lean = -0.18 * math.sin(u / 0.5 * math.pi / 2), up = 0, along = 0, squash = 1 }
	elseif u < 2.3 then
		local pull = math.min((u - 0.5) / 0.25, 1)
		return {
			lean = -0.18 + 0.7 * pull,
			up = 0,
			along = 0.02 * math.sin(u * 60) * pull,
			squash = 1 + 0.05 * pull,
		}
	elseif u < 3.4 then
		local sinks = math.sin((u - 2.3) / 1.1 * math.pi)
		return {
			lean = 0.52 * (1 - math.min((u - 2.3) / 0.4, 1)),
			up = 0,
			along = 0,
			squash = 1 - 0.18 * sinks,
		}
	end
	return { lean = 0, up = 0, along = 0, squash = 1 }
end

return Slider
