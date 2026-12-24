--[[
	Glass: under a prism the body she has just been stays beside her for a beat, made of glass, and hits what it beats (Laws, `glass`).
	Everybody sees it from the end of a clash to the end of the next one: a pale copy that shimmers through the colours, half behind the
	two. When it hits it jumps at the other one and breaks; when it does not it is gone with a twinkle.

		Glass.new(stand) -> glass
		glass:Leave(fighter, who, size, other, seat)      the body it wears now stays there; who = "me" | "it", other = size of the other one
		glass:Hit(fighter, rival)                         it has hit: off it goes
		glass:Gone(fighter)                               it breaks where it stands          glass:Has(fighter) -> size | nil
				glass:End()                                       the fight is over: those that stand are gone, whoever jumps still hits
		glass:Step(dt)        glass:Clear()

]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local pi, sin, rad = math.pi, math.sin, math.rad
local SEE = 0.5 -- how clear it is
local PALE, ROUND = 0.38, 0.22 -- how much colour, and how often a second it goes through all of them
local SLIDE = 0.35 -- seconds until it stands beside her
local JUMP = 0.16 -- seconds from there to the other one

local Glass = {}
Glass.__index = Glass

function Glass.new(stand)
	return setmetatable({ stand = stand, all = {}, t = 0 }, Glass)
end

function Glass:Has(fighter): number?
	local one = self.all[fighter]
	return if one and not one.rival then one.size else nil
end

function Glass:Leave(fighter, who: string, size: number, other: number, seat: number?)
	self:Gone(fighter)
	local model = fighter:Ghost(Color3.fromHSV(0.55, PALE, 1), SEE)
	if not model then
		return
	end
	local pieces = {}
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			table.insert(pieces, piece)
		end
	end
	local home, turn = Places.glass(who, size, other, seat)
	self.all[fighter] = {
		model = model,
		pieces = pieces,
		size = size,
		tall = fighter.tall,
		from = fighter.at,
		home = home,
		at = fighter.at,
		turn = turn,
		t = 0,
	}
end

function Glass:Hit(fighter, rival)
	local one = self.all[fighter]
	if one and not one.rival then
		one.rival, one.from, one.t = rival, one.at, 0
	end
end

function Glass:_break(fighter, loud: boolean)
	local one = self.all[fighter]
	self.all[fighter] = nil
	one.model:Destroy()
	local stage = self.stand.stage
	local middle = one.at + V(0, one.tall * 0.5, 0)
	stage.Fx:Burst(if loud then "shatter" else "sparkle", middle, { size = math.max(0.5, one.tall / 9) })
	if loud then
		stage.Sound:Play("shatter", { at = one.at, volume = 0.6, pitch = 1.3 - 0.15 * one.size })
	end
end

function Glass:Gone(fighter)
	if self.all[fighter] then
		self:_break(fighter, false)
	end
end

function Glass:End()
	for fighter, one in self.all do
		if not one.rival then
			self:_break(fighter, false)
		end
	end
end

function Glass:Step(dt: number)
	self.t += dt
	for fighter, one in self.all do
		one.t += dt
		local share = math.min(1, one.t / (if one.rival then JUMP else SLIDE))
		if one.rival then
			one.at = one.from:Lerp(one.rival.at, share * share) + V(0, sin(share * pi) * 0.3 * one.tall, 0)
			if share == 1 then
				self:_break(fighter, true)
				one.rival.body:Squash(0.35)
				continue
			end
		else
			one.at = one.from:Lerp(one.home, share * (2 - share))
		end
		local lean = rad(3) * sin(one.t * 2.6)
		one.model:PivotTo(self.stand:Frame(C(one.at) * A(0, rad(one.turn) + pi, lean)))
		for index, piece in one.pieces do
			piece.Color = Color3.fromHSV((self.t * ROUND + index * 0.13) % 1, PALE, 1)
		end
	end
end

function Glass:Clear()
	for fighter, one in self.all do
		one.model:Destroy()
		self.all[fighter] = nil
	end
end

return Glass
