--[[
	Natures: what a thing of a land does when it is touched at home. 1,400 things, so it goes by what they are: a house has
	a door and a chimney, a mushroom throws you up, a tree rains leaves, a bell rings, a sheep jumps. Whatever fits
	nowhere wobbles, and that is a nature as well. The verbs are those of decor's acts (decor/shared/Acts/Kit.luau).

		Natures.act(thing) -> act          which nature a thing has: shared/Kinds.luau
]]

local Kinds = require(game:GetService("ReplicatedStorage").Systems.Home.Kinds)

local Natures = {}

local V = Vector3.new

local function top(p: any): Vector3
	return V(0, p.State.high or p.Size, 0)
end

local ACTS: { [string]: any } = {
	house = {
		touch = function(p)
			-- Knock, and somebody is at home: the roof lifts, smoke comes out, a light goes over the walls.
			p:Busy(1.6)
			for index = 0, 1 do
				p:After(index * 0.16, function()
					p:Sound("wood", 1.1 + index * 0.1)
					p:Kick("body", "tilt", 1.5)
				end)
			end
			p:After(0.5, function()
				p:Kick("body", "fat", 0.16)
				p:Sound("bell", 1.2, 0.6)
				p:Glow("body", Color3.fromRGB(255, 226, 150))
				p:Burst("smoke", top(p), { size = p.Size * 0.12 })
			end)
			p:After(1.2, function()
				p:Glow("body", nil)
			end)
		end,
	},
	bounce = {
		touch = function(p, who)
			p:Kick("body", "fat", -0.45)
			p:Sound("bounce", 1)
			p:Burst("dust", V(0, 0.2, 0), { size = p.Size * 0.2 })
			who:Fling(p.Size * 1.6 + 3)
		end,
	},
	ring = {
		touch = function(p)
			local n = (p.State.n or 0) % 5 + 1
			p.State.n = n
			p:Kick("body", "roll", 9)
			p:Note(n)
			p:Glow("body", Color3.fromRGB(255, 236, 160))
			p:Burst("sparkle", top(p), { size = p.Size * 0.15 })
			p:After(0.4, function()
				p:Glow("body", nil)
			end)
		end,
	},
	leaf = {
		touch = function(p)
			p:Kick("body", "roll", 7)
			p:Kick("body", "tilt", -5)
			p:Sound("rustle", 1)
			p:Burst("petals", V(0, (p.State.high or p.Size) * 0.7, 0), { size = p.Size * 0.18 })
		end,
	},
	beast = {
		touch = function(p, who)
			p:Busy(1)
			p:Kick("body", "up", (p.State.high or p.Size) * 0.35)
			p:Kick("body", "fat", 0.2)
			p:Sound(if (p.State.n or 0) % 3 == 2 then "giggle" else "squeak", 1)
			p.State.n = (p.State.n or 0) + 1
			p:Burst("hearts", top(p), { size = p.Size * 0.15 })
			who:Turn(p:Spot(0, 1, 0))
		end,
	},
	wet = {
		touch = function(p)
			p:Kick("body", "fat", -0.2)
			p:Sound("splash", 1)
			p:Burst("splash", V(0, 0.4, 0), { size = p.Size * 0.3 })
		end,
	},
	spin = {
		touch = function(p)
			p:Busy(1.4)
			p:Sound("whoosh", 1.2, 0.6)
			p:Run(1.4, function(share)
				p:Shift("body", CFrame.Angles(0, (1 - (1 - share) ^ 2.6) * 4 * math.pi, 0))
			end, function()
				p:Shift("body", nil)
			end)
		end,
	},
	plain = {
		touch = function(p)
			p:Kick("body", "fat", -0.2)
			p:Kick("body", "roll", 4)
			p:Sound("wobble", 1.2, 0.7)
		end,
	},
}

local IDLE = {
	house = { breathe = 0.008, period = 4 },
	bounce = { breathe = 0.02, period = 3 },
	leaf = { sway = 1.6, period = 4.4 },
	beast = { breathe = 0.03, period = 2.2 },
	ring = { sway = 1, period = 5 },
	wet = { breathe = 0.012, period = 3.4 },
}

local made: { [string]: any } = {}

function Natures.act(thing: any): any
	local kind = Kinds.of(thing.id)
	local name = kind .. math.round(thing.height)
	if not made[name] then
		local act = table.clone(ACTS[kind])
		act.idle = IDLE[kind] and { body = IDLE[kind] }
		act.start = function(p)
			p.State.high = thing.height
		end
		made[name] = act
	end
	return made[name]
end

return Natures
