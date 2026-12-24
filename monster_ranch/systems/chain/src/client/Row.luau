--[[
	Row: plays one chain. Everything that falls is a function of the time since the first touch, so nothing is simulated, every phone
	shows the same, and getting up again is the same film backwards, four times as fast.

		local row = Row.new(host, links, sum)
		    host = { stage = ctx.Stage, say = fn(text) -> text, piece = fn(slot) -> Piece | nil (what is drawn; decor/shared/World/Piece),
		             kit = ctx.World.Kit, plot = fn() -> CFrame of the ranch, act = fn(slot), laugh = fn(seconds), first = the slot that has answered already }
		row:Step(dt) -> boolean      false: all stands again
		row:Up()                     get up now
		Row.lean(link, t) -> angle   radians, t seconds after it was touched

	A thing leans on the next one, and lies down as that one goes. What was too heavy stops it. At most MOVING things tilt at a time,
	others jump to where they end.
]]

local replicated = game:GetService("ReplicatedStorage")
local Chain = require(replicated.Systems.Chain.Chain)

local Brick = require(script.Parent.Brick)
local Paw = require(script.Parent.Paw)

local Row = {}
Row.__index = Row

local MOVING = 24
local LIE = 2 -- seconds they lie there and giggle
local BACK = 4
local WORDS = { "tink", "tonk", "TOCK!", "BOMM!" }
local COLOURS = {
	Color3.fromRGB(150, 236, 255),
	Color3.fromRGB(150, 255, 190),
	Color3.fromRGB(255, 168, 214),
	Color3.fromRGB(255, 122, 107),
}
local OCTAVE = { 2.4, 1.2, 0.6, 0.3 }
local STUDS = { 2, 8, 26, 96 }
local FLAT, REST = math.rad(90), math.rad(76)
local UP = Vector3.new(0, 1, 0)

local min, max, sin = math.min, math.max, math.sin

-- How long it falls until it touches something, how far it has tipped by then, how far it goes, and when it lies still.
local function measure(link: any): (number, number, number, number)
	local wait = link.lasts / 1.4
	if link.far then
		local touch = wait * Chain.share(link.far, link.tall)
		local angle = math.asin(min(0.97, max(0.05, link.far / link.tall)))
		return touch,
			angle,
			if link.tink and #link.to == 0 then angle else max(REST, angle),
			touch + wait * 0.9
	end
	if link.size == 3 then -- a hill that would fall on the neighbour is caught
		return wait * 0.8, Paw.CAUGHT, Paw.CAUGHT, wait * 1.7
	end
	return wait, FLAT, FLAT, wait * 1.9
end

function Row.lean(link: any, t: number): number
	if t <= 0 then
		return 0
	end
	local touch, angle, last, still = measure(link)
	if t < touch then
		return angle * (t / touch) ^ 1.8
	end
	local x = min(1, (t - touch) / (still - touch))
	if last > angle + 0.01 then
		return angle + (last - angle) * x * (2 - x)
	end
	-- It has hit the ground, or something that does not move: two small hops.
	return last - math.rad(9) * math.abs(sin(x * 2 * math.pi)) * (1 - x) ^ 2
end

function Row.new(host: any, links: { any }, sum: any): any
	local self = setmetatable({
		host = host,
		links = links,
		sum = sum,
		t = 0,
		lying = 0, -- when all of it lies still
		up = false,
		marks = {},
		at = 1, -- the next mark
	}, Row)
	local marks = self.marks
	for index, link in links do
		local touch, still = 0.1, link.lasts
		if link.verb == "fall" then
			local _angle, _last
			touch, _angle, _last, still = measure(link)
		end
		link.still = still
		self.lying = max(self.lying, link.at + still)
		if not link.base then
			table.insert(marks, { at = link.at, link = link, index = index, what = "begin" })
			table.insert(marks, { at = link.at + touch, link = link, index = index, what = "hit" })
		end
	end
	table.sort(marks, function(a, b)
		return if a.at ~= b.at
			then a.at < b.at
			elseif a.index ~= b.index then a.index < b.index
			else a.what < b.what
	end)
	self.lying = max(self.lying, sum.seconds)
	self.stands = sum.seconds + LIE -- when they begin to get up
	return self
end

function Row:_note(link: any, index: number, volume: number)
	local piece = self.host.piece(link.slot)
	self.host.stage.Sound:Play("topple", {
		body = link.size,
		note = (index - 1) // 3 % 10,
		at = piece and piece.At.Position,
		volume = volume,
	})
end

-- Where the upper edge of a falling thing is just now.
function Row:_tip(link: any, piece: any): Vector3
	local way = self.host.plot():VectorToWorldSpace(Vector3.new(link.dx, 0, link.dz))
	local lean = Row.lean(link, self.t - link.at)
	return piece.At.Position
		+ way * (link.edge + sin(lean) * link.tall)
		+ Vector3.yAxis * math.cos(lean) * link.tall
end

function Row:_mark(mark: any)
	local link, host = mark.link, self.host
	local stage, piece = host.stage, host.piece(link.slot)
	if mark.what == "begin" then
		if link.verb == "fall" then
			if piece then
				Brick.face(piece, "oh")
			end
		elseif link.slot ~= host.first then
			host.act(link.slot)
		end
		return
	elseif link.verb ~= "fall" then
		return
	end
	self:_note(link, mark.index, 1)
	if not piece then
		return
	end
	local size, studs = link.size, STUDS[link.size + 1]
	local tip, foot = self:_tip(link, piece), piece.At.Position
	local last = self.links[mark.index - 1]
	-- In a long row of small ones every fourth says it, else the words lie on each other; whoever is larger than the last one always does.
	if size >= 2 or (mark.index - 1) % 4 == 0 or last and last.size < size then
		stage.Fx:Pop(
			host.say(WORDS[size + 1]),
			tip + Vector3.new(0, studs * (if size >= 2 then 0.5 else 0.25) + 1, 0),
			{
				colour = COLOURS[size + 1],
				size = ({ 0.8, 1, 1.4, 2 })[size + 1],
				life = 0.7 + size * 0.25,
			}
		)
	end
	if link.tink then
		local heavy = host.piece(link.tink)
		if heavy then
			heavy:Kick("all", "fat", 0.05) -- it noticed, and looks down
		end
	end
	if #link.to == 0 and not link.tink then -- the last one: it lies on the ground
		stage.Fx:Burst("dust", Vector3.new(tip.X, foot.Y + 0.3, tip.Z), { size = max(0.6, studs / 6) })
		stage.Sound:Play("land", { at = foot, pitch = OCTAVE[size + 1], volume = 0.5 + size * 0.15 })
		if size >= 2 then
			stage.Ground:Jolt(foot, (size - 1) / 2)
			stage.Camera:Shake(0.3 * (size - 1), foot)
		end
	else
		stage.Fx:Burst("dust", Vector3.new(tip.X, foot.Y + 0.2, tip.Z), { size = max(0.3, studs / 14) })
	end
end

local function set(piece: any, shift: CFrame?)
	piece:Shift("all", shift)
end

function Row:_pose(link: any, t: number, moving: number): number
	if link.verb ~= "fall" or link.base then
		return moving -- what stands on a thing is carried by it (home's Yard)
	end
	local since = t - link.at
	local lean
	if since > 0 and since < link.still then
		moving += 1
		lean = if moving > MOVING then Row.lean(link, link.still) else Row.lean(link, since)
	else
		lean = if since <= 0 then 0 else Row.lean(link, link.still)
	end
	local piece = self.host.piece(link.slot)
	if
		not piece
		or link.piece == piece and math.abs((link.lean or 0) - lean) < 1e-4 and link.from == piece.At
	then
		return moving
	end
	link.piece, link.lean, link.from = piece, lean, piece.At
	if lean == 0 then
		set(piece, nil)
		return moving
	end
	local way = self.host.plot():VectorToWorldSpace(Vector3.new(link.dx, 0, link.dz))
	local rest = piece.At
	local hinge = CFrame.new(rest.Position + way * link.edge)
	local there = hinge * CFrame.fromAxisAngle(UP:Cross(way), lean) * hinge:Inverse() * rest
	local shift = rest:Inverse() * there
	set(piece, shift.Rotation + shift.Position / piece.Scale) -- a piece is stretched round its foot after this
	return moving
end

function Row:Up()
	if not self.up then
		self.up = true
		self.t = min(self.t, self.lying)
		self.at = #self.marks
		while self.at > 0 and self.marks[self.at].at > self.t do
			self.at -= 1
		end
		self.host.stage.Sound:Play("rewind", { volume = 0.6 })
	end
end

function Row:Step(dt: number): boolean
	local marks = self.marks
	if not self.up then
		self.t += dt
		while marks[self.at] and marks[self.at].at <= self.t do
			self:_mark(marks[self.at])
			self.at += 1
		end
		if not self.told and self.t >= self.sum.seconds + 0.25 then
			self.told = true
			for _, link in self.links do
				local piece = self.host.piece(link.slot)
				if piece then
					Brick.face(piece, "giggle")
				end
			end
			local last = self.links[#self.links]
			local piece = self.host.piece(last.slot)
			if piece and last.verb == "fall" then
				self.host.stage.Sound:Play(
					"giggle",
					{ at = piece.At.Position, pitch = OCTAVE[last.size + 1] ^ 0.5 }
				)
			end
			if self.sum.laugh > 0 then
				self.host.laugh(self.sum.laugh)
			end
		end
		if self.told and self.t > self.sum.seconds + 0.25 and self.t < self.stands then
			for index, link in self.links do -- they shake with laughter
				local piece = self.host.piece(link.slot)
				if
					piece
					and piece.Id == "home_brick"
					and (self.t * 4 + index * 0.37) % 1 < dt * 4
					and index <= MOVING
				then
					piece:Kick("body", "fat", 0.05)
				end
			end
		end
		if self.t >= self.stands then
			self:Up()
		end
	else
		self.t -= dt * BACK
		while self.at > 0 and marks[self.at].at >= self.t do
			local mark = marks[self.at]
			if mark.what == "begin" and mark.link.verb == "fall" then
				self:_note(mark.link, mark.index, 0.5)
				local piece = self.host.piece(mark.link.slot)
				if piece then
					Brick.face(piece, "sleep")
					piece:Kick("all", "fat", 0.14)
				end
			end
			self.at -= 1
		end
	end
	local moving = 0
	for _, link in self.links do
		moving = self:_pose(link, self.t, moving)
		if link.size == 3 and link.verb == "fall" and not link.far and not link.base then
			self:_catch(link)
		end
	end
	return not (self.up and self.t <= 0)
end

function Row:_catch(link: any)
	local piece = self.host.piece(link.slot)
	if not link.paw then
		if not piece or self.t < link.at then
			return
		end
		local way = self.host.plot():VectorToWorldSpace(Vector3.new(link.dx, 0, link.dz))
		link.paw = Paw.new(self.host, piece.At.Position + way * link.edge, way, link.tall)
	end
	link.paw:Step(self.t - link.at, (measure(link)), self.up)
end

-- At once, without a film: the yard goes.
function Row:Stop()
	for _, link in self.links do
		if link.paw then
			link.paw:Destroy()
		end
		local piece = link.piece
		if piece and not piece.gone then
			set(piece, nil)
		end
	end
end

return Row
