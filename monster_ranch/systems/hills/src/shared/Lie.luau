--!strict
--[[
	Lie: where a Hill lies as ground, and where one is put when it moves. Server and client ask the same.

		Lie.into(row, x, z) -> x, z                  from the world into its frame
		Lie.lies(awake, now) -> boolean              is the one that is awake lying in its bed just now?
		Lie.over(row, awake, now, x, z, up?) -> studs | nil      what Land:RegisterTop wants, within Lie.FAR of its middle;
		                                       awake = state global.Hills.awake
		Lie.top(awake, now, x, z, up?) -> studs | nil     the same, of all of them
		Lie.breath(now) -> studs                     how far its back is up at this moment
		Lie.beside(row, form, x, z, out) -> x, z     the nearest place outside it, in the world; x, z in its frame
]]

local Config = require(script.Parent.Config)
local Event = require(script.Parent.Event)
local Form = require(script.Parent.Form)
local Forms = require(script.Parent.Forms) :: any

type Any = any

local Lie = { FAR = 161 } -- so far from its middle its paws may reach

function Lie.into(row: Any, x: number, z: number): (number, number)
	local a = math.rad(row.turn)
	local c, s = math.cos(a), math.sin(a)
	local dx, dz = x - row.x, z - row.z
	return dx * c - dz * s, dx * s + dz * c
end

-- It stands up and lies down again within the first seconds; as a house it has left its bed.
function Lie.lies(awake: Any, now: number): boolean
	if not awake then
		return true
	elseif awake.size < 3 or awake.mood == "home" then
		return false
	elseif awake.mood == "wake" then
		local t = now - awake.at
		return t < Config.UP[1] or t > Config.UP[2]
	end
	return true
end

function Lie.breath(now: number): number
	return math.sin(now % 6 / 6 * 2 * math.pi) * 1.1
end

-- up(key): this one is out for a walk (shared/Round).
function Lie.over(
	row: Any,
	awake: Any,
	now: number,
	x: number,
	z: number,
	up: ((string) -> boolean)?
): number?
	local fx, fz = Lie.into(row, x, z)
	local y = Form.feet(Forms[row.form], fx, fz)
	if y <= 0 or awake and awake.key == row.key and not Lie.lies(awake, now) or up and up(row.key) then
		return nil
	end
	return y + (row.y or 0) + Lie.breath(now)
end

function Lie.top(awake: Any, now: number, x: number, z: number, up: ((string) -> boolean)?): number?
	for _, row in Config.Rows do
		local dx, dz = x - row.x, z - row.z
		local y = if dx * dx + dz * dz < Lie.FAR * Lie.FAR then Lie.over(row, awake, now, x, z, up) else nil
		if y then
			return y
		end
	end
	return nil
end

function Lie.beside(row: Any, form: Any, x: number, z: number, out: number): (number, number)
	local mx, mz = form.middle[1], form.middle[2]
	local dx, dz = x - mx, z - mz
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 1 then
		dx, dz, d = 0, 1, 1
	end
	dx, dz = dx / d, dz / d
	-- Outwards until neither body nor head nor a paw is under the feet.
	local far = d
	while far < 220 and Form.feet(form, mx + dx * far, mz + dz * far) > 0 do
		far += 4
	end
	return Event.world(row, mx + dx * (far + out), mz + dz * (far + out))
end

return Lie
