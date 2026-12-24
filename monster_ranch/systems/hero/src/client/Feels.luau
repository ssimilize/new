--[[
	Feels: how the heroes take what happens. A cue of any system on the left, what she does on the right (core/client/Hero/Mind
	REACT); and what is heard and seen of the scenes and dances (packages/Wear/Acts say it in words: "land" "clap" "snore").

		Feels.start(ctx, system)
		Feels.said(ctx, walker, own) -> fn(word)
		Feels.world(ctx) -> fn() -> { night, music, clock, ... }        what the ranch is like now, for Mind
]]

local Feels = {}

-- Of the own hero. What is written as a function gets what the cue brings and answers with the name, or nil.
local CUES: { [string]: any } = {
	["Eggs.Cracked"] = "star",
	["Eggs.Hatched"] = "gift",
	["Eggs.WeatherChanged"] = "there",
	["Pets.Evolved"] = "won",
	["Pets.Poured"] = "yes",
	["Pets.TeamShown"] = "yes",
	["Ranch.PileBurst"] = "gift",
	["Ranch.WishGranted"] = "love",
	["Ranch.MamaStirred"] = function(up: boolean)
		return if up then "fright" else "phew"
	end,
	["Seesaw.Bought"] = "yes",
	["Starbirth.Home"] = "gift",
	["Together.Clapped"] = "laugh",
	["Together.FriendPassed"] = "call",
	["Together.GreatSoon"] = "there",
	["Toys.Fetched"] = "bravo",
	["Toys.Ate"] = "laugh",
	["Decor.Played"] = "laugh",
	["Worlds.Opened"] = "won",
}

-- What the scenes say: { sound?, volume?, burst?, size?, at = "feet" | "head" | "chest" }
local SAID: { [string]: any } = {
	step = { burst = "step", size = 0.45 },
	land = { sound = "step.light", volume = 0.5, burst = "dust", size = 0.6 },
	stomp = { sound = "step.heavy", volume = 0.7, burst = "land", size = 0.8, thump = 0.35 },
	roar = { sound = "effort", volume = 0.7, burst = "impact", size = 0.8, thump = 0.6 },
	splat = { sound = "splat", volume = 0.8, burst = "dust", size = 1.4, after = "dizzy" },
	kick = { sound = "tap", volume = 0.7, burst = "step", size = 0.6 },
	pat = { sound = "pat", burst = "hearts", size = 0.5, at = "chest" },
	hug = { sound = "heart", volume = 0.5, burst = "hearts", size = 0.7, at = "chest" },
	heart = { sound = "heart", volume = 0.4, burst = "hearts", size = 0.7, at = "chest" },
	pop = { sound = "pop", volume = 0.6, burst = "stars", size = 0.8, at = "chest" },
	aha = { sound = "sparkle", volume = 0.5, burst = "sparkle", size = 0.6, at = "head" },
	clap = { sound = "tap", volume = 0.45 },
	whirl = { sound = "whoosh", volume = 0.35 },
	flap = { sound = "flap", volume = 0.5, burst = "dust", size = 0.6 },
	float = { sound = "whoosh", volume = 0.25 },
	slide = { sound = "slide", volume = 0.3, burst = "step", size = 0.5 },
	wash = { sound = "sweep", volume = 0.3 },
	wobble = { sound = "wobble", volume = 0.3 },
	tick = { sound = "clank", volume = 0.2 },
	on = { sound = "toggle", volume = 0.5 },
	off = { sound = "deflate", volume = 0.35 },
	drum = { sound = "wood", volume = 0.4 },
	yes = { sound = "cheer", volume = 0.4 },
	hello = { sound = "cheer", volume = 0.35 },
	call = { sound = "asks", volume = 0.6, calls = true },
	gasp = { sound = "surprised", volume = 0.45 },
	giggle = { sound = "giggle", volume = 0.5 },
	yawn = { sound = "yawn", volume = 0.4 },
	snore = { sound = "snore", volume = 0.25, burst = "zzz", size = 0.6, at = "head" },
	sneeze = { sound = "sneeze", volume = 0.6, burst = "dust", size = 0.6, at = "head" },
	whoa = { sound = "wobble", volume = 0.4 },
}

function Feels.world(ctx: any): () -> any
	local out = {}
	return function()
		local stage = ctx.Stage
		out.night = stage.Rooms ~= nil and stage.Rooms.Place == "ranch.night"
		out.music = ctx.Prefs.Music() > 0.05
		out.clock = stage.Beat() * 0.5
		return out
	end
end

function Feels.said(ctx: any, walker: any, own: boolean): (string) -> ()
	local names: { [string]: boolean }? = nil
	return function(word: string)
		local row = SAID[word]
		local hero = walker.Hero
		if not row or not hero:Ready() then
			return
		end
		local place = hero:Feet().Position
		if row.at == "head" then
			place = hero:Head().Position + Vector3.new(0, 0.9, 0)
		elseif row.at == "chest" then
			place = hero:Middle().Position + hero:Feet().LookVector * 0.9
		end
		if not names then
			names = {}
			for _, name in ctx.Stage.Sound:Names() do
				(names :: any)[name] = true
			end
		end
		if row.sound and (names :: any)[row.sound] then
			ctx.Stage.Sound:Play(
				row.sound,
				{ at = place, volume = (row.volume or 0.5) * (if own then 1 else 0.5) }
			)
		end
		if row.burst then
			ctx.Stage.Fx:Burst(row.burst, place, { size = row.size })
		end
		if row.after then
			ctx.Stage.Fx:Burst(row.after, hero:Head().Position + Vector3.new(0, 1, 0), { size = 0.7 })
		end
		if not own or not ctx.Critters then
			return
		end
		if row.thump then -- small pets hop when she stamps
			ctx.Critters.Thump(place, row.thump)
		end
		if row.calls then
			for i, critter in ctx.Critters.Near(place, 20) do
				if i > 4 then
					break
				end
				critter:LookAt(hero:Head().Position)
				task.delay(0.15 * i, function()
					if not critter.gone and not critter:Doing() then
						critter:Do("hop")
					end
				end)
			end
		end
	end
end

function Feels.start(ctx: any, system: any)
	for cue, answer in CUES do
		ctx.Cue:Subscribe(cue, function(...)
			local walker = system:Of()
			local name = if type(answer) == "function" then answer(...) else answer
			if walker and name then
				walker.Mind:React(name)
			end
		end)
	end
	-- A pet that lands from the sky shakes whoever stands there, by its weight.
	ctx.Cue:Subscribe("Seesaw.Landing", function(_, _, kg: number?)
		local heavy = math.clamp(math.log10(math.max(kg or 1, 1)) / 5, 0.05, 0.8)
		for _, walker in system:All() do
			if walker.Doing == "stand" and walker.Hero:Ready() then
				walker.Hero._mover:Press(heavy)
			end
		end
	end)
end

return Feels
