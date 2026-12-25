--[[
	Tuft: whoever has no body, not yet or because there are too many near her, sits under a leaf as large as itself and peeps out:
	nobody sees a bare shape near by. When the body is there the leaf flies off. If it has to go meanwhile, the leaf hops along.

		local tuft = Tuft.new(ctx)
		tuft:Show(row, x, y, z, r, speed, now)      this frame it is under its leaf
		tuft:Lift(row, now)                         its body is here: the leaf flies off (row.tuft is nil from now on)
		tuft:Hide(row)                              away with it at once
		tuft:Step(now)                              those that fly
		tuft:Count() -> number
]]

local Workspace = game:GetService("Workspace")
local Thing = require(script.Parent.Thing)

local Tuft = {}
Tuft.__index = Tuft

local GROW = 0.35 -- seconds until the leaf lies there
local FLIES = 0.6
local sin, abs, clamp, pi = math.sin, math.abs, math.clamp, math.pi

-- What grows in a land of this stuff.
local LEAF = {
	ink = Color3.fromRGB(110, 214, 92),
	jelly = Color3.fromRGB(70, 214, 196),
	clay = Color3.fromRGB(150, 196, 84),
	plush = Color3.fromRGB(255, 158, 190),
	foil = Color3.fromRGB(255, 196, 74),
	paint = Color3.fromRGB(92, 190, 120),
	film = Color3.fromRGB(176, 180, 200),
	fluff = Color3.fromRGB(150, 214, 255),
	moon = Color3.fromRGB(186, 164, 255),
}

local function at(one: any, place: CFrame, scale: number)
	scale = math.max(scale, 0.02)
	one.thing:At(place, scale)
	one.eyes:At(place, scale)
end

local function gone(one: any)
	one.thing:Destroy()
	one.eyes:Destroy()
end

function Tuft.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, on = {} :: { [any]: boolean }, flying = {} :: { any } }, Tuft)
	ctx.World.Kit:Expect("wild/leaf", 600)
	ctx.World.Kit:Expect("wild/peep", 600)
	ctx.Bin:Add(function()
		for row in self.on do
			self:Hide(row)
		end
		for _, one in self.flying do
			gone(one)
		end
		table.clear(self.flying)
	end)
	return self
end

function Tuft:Show(row, x: number, y: number, z: number, r: number, speed: number, now: number)
	local one = row.tuft
	if not one then
		one = {
			thing = Thing.new(self.ctx.World.Kit, "wild/leaf", Workspace, {
				shadow = row.studs > 5,
				colour = LEAF[row.stuff] or LEAF.ink,
			}),
			eyes = Thing.new(self.ctx.World.Kit, "wild/peep", Workspace),
			from = now,
			turn = ((row.id * 0.618) % 1 - 0.5) * 0.9, -- no two lie the same way, but the eyes look where it goes
		}
		row.tuft = one
		self.on[row] = true
	end
	local k = clamp((now - one.from) / GROW, 0, 1)
	local s = row.studs
	local hop = 0
	if speed > 0.1 then
		hop = abs(sin((now + row.id * 0.7) * (2.2 + speed / (2 * s)) * pi * 0.5)) * 0.16 * s
	end
	-- It breathes: the leaf goes up and down on somebody's back.
	local breath = sin(now * 1.6 + row.id)
	one.place = CFrame.new(x, y + hop + 0.012 * breath * s, z)
		* CFrame.Angles(0, r + pi + one.turn, 0) -- the eyes are at its tip
		* CFrame.Angles(0.025 * breath, 0, 0.02 * sin(now * 0.9 + row.id))
	one.scale = s * k * (2 - k)
	at(one, one.place, one.scale)
end

function Tuft:Lift(row, now: number)
	local one = row.tuft
	if one then
		if now - one.from < GROW then -- it had hardly begun to lie there
			self:Hide(row)
			return
		end
		row.tuft, self.on[row] = nil, nil
		one.off = now
		table.insert(self.flying, one)
	end
end

function Tuft:Hide(row)
	local one = row.tuft
	if one then
		row.tuft, self.on[row] = nil, nil
		gone(one)
	end
end

function Tuft:Step(now: number)
	for i = #self.flying, 1, -1 do
		local one = self.flying[i]
		local k = (now - one.off) / FLIES
		if k >= 1 then
			gone(one)
			table.remove(self.flying, i)
		else
			local s = one.scale
			at(
				one,
				one.place
					* CFrame.new(0.5 * s * sin(k * 5), s * (1.5 * k - 0.5 * k * k), -1.1 * s * k)
					* CFrame.Angles(-k * 2.6, k * 1.4, 0.6 * sin(k * 7)),
				s * (1 - k * k)
			)
		end
	end
end

function Tuft:Count(): number
	local n = 0
	for _ in self.on do
		n += 1
	end
	return n
end

return Tuft
