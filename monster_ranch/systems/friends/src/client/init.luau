--[[
	Friends, client: what I own, the two who go along behind me, and whoever others have set down near me (Pal). The lead belongs to mount.

	Get it with ctx:Get("Friends").

	API
	  Friends:Get(id) -> row in monsters | nil        Friends:List() -> { id }        Friends:Team() -> { id }
	  Friends:Holds(id) -> 0..3                       Friends:Key(id) -> body key
	  Friends:Called(id) -> its name, or that of its family
	  Friends:Trust(line) -> hearts, of how many
	  Friends:Body(key) -> critter | nil              one of those who go along, anybody's
	  Friends:Pack(user) -> { critter }
	  Friends:IsOut(id) -> boolean                    it was set down and stands somewhere
	  Friends:Place(id) -> boolean, why               one touch for both: it stays here, or comes back if it was set down (asks the server)
	  Friends:Perch(id, seconds)                      this one leaps onto the head of the lead and stays there so long, also while she stands
	  Friends.Photos                                  the pictures of the first times of this visit
	Screens   Friends.Album { id }                    Friends.Book { land }
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Content.Big)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(ReplicatedStorage.Systems.Friends.Config)
local Pal = require(script.Pal)
local Photos = require(script.Photos)

local Friends = { Name = "Friends", Dependencies = { "Big" }, Screens = { "Album", "Book" }, Photos = Photos }

local ctx: any
local env: any
local perch: { [string]: number } = {} -- [body key] = until when it sits on her head
local packs: { [string]: any } = {} -- [u<id>] = { user, pals = { [key] = pal }, leader }

local SHOWN = 170 -- studs from the camera: so far a kitten that somebody has set down is seen
local BLINK = 0.25 -- above so many seconds between two looks a speed means nothing

local function mine(path: string): any
	return ctx.Store:Get("profile.Friends." .. path)
end

function Friends:Get(id: string): any
	return mine("monsters." .. id)
end

function Friends:List(): { string }
	local list = {}
	for id in mine("monsters") or {} do
		table.insert(list, id)
	end
	table.sort(list, function(a, b)
		return (tonumber(string.sub(a, 2)) or 0) < (tonumber(string.sub(b, 2)) or 0)
	end)
	return list
end

function Friends:Team(): { string }
	return table.clone(mine("team") or {})
end

function Friends:Key(id: string): string
	return "m_" .. ctx.Player.UserId .. "_" .. string.sub(id, 2)
end

function Friends:Holds(id: string): number
	local monster = Friends:Get(id)
	if not monster then
		return 0
	end
	local count = 0
	for _ in monster.memories do
		count += 1
	end
	return Rules.holds(count, monster.start)
end

function Friends:Called(id: string): string
	local monster = Friends:Get(id)
	if not monster then
		return ""
	elseif monster.name ~= "" then
		return monster.name
	elseif monster.way == "mama" then
		return "Mama Mountain"
	end
	return Lines.ById[monster.line].name
end

function Friends:Trust(line: string): (number, number)
	return mine("trust." .. line) or 0, Config.HEARTS[Lines.ById[line].rarity]
end

function Friends:Body(key: string): any
	for _, pack in packs do
		local pal = pack.pals[key]
		if pal then
			return pal.critter
		end
	end
	return nil
end

function Friends:Pack(user: number): { any }
	local list, pack = {}, packs["u" .. user]
	for _, pal in if pack then pack.pals else {} do
		table.insert(list, pal.critter)
	end
	return list
end

function Friends:Perch(id: string, seconds: number)
	perch[Friends:Key(id)] = ctx:Now() + seconds -- it may still have to come
end

function Friends:IsOut(id: string): boolean
	return (ctx.Store:Get("global.Friends.out") or {})[Friends:Key(id)] ~= nil
end

function Friends:Place(id: string): (boolean, any)
	return ctx.Net:Request(if Friends:IsOut(id) then "Whistle" else "Set", { id = id })
end

-- ─── Those who go along ──────────────────────────────────────────────────────────────

local function clear(name: string)
	local pack = packs[name]
	if pack then
		for _, pal in pack.pals do
			pal:Destroy()
		end
		packs[name] = nil
	end
end

-- Whom they follow: the body mount shows, or the figure on foot.
local function lead(pack, now: number): any
	local Mount = ctx:Get("Mount")
	local critter = Mount and Mount:Body(pack.user)
	local at, r, height
	if critter and critter.place then
		at, height = critter.place.Position, critter.height
		local look = critter.place.LookVector
		r = Pal.angle(look.X, look.Z)
	else
		local player = Players:GetPlayerByUserId(pack.user)
		local root = player and player.Character and player.Character.PrimaryPart
		if not root then
			-- She is too far away for my screen, or not born yet. Who was set down stands here all the same, and looks where she went.
			if pack.user ~= ctx.Player.UserId and not pack.leader then
				pack.leader =
					{ at = Vector3.zero, r = 0, height = 5, speed = 0, vx = 0, vz = 0, still = 0, seen = now }
			end
			return pack.leader
		end
		local look = root.CFrame.LookVector
		at, r, height = root.Position - Vector3.new(0, 3, 0), Pal.angle(look.X, look.Z), 5
	end
	local leader = pack.leader
	if not leader then
		leader = { at = at, r = r, height = height, speed = 0, vx = 0, vz = 0, still = 0, seen = now }
		pack.leader = leader
	end
	local dt = now - leader.seen
	if dt > 0 and dt < BLINK then
		local k = 1 - math.exp(-dt * 10)
		leader.vx += ((at.X - leader.at.X) / dt - leader.vx) * k
		leader.vz += ((at.Z - leader.at.Z) / dt - leader.vz) * k
		leader.speed = math.sqrt(leader.vx ^ 2 + leader.vz ^ 2)
		leader.still = if leader.speed < 1 then leader.still + dt else 0
	end
	leader.at, leader.r, leader.height, leader.seen = at, r, height, now
	leader.back = critter and critter:Anchor("back").WorldCFrame
	leader.head = critter and critter:Anchor("head").WorldCFrame
	return leader
end

local function same(a, b): boolean
	return a.line == b.line and a.stuff == b.stuff and a.coat == b.coat and a.hat == b.hat
end

local function beside(place, size: number, eye: Vector3): boolean
	if not place then
		return false
	end
	local reach = SHOWN * (1 + size / 2) -- a house is seen from further away
	return (place.x - eye.X) ^ 2 + (place.z - eye.Z) ^ 2 < reach * reach
end

-- Who is in sight, who has come, who has gone.
local function look()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local now = ctx:Now()
	local all = ctx.Store:Get("global.Friends.packs") or {}
	local out = ctx.Store:Get("global.Friends.out") or {}
	local sizes = ctx.Store:Get("global.Big.sizes") or {}
	for name in packs do
		if not all[name] then
			clear(name)
		end
	end
	for name, list in all do
		local pack = packs[name]
		if not pack then
			pack = { user = tonumber(string.sub(name, 2)), pals = {} }
			packs[name] = pack
		end
		local leader = lead(pack, now)
		local me = pack.user == ctx.Player.UserId
		local still = {}
		for index, row in if leader then list else {} do
			-- Of others one sees only those they have set down: who merely runs behind them is not drawn (NUMBERS.md 14.11). How far it
			-- stands from me counts, not where its player has gone.
			if not me and not beside(out[row.key], sizes[row.key] or 0, camera.CFrame.Position) then
				continue
			end
			still[row.key] = true
			local pal = pack.pals[row.key]
			if pal and not same(pal.row, row) then
				pal:Destroy()
				pal = nil
			end
			if not pal then
				row = table.clone(row)
				row.mine = me
				pal = Pal.new(env, row, index)
				pack.pals[row.key] = pal
			end
			pal.index, pal.side = index, Pal.side(index) -- after another one leads the two must not sit inside each other
			pal.perch = perch[row.key]
			if pal.perch and now > pal.perch then
				perch[row.key], pal.perch = nil, nil
			end
			local place = out[row.key]
			if place then
				pal:Stand(place.x, place.z, place.r, sizes[row.key] or 0)
			else
				pal:Stand(nil, nil, nil, 0)
			end
		end
		for key, pal in pack.pals do
			if not still[key] then
				pal:Destroy()
				pack.pals[key] = nil
			end
		end
	end
end

local function think()
	local now = ctx:Now()
	for _, pack in packs do
		if pack.leader and next(pack.pals) then
			for key, pal in pack.pals do
				local other
				for name, one in pack.pals do
					if name ~= key then
						other = one
					end
				end
				pal:Think(now, pack.leader, other)
			end
		end
	end
end

local function step(dt: number)
	local now = ctx:Now()
	for _, pack in packs do
		if next(pack.pals) then
			local leader = lead(pack, now)
			if leader then
				for _, pal in pack.pals do
					pal:Step(dt, leader)
				end
			end
		end
	end
end

function Friends.Init(context)
	ctx = context
	-- The album's hanger; the wardrobe brings the same drawing, but the album must not need the wardrobe.
	ctx.UI.Icons.hanger = ctx.UI.Icons.hanger
		or {
			"gold",
			{ { "arc", 0, -26, 11, 180, 90, 4 }, { "line", { 0, -12, -42, 22, 42, 22, 0, -12 }, 5 } },
		}
	local Land = ctx:Get("Land")
	env = {
		Critters = ctx.Critters,
		rng = Rng.new(Rng.seed("pals", ctx.Player.UserId)),
		Height = function(x: number, z: number): number
			Land = Land or ctx:Get("Land")
			return if Land then Land:Height(x, z) else 0
		end,
	}
	table.clear(packs)
	Photos.Clear()
	ctx.Net:On("Joined", function(new)
		local Hud = ctx:Get("Hud")
		if new.tell and Hud then
			Hud:Toast({ Text = { "%s is with you now.", Lines.ById[new.line].name }, Icon = "heart" })
			ctx.Stage.Sound:Play("heart")
		end
	end)
	ctx.Net:On("Remembered", function(first)
		Photos.Take(first.kind, first.id)
	end)
	ctx:OnStep(look, { hz = 4, name = "look" })
	ctx:OnStep(think, { hz = 6, name = "think" })
	ctx:OnStep(step, { name = "step" })
	ctx.Bin:Add(function()
		for name in packs do
			clear(name)
		end
	end)
end

return Friends
