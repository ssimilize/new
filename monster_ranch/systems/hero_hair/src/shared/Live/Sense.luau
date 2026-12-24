--!native
--[[
	Sense: what an effect on her head knows of her.

		Sense.felt(kit, "star", ...)   seconds since that happened to her, if it was the last thing that did
		Sense.once(s, "bite", when)    true in the one step in which `when` (seconds, or nil) passes 0
		Sense.clock(kit)               the clock the bones of the same piece go by (Build/Act: s.time)
		Sense.pace(s, at, dt)          how fast a place moves, smoothed; keeps what it needs in s
		Sense.sound(kit, name, much)   heard from her own head only
]]

local Sense = {}

function Sense.felt(kit: any, ...: string): number?
	local alive = kit.hero._alive
	local mood = alive and alive.mood
	if not mood or not mood.event then
		return nil
	end
	for _, name in { ... } do
		if mood.event == name then
			return mood.time - mood.felt
		end
	end
	return nil
end

function Sense.once(s: any, key: string, when: number?): boolean
	local was = s[key]
	s[key] = when
	return when ~= nil and when >= 0 and (was == nil or was < 0)
end

function Sense.clock(kit: any): number
	local sway = kit.hero._sway
	return if sway then sway.time else kit.time
end

function Sense.pace(s: any, at: Vector3, dt: number): Vector3
	local now = if s._was and dt > 0 then (at - s._was) / dt else Vector3.zero
	s._was = at
	if now.Magnitude > 200 then
		now = Vector3.zero
	end
	s._pace = (s._pace or now):Lerp(now, 1 - math.exp(-dt * 9))
	return s._pace
end

function Sense.sound(kit: any, name: string, much: number)
	if kit.own and kit.stage then
		kit.stage.Sound:Play(name, { volume = much })
	end
end

return Sense
