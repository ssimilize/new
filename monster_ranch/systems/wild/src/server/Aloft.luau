--!native
--[[
	Aloft: how a member gets to its place that is not on the ground, stays there and comes down (shared/Perches; Habits.up and .bed).
	It carries `perch` = { spot, act, state, at, till, bed }; state: go (on foot, until it stands before it), leap, on, off, fly.

		Aloft.Up(life, h, m, now) -> boolean        a free place for it? Then it goes there
		Aloft.Bed(life, h, m, now) -> boolean       the same for its sleep
		Aloft.Put(h, m, now, bed, seconds)          it is there already (somebody comes near a herd for the first time)
		Aloft.Step(life, h, m, now, dt) -> boolean  true as long as this decides what it does
		Aloft.Off(m)                                something else wants it: down at once, it stands before its place
		Aloft.Near(m, far, p) -> boolean            may it notice this player? Up there only who comes right under it
]]

local sqrt, min, atan2 = math.sqrt, math.min, math.atan2

local Aloft = {}

local LEAP = 0.5 -- seconds from the ground to its place
local COMET = 120 -- studs a second

local Life: any
function Aloft.Attach(life)
	Life = life
end

local function free(h, list, m): any
	for _, spot in list or {} do
		local by = spot.by
		if by and (by.gone or not by.perch or by.perch.spot ~= spot) then
			spot.by, by = nil, nil
		end
		if
			not by
			and (not spot.most or m.size <= spot.most)
			and not (spot.key and h.life.env.Gone and h.life.env.Gone(spot.key))
		then
			return spot
		end
	end
	return nil
end

local function take(m, spot, act: string, state: string, now: number, bed: boolean?)
	spot.by = m
	m.perch = { spot = spot, act = act, state = state, at = now, till = 0, bed = bed or false }
	return m.perch
end

local function places(h, m, bed: boolean?): any
	local found = h.perches
	if not found then
		return nil
	elseif bed then
		return if m.habit.bed then found.bed else nil
	end
	return if m.habit.up and found.up then found.up[m.size] else nil
end

local function stay(life, m): number
	local long = m.habit.up.stay
	return long[1] + life.rng:Next() * (long[2] - long[1])
end

function Aloft.Up(_life, h, m, now: number): boolean
	if now < (m.rested or 0) or m.notice or h.alone then
		return false
	end
	local spot = free(h, places(h, m), m)
	if not spot then
		return false
	end
	take(m, spot, m.habit.up.act, "go", now)
	Life.Go(m, spot.ox, spot.oz, Life.Walks(m) * 1.6, "stand", spot.r, 0.2)
	return true
end

function Aloft.Bed(_life, h, m, now: number): boolean
	local spot = free(h, places(h, m, true), m)
	if not spot then
		return false
	end
	local perch = take(m, spot, m.habit.bed, "go", now, true)
	if spot.high then
		perch.state = "fly"
		Life.Halt(m)
	else
		Life.Go(m, spot.ox, spot.oz, Life.Walks(m) * 1.3, "yawn", spot.r, 2.2)
	end
	return true
end

function Aloft.Put(h, m, now: number, bed: boolean, seconds: number): boolean
	local spot = free(h, places(h, m, bed), m)
	if not spot then
		return false
	end
	local perch = take(m, spot, if bed then m.habit.bed else m.habit.up.act, "on", now, bed)
	perch.till = now + seconds
	m.x, m.z, m.r, m.v = spot.x, spot.z, spot.r, 0
	Life.Halt(m)
	Life.Say(m, perch.act)
	return true
end

function Aloft.Off(m)
	local perch = m.perch
	if not perch then
		return
	end
	local spot = perch.spot
	m.perch, spot.by = nil, nil
	Life.Halt(m)
	m.face, m.v = nil, 0
	if not m.held and not spot.high and perch.state ~= "go" then
		m.x, m.z, m.tell = spot.ox, spot.oz, 3
	end
end

function Aloft.Near(m, far: number, p): boolean
	local perch = m.perch
	if not perch or perch.state == "go" then
		return true
	end
	return not perch.bed and not perch.spot.high and p.speed < 12 and far < 0.9 * m.studs + 0.6 * p.studs + 4
end

local function fly(m, x: number, z: number, dt: number): boolean
	local dx, dz = x - m.x, z - m.z
	local far = sqrt(dx * dx + dz * dz)
	local step = COMET * dt
	if far <= step then
		m.x, m.z, m.tell = x, z, 3
		return true
	end
	m.x += dx / far * step
	m.z += dz / far * step
	m.r = atan2(-dx, -dz)
	m.v = 0
	Life.Say(m, "comet")
	m.tell = 3
	return false
end

function Aloft.Step(life, h, m, now: number, dt: number): boolean
	local perch = m.perch
	if not perch then
		return false
	end
	local spot, state = perch.spot, perch.state
	if (perch.bed and not h.asleep) or (not perch.bed and (h.asleep or h.scene or h.trip)) then
		if state == "on" and perch.bed and now <= (m.bedAt or 0) then
			return true -- the others are up already
		elseif state == "go" or not perch.bed then
			Aloft.Off(m)
			return false
		elseif state ~= "home" and state ~= "off" then
			perch.state, perch.at = if spot.high then "home" else "off", now
			state = perch.state
		end
	end
	if state == "go" then
		if life:Carry(m, dt, now) then
			perch.state, perch.at, perch.x, perch.z = "leap", now, m.x, m.z
		end
	elseif state == "leap" then
		local k = min(1, (now - perch.at) / LEAP)
		m.x, m.z = perch.x + (spot.x - perch.x) * k, perch.z + (spot.z - perch.z) * k
		m.r, m.tell = spot.r, 3
		Life.Say(m, perch.act)
		if k >= 1 then
			perch.state, perch.till = "on", if perch.bed then math.huge else now + stay(life, m)
		end
	elseif state == "on" then
		m.v = 0
		if now > perch.till or spot.key and life.env.Gone and life.env.Gone(spot.key) then
			perch.state, perch.at = "off", now
		end
	elseif state == "off" then
		local k = min(1, (now - perch.at) / LEAP)
		m.x, m.z, m.tell = spot.x + (spot.ox - spot.x) * k, spot.z + (spot.oz - spot.z) * k, 3
		Life.Say(m, "hop")
		if k >= 1 then
			local rest = if m.habit.up then m.habit.up.rest else nil
			m.rested = now + (if rest then rest[1] + life.rng:Next() * (rest[2] - rest[1]) else 0)
			m.up, m.till = true, now + 0.4
			Aloft.Off(m)
		end
	elseif state == "fly" then
		if fly(m, spot.x, spot.z, dt) then
			m.r, perch.state, perch.till = spot.r, "on", math.huge
			Life.Say(m, perch.act)
		end
	elseif state == "home" then
		-- One after the other they let go and fall into the meadow.
		if not perch.x then
			local a = m.luck * 6.28
			perch.x, perch.z = h.x + math.sin(a) * h.r * 0.4, h.z + math.cos(a) * h.r * 0.4
		end
		if fly(m, perch.x, perch.z, dt) then
			Aloft.Off(m)
			m.up, m.till = true, now + 1.6
			Life.Say(m, "tumble")
			m.after = "tumble"
		end
	end
	return m.perch ~= nil or state == "home"
end

return Aloft
