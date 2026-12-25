--[[
	Bed: a Hill as it lies in the land, and all that lives on its back. Pieces of the Kit, moved together; no bones.

		Bed.new(ctx, row) -> bed
		bed:Show(on)                 there or not; what is not there costs nothing
		bed:Pose(pose)               every frame while somebody is near:
			{ up, roll, nod, look, swell, ear = { left, right }, face = "asleep" | "peek" | "awake", now }      studs and degrees;
			look = its nose to the side
		bed.At(x, z, up?) -> CFrame  a place on its skin as it is now, upright
		bed:Hole(on)                 the earth it lay on, while it is up
		bed:Destroy()
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Form = require(Hills.Form)
local Forms = require(Hills.Forms)
local Skin = require(Hills.Skin)

local Bed = {}
Bed.__index = Bed

local rad, sin = math.rad, math.sin
local FACES = { asleep = "_eyes", peek = "_eyes_peek", awake = "_eyes_awake" }
local GLOWS = { asleep = "_glow", peek = "_glow_awake", awake = "_glow_awake" } -- what lights up when an eye opens (form.glow)

local function place(p: { number }): CFrame
	return CFrame.new(p[1], p[2], p[3])
		* CFrame.Angles(0, rad(p[5]), 0)
		* CFrame.Angles(rad(p[4]), 0, rad(p[6]))
end

function Bed.new(ctx: any, row: any): any
	local form = Forms[row.form]
	local self = setmetatable({
		ctx = ctx,
		row = row,
		form = form,
		root = Form.place(row) + Vector3.new(0, row.y or 0, 0),
		body = CFrame.new(),
		pieces = {} :: { any },
		on = false,
		face = "asleep",
	}, Bed)
	self.At = function(x: number, z: number, up: number?): CFrame
		return self.root * self.body * CFrame.new(x, Form.feet(form, x, z) + (up or 0), z)
	end
	return self
end

function Bed:_put(name: string, offset: CFrame, part: string, scale: number?)
	local thing = self.ctx.World.Kit:Put(name, self.root * offset, { scale = scale })
	local piece = { thing = thing, offset = offset, part = part }
	table.insert(self.pieces, piece)
	return piece
end

function Bed:Names(): { string }
	local name = self.row.land .. "/" .. self.row.form
	local names = {
		name .. "_body",
		name .. "_head",
		name .. "_ear",
		name .. "_paw",
		name .. "_tuft",
		name .. "_bird",
		self.row.land .. "/hill_hole",
	}
	for _, face in FACES do
		table.insert(names, name .. face)
	end
	if self.form.glow then
		table.insert(names, name .. "_glow")
		table.insert(names, name .. "_glow_awake")
	end
	for _, g in self.form.groves do
		if not table.find(names, g[1]) then
			table.insert(names, g[1])
		end
	end
	for _, ring in self.form.rings or {} do
		if not table.find(names, ring[1]) then
			table.insert(names, ring[1])
		end
	end
	for _, one in self.form.load or {} do
		if not table.find(names, one[1]) then
			table.insert(names, one[1])
		end
	end
	for _, one in self.form.parts or {} do
		if not table.find(names, one[1]) then
			table.insert(names, one[1])
		end
	end
	if self.row.ways and self.row.ways.lit then
		table.insert(names, self.row.ways.lit)
	end
	local cover = self.row.ways and self.row.ways.cover
	if cover and not table.find(names, cover) then
		table.insert(names, cover)
	end
	if self.row.ways and self.row.ways.house == "ink" and not table.find(names, name .. "_drawing") then
		table.insert(names, name .. "_drawing")
	end
	if self.form.mill then
		table.insert(names, self.row.land .. "/mill")
		table.insert(names, self.row.land .. "/mill_sails")
	end
	return names
end

function Bed:Hole(on: boolean)
	if on == (self.hole ~= nil) then
		return
	end
	local Kit = self.ctx.World.Kit
	if on then
		local mid = self.form.middle
		self.hole = Kit:Put(
			self.row.land .. "/hill_hole",
			self.root * CFrame.new(mid[1], 0, mid[2]),
			{ scale = self.form.reach / 150 }
		)
	else
		Kit:Drop(self.hole)
		self.hole = nil
	end
end

function Bed:Show(on: boolean)
	if on == self.on then
		return
	end
	self.on = on
	local Kit = self.ctx.World.Kit
	if not on then
		for _, piece in self.pieces do
			Kit:Drop(piece.thing)
		end
		table.clear(self.pieces)
		self.eyes, self.glow = nil, nil
		return
	end
	local form, name = self.form, self.row.land .. "/" .. self.row.form
	local function grown(x: number, z: number, turn: number, sunk: number): CFrame
		return CFrame.new(x, Form.top(form, x, z) - sunk, z) * CFrame.Angles(0, rad(turn), 0)
	end
	self:_put(name .. "_body", CFrame.new(), "body")
	self:_put(name .. "_head", place(form.head), "head")
	self.eyes = self:_put(name .. FACES[self.face], place(form.head), "head")
	if form.glow then
		self.glow = self:_put(name .. GLOWS[self.face], CFrame.new(), "body")
	end
	for i, ear in form.ears do
		self:_put(name .. "_ear", place(ear), "ear" .. i)
	end
	for i, paw in form.paws do
		self:_put(name .. "_paw", place(paw), "paw" .. i)
	end
	for _, one in form.parts or {} do
		self:_put(one[1], place({ one[2], one[3], one[4], one[5], one[6], one[7] }), "body")
	end
	for _, g in form.groves do
		self:_put(g[1], grown(g[2], g[3], g[4], g[6] or 1.5), "back", g[5])
	end
	for _, ring in form.rings or {} do
		for _, p in Skin.contour(Form, form, ring[2], rad(ring[3]), rad(ring[4]), ring[5] - 1) do
			local a = math.atan2(p[3] - form.middle[2], p[1] - form.middle[1])
			-- its long side along the hill, level like a step, its back in the slope
			local at = CFrame.new(p[1], p[2], p[3]) * CFrame.Angles(0, math.pi / 2 - a, 0)
			self:_put(ring[1], at, "back", ring[6])
		end
	end
	local mill = form.mill
	if mill then
		local at = grown(mill[1], mill[2], mill[3], mill[5])
		self:_put(self.row.land .. "/mill", at, "back", mill[4])
		self:_put(self.row.land .. "/mill_sails", at, "sails", mill[4])
	end
end

function Bed:_change(piece: any?, what: string)
	if piece then
		self.ctx.World.Kit:Drop(piece.thing)
		local name = self.row.land .. "/" .. self.row.form .. what
		piece.thing = self.ctx.World.Kit:Put(name, self.root * piece.offset)
	end
end

function Bed:Pose(pose: any)
	if not self.on then
		return
	end
	if pose.face and pose.face ~= self.face then
		self.face = pose.face
		self:_change(self.eyes, FACES[pose.face])
		self:_change(self.glow, GLOWS[pose.face])
	end
	local now = pose.now
	local body = CFrame.new(0, pose.up or 0, 0) * CFrame.Angles(0, 0, rad(pose.roll or 0))
	self.body = body
	local root = self.root * body
	-- The head hangs a little behind the breath, as if on a long neck.
	-- Who lies with the chin on the earth turns it about the shoulders and lifts it when nodding deep, or the chin would go in; who sits
	-- turns it about the neck.
	local head = self.form.head
	local sits = head[2] > 15
	local neck = if sits then Vector3.new(0, head[2], head[3]) else Vector3.new(0, 0, 40)
	local lift = if sits then 0 else math.max(0, (pose.nod or 0) - 8) * 1.4
	local nod = CFrame.new(0, -(pose.up or 0) * 0.35 + lift, 0)
		* CFrame.new(neck)
		* CFrame.Angles(0, rad(pose.look or 0), 0)
		* CFrame.Angles(rad(pose.nod or 0), 0, rad(-(pose.roll or 0) * 0.6))
		* CFrame.new(-neck)
	local ears = pose.ear or {}
	for _, piece in self.pieces do
		local part, at = piece.part, piece.offset
		if part == "head" then
			at = nod * at
		elseif part == "ear1" or part == "ear2" then
			local side = if part == "ear1" then 1 else -1
			at = nod
				* at
				* CFrame.Angles(
					rad(-(ears[if side > 0 then 1 else 2] or 0)),
					0,
					rad(side * 3 * sin(now * 1.1))
				)
		elseif part == "paw1" or part == "paw2" then
			at = CFrame.new(0, -(pose.up or 0) * 0.8 + math.max(0, pose[part] or 0), 0) * at
		elseif part == "sails" then
			at *= CFrame.Angles(0, 0, now * 0.5)
		end
		piece.thing:PivotTo(root * at)
	end
end

function Bed:Destroy()
	self:Hole(false)
	self:Show(false)
end

return Bed
