--!native
--[[
	Glory: what stays with her while she is awake. The film ends, but for the next seconds (Walker: AWAKE) her everyday aura is not
	all she has: what stood behind her under the other sky, the wings, the fan, the moon, the moth, stands behind her here too, and
	breathes. When she walks it folds until it is half as large, in the air it is no larger than she is; it closes by itself
	before she is herself again.

		piece.aura = Glory.of(piece)            last line of an awakening; the aura of its set goes on beside it
		piece.hold = { 1.12, 1.46 }             seconds of its short version (piece.far) between which all of it is open

	It is the short version itself, held at its best moment: nothing here is drawn twice. What the aura has too, a film leaves out
	when `kit.stays` is set.
]]
local Aura = script.Parent.Parent.Wear.aura

type Any = any
local V = Vector3.new
local cos, exp, max = math.cos, math.exp, math.max

local Glory = {}
local HOLD = { 1.12, 1.46 }
local FROM, OVER = 0.36, 2.2 -- where the short version begins to open, and where nothing of it is left
local LONG = 22.5 -- seconds; she is awake for 25
local PACE = 4.4
local ALOUD = 0.3 -- the strength of an aura from which it is meant
local MIDDLE = V(0, 2.2, 0)

-- The kit of the aura once more: everything put with it is nearer to her middle and smaller, by `zoom`.
local function near(kit: Any): Any
	local own: Any = { as = "far", stays = true, zoom = 1, middle = Vector3.zero }
	local calls: { [string]: Any } = {}
	local sizes: { [Any]: Vector3 } = {}
	function own.Put(_: Any, part: BasePart, cframe: CFrame, size: Vector3?)
		local zoom, middle = own.zoom, own.middle
		-- (what is hidden lies far below everything)
		if cframe.Position.Y > middle.Y - 200 then
			sizes[part] = sizes[part] or part.Size
			cframe -= (cframe.Position - middle) * (1 - zoom)
			size = (size or sizes[part]) * zoom
		end
		kit:Put(part, cframe, size)
	end
	return setmetatable(own, {
		__index = function(_, key)
			local value = kit[key]
			if type(value) ~= "function" then
				return value
			end
			-- (kit:Put(...) speaks to the kit, kit.mix(...) does not)
			calls[key] = calls[key]
				or function(first: Any, ...: any): ...any
					if first == own then
						return value(kit, ...)
					end
					return value(first, ...)
				end
			return calls[key]
		end,
	})
end

function Glory.of(piece: Any): Any
	local aura: Any = require((Aura :: Any)[piece.set])
	local hold = piece.hold or HOLD
	local budget = aura.budget or {}
	return {
		id = piece.id .. "_glory",
		slot = "aura",
		name = piece.name,
		set = piece.set,
		tier = piece.tier,
		channels = aura.channels,
		budget = {
			particles = (budget.particles or 0) + 14,
			parts = (budget.parts or 0) + (piece.far and piece.far.budget and piece.far.budget.parts or 12),
			lights = budget.lights,
		},
		start = function(kit: Any): Any
			return { kit = kit, aura = aura.start(kit), clock = 0, sway = 0, at = FROM, open = false }
		end,
		step = function(state: Any, dt: number)
			local kit = state.kit
			state.aura.kit = kit
			aura.step(state.aura, dt)
			local loud = kit.strength > ALOUD
			state.clock = if loud then state.clock + dt elseif kit.strength <= 0.01 then 0 else state.clock
			local want = loud and state.clock < LONG
			if want and not state.kit2 then
				-- Its drawings are there since the film; until then they are nobody's burden.
				state.kit2 = near(kit)
				task.spawn(function()
					local film = piece.start(state.kit2)
					film.kit = state.kit2
					state.film = film
				end)
			end
			local film = state.film
			if not film then
				return
			end

			local own = state.kit2
			local speed = kit:Feel()
			local floor, feet = kit.hero.Floor, kit.hero:Feet().Position
			local air = floor == nil or feet.Y - floor > 2.5
			local zoom = if air then 0.42 elseif (speed or 0) > 3 then 0.52 else 1
			own.zoom += (zoom - own.zoom) * (1 - exp(-dt * 5))
			own.middle = feet + MIDDLE

			if want then
				if not state.open then
					state.open, state.at, state.sway, film.done = true, FROM, 0, nil
				end
				if state.at < hold[1] and state.sway == 0 then
					state.at += dt
				else
					state.sway += dt
					state.at = hold[1] + (hold[2] - hold[1]) * 0.5 * (1 - cos(state.sway * PACE))
				end
			elseif state.open then
				state.at = max(state.at, hold[1]) + dt
				if state.at > OVER then
					state.open = false
				end
			else
				return
			end
			film.t = state.at
			piece.step(film, 0)
		end,
		stop = function(state: Any)
			if aura.stop then
				aura.stop(state.aura)
			end
			if piece.stop and state.film then
				piece.stop(state.film)
			end
		end,
	}
end

return Glory
