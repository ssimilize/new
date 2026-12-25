--[[
	Tiny: who stands before the plank with a suitcase, what it would like to live in, and what they have built onto the plank since
	(rules: shared/Tiny). An Extra of my own yard; reads profile.Home.tiny.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Tiny = require(replicated.Systems.Home.Tiny)

local Show = {}
Show.__index = Show

local V = Vector3.new
local SEEN, READ = 70, 34 -- studs from the plank: there they are; there one sees what it thinks of
local SMALL = 1.3
local WAITS = V(1.6, 0, 6.4) -- before the plank, on the side of the gate
local EVENING, MORNING = 18.6, 5.8

-- In the frame of the plank: recipe, where, scale. Its board is 7.4 wide and 4.2 deep, its top at 3.95.
local PARTS: { [string]: { any } } = {
	lamp = { "toon/home_lantern", CFrame.new(4.3, 0, 2.3), 0.62 },
	ladder = { "toon/home_tiny_ladder", CFrame.new(-2.3, 0, 2.2), 1 },
	flag = { "toon/home_flag", CFrame.new(2.9, 3.9, -0.6), 0.32 },
	bridge = { "toon/home_tiny_bridge", CFrame.new(-3.6, 3.9, 0.2), 1 },
	string = { "toon/home_tiny_string", CFrame.new(0, 3.9, 0), 1 },
}

function Show.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, clock = 0, parts = {}, shown = nil }, Show)
end

function Show:_plank(): CFrame
	return self.yard:Frame({ x = Config.TOWN.x, z = Config.TOWN.z, turn = 0 })
end

local function thought(): any
	local village = script.Parent.Parent.Parent:FindFirstChild("Village")
	local world = village and village:FindFirstChild("World")
	return world and require(world:FindFirstChild("Thought")) :: any
end

-- ─── Whoever waits ───────────────────────────────────────────────────────────────────

function Show:_comes(want: string)
	local ctx, who, lands = self.ctx, Tiny.who(want), Rules.lands()
	local at = self:_plank() * CFrame.new(WAITS)
	local critter = ctx.Critters.New({
		line = Lines.List[who % #Lines.List + 1].id,
		form = 1,
		stuff = lands[who % #lands + 1].stuff,
		size = SMALL,
		own = false,
		parent = self.yard.folder,
	})
	critter:Place(at)
	self.one = {
		want = want,
		critter = critter,
		at = at,
		next = 0,
		case = ctx.World.Kit:Put(
			"toon/home_tiny_case",
			at * CFrame.new(1.1, 0, 0.2),
			{ parent = self.yard.folder }
		),
	}
end

function Show:_goes()
	local one = self.one
	if one then
		self.one = nil
		if one.cloud then
			one.cloud:Destroy()
		end
		if one.case then
			self.ctx.World.Kit:Drop(one.case)
		end
		one.critter:Destroy()
	end
end

-- That is it: off it runs, in it goes, and the house says pop.
function Show:_moves(slot: string)
	local one, ctx = self.one, self.ctx
	one.moving, one.till = slot, self.clock + 7
	if one.cloud then
		one.cloud:Destroy()
		one.cloud = nil
	end
	one.critter:Do("cheer")
	ctx.Stage.Sound:Play("giggle", { at = one.at.Position, pitch = 1.8 })
	ctx.Stage.Fx:Burst("hearts", one.at.Position + V(0, 1.6, 0), { size = 0.9 })
	self.yard.later(1.1, function()
		local piece = self.yard.pieces[slot]
		if self.one ~= one or not piece then
			return
		end
		one.critter:WalkTo((piece.At * CFrame.new(0, 0, 1)).Position, { speed = "run" }):Then(function()
			if self.one == one and not piece.gone then
				piece:Kick("all", "fat", 0.3)
				piece:Burst("sparkle", nil, { size = 1 })
				ctx.Stage.Sound:Play("pop", { at = piece.At.Position, pitch = 1.5 })
			end
			one.till = self.clock
		end)
	end)
end

function Show:_waits(dt: number, me: Vector3)
	local one = self.one
	if one.moving then
		local at = one.critter.place
		if one.case then -- it does not let go of it
			one.case:PivotTo(at * CFrame.new(0.9, 0.3, 0))
		end
		if self.clock >= one.till then
			self:_goes()
		end
		return
	end
	local away = (one.at.Position - me).Magnitude
	if away < READ and not one.cloud then
		local Thought = thought()
		one.cloud = Thought
			and self.ctx:Get("Folk")
			and Thought.new(self.ctx, self.yard.folder, { recipe = one.want, thing = 1, body = 0 })
	elseif away > READ * 1.2 and one.cloud then
		one.cloud:Destroy()
		one.cloud = nil
	end
	if one.cloud then
		one.cloud:Step(dt, one.at.Position + V(0, SMALL + 0.4, 0), 0)
	end
	if self.clock > one.next then
		one.next = self.clock + 3.5
		one.critter:Face(if away < READ then me else self:_plank().Position)
		one.critter:Do(if away > READ then "sit" elseif self.clock % 2 < 1 then "hop" else "wave")
	end
end

-- ─── What they have built ────────────────────────────────────────────────────────────

function Show:_build(n: number)
	local ctx, plank = self.ctx, self:_plank()
	local fresh = self.shown ~= nil and n > self.shown
	self.shown = n
	for _, name in Tiny.built(n) do
		if not self.parts[name] then
			local row = PARTS[name]
			self.parts[name] = {
				at = row[2],
				thing = ctx.World.Kit:Put(
					row[1],
					plank * row[2],
					{ parent = self.yard.folder, scale = row[3], shadow = false }
				),
			}
			if fresh then
				local at = (plank * row[2]).Position
				ctx.Stage.Sound:Play("home.pop", { at = at, pitch = 1.6 })
				ctx.Stage.Fx:Burst("dust", at, { size = 0.8 })
				ctx.Stage.Fx:Burst("sparkle", at + V(0, 1, 0), { size = 0.8 })
			end
		end
	end
end

function Show:_clear()
	self:_goes()
	for name, one in self.parts do
		self.ctx.World.Kit:Drop(one.thing)
		self.parts[name] = nil
	end
	self.shown = nil
end

-- They feast: all who live here dance before the plank, and above it rise lights.
function Show:_feast(save: any)
	local Land = self.ctx:Get("Land")
	local hour = if Land and Land.Hour then Land:Hour() else 12
	if not Tiny.feast(save.n) or save.want or hour < EVENING and hour > MORNING then
		return
	end
	local place = self.yard.extras.place
	for _, one in place and place.tenants or {} do
		one.next = self.clock + 9 -- they are busy
		one.critter:Do(if self.ctx:Now() % 5 < 2.5 then "cheer" else "hop")
	end
	self.ctx.Stage.Fx:Burst(
		"sparkle",
		(self:_plank() * CFrame.new(math.random(-4, 4), 5, 2)).Position,
		{ size = 1.4 }
	)
end

function Show:Step(dt: number)
	self.clock += dt
	self.look -= dt
	local yard = self.yard
	local me = yard.me()
	if self.look <= 0 then
		self.look = 0.5
		local save = self.ctx.Store:Get("profile.Home.tiny")
		local place = yard.extras.place
		if
			not save
			or not me
			or yard.walks
			or yard.quiet
			or not (place and place.pieces.town)
			or (self:_plank().Position - me).Magnitude > SEEN
		then
			self:_clear()
			return
		end
		local one = self.one
		if one and not one.moving and one.want ~= save.want then
			local slot = if not save.want then save.slot else nil
			if slot and yard.pieces[slot] then
				self:_moves(slot)
			else
				self:_goes()
			end
		elseif not one and save.want then
			self:_comes(save.want)
		end
		if not (self.one and self.one.moving) then -- first it moves in, then they build
			self:_build(save.n or 0)
		end
		self:_feast(save)
	end
	if self.one and me then
		self:_waits(dt, me)
	end
end

function Show:Destroy()
	self:_clear()
end

return Show
