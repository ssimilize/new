--[[
	Hero, client: everybody on the ranch is their hero. The characters of Roblox go on walking, unseen; the heroes stand on
	their feet (core/client/Hero/Walker). What each one wears says HeroStudio; without it everybody stays as Roblox has them.

	Hears     HeroStudio.Changed (userId, look)      HeroStudio.Moved (userId, path): somebody shows a pose, a dance, an awakening
	          Flight.Fever                           she awakens in the fever
	          Mount.Afoot, Dreams.Closed, Entered    she comes with her entrance (Enters)
	          what else happens on the ranch: Feels, the table CUES
	Asks      HeroStudio:Look(userId?)                 Cue  Felt (userId, id): somebody shows a feeling
	API       Hero:Do(name, how?, userId?) -> boolean      the one door: "pull" "pour" "call" "power" "won" "feel" ... or any
	                                           pose there is. README, "Hero:Do"
	          Hero:Held(key | false, at?, tall?, want?)      a finger lies on a thing: she has it by its light
	          Hero:Feel(id)                    one of the eight Feelings (src/shared/Feelings), for everybody to see
	          Hero:Feels() -> id?              which of the eight she shows now, if it is one that stays
	          Hero:Wheel(on?)                  the eight in a ring around her (Wheel); a finger that rests on her, G and the right stick do it
	          Hero:Of(userId?) -> walker?      the hero of a player who is here: .Hero:Face(...), :Pose("wave", 2)
	          Hero:Lend(on)                    a film shows me with a figure of its own: mine is not seen until Lend(false)
	          Hero:Mine() -> hero?             mine, for a spec, a photo, a cheer
	          Hero:Hands(soon?) -> hands?      my two hands from near, in my colours (core/client/Hero/Hands): Pose, Palm, Touch,
	                                           Clap, Step, Destroy. They follow my clothes. soon = true: only makes them, a
	                                           second before somebody needs them -> true: they are there
	          Hero:All() -> { walker }
	          Hero:Move(path, userId?) -> boolean      "pose/star", "dance/paws", "awakening/..", "hand/.." (she uses what she
	                                           holds), "friend/.." (she plays with it), or "none": she stops. Only on
	                                           this screen; HeroStudio:Move tells the others
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bin = require(ReplicatedStorage.Packages.Bin)
local Around = require(script.Around)
local Glad = require(script.Glad)
local Crowd = require(script.Crowd)
local Door = require(script.Door)
local Enters = require(script.Enters)
local Feels = require(script.Feels)
local Finds = require(script.Finds)
local Fives = require(script.Fives)
local Nudged = require(script.Nudged)
local Ringside = require(script.Ringside)
local Rows = require(script.Rows)
local Saddle = require(script.Saddle)
local Shows = require(script.Shows)
local Sings = require(script.Sings)
local Tools = require(script.Tools)
local Turns = require(script.Turns)
local Wheel = require(script.Wheel)

local MEETS = { 13, 24, 48, 140 } -- studs, by the larger one of two monsters: kitten (or on foot), horse, house, hill
local CHANGES = 2 -- seconds: others may change their clothes as fast as they like, here it is every so often at most

local System = { Name = "Hero" } :: any

local ctx: any
local walkers: { [Player]: any } = {}
local worn: { [Player]: any } = {}
local sewn: { [Player]: number } = {} -- before this moment they get no other clothes
local later: { [Player]: any } = {} -- what they have put on meanwhile
local bins: { [Player]: any } = {}
local folder: Folder?
local door: any
local saddle: any
local tools: any
local ringside: ((number) -> ())?
local around: ((number) -> ())?
local glad: ((number) -> ())?
local sings: ((number) -> ())?
local finds: (() -> ())?
local fives: any
local shows: (() -> ())?
local nudged: any
local wheel: any
local enters: any
local met: { [Player]: number } = {} -- before this moment she does not wave to them again
local near: { any } = {} -- her hands in pictures in which one looks down at them
local greeted = 0 -- and to nobody: in a crowd she has other things to do
local turns = Turns.new()
local dancing = 0 -- until the pets around are asked again
local lent = false -- a film shows me with a figure of its own
local avatars: { [Player]: any } = {} -- characters of Roblox that nobody is to see, until their walkers keep them so

function System:Of(userId: number?): any
	for player, walker in walkers do
		if player.UserId == (userId or ctx.Player.UserId) then
			return walker
		end
	end
	return nil
end

function System:Mine(): any
	local walker = System:Of()
	return walker and walker.Hero
end

function System:All(): { any }
	local out = {}
	for _, walker in walkers do
		table.insert(out, walker)
	end
	return out
end

function System:Do(name: string, how: any?, userId: number?): boolean
	return door ~= nil and door:Do(name, how, userId)
end

function System:Held(key: string | boolean, at: Vector3?, tall: number?, want: number?)
	if door then
		door:Held(key, at, tall, want)
	end
end

function System:Feel(id: string): boolean
	return door ~= nil and door:Feel(id)
end

function System:Feels(): string?
	return door and door:Feels()
end

function System:Wheel(on: boolean?)
	if wheel then
		wheel:Toggle(on)
	end
end

function System:Move(path: string, userId: number?): boolean
	local walker = System:Of(userId)
	local slot, id = string.match(path, "^(%l+)/(%w+)$")
	if not walker then
		return false
	elseif slot == "awakening" then
		local hud = ctx.UI.Hud
		local mine = userId == nil
		local starts = walker:Awaken(function()
			if mine then
				hud:Aside("hero_awake", false)
			end
		end)
		if starts and mine then
			hud:Aside("hero_awake", true)
		end
		return starts
	elseif slot == "dance" then
		walker:Pose(id, math.huge)
		dancing = 0
	elseif slot == "pose" then
		walker:Pose(id, if walker.Seconds(id) then nil else 4)
	elseif slot == "hand" then
		-- She uses what she holds, and it answers.
		if not walker.Hero.Holds then
			return false
		end
		walker:Pose("use")
		walker.Hero:Feel("use")
	elseif slot == "friend" then
		if not walker.Hero.Friend then
			return false
		end
		walker:Pose("tryfriend")
		walker.Hero:Feel("love")
	else
		walker:Pose(nil)
	end
	return true
end

--[[
	A film shows me with a figure of its own (story): on = true, and neither the one that walks nor the character of Roblox is seen,
	whatever happens to them meanwhile; false: they are there again in the same frame. There is one of me (tests/client_one).
]]
function System:Hands(soon: boolean?): any
	local Near = (require(ctx.Player.PlayerScripts.Core.Hero) :: any).Near
	local mine = System:Mine()
	local colours = mine and mine:Wrists() or nil
	if soon then
		return colours ~= nil and Near.Soon(colours)
	end
	local hands = Near.New({ colours = colours, parent = folder })
	hands._wears = colours
	table.insert(near, hands)
	return hands
end

-- Other clothes, other sleeves.
local function sleeves()
	for i = #near, 1, -1 do
		local hands = near[i]
		if hands._gone then
			table.remove(near, i)
			continue
		end
		local mine = System:Mine()
		local colours = mine and mine:Wrists() or nil
		if colours and colours ~= hands._wears then
			hands._wears = colours
			hands:Dress(colours)
		end
	end
end

local BESIDE = 90 -- studs: who is meant by a sign that asks for somebody
-- Whom I do not want to see, or who does not want to see me.
local function hidden(player: any): boolean
	local Hud = ctx:Get("Hud")
	return Hud ~= nil and Hud.Hidden ~= nil and Hud:Hidden(ctx.Player, player)
end

-- Who stands near enough to be meant by a sign, the nearest first: { player }.
function System:Beside(most: number): { any }
	local mine, list, far = walkers[ctx.Player], {}, {}
	if not mine or not mine.Hero:Ready() then
		return list
	end
	local here = mine.Hero:Feet().Position
	for player, walker in walkers do
		if player ~= ctx.Player and walker.Hero:Ready() and not hidden(player) then
			far[player] = (walker.Hero:Feet().Position - here).Magnitude
			if far[player] < BESIDE then
				table.insert(list, player)
			end
		end
	end
	table.sort(list, function(a, b)
		return far[a] < far[b]
	end)
	while #list > most do
		table.remove(list)
	end
	return list
end

function System:Lend(on: boolean)
	lent = on
	local mine = walkers[ctx.Player]
	if mine then
		mine:Lend(on)
	end
end

-- The same look has the same code, whatever table it comes in.
local function name(wears: any): any
	return wears.code or wears
end

local function look(player: Player): any
	local mine = player == ctx.Player
	return ctx:Get("HeroStudio"):Look(if mine then nil else player.UserId), mine
end

local function leave(player: Player)
	local walker = walkers[player]
	if walker then
		walkers[player], worn[player], met[player] = nil, nil, nil
		sewn[player], later[player] = nil, nil
		saddle:Leave(player)
		tools:Drop(walker)
		turns:Fresh()
		walker:Destroy()
	end
end

local function come(player: Player, character: any)
	leave(player)
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: any
	local wears, mine = look(player)
	worn[player] = name(wears)
	local walker = Hero.Walker({
		character = character,
		look = wears,
		own = mine,
		stage = ctx.Stage,
		parent = folder,
		critters = ctx.Critters,
		world = Feels.world(ctx, System),
	})
	walkers[player], walker.User = walker, player.UserId
	turns:Fresh()
	if mine and lent then
		walker:Lend(true)
	end
	walker.Hero._mover.Said = Feels.said(ctx, walker, mine)
end

-- What somebody puts on: mine at once, others' the last ones there are when their time has come.
local function dress(player: Player, wears: any)
	local walker = walkers[player]
	if not walker then
		return
	elseif player ~= ctx.Player and os.clock() < (sewn[player] or 0) then
		later[player] = wears
		return
	end
	later[player] = nil
	if player == ctx.Player or name(wears) ~= worn[player] then
		sewn[player], worn[player] = os.clock() + CHANGES, name(wears)
		walker:Look(wears)
	end
end

-- Off the server for good: nothing of them stays, and nothing waits for them.
local function part(player: Player)
	leave(player)
	local bin = bins[player]
	if bin then
		bins[player] = nil
		ctx.Bin:Remove(bin)
		bin:Destroy()
	end
end

local function meet(player: Player)
	local bin = ctx.Bin:Add(Bin.new())
	bins[player] = bin
	bin:Add(player.CharacterAdded:Connect(function(character)
		come(player, character)
	end))
	if player.Character then
		come(player, player.Character)
	end
end

-- Two heroes who meet greet each other, once in a while: on foot, and from the backs of their monsters, which see each other from
-- further away the larger they are. Both wave here; on the other screen both do as well, nobody has to be told.
local function size(walker: any): number
	local how = walker:Carried()
	return if how and how.ride then how.ride.size + 1 else 1
end
local function free(walker: any): boolean
	return walker:Away() ~= nil
		and not walker:Shows()
		and not walker.Hero:Deeds()
		and not walker.Stance
		and (walker.Doing == "stand" or walker:Riding())
end
-- One looks at the other one and says hello.
local function hail(who: any, whom: any, after: number)
	task.delay(after, function()
		local walker, other = walkers[who], walkers[whom]
		if walker and other and not walker.Hero._gone and free(walker) then
			walker.Mind:Notice(function()
				return if other.Hero._gone then nil else other.Hero:Head().Position
			end, 2.6, 0.7)
			walker:Pose("hello")
		end
	end)
end
-- The noses of two monsters touch (Mount.Nosed): whoever sits on them bends over to look, and then they greet, on every screen.
-- A rider of the land greets by itself; there it is only she.
local function nosed(user: number, other: any, at: Vector3)
	local a, b = Players:GetPlayerByUserId(user), nil
	if type(other) == "number" then
		b = Players:GetPlayerByUserId(other)
	end
	for _, player in { a, b } do
		local walker = walkers[player]
		if walker and walker:Riding() then
			met[player] = os.clock() + 90
			walker.Mind:Notice(at, 1.1, 0.9)
		end
	end
	if a and b then
		if a ~= ctx.Player and b ~= ctx.Player or not hidden(if a == ctx.Player then b else a) then
			hail(a, b, 1.1)
			hail(b, a, 1.4)
		end
	elseif a and walkers[a] then
		task.delay(1.1, function()
			local walker = walkers[a]
			if walker and not walker.Hero._gone and free(walker) then
				walker.Mind:React("love")
				walker:Pose("hello")
			end
		end)
	end
end
local function greet(now: number)
	local mine = walkers[ctx.Player]
	if not mine or not free(mine) then
		return
	end
	for player, walker in walkers do
		if
			player ~= ctx.Player
			and free(walker)
			and not hidden(player)
			and fives:Try(mine, walker, player)
		then
			return
		end
	end
	if now < greeted then
		return
	end
	local here = mine.Hero:Feet()
	for player, walker in walkers do
		if player ~= ctx.Player and now > (met[player] or 0) and free(walker) and not hidden(player) then
			local way = walker.Hero:Feet().Position - here.Position
			if
				way.Magnitude < MEETS[math.max(size(mine), size(walker))]
				and way.Magnitude > 0.1
				and way.Unit:Dot(here.LookVector) > 0.2
			then
				met[player], greeted = now + 90, now + 8
				if enters:Meets(mine, walker) then
					return
				end
				hail(ctx.Player, player, 0)
				hail(player, ctx.Player, 0.55)
				return
			end
		end
	end
end

-- Who dances is not alone for long: the pets around her join in.
local function along(dt: number)
	local mine = walkers[ctx.Player]
	dancing -= dt
	if not mine or dancing > 0 or not ctx.Critters then
		return
	end
	local dance = mine._gesture
	if dance and mine.Dances(dance) then
		dancing = 4
		for i, critter in ctx.Critters.Near(mine.Hero:Feet().Position, 16) do
			if i > 6 then
				break
			elseif not critter:Doing() then
				task.delay(ctx.Stage.ToBeat(1) + i % 2 * 0.5, function()
					if not critter.gone and mine._gesture == dance then
						critter:Do("dance", { seconds = 4.5 })
					end
				end)
			end
		end
	end
end

function System.Init(context: any)
	ctx = context
	tools, saddle = Tools.new(ctx), Saddle.new(ctx)
	door = Door.new(ctx, System, tools)
	ctx.Bin:Add(function()
		tools:Drop()
	end)
end

-- The studio starts after this system, and may not be there at all.
local function begin()
	folder = ctx.Bin:Add(Instance.new("Folder"))
	folder.Name = "Heroes"
	folder.Parent = Workspace
	for _, player in Players:GetPlayers() do
		meet(player)
	end
	ctx.Bin:Add(Players.PlayerAdded:Connect(meet))
	ctx.Bin:Add(Players.PlayerRemoving:Connect(part))
	ctx.Cue:Subscribe("HeroStudio.Changed", function(userId: number, wears: any)
		for player in walkers do
			if player.UserId == userId then
				dress(player, wears)
				break
			end
		end
	end)
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: any
	Hero.Worn.Quality = function()
		return ctx.Prefs.Quality()
	end
	ctx.Cue:Subscribe("HeroStudio.Moved", function(userId: number, path: string)
		if userId ~= ctx.Player.UserId then
			System:Move(path, userId)
		end
	end)
	ctx.Cue:Subscribe("Flight.Fever", function(on: boolean)
		local flyer = Hero.Flying()
		if flyer then
			flyer:Hot(on)
		end
	end)
	Feels.start(ctx, System)
	Feels.looks(ctx, System)
	ctx.Cue:Subscribe("Mount.Nosed", nosed)
	ringside = Ringside.start(ctx, System)
	around = Around.start(ctx, System)
	glad = Glad.start(ctx, System)
	sings = Sings.start(ctx, System)
	finds = Finds.start(ctx, System)
	fives = Fives.new(ctx)
	shows = Shows.start(ctx, System)
	nudged = Nudged.new(ctx)
	wheel = Wheel.new(ctx, System)
	enters = Enters.new(ctx, System)
	door:Start()
	-- Of others the studio says nothing by itself: their look comes with their plot.
	ctx.Store:Watch("global.Ranch.plots", function()
		for player in walkers do
			if player ~= ctx.Player then
				dress(player, (look(player)))
			end
		end
	end)
end

--[[
	Every frame, before Mount moves the monsters (tests/client_ride). Critters draws them first of all, where they were put a frame
	ago, and that is where critter.place still says they are now: a rider who came after Mount would be a frame ahead of the fur.
]]
local wait = 1
local function walk(dt: number)
	local Mount = ctx:Get("Mount")
	for player, walker in walkers do
		if player.Parent then
			-- A stranger in my film of minute one, a friend whom a fight draws itself: then his monster is not there, nor is he.
			walker:Lend(
				lent and player == ctx.Player
					or Mount ~= nil and Mount.Hidden ~= nil and Mount:Hidden(player.UserId) == true
			)
			saddle:Step(player, walker, dt)
			if nudged then
				nudged:Step(walker, player.UserId, dt)
			end
		else
			leave(player)
		end
	end
	turns:Step(dt, walkers, ctx.Prefs.Quality(), function(walker, may)
		walker:Step(dt, may)
		tools:Glides(walker)
	end)
	if shows then
		shows()
	end
	door:Step(dt)
	tools:Step(dt)
	Crowd.step(dt, walkers)
	wait -= dt
	if wait <= 0 then
		wait = 0.5
		greet(os.clock())
		if finds then
			finds()
		end
		enters:Step(0.5)
		sleeves()
		Rows.step(ctx, walkers)
		for player, wears in table.clone(later) do
			dress(player, wears)
		end
	end
	along(dt)
end

-- Before anybody knows who wears what nobody stands there: the avatar of Roblox is not who one is here.
local function unseen(dt: number)
	local Avatar = (require(ctx.Player.PlayerScripts.Core.Hero) :: any).Avatar
	for _, player in Players:GetPlayers() do
		local character, avatar = player.Character, avatars[player]
		if avatar and avatar._character ~= character then
			avatar:Destroy()
			avatar = nil
		end
		if character and not avatar then
			avatar = Avatar.new(character, player == ctx.Player)
		end
		avatars[player] = avatar
		if avatar then
			avatar:Step(dt)
		end
	end
end
local function uncover()
	for _, avatar in avatars do
		avatar:Destroy()
	end
	table.clear(avatars)
end

function System.Start()
	local loaded = false
	ctx.Store:WhenReady(function()
		loaded = true
	end)
	ctx:OnStep(function(dt: number)
		if not folder then
			local studio = ctx:Get("HeroStudio")
			if loaded and studio then
				begin()
				uncover()
			else
				unseen(dt)
			end
			return
		end
		if ringside then
			ringside(dt)
			around(dt)
			glad(dt)
			sings(dt)
			wheel:Step(dt)
		end
		walk(dt)
	end, { name = "Walk" })
	ctx.Bin:Add(function()
		uncover()
		for player in table.clone(walkers) do
			leave(player)
		end
	end)
end

return System
