--[[
	Heads: at dusk the four on the jars yawn one after another, clockwise (Clock.yawn): each leans back, says it in its own voice, and
	lets a bubble go.

		local heads = Heads.new(ctx)
		heads:Step(hour)               every frame near the lagoon
		heads:Clear()                  they sit straight
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Clock = require(Shared.Clock)
local Place = require(Shared.Place)

local Heads = {}
Heads.__index = Heads

local LEAN, RISE = math.rad(13), 5
local NECK = 72 -- the top of the mould they sit on
local OUT = 50 -- studs from the middle of a head to before its mouth
-- whose voice, and how heavy they are
local VOICE = {
	hippo = { "gulperling", 900 },
	axolotl = { "bubblin", 300 },
	puffer = { "jellow", 500 },
	frog = { "mudpuff", 700 },
}

function Heads.new(ctx: any): any
	return setmetatable({ ctx = ctx, rows = nil, hats = {}, wide = {} }, Heads)
end

function Heads:_rows(): { any }
	if not self.rows then
		self.rows = {}
		for _, row in self.ctx:Get("Land"):Rows("jelly") do
			local n = table.find(Place.HEADS, string.sub(row.recipe, 7))
			if n then
				self.rows[n] = row
			end
		end
		for _, row in self.ctx:Get("Land"):Rows("jelly") do -- the cherry on the puffer
			for _, head in self.rows do
				if row.recipe == "jelly/cherry" and (row.x - head.x) ^ 2 + (row.z - head.z) ^ 2 < 25 then
					self.hats[head] = row
				end
			end
		end
	end
	return self.rows
end

function Heads:_say(row: any, n: number)
	local voice = VOICE[Place.HEADS[n]]
	local at = Vector3.new(row.x, 110, row.z)
	self.ctx.Stage.Sound:Voice(voice[1], "yawn", { kg = voice[2], at = at })
end

function Heads:Step(hour: number)
	for n, row in self:_rows() do
		local wide = Clock.yawn(hour, n)
		local was = self.wide[n] or 0
		if wide ~= was then
			self.wide[n] = wide
			self:_lay(row, wide)
			if was == 0 then
				self:_say(row, n)
			elseif wide == 0 then
				local at = Vector3.new(row.x, 110, row.z)
				local out = (Vector3.new(Place.X, 110, Place.Z) - at).Unit * OUT
				self.ctx.Stage.Fx:Burst("bubbles", at + out, { size = 14 })
			end
		end
	end
end

-- Back over the neck, away from the lagoon.
function Heads:_lay(row: any, wide: number)
	local Land = self.ctx:Get("Land")
	local move: CFrame? = nil
	if wide > 0 then
		local neck = CFrame.lookAt(Vector3.new(row.x, NECK, row.z), Vector3.new(Place.X, NECK, Place.Z))
		move = neck * CFrame.new(0, RISE * wide, 0) * CFrame.Angles(LEAN * wide, 0, 0) * neck:Inverse()
	end
	Land:Lay(row, move)
	if self.hats[row] then
		Land:Lay(self.hats[row], move)
	end
end

function Heads:Clear()
	for n, wide in self.wide do
		if wide > 0 then
			self:_lay(self:_rows()[n], 0)
		end
	end
	table.clear(self.wide)
end

return Heads
