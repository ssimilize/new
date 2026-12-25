--[[
	Behind every tower hangs a rope, by itself: touch it and it pulls you up, touch it up there and you slide down. It reaches to the
	highest thing one can stand on (Stack.summit). For whoever is at most as large as a horse. An Extra of the yard.

		local ropes = Ropes.new(ctx, yard)     ropes.all[root slot] = { foot, tip, stop, parts, key }     ropes:Climb(root slot)
]]

local replicated = game:GetService("ReplicatedStorage")
local Stack = require(replicated.Systems.Home.Stack)
local Prompt = require(script.Parent.Prompt)

local Ropes = {}
Ropes.__index = Ropes

local LOOK = 0.4
local SEEN = 220 -- studs
local LOW = 9 -- studs: onto less than that one hops
local TILE = 10 -- studs of rope in one mesh
local UP, DOWN = 40, 60 -- studs a second
local TALL = 9 -- whoever is larger tears it off
local FLAT = Vector3.new(1, 0, 1)

function Ropes.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, all = {} }, Ropes)
end

function Ropes:_drop(root: string)
	local one = self.all[root]
	self.all[root] = nil
	one.stop()
	for _, thing in one.parts do
		self.ctx.World.Kit:Drop(thing)
	end
end

function Ropes:_hang(root: string, foot: Vector3, tip: Vector3, on: Vector3, key: string)
	local ctx, yard = self.ctx, self.yard
	local long = tip.Y - foot.Y
	local n = math.max(1, math.ceil(long / TILE - 0.2))
	local scale = long / (n * TILE)
	local one: any = { foot = foot, tip = tip, on = on, key = key, parts = {} }
	for index = 1, n do
		one.parts[index] = ctx.World.Kit:Put(
			"toon/home_rope",
			CFrame.new(foot + Vector3.new(0, (index - 1) * TILE * scale, 0)) * yard.plot.Rotation,
			{ parent = yard.folder, scale = scale }
		)
	end
	one.stop = Prompt(ctx, {
		At = function()
			local me = yard.me()
			local high = me ~= nil and me.Y > (foot.Y + tip.Y) / 2
			return if high then tip else foot + Vector3.new(0, 4, 0)
		end,
		Size = 3,
		Near = 14,
		Far = 60,
		Icon = "tower",
		Name = "HomeRope" .. root,
		On = function()
			return not yard.quiet and not yard.player.ride and yard:_tall() <= TALL
		end,
		Do = function()
			self:Climb(root)
		end,
	})
	self.all[root] = one
end

function Ropes:_sync()
	local yard, there = self.yard, {}
	local near = yard.at and ((yard.plot.Position - yard.at) * FLAT).Magnitude < SEEN and not yard.walks
	for root, tower in if near then yard.towers.all else {} do
		local piece = yard.pieces[root]
		local slot, high = Stack.summit(yard.want, root)
		local top = slot and yard.pieces[slot]
		if piece and top and high >= LOW and not yard.want[root].on and yard.open == nil then
			local foot = piece.At.Position
			local back = yard.plot:VectorToWorldSpace(Vector3.new(0, 0, -1))
			local at = foot + back * (tower.wide + 0.8)
			local key = string.format("%s %.0f %.0f %.0f %.0f", slot, at.X, at.Z, foot.Y, high)
			local one = self.all[root]
			there[root] = true
			if yard.player.ride and one then
				continue -- not from under her hands
			elseif not one or one.key ~= key then
				if one then
					self:_drop(root)
				end
				local on = Vector3.new(top.At.X, foot.Y + high, top.At.Z)
				self:_hang(root, at, Vector3.new(at.X, foot.Y + high + 1, at.Z), on, key)
			end
		end
	end
	for root in table.clone(self.all) do
		if not there[root] then
			self:_drop(root)
		end
	end
end

-- Up when she stands below, down when she stands above. She may let go on the way, like from every ride.
function Ropes:Climb(root: string)
	local ctx, yard, one = self.ctx, self.yard, self.all[root]
	local me = yard.me()
	local piece = yard.pieces[root]
	if not one or not me or not piece then
		return
	end
	local up = me.Y < (one.foot.Y + one.tip.Y) / 2
	-- The ride belongs to the widest thing of the tower: the rope hangs at its rim.
	for _, slot in yard.towers.all[root].slots do
		local other = yard.pieces[slot]
		if other and other.Size * other.Scale > piece.Size * piece.Scale then
			piece = other
		end
	end
	local from, to = if up then one.foot else one.tip, if up then one.tip else one.foot
	local rim = (one.on - one.tip) * FLAT
	local off = if up
		then one.on - (if rim.Magnitude > 3 then rim.Unit * (rim.Magnitude * 0.35) else Vector3.zero)
		else one.foot + yard.plot:VectorToWorldSpace(Vector3.new(0, 0, -2.5))
	local face =
		CFrame.lookAt(Vector3.zero, if rim.Magnitude > 0.1 then rim else Vector3.new(0, 0, -1)).Rotation
	local seconds = math.clamp(math.abs(to.Y - from.Y) / (if up then UP else DOWN), 0.5, 8)
	local guest = yard.player
	guest.piece, guest.tall = piece, (yard:_tall())
	guest:Free()
	guest:Ride(
		function(share)
			local now = if up then share else share * share
			return CFrame.new(piece:In(from:Lerp(to, now))) * face
		end,
		seconds,
		{
			act = "stand",
			fits = true, -- a tower of small houses is measured small, she is not (TALL)
			out = piece:In(off),
			done = function(cut)
				if not cut then
					ctx.Stage.Sound:Play("land", { pitch = 1.2 })
				end
			end,
		}
	)
	if guest.ride then
		ctx.Stage.Sound:Play(if up then "whoosh" else "launch", { pitch = 1.2, volume = 0.6 })
		ctx.Stage.Buzz("medium")
	end
end

function Ropes:Step(dt: number)
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_sync()
	end
end

function Ropes:Destroy()
	for root in table.clone(self.all) do
		self:_drop(root)
	end
end

return Ropes
