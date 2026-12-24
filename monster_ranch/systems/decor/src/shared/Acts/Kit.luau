--[[
	What several acts share. `p` = Piece, `who` = Guest; both headers say what they can do.

		An act: { idle = { [part] = movements }, start(p), step(p, dt, beat), stop(p),
		          touch(p, who)      a player walked into it or put a finger on it (who may be far away: then it plays alone)
		          pet(p, who)        a small pet plays with it; without this it is `touch`
		          giant(p, who) }    a giant stepped on it; without this it is pressed flat and pops up again
		movements: bob sway nod swing spin roll hop breathe, period, phase (as in World.Life)
]]

local Kit = {}

local TAU = 2 * math.pi

-- Along points of the piece's frame, looking ahead. share -> CFrame in the world.
function Kit.path(p: any, points: { Vector3 }): (number) -> CFrame
	local lengths, sum = {}, 0
	for index = 2, #points do
		local long = (points[index] - points[index - 1]).Magnitude
		lengths[index] = long
		sum += long
	end
	local function at(share: number): Vector3
		local far = math.clamp(share, 0, 1) * sum
		for index = 2, #points do
			if far <= lengths[index] or index == #points then
				return points[index - 1]:Lerp(points[index], math.min(1, far / lengths[index]))
			end
			far -= lengths[index]
		end
		return points[#points]
	end
	return function(share)
		local here, ahead = at(share), at(math.min(1, share + 0.03))
		if (ahead - here).Magnitude < 0.01 then
			here, ahead = at(share - 0.03), here
			return p.At * (CFrame.lookAt(here, ahead).Rotation + ahead)
		end
		local flat = Vector3.new(ahead.X, here.Y + (ahead.Y - here.Y) * 0.5, ahead.Z)
		return p.At * CFrame.lookAt(here, flat)
	end
end

-- Sliding: slow at the start, fast at the end.
function Kit.slide(p: any, who: any, climb: { Vector3 }, slope: { Vector3 }, out: Vector3)
	p:Busy(1)
	local up, down = Kit.path(p, climb), Kit.path(p, slope)
	who:Ride(
		function(share)
			if share < 0.35 then
				return up(share / 0.35)
			end
			return down(((share - 0.35) / 0.65) ^ 1.7)
		end,
		2.8,
		{
			out = p:Spot(out.X, out.Y, out.Z),
			done = function(cut)
				if not cut then
					p:Burst("dust", out, { size = 0.8 })
					who:Do("cheer", 1.4)
				end
			end,
		}
	)
	p:After(1, function()
		p:Sound("slide")
	end)
end

-- Sits on a part and goes where it goes.
function Kit.sit(p: any, who: any, name: string, seat: CFrame, seconds: number, options: any?)
	local o = options or {}
	who:Ride(function()
		return p:Frame(name) * seat
	end, seconds, { act = o.act, out = o.out, done = o.done })
end

-- A part turns by itself: quick at first, then slower until it stands where it was. turns = how often.
function Kit.whirl(p: any, name: string, turns: number, seconds: number, done: any?)
	p:Run(seconds, function(share)
		local gone = 1 - (1 - share) ^ 2.6
		p:Shift(name, CFrame.Angles(0, gone * turns * TAU, 0))
	end, function()
		p:Shift(name, nil)
		if done then
			done()
		end
	end)
end

-- Hops from thing to thing: stops = { { part, note } }. Each one goes down under the paws and rings.
function Kit.tune(
	p: any,
	who: any,
	names: { string },
	notes: { number },
	top: number,
	pressed: (string, number) -> ()
)
	local step = 0.32
	for index, note in notes do
		p:After(step * index, function()
			local name = names[(note - 1) % #names + 1]
			pressed(name, note)
			p:Note(note)
		end)
	end
	p:Busy(step * (#notes + 1))
	if who:Near(p) then
		who:Ride(function(share)
			local at = share * #notes
			local index = math.clamp(math.ceil(at), 1, #notes)
			local before = notes[math.max(1, index - 1)]
			local from = p:Frame(names[(before - 1) % #names + 1]).Position
			local to = p:Frame(names[(notes[index] - 1) % #names + 1]).Position
			local s = math.clamp(at - (index - 1), 0, 1)
			local here = from:Lerp(to, s) + Vector3.new(0, top + 7 * s * (1 - s), 0)
			return p.At.Rotation * CFrame.Angles(0, math.pi, 0) + here
		end, step * #notes + 0.1, { act = "stand", out = p:Spot(0, 0, p.Size) })
	end
end

-- Everybody near does something, one after the other.
function Kit.all(p: any, far: number, seconds: number, act: any, delay: number?): number
	return p.stage.gather(p, far * p.Scale, seconds, function(guest, index)
		p:After((delay or 0.12) * index, function()
			if type(act) == "function" then
				act(guest, index)
			else
				guest:Do(act, seconds)
			end
		end)
	end)
end

-- Looks after somebody: a part turns slowly towards the nearest one. How far it turned is remembered in p.State[name].
function Kit.watch(p: any, name: string, dt: number, options: any?)
	local o = options or {}
	local star = p:Star(o.far or 40)
	local state = p.State[name] or {}
	p.State[name] = state
	local yaw, pitch = state.yaw or 0, state.pitch or 0
	local wantYaw, wantPitch = 0, 0
	if star then
		local at = p.At * p.parts[name].rest.Position
		local way = p.At:VectorToObjectSpace(star - at)
		wantYaw = math.atan2(way.X, way.Z)
		wantPitch = -math.atan2(way.Y, math.max(2, math.sqrt(way.X ^ 2 + way.Z ^ 2)))
	end
	local most = o.most or math.pi
	wantYaw = math.clamp(wantYaw, -most, most)
	local off = (wantYaw - yaw + math.pi) % TAU - math.pi
	yaw += off * math.min(1, dt * (o.speed or 2.5))
	pitch += (math.clamp(wantPitch, -0.7, 0.7) - pitch) * math.min(1, dt * 2.5)
	if math.abs(yaw - (state.yaw or 9)) > 0.002 or math.abs(pitch - (state.pitch or 9)) > 0.002 then
		state.yaw, state.pitch = yaw, pitch
		p:Shift(name, CFrame.Angles(0, yaw, 0) * CFrame.Angles(if o.flat then 0 else pitch, 0, 0))
	end
end

-- Seats that swing to and fro under a point `high` above them.
function Kit.swing(p: any, who: any, seat: string, high: number, top: Vector3, seconds: number)
	p:Busy(seconds)
	p:Run(seconds, function(share, t)
		local wide = math.rad(34)
			* math.sin(math.min(1, share * 4) * math.pi / 2)
			* (1 - math.max(0, share - 0.75) * 4)
		p:Shift(seat, CFrame.Angles(wide * math.sin(t * 2.4), 0, 0))
	end, function()
		p:Shift(seat, nil)
	end)
	Kit.sit(p, who, seat, CFrame.new(top.X, top.Y - high, top.Z) * CFrame.Angles(0, math.pi, 0), seconds, {
		done = function(cut)
			if not cut then
				who:Do("cheer", 1.4)
			end
		end,
	})
	for index = 1, math.floor(seconds / 1.3) do
		p:After(index * 1.3 - 0.6, function()
			p:Sound(if index % 2 == 0 then "whoosh" else "creak", 0.9, 0.4)
		end)
	end
end

return Kit
