--!native
--[[
	Tools: what she has in her hands while she shows a monster its work, once (Packages/Wear/Jobs has the movements, shared/Kit/tools
	the things). They come with the stroke that needs them and are gone when it is over.

		local tools = Tools.new(ctx)
		tools:Begin(walker, place)      she starts to show the work of this place
		tools:Glides(walker)            whoever has nothing on her back sails down on a leaf; when she is down it flies on without her
		tools:Step(dt)                  every frame, after the walkers
		tools:Drop(walker?)             one, or all of them
		Tools.OF[place] = { row }       row = { thing, on, from, to, ... }

	A row: thing = toon/tool_<thing>; from, to = seconds of the job.
	  on = "right" "left"      in this fist: +Y where the thumb is, -Z along the arm. turn = CFrame in there
	  on = "both"              between the two fists, +X from the left one to the right one, upright. stretch = studs it is long as drawn:
	                           it reaches from hand to hand. to = "pivot": its -Y looks at the place `pivot` before her (feet, ahead,
	                           up), so that a paddle stirs around one place and a crank turns around its axle
	                           hangs: she hangs from it, and it stands over both fists as her arms go
	  on = "mouth"             before her lips, -Z ahead
	  spin                     radians a second around the arm    flies = Vector3 studs a second at the end of it (right, up, ahead)
]]

local Tools = {}
Tools.__index = Tools

local V3, CF, ANGLES = Vector3.new, CFrame.new, CFrame.Angles
local rad, clamp = math.rad, math.clamp

-- The middle of a closed fist in the space of its wrist, as Packages/Wear/Hand.HOLD has it: +Y the thumb, -Z the fingers' way.
local TURN = ANGLES(0, rad(46), 0)
local FIST = {
	right = TURN * CFrame.fromMatrix(V3(-0.15, -0.3, -0.01), V3(1, 0, 0), V3(0, 0, -1), V3(0, 1, 0)),
	left = TURN:Inverse() * CFrame.fromMatrix(V3(0.15, -0.3, -0.01), V3(1, 0, 0), V3(0, 0, -1), V3(0, 1, 0)),
}
local FLIES = 0.7 -- seconds
local GROWS = 0.09

Tools.OF = {
	garden = { { thing = "carrot", on = "both", from = 0.33, to = 1.6 } },
	mill = {
		{ thing = "sail", on = "right", from = 0, to = 1.55 },
		{ thing = "sail", on = "left", from = 0, to = 1.55 },
	},
	fetch = {
		{ thing = "loop", on = "right", from = 0, to = 0.42, spin = 15, flies = V3(0, 7, 26) },
		{ thing = "coil", on = "left", from = 0, to = 1.6 },
	},
	collector = { { thing = "armful", on = "both", from = 0.4, to = 1.6, turn = CF(0, 0.12, 0.1) } },
	post = {
		{ thing = "stamp", on = "right", from = 0, to = 0.72, turn = ANGLES(rad(-70), 0, 0) },
		{
			thing = "letter",
			on = "left",
			from = 0,
			to = 0.95,
			turn = CF(0, 0.12, -0.12),
			flies = V3(-2, 9, 14),
		},
	},
	oven = { { thing = "towel", on = "right", from = 0.86, to = 1.6 } },
	press = { { thing = "mallet", on = "right", from = 0, to = 1, turn = ANGLES(rad(-62), 0, 0) } },
	dye = { { thing = "paddle", on = "both", from = 0, to = 1.55, pivot = V3(0, 0.7, 1.25) } },
	rain = { { thing = "can", on = "both", from = 0, to = 1.05, turn = ANGLES(rad(-34), 0, 0) } },
	dynamo = { { thing = "crank", on = "both", from = 0, to = 1.12, pivot = V3(0, 2.1, 1.75) } },
	copier = { { thing = "dolls", on = "both", from = 0.02, to = 1.55, stretch = 2 } },
	tower = { { thing = "horn", on = "mouth", from = 0, to = 1 } },
	leaf = { { thing = "leaf", on = "both", hangs = true, from = 0, to = math.huge, flies = V3(-3, 9, 16) } },
}

function Tools.new(ctx: any): any
	return setmetatable({ ctx = ctx, shows = {} }, Tools)
end

function Tools:Begin(walker: any, place: string)
	self:Drop(walker)
	local rows = Tools.OF[place]
	if not rows then
		return
	end
	local names, things = {}, {}
	for i, row in rows do
		names[i] = "toon/tool_" .. row.thing
		things[i] = { row = row }
	end
	self.ctx.World.Kit:Expect(names)
	self.shows[walker] = { time = 0, act = "job" .. place, things = things }
end

function Tools:Glides(walker: any)
	local by, open = walker:Glide()
	local show = self.shows[walker]
	local leaf = show and show.act == "jobleaf"
	if by == "leaf" and walker.Legs and not self.expects then
		self.expects = true -- made before she jumps
		self.ctx.World.Kit:Expect({ "toon/tool_leaf" })
	end
	if open and by == "leaf" and not leaf then
		self:Begin(walker, "leaf")
		self.shows[walker].leaf = true
	elseif leaf and not open and show.leaf then
		show.leaf = false
		local one = show.things[1]
		one.row = table.clone(one.row)
		one.row.to = show.time
	end
end

function Tools:Drop(walker: any?)
	for who, show in self.shows do
		if not walker or who == walker then
			for _, one in show.things do
				if one.body then
					self.ctx.World.Kit:Drop(one.body)
					one.body = nil
				end
			end
			self.shows[who] = nil
		end
	end
end

-- Where it is now, and how large.
local function place(hero: any, row: any, time: number): (CFrame, number)
	local k = hero._k
	local feet = hero:Feet()
	local function fist(side: string): CFrame
		local at = FIST[side]
		return hero:At(side .. "wrist") * (at.Rotation + at.Position * k)
	end
	local out
	local size = k
	if row.on == "mouth" then
		out = hero:Head() * CF(0, -0.42 * k, -1 * k)
	elseif row.on == "both" then
		local a, b = fist("left").Position, fist("right").Position
		local middle, way = a:Lerp(b, 0.5), b - a
		local x = if way.Magnitude > 0.05 * k and not row.hangs then way.Unit else feet.RightVector
		if row.stretch then
			size = clamp(way.Magnitude / row.stretch, 0.35 * k, 1.3 * k)
		end
		local up = Vector3.yAxis
		if row.pivot then
			local p = row.pivot * k
			local to = middle - feet * V3(p.X, p.Y, -p.Z)
			up = if to.Magnitude > 0.05 * k then to.Unit else up
			x = feet.RightVector
		elseif row.hangs then
			up = (middle - hero:Middle().Position).Unit
		end
		local z = x:Cross(up)
		z = if z.Magnitude > 0.05 then z.Unit else -feet.LookVector
		x = if row.pivot then up:Cross(z).Unit else x
		out = CFrame.fromMatrix(middle, x, z:Cross(x).Unit, z)
	else
		out = fist(row.on)
	end
	if row.spin then
		out *= ANGLES(0, 0, row.spin * time)
	end
	if row.turn then
		out *= row.turn.Rotation + row.turn.Position * k
	end
	return out, size
end

function Tools:Step(dt: number)
	local kit = self.ctx.World.Kit
	for walker, show in self.shows do
		local hero = walker.Hero
		show.time += dt
		local now = show.time
		local busy = walker._gesture == show.act or hero:Deeds() == show.act or show.leaf ~= nil
		local left = 0
		for _, one in show.things do
			local row = one.row
			local ends = row.to + (if row.flies then FLIES else 0)
			-- Cut short in the middle of it: her hands are empty at once, only what flies goes on.
			if now > ends or not busy and now > 0.1 and now < row.to then
				if one.body then
					kit:Drop(one.body)
					one.body = nil
				end
				continue
			end
			left += 1
			if now < row.from or hero._gone or not hero:Ready() then
				continue
			end
			local at, size
			if now > row.to and one.at then
				local t = now - row.to
				one.way = one.way or hero:Feet():VectorToWorldSpace(row.flies * V3(1, 1, -1)) * hero._k
				at = one.at + one.way * t - Vector3.yAxis * (9 * hero._k * t * t)
				size = one.size * (1 - (t / FLIES) ^ 3)
			else
				at, size = place(hero, row, now)
				one.at, one.size = at, size
				size *= clamp((now - row.from) / GROWS, 0.2, 1) * clamp(
					(row.to - now) / GROWS,
					if row.flies then 1 else 0.2,
					1
				)
			end
			if one.body and one.drawn and math.abs(size - one.drawn) > 0.05 * hero._k then
				kit:Drop(one.body)
				one.body = nil
			end
			if one.body then
				one.body:PivotTo(at)
			else
				one.body = kit:Put("toon/tool_" .. row.thing, at, { scale = size, shadow = false })
				one.drawn = size
			end
		end
		if left == 0 then
			self:Drop(walker)
		end
	end
end

return Tools
