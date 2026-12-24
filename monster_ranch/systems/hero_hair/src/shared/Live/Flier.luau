--!native
--[[
	Flier: a small creature that has found her hat: a moth around the lamp, a bee at the sunflower, a fly the frog has seen.
	Two drawings, wings up and wings down. When she flies off it comes after her as well as it can.

		local moth = Flier.new(kit, "moth" | "bee" | "fly")
		moth:Step(dt, goal, { beat = 24, near = 5, size = 1, rest = false })      goal: where it wants to be, in the world
		moth.at      moth:Hide()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Move = require(ReplicatedStorage.Packages.Wear.Move)

local Flier = {}
Flier.__index = Flier

local KINDS = {
	moth = {
		wing = 0xFFE9C2,
		spot = 0xD9925A,
		body = 0xB9805A,
		wide = 0.3,
		high = 0.2,
		long = 0.15,
		thick = 0.085,
	},
	bee = {
		wing = 0xE9F6FF,
		body = 0xFFC62E,
		stripe = 0x3A2430,
		wide = 0.2,
		high = 0.13,
		long = 0.17,
		thick = 0.13,
	},
	fly = { wing = 0xDDF0FF, body = 0x4A3E66, wide = 0.19, high = 0.1, long = 0.12, thick = 0.105 },
}

function Flier.new(kit: any, kind: string): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local own: any = KINDS[kind]
	local things = {}
	for form = 1, 2 do
		things[form] = Toon.thing(kit, "head." .. kind .. form, function(w, c)
			local card = Toon.card(w)
			local ink = Toon.ink(c)
			local up = if form == 1 then 0.85 else -0.35
			for _, way in { "ink", "fill" } do
				for side = -1, 1, 2 do
					local wing = Toon.oval(
						side * own.wide * 0.72,
						up * own.wide * 0.5 + 0.03,
						own.wide,
						own.high,
						side * up * 0.8
					)
					card:Fill(
						if way == "ink" then Toon.grow(wing, 0.035) else wing,
						if way == "ink" then ink else own.wing
					)
					if own.spot and way == "fill" then
						card:Fill(
							Toon.oval(side * own.wide * 0.95, up * own.wide * 0.62 + 0.03, 0.09, 0.07, 0),
							own.spot
						)
					end
				end
			end
			local body = Toon.oval(0, 0, own.thick, own.long, 0)
			card:Fill(Toon.grow(body, 0.035), ink)
			card:Fill(body, own.body)
			if own.stripe then
				card:Fill(Toon.oval(0, -0.05, own.thick * 0.94, 0.028, 0), own.stripe)
				card:Fill(Toon.oval(0, -0.125, own.thick * 0.62, 0.022, 0), own.stripe)
			end
			-- Two eyes that see everything.
			for side = -1, 1, 2 do
				card:Fill(Toon.oval(side * 0.06, own.long * 0.55, 0.062, 0.068, 0), 0xFFFFFF)
				card:Fill(Toon.oval(side * 0.05, own.long * 0.55, 0.03, 0.036, 0), 0x1C1430)
			end
			return card.shape
		end, { line = 0, tones = false })
	end
	return setmetatable({ kit = kit, Toon = Toon, flip = Toon.flip(kit, things), clock = 0 }, Flier)
end

function Flier:Hide()
	self.flip:Hide()
	self.at = nil
end

function Flier:Step(dt: number, goal: Vector3, o: any?)
	local more: any = o or {}
	local was = self.at or goal
	if (goal - was).Magnitude > 9 then
		was = goal + (was - goal).Unit * 9 -- it takes a short cut
	end
	local at = was:Lerp(goal, 1 - math.exp(-dt * (more.near or 5)))
	local pace = if dt > 0 then (at - was) / dt else Vector3.zero
	self.at = at
	self.clock += dt * (more.beat or 24)
	local out = self.kit:Facing(at)
	-- It leans to where it goes.
	local side = pace:Dot(out.RightVector)
	self.lean = (self.lean or 0)
		+ (math.clamp(side * 7, -50, 50) - (self.lean or 0)) * (1 - math.exp(-dt * 8))
	local bob = if more.rest then 0 else 0.05 * Move.wave(self.clock * 0.6, 2)
	self.flip:Show(
		if more.rest and self.clock % 9 > 1 then 1 elseif self.clock % 2 < 1 then 1 else 2,
		self.Toon.upright(self.kit, at + Vector3.new(0, bob, 0)) * CFrame.Angles(0, 0, math.rad(self.lean)),
		more.size or 1
	)
end

return Flier
