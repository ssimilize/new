--[[
	Upside: she walks on the ceiling. Lamps grow like flowers, tables hang down with their cloth, and in the floor is the sky.
	Wrong under a cloth: it winds round her and unwinds again, back where she came from. Wrong over the sky: the wind blows her back.
]]
local Players = game:GetService("Players")
local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local TALL = 17

local Upside = { Names = { "train/table", "train/skylight", "train/cake", "train/guard", "train/bubble" } }
Upside.__index = Upside

function Upside.new(inside: any, n: number, state: any): any
	local self = setmetatable({ inside = inside, n = n, time = 0, strips = {}, hung = {} }, Upside) :: any
	local at = inside:At(n)
	for i, strip in state.strips do
		local small = strip.size == 0
		local middle = at * CF(0, if small then TALL else 0, (strip.from + strip.to) / 2)
		self.strips[i] = {
			it = inside:Thing(if small then "train/table" else "train/skylight", { shadow = small }),
			at = middle,
			size = strip.size,
			wobble = 0,
			wind = if small
				then nil
				else inside.ctx.Stage.Fx:Loop(
					"dust",
					self:_spot(middle * CF(0, 1, 0)),
					{ size = 2, colour = Color3.fromRGB(230, 246, 255), life = 0.7 }
				),
		}
	end
	-- A cake that ought to stand, and one of his guards who has not noticed yet.
	self.hung[1] = { it = inside:Thing("train/cake"), at = at * CF(-5.5, TALL, 5) }
	self.hung[2] =
		{ it = inside:Thing("train/guard"), at = at * CF(5.6, TALL - 1.4, 38.5) * TURN(0, 0.4, math.pi) }
	self.hung[3] = { it = inside:Thing("train/cake"), at = at * CF(-6, TALL, 39) }
	return self
end

function Upside:_spot(at: CFrame): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency =
		"TrainWind", true, false, false, false, 1
	part.Size, part.CFrame, part.Parent = V(18, 0.2, 6), at, self.inside.folder
	return part
end

function Upside:Step(dt: number, state: any, _now: number, here: boolean)
	self.time += dt
	local time, inside = self.time, self.inside
	local x, z, size = inside:Me(self.n)
	for i, strip in self.strips do
		local row = state.strips[i]
		local under = here and z > row.from and z < row.to
		strip.wobble = math.max(0, strip.wobble - dt * 1.3)
		local w = strip.wobble
		if strip.size == 0 then
			-- It sways with the train, and rustles over the back of whoever creeps under it.
			local sway = 0.02 * math.sin(time * 2.4 + i) + 0.16 * w * math.sin(time * 15)
			strip.it:At(strip.at * TURN(sway * 0.6, 0, sway), 1, V(1, 1 + 0.03 * w * math.sin(time * 20), 1))
			if under and math.floor(z / 2.6) ~= self.brushed then
				self.brushed = math.floor(z / 2.6)
				inside:Say("rustle", inside:At(self.n) * V(x, 3, z), 1.2, 0.5)
			end
		else
			strip.it:At(strip.at, 1)
			strip.wind:Set(0.35 + w)
			if under and math.floor(z / 3.4) ~= self.barred then
				self.barred = math.floor(z / 3.4)
				inside:Say("clink", inside:At(self.n) * V(x, 0, z), 0.8 + 0.1 * (self.barred % 3), 0.7)
			end
		end
	end
	for i, one in self.hung do
		local sway = 0.05 * math.sin(time * 2.4 + i)
		one.it:At(one.at * TURN(sway, 0, sway), 1)
	end
	if here then
		local past = state.past["u" .. Players.LocalPlayer.UserId] or 0
		local row = state.strips[past + 1]
		inside:Wants(
			if not state.open and row and row.size ~= size and z > row.from - 9 then row.size else nil
		)
	end
end

function Upside:Fact(fact: any, mine: boolean)
	local inside, strip = self.inside, self.strips[fact.strip or 0]
	if fact.what == "slip" and strip then
		strip.wobble = 1
		if strip.size == 0 then
			inside:Say("bounce", strip.at.Position - V(0, 12, 0), 0.8)
			inside:Say("bell", strip.at.Position - V(0, 12, 0), 1.6, 0.7)
		else
			inside:Say("wind", strip.at.Position, 1.3)
			inside:Say("whoosh", strip.at.Position, 1.2)
			inside.ctx.Stage.Fx:Burst("poof", strip.at.Position + V(0, 2, 0), { size = 2.6 })
		end
		if mine then
			inside:Slip(self.n, fact.back)
		end
	elseif fact.what == "past" and strip then
		inside:Say("star", strip.at.Position, 1 + fact.strip * 0.15, 0.8)
	end
end

function Upside:Destroy()
	for _, strip in self.strips do
		strip.it:Destroy()
		if strip.wind then
			strip.wind:Stop()
		end
	end
	for _, one in self.hung do
		one.it:Destroy()
	end
	for _, part in self.inside.folder:GetChildren() do
		if part.Name == "TrainWind" then
			part:Destroy()
		end
	end
	self.inside:Wants(nil)
end

return Upside
