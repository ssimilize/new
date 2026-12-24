--[[
	Slope, client: she sits up with the quilt in her paws, and it is one long slope down to Toon (rules: shared/Slope). And what everybody
	sledges on: a hat, a spool that rolls, a bear on his belly.

	  Slope.new(ctx, seek) -> slope            seek = client/Seek, whose eyes go up with her
	  slope:Step(dt, now, round, runs, here)   runs = global.Plush.sledges     here = I am near enough to see it
	  slope:Up() -> 0..1
	  slope:Destroy()
	  Slope.body(run, t, floor) -> CFrame, seat        where a sledge is; seat = how high over it one sits
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Rules = require(Shared.Slope)
local Swap = require(script.Parent.Swap)
local SLOPE = Config.SLOPE

local FALL = math.atan2(SLOPE.top.up - SLOPE.foot.up, SLOPE.foot.x - SLOPE.top.x)
local LIFT = 4 -- the quilt is so thick; its recipe has its middle in the origin
local KINDS = {
	{ recipe = "plush/sledge_hat", seat = 0.2 },
	{ recipe = "plush/sledge_spool", seat = 0.72, rolls = 0.36 },
	{ recipe = "plush/sledge_bear", seat = 0.36 },
}

local Slope = {}
Slope.__index = Slope

function Slope.new(ctx: any, seek: any): any
	return setmetatable({
		ctx = ctx,
		seek = seek,
		up = 0,
		fields = {}, -- { thing, x, seam }
		sledges = {}, -- [u<id>] = { thing, kind, began }
		head = Swap.new(ctx, "plush/sleeper", "plush/sleeper"),
		body = nil,
	}, Slope)
end

function Slope:Up(): number
	return self.up
end

local function world(x: number, y: number, z: number): Vector3
	local wx, wz = Config.at(x, z)
	return Vector3.new(wx, y, wz)
end

function Slope.body(run: any, t: number): (CFrame, number)
	local studs = Big.SIZES[run.size + 1].studs
	local x, y, hop, turn = Rules.at(run, t)
	local bx, by, bhop = Rules.at(run, t + 0.06)
	-- Its nose goes with the way; in her lap, where it turns round, it lies as the quilt lies.
	local far, up = math.abs(bx - x), by + bhop - y - hop
	local nose = if far > 0.05 then math.atan2(up, far) else FALL * (1 - 2 * turn)
	return CFrame.new(world(x, y + hop, SLOPE.lanes[run.lane])) * CFrame.Angles(
		0,
		math.rad(90) - math.pi * turn,
		0
	) * CFrame.Angles(math.clamp(nose, -0.7, 0.7), 0, 0),
		KINDS[run.kind].seat * studs
end

function Slope:_show(floor: (number, number) -> number)
	local Kit = self.ctx.World.Kit
	if #self.fields == 0 then
		local long = SLOPE.field
		local count = math.floor((SLOPE.foot.x - SLOPE.top.x) / long + 0.5)
		for i = 1, count do
			local x = SLOPE.top.x + (i - 0.5) * long
			table.insert(
				self.fields,
				{ thing = Kit:Put("plush/slope", CFrame.identity), x = x, turn = i % 2 }
			)
		end
		for _, x in SLOPE.seams do
			table.insert(
				self.fields,
				{ thing = Kit:Put("plush/slope_seam", CFrame.identity), x = x, seam = true }
			)
		end
		self.body = Kit:Put("plush/sleeper_sit", CFrame.identity)
		self.shown = nil
	end
	if self.shown == self.up then
		return
	end
	self.shown = self.up
	for _, field in self.fields do
		local at = world(field.x, 0, 0)
		local base = floor(at.X, at.Z)
		local y = Rules.line(field.x) - (if field.seam then SLOPE.bulge else 0)
		at += Vector3.new(0, base - LIFT * 2 + (y + LIFT * 2 - base) * self.up, 0)
		-- The recipes are long along z, their front is +z; here that is down to Toon.
		local place = CFrame.new(at) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(FALL * self.up, 0, 0)
		field.thing:PivotTo(
			place * CFrame.Angles(0, (field.turn or 0) * math.pi, 0) * CFrame.new(0, -LIFT, 0)
		)
	end
end

function Slope:_hide()
	local Kit = self.ctx.World.Kit
	for _, field in self.fields do
		Kit:Drop(field.thing)
	end
	table.clear(self.fields)
	if self.body then
		Kit:Drop(self.body)
		self.body = nil
	end
	self.head:Set(false)
	self.seek:Raise(nil)
end

-- Head, eyes and what is under them: up out of the pillow, and a little forward.
function Slope:_her(now: number)
	self.head:Set(true)
	local row, head = self.head:Row(), self.head:Other()
	if not row or not head then
		return
	end
	local lies = self.ctx:Get("Land"):Place(row)
	local rocks = math.sin(now * 5) * 0.02 * self.up -- she laughs
	local rise = CFrame.new(0, SLOPE.sits_up * self.up, SLOPE.leans * self.up) * CFrame.Angles(0, 0, rocks)
	head:PivotTo(lies * rise)
	self.seek:Raise(rise)
	self.body:PivotTo(
		lies * CFrame.new(0, SLOPE.sits_up * (self.up - 1) - 40 * (1 - self.up), SLOPE.leans * self.up)
	)
end

function Slope:_sledges(runs: any, now: number)
	local Kit = self.ctx.World.Kit
	for id, one in self.sledges do
		if not runs[id] or runs[id].began ~= one.began then
			Kit:Drop(one.thing)
			self.sledges[id] = nil
		end
	end
	for id, run in runs do
		local kind = KINDS[run.kind]
		local one = self.sledges[id]
		if not one then
			one = {
				began = run.began,
				thing = Kit:Put(kind.recipe, CFrame.identity, { scale = Big.SIZES[run.size + 1].studs / 8 }),
			}
			self.sledges[id] = one
		end
		local t = math.max(now - run.began, 0)
		local at = Slope.body(run, t)
		if kind.rolls then
			local r = kind.rolls * Big.SIZES[run.size + 1].studs
			local x, _, _, turn = Rules.at(run, t)
			at = at
				* CFrame.new(0, r, 0)
				* CFrame.Angles((if turn > 0.5 then -x else x) / r % (2 * math.pi), 0, 0)
		else
			at = at * CFrame.Angles(0, math.pi, 0) -- the front of a recipe is +z
		end
		one.thing:PivotTo(at)
	end
end

function Slope:Step(_dt: number, now: number, round: any, runs: any, here: boolean)
	local was = self.up
	self.up = Rules.up(round, now)
	if not here or self.up <= 0 then
		if #self.fields > 0 then
			self:_hide()
		end
		self:_sledges({}, now)
		return
	end
	local Land = self.ctx:Get("Land")
	self:_show(function(x, z)
		return Land:Floor(x, z)
	end)
	self:_her(now)
	self:_sledges(runs, now)
	if was <= 0 then
		self.ctx.Stage.Sound:Play("rustle", { at = world(SLOPE.top.x, SLOPE.top.up, 0), pitch = 0.5 })
		self.ctx.Stage.Buzz("medium")
	end
end

function Slope:Destroy()
	if #self.fields > 0 then
		self:_hide()
	end
	self:_sledges({}, 0)
	self.up = 0
end

return Slope
