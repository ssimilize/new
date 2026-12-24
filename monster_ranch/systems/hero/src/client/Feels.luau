--[[
	Feels: how the heroes take what happens. A cue of any system on the left, what she does on the right (core/client/Hero/Mind
	REACT); and what is heard and seen of the scenes and dances (packages/Wear/Acts say it in words: "land" "clap" "snore").

		Feels.start(ctx, system)
		Feels.said(ctx, walker, own) -> fn(word)
		Feels.looks(ctx, system)                     a hill that wakes, a friend who waves, a wild one that bows: she sees it first
		Feels.world(ctx, system) -> fn() -> { night, rain, cold, music, clock }      what it is like around her now, for Mind
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Around = require(script.Parent.Around)

local Feels = {}

-- The dog of Toon gets up twelve minutes a week: his tail beats, he stands, and he yawns as he lies down again, which is catching.
local HOUND: { [string]: string } = { beats = "there", wakes = "awe", stands = "awe", lies = "tired" }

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
	-- The open world
	["Wild.Bowed"] = "dared",
	["Mount.Crossed"] = "awe",
	["Dreams.Opened"] = "awe",
	["Dreams.Closed"] = "woke",
	["Nests.Hatched"] = "gift",
	["Hold.Over"] = function(joined: boolean)
		return if joined then "love" else nil
	end,
	["Tasks.Ended"] = function(_, solved: boolean)
		return if solved then "won" else "missed"
	end,
	["Toon.Chord"] = "yes", -- the stones have sung
	["Jelly.Song"] = "yes",
	["Land.Cloud"] = "laugh", -- a cloud has thrown her back
	["Land.Hound"] = function(what: string)
		return HOUND[what]
	end,
	["Leap.Landed"] = function(landed: any)
		return if type(landed) == "table" and (landed.stars or 0) >= 3 then "won" else "yes"
	end,
}

local HILL = 3 -- a size
local WAKES = 420 -- studs: a hill that rises there is worth a look, whatever she does
local LAUGHS = 90 -- studs: so near a pile that laughs, she laughs as well
local GREETS = 60 -- studs: so far she sees that a friend waves
local WAVES = { wave = true, ["pose/hello"] = true, ["pose/wave"] = true, ["pose/call"] = true }

-- The nine baths: what runs off her, and what she makes of what has become of her monster (rows of Mind.REACT).
local BATHS: { [string]: { colour: Color3, after: string } } = {
	ink = { colour = Color3.fromHex("33225A"), after = "laugh" },
	jelly = { colour = Color3.fromHex("FF7FBE"), after = "laugh" },
	clay = { colour = Color3.fromHex("D97F52"), after = "what" },
	plush = { colour = Color3.fromHex("FFC4CF"), after = "love" },
	foil = { colour = Color3.fromHex("C9D2E6"), after = "gift" },
	paint = { colour = Color3.fromHex("FFC531"), after = "gift" },
	film = { colour = Color3.fromHex("5A5650"), after = "what" },
	fluff = { colour = Color3.fromHex("FFF6EA"), after = "cold" },
	moon = { colour = Color3.fromHex("C6D0FF"), after = "awe" },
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
	shake = { sound = "sweep", volume = 0.5, burst = "splash", size = 0.8, at = "chest", bath = true },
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
	-- Off her monster, down from a hill (core/client/Hero/Feet): it opens, it beats, she is down. others: of my own hero and of whoever
	-- gets on Mount says it (Feel:Hops, :Mounts, :Did).
	hopoff = { sound = "hop.off", volume = 0.8, others = true },
	open = { sound = "hop.open", volume = 0.9, burst = "impact", size = 0.9, at = "chest" },
	beat = { sound = "hop.flap", volume = 0.5 },
	down = { sound = "hop.down", volume = 0.8, burst = "dust", size = 1.3, others = true },
}

function Feels.world(ctx: any, system: any): () -> any
	local out = {}
	return function()
		local stage = ctx.Stage
		local open = Around.of(ctx, system)
		if open then
			out.night, out.rain, out.cold = open.night, open.rain, open.cold
		else
			out.night = stage.Rooms ~= nil and stage.Rooms.Place == "ranch.night"
		end
		out.music = ctx.Prefs.Music() > 0.05
		out.clock = stage.Beat() * 0.5
		return out
	end
end

function Feels.said(ctx: any, walker: any, own: boolean): (string, any) -> ()
	local names: { [string]: boolean }? = nil
	return function(word: string, more: any)
		local row = SAID[word]
		local hero = walker.Hero
		if not row or not hero:Ready() or walker._lent or own and row.others then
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
			ctx.Stage.Sound:Play(row.sound, {
				at = place,
				volume = (row.volume or 0.5) * (if own then 1 else 0.5),
				kind = if more then more.by else nil,
				body = if more then more.body else nil,
			})
		end
		if row.burst then
			ctx.Stage.Fx:Burst(
				row.burst,
				place,
				{ size = row.size, colour = if row.bath then walker.bath else nil }
			)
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

-- Into the bath with her monster and out of it again; what she says of it, it says as well (Bath of the critters, one second).
local function baths(ctx: any, system: any)
	local last: string? = nil
	ctx.Store:Watch("session.Mount.dip", function()
		local dip = ctx.Store:Get("session.Mount.dip")
		local stuff = if type(dip) == "table" then dip.stuff else nil
		if stuff == last then
			return
		end
		last = stuff
		local row, walker = stuff and BATHS[stuff], system:Of()
		if not row or not walker or not walker.Hero:Ready() then
			return
		end
		walker.bath = row.colour
		system:Do("dunk", {
			done = function()
				walker.Mind:React(row.after)
			end,
		})
	end)
end

function Feels.start(ctx: any, system: any)
	baths(ctx, system)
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

-- What is worth a look: she finds it before the player does, and the player follows her eyes.
function Feels.looks(ctx: any, system: any)
	local function me(): (any, Vector3?)
		local mine = system:Of()
		if not mine or not mine.Hero:Ready() then
			return nil, nil
		end
		return mine, mine.Hero:Feet().Position
	end
	-- Something becomes a hill, or stops being one.
	ctx.Cue:Subscribe("Big.Sized", function(key: string, size: number?, was: number?)
		if size ~= HILL and was ~= HILL then
			return
		end
		local mine, here = me()
		local Big, Mount = ctx:Get("Big"), ctx:Get("Mount")
		if not mine or Mount and Mount.Lead and Mount:Lead() == key then
			return
		end
		local user = tonumber(string.match(key, "^m_(%d+)_"))
		local body = user and Mount and Mount.Body and Mount:Body(user)
		local thing = Big and Big.Find and Big:Find(key)
		local function top(): Vector3?
			if body and not body.gone then
				return body.place.Position + Vector3.new(0, body.height * 0.8, 0)
			end
			return thing and thing.at + Vector3.new(0, (thing.tall or 8) * 0.8, 0)
		end
		local at = top()
		if at and (at - here :: Vector3).Magnitude < WAKES then
			mine.Mind:Notice(top, 3.4, 0.9)
			if size == HILL then
				mine.Mind:React("awe")
			end
		end
	end)
	-- The light flies ahead: she looks where it goes, and points.
	local led: any = nil
	ctx.Cue:Subscribe("Story.Lead", function(lead: any)
		local mine, here = me()
		if not mine or type(lead) ~= "table" or not lead.x or lead.id == led then
			return
		end
		led = lead.id
		mine.Mind:Notice(Vector3.new(lead.x, (here :: Vector3).Y + 6, lead.z), 2.4, 0.8)
		mine.Mind:React("there")
	end)
	-- A wild one asks her to play.
	ctx.Cue:Subscribe("Wild.Bowed", function(row: any)
		local mine = me()
		local Wild = ctx:Get("Wild")
		if mine and Wild and type(row) == "table" then
			mine.Mind:Notice(function()
				local at = Wild:At(row.key)
				return at and at.Position + Vector3.new(0, 1.5, 0)
			end, 3, 0.85)
		end
	end)
	-- Three rocks sing their sizes and she gives them back: each with the call of that size, as in a fight.
	local task: string? = nil
	ctx.Cue:Subscribe("Tasks.Began", function(kind: string)
		task = kind
	end)
	ctx.Cue:Subscribe("Tasks.Ended", function()
		task = nil
	end)
	ctx.Cue:Subscribe("Big.Tapped", function(size: number)
		if task == "copy" then
			system:Do("call", { size = size })
		end
	end)
	-- The dog of Toon: first his tail, then his face, as high as he has it now.
	ctx.Cue:Subscribe("Land.Hound", function(what: string)
		local mine, Land = me(), ctx:Get("Land")
		local folder = ReplicatedStorage.Systems:FindFirstChild("Land")
		if not mine or not Land or not Land.Hound or not folder then
			return
		end
		local Dog = require(folder.Dog) :: any
		local tail, head = Dog.TAIL[4], Dog.HEAD
		local spot = if what == "beats"
			then Vector3.new(tail[1], tail[2], tail[3])
			else Vector3.new(head[1], 50, head[2])
		mine.Mind:Notice(function()
			return Land:Hound() * spot
		end, 4, 0.8)
	end)
	-- The one underneath a pile of friends laughs, and everybody around has to.
	ctx.Cue:Subscribe("Chain.Laugh", function(news: any)
		local mine, here = me()
		local Home = ctx:Get("Home")
		local yard = Home and Home.Yard and type(news) == "table" and Home:Yard(news.user)
		if mine and yard and (yard.plot.Position - here :: Vector3).Magnitude < LAUGHS then
			mine.Mind:Notice(yard.plot.Position + Vector3.new(0, 6, 0), 2.6, 0.8)
			mine.Mind:React("laugh")
		end
	end)
	-- A friend shows something: she looks, and whoever waves gets a wave.
	local function shown(userId: number, path: string)
		local mine, here = me()
		local other = userId ~= ctx.Player.UserId and system:Of(userId)
		if not mine or not other or not other.Hero:Ready() or path == "none" then
			return
		end
		if (other.Hero:Feet().Position - here :: Vector3).Magnitude < GREETS then
			mine.Mind:Notice(function()
				return if other.Hero._gone then nil else other.Hero:Head().Position
			end, 2.8, 0.75)
			if WAVES[path] and not mine:Shows() then
				task.delay(0.5, function()
					if system:Of() == mine and not mine:Shows() then
						mine:Pose("hello")
					end
				end)
			end
		end
	end
	ctx.Cue:Subscribe("HeroStudio.Moved", shown)
	ctx.Cue:Subscribe("Felt", shown)
end

return Feels
