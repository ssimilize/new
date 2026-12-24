--[[
	Sleepers: in the Long Breath the floor of the lagoon lies dry, and in four open shells old Gulperlings are asleep, as every week,
	each with the pearl it guards before its nose.
	They snore one after the other. Whoever comes close wakes one: it yawns, looks, and sleeps on. When the water comes back they are
	covered again, and gone.

		local sleepers = Sleepers.new(ctx)
		sleepers:Step(at, held, dt)      at = where I am, held = how much of the lagoon is away (Clock.breath)
		sleepers:Clear()
]]

local Place = require(game:GetService("ReplicatedStorage").Systems.Jelly.Place)

local Sleepers = {}
Sleepers.__index = Sleepers

local DRY = 0.4 -- so much of the water has to be away
local NEAR = 420 -- studs: they are bodies, and only built for whoever can see them
local WIDE = 15 -- studs from a shell: this shell, not one of the shore
local LIFT = 0.16 -- of the shell's height: the bottom of its bowl
local TALL = 0.42 -- of its width
local TOUCH = 15
local SNORE, AWAKE = 6, 9 -- seconds

function Sleepers.new(ctx: any): any
	return setmetatable({ ctx = ctx, shells = nil, beds = {} }, Sleepers)
end

-- The large shells on the floor, each with its pearl.
function Sleepers:_shells(): { any }
	if not self.shells then
		self.shells, self.pearls = {}, {}
		local rows = self.ctx:Get("Land"):Rows("jelly")
		for _, row in rows do
			if row.recipe == "jelly/decor_clam" and Place.water(row.x, row.z) and row.wide > WIDE then
				table.insert(self.shells, row)
			end
		end
		for _, row in rows do
			local n = row.recipe == "jelly/decor_pearl" and row.on and table.find(self.shells, row.on)
			if n then
				self.pearls[n] = row
			end
		end
	end
	return self.shells
end

function Sleepers:_wake(bed: any, up: boolean)
	bed.awake = if up then AWAKE else nil
	if up then
		bed.pet:Do("yawn")
		bed.pet:Mood("happy")
		self.ctx.Stage.Sound:Voice("gulperling", "surprised", { kg = 900, at = bed.at.Position })
	else
		bed.pet:LookAt(nil)
		bed.pet:Mood("sleepy")
		bed.pet:Do("sleep")
	end
end

function Sleepers:Step(at: Vector3, held: number, dt: number)
	if held < DRY or (at.X - Place.X) ^ 2 + (at.Z - Place.Z) ^ 2 > NEAR * NEAR then
		self:Clear()
		return
	end
	local Stage = self.ctx.Stage
	for n, row in self:_shells() do
		local bed = self.beds[n]
		if not bed then
			local place = self.ctx:Get("Land"):Place(row, 1) * CFrame.new(0, row.foot + row.tall * LIFT, 0)
			local pet = self.ctx.Critters.New({
				line = "gulperling",
				form = 3,
				size = row.wide * TALL,
				still = true,
				quiet = true,
				own = false,
				role = "tail",
			})
			pet:Place(place)
			bed = { pet = pet, at = place, snore = n * SNORE / 4, awake = nil }
			self.beds[n] = bed
			self:_wake(bed, false)
			if self.pearls[n] then
				self.ctx:Get("Land"):Lay(self.pearls[n], CFrame.new(place.LookVector * row.wide * 0.33))
			end
		end
		local close = (at - bed.at.Position).Magnitude < TOUCH + row.wide * 0.3
		if bed.awake then
			bed.awake -= dt
			bed.pet:LookAt(at)
			if bed.awake <= 0 and not close then
				self:_wake(bed, false)
			end
			continue
		elseif close then
			self:_wake(bed, true)
			continue
		end
		bed.snore -= dt
		if bed.snore <= 0 then
			bed.snore = SNORE
			local mouth = bed.at * CFrame.new(0, row.wide * TALL * 0.6, -row.wide * 0.2)
			Stage.Sound:Voice("gulperling", "snore", { kg = 900, at = mouth.Position })
			Stage.Fx:Burst("bubbles", mouth.Position, { size = 3 })
		end
	end
end

function Sleepers:Clear()
	for n, bed in self.beds do
		bed.pet:Destroy()
		self.beds[n] = nil
		if self.pearls[n] then
			self.ctx:Get("Land"):Lay(self.pearls[n], nil)
		end
	end
end

return Sleepers
