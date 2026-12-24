--[[
	Keeps: the twelve keepsakes from dreams, each with one small thing it does (shared/Keeps.luau says what they look like).

		Keeps.act(id) -> act | nil
]]

local Keeps = {}

local V = Vector3.new
local GOLD = Color3.fromRGB(255, 226, 150)
local HUM = { 1, 3, 5, 3, 6, 5, 3, 2 }
local WORDS = { "♥", "♪", "!", "?", "zzz" }

local function top(p: any): Vector3
	return V(0, p.Size * 1.2, 0)
end

local function count(p: any, most: number): number
	p.State.n = (p.State.n or 0) % most + 1
	return p.State.n
end

local ACTS: { [string]: any } = {
	hugging_socks = {
		idle = { body = { sway = 2, period = 3 } },
		touch = function(p, who)
			-- They hold on for a moment, and do not want to let go.
			p:Busy(1.4)
			p:Goal("body", "fat", -0.3)
			who:Turn(p:Spot(0, 1, 0))
			p:Sound("purr", 1.3)
			p:Burst("hearts", top(p))
			p:After(1.1, function()
				p:Goal("body", "fat", 0)
				p:Sound("pop", 1.2)
			end)
		end,
	},
	crown_that_giggles = {
		idle = { body = { breathe = 0.02, period = 2 } },
		touch = function(p)
			p:Busy(0.9)
			for index = 0, 5 do
				p:After(index * 0.12, function()
					p:Kick("body", "roll", if index % 2 == 0 then 5 else -5)
				end)
			end
			p:Sound("giggle", 0.9 + count(p, 4) * 0.12)
			p:Burst("sparkle", top(p))
		end,
	},
	paper_moon = {
		idle = { body = { bob = 0.4, sway = 3, period = 5 } },
		touch = function(p)
			-- It opens one eye, shines and goes on sleeping.
			p:Busy(2.2)
			p:Goal("body", "up", p.Size * 0.6)
			p:Glow("body", GOLD)
			p:Sound("snore", 1.2)
			p:After(2, function()
				p:Goal("body", "up", 0)
				p:Glow("body", nil)
			end)
		end,
	},
	humming_stone = {
		idle = { body = { breathe = 0.02, period = 2.4 } },
		touch = function(p)
			p:Kick("body", "fat", 0.15)
			p:Note(HUM[count(p, #HUM)]) -- every touch is the next tone of the lullaby
			p:Burst("stars", top(p))
		end,
	},
	late_candle = {
		touch = function(p)
			-- Blown out; after a while it lights itself, too late as always.
			p:Busy(2.6)
			p:Sound("whoosh", 1.6, 0.5)
			p:Glow("body", Color3.fromRGB(120, 120, 140))
			p:Burst("smoke", top(p))
			p:After(2.2, function()
				p:Glow("body", nil)
				p:Kick("body", "up", p.Size * 0.3)
				p:Sound("cheer", 1.4, 0.6)
				p:Burst("confetti", top(p))
			end)
		end,
	},
	sky_button = {
		idle = { body = { sway = 1.5, period = 4 } },
		touch = function(p)
			p:Busy(1)
			p:Sound("clink", 1)
			p:Run(1, function(share)
				p:Shift("body", CFrame.Angles(0, (1 - (1 - share) ^ 3) * 6 * math.pi, 0))
			end, function()
				p:Shift("body", nil)
				local star = p:Star(300)
				p:BurstAt("sparkle", star or p:Spot(0, p.Size * 3, 0), { size = 3 })
			end)
		end,
	},
	never_empty_cup = {
		touch = function(p)
			-- One gulp, and it fills itself.
			p:Busy(1)
			p:Kick("body", "fat", -0.35)
			p:Sound("gulp", 1.1)
			p:Burst("crumbs", top(p))
			p:After(0.7, function()
				p:Kick("body", "fat", 0.35)
				p:Sound("pop", 0.9 + count(p, 5) * 0.08)
			end)
		end,
	},
	shy_lamp = {
		touch = function(p, who)
			-- It goes out as soon as somebody looks, and peeps when nobody does.
			p:Busy(2)
			who:Turn(p:Spot(0, 1, 0))
			p:Glow("body", Color3.fromRGB(70, 70, 100))
			p:Goal("body", "tilt", -12)
			p:Sound("squeak", 1.4, 0.6)
			p:After(1.8, function()
				p:Goal("body", "tilt", 0)
				p:Glow("body", nil)
			end)
		end,
	},
	warm_blanket = {
		idle = { body = { breathe = 0.05, period = 4 } },
		touch = function(p, who)
			p:Busy(1.8)
			who:Do("curl", 1.8)
			p:Goal("body", "fat", 0.12)
			p:Glow("body", GOLD)
			p:Sound("snore", 1, 0.6)
			p:After(1.6, function()
				p:Goal("body", "fat", 0)
				p:Glow("body", nil)
			end)
		end,
	},
	tiptoe_stool = {
		touch = function(p)
			-- It stands on its toes, as high as it can.
			p:Busy(1.5)
			p:Goal("body", "fat", 0.5)
			p:Sound("proud", 1.3)
			p:After(1.2, function()
				p:Goal("body", "fat", 0)
				p:Kick("body", "roll", 6)
				p:Sound("wobble", 1.2)
			end)
		end,
	},
	letter_box = {
		touch = function(p)
			p:Kick("body", "tilt", 6)
			p:Sound("rustle", 1.2)
			p:Say(WORDS[count(p, #WORDS)], { up = p.Size * 1.6 })
		end,
	},
	door_to_nowhere = {
		touch = function(p, who)
			-- In at the front, out at the front.
			p:Busy(1.2)
			p:Kick("body", "fat", 0.25)
			p:Sound("whoosh", 0.9)
			p:Burst("smoke", V(0, p.Size * 0.6, 0))
			who:Fling(p.Size * 0.6 + 2)
		end,
	},
}

function Keeps.act(id: string): any
	return ACTS[string.match(id, "^dream_(.+)$") or ""]
end

return Keeps
