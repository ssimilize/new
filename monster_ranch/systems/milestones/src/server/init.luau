--[[
	Milestones, server: looks once a second at everybody for whom something has happened, and writes down what is reached.

	Save      count[stat] = what only this system counts; got[stat] = steps reached;
	          now[stat] = the number itself, for the bars of the book; day[stat .. step] = the day of it;
	          rules[sky rule] = true once it gave a medal; codes[code] = true
	Actions   Code           Event   Earned { ids }           Topics   Earned { stat, step }
	Public    global.Ranch.plots.p<n>.cups = "120340010", through Ranch:RegisterVisitorView
	API       Milestones:Count(player)

	What other systems know (height, weight, pets) is read from them and never counted twice, so an old save gets its medals
	on the first day. As long as an egg waits to be opened nothing about pets is looked at: nobody spoils a surprise.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.Milestones
local Config = require(shared.Config)
local Medals = require(shared.Medals)
local Rules = require(shared.Rules)
local Codes = require(script.Codes)

local Milestones = {
	Name = "Milestones",
	Dependencies = { "Pets", "Worlds" },
	OptionalDependencies = {
		"Eggs",
		"Flight",
		"Seesaw",
		"Ranch",
		"Starbirth",
		"Together",
		"Band",
		"Decor",
		"Wardrobe",
		"Postcards",
	},
	Profile = {
		Version = 1,
		Default = function()
			return { count = {}, got = {}, now = {}, day = {}, rules = {}, codes = {} }
		end,
	},
}

local LEGENDARY, GIANT = 4, 4

local ctx, Pets, Worlds
local due: { [any]: boolean } = {}

-- ─── What others know ────────────────────────────────────────────────────────────────

local HIDDEN =
	{ lines = true, twins = true, coats = true, hatched = true, legends = true, giants = true, pages = true }

local function look(player, save): { [string]: number }
	local megas, lines, twins, coats = 0, 0, 0, 0
	for _, line in Pets:Lines(player) do
		local pet = Pets:Get(player, line)
		lines += 1
		twins += pet.twins
		coats += #pet.coats
		megas += if Pets:Form(player, line) >= 4 then 1 else 0
	end
	local now: { [string]: number } = {
		place = Worlds:Highest(player),
		kg = select(2, Pets:Heaviest(player)),
		megas = megas,
		lines = lines,
		twins = twins,
		coats = coats,
		pages = #Worlds:Pages(player),
	}
	if ctx:HasSystem("Eggs") then
		now.hatched = ctx:GetSystem("Eggs"):Hatched(player)
	end
	if ctx:HasSystem("Seesaw") then
		now.jumpers = ctx:GetSystem("Seesaw"):Places(player)
	end
	if ctx:HasSystem("Starbirth") then
		now.births = ctx:GetSystem("Starbirth"):Births(player)
	end
	for stat, value in save.count do
		now[stat] = math.max(now[stat] or 0, value)
	end
	return now
end

local function badge(player, id: string)
	local badgeId = Config.BADGES_ON and Config.BADGES[id]
	if badgeId then
		local userId = player.UserId
		ctx.Services.Spawn(function()
			ctx.Services.Badges.Award(userId, badgeId)
		end)
	end
end

local function check(player)
	local save = ctx:Section(player)
	if not save then
		return
	end
	local shell = ctx:HasSystem("Eggs") and ctx:GetSystem("Eggs"):Shell(player)
	local new, moved = {}, false
	local now = look(player, save)
	for _, family in Medals.List do
		for _, ladder in family.ladders do
			local stat = ladder.stat
			if shell and HIDDEN[stat] then
				due[player] = true -- looked at again when it is open
				continue
			end
			local value = now[stat] or 0
			if value ~= save.now[stat] then
				save.now[stat] = value
				moved = true
			end
			local had, has = save.got[stat] or 0, Rules.reached(stat, value)
			for step = had + 1, has do
				save.day[stat .. step] = ctx:Day()
				table.insert(new, { stat = stat, step = step })
			end
			if has > had then
				save.got[stat] = has
			end
		end
	end
	if moved then
		ctx:Dirty(player, "now")
	end
	if #new == 0 then
		return
	end
	ctx:Dirty(player, "got")
	ctx:Dirty(player, "day")
	ctx.Net:Fire(player, "Earned", { ids = new })
	for _, medal in new do
		badge(player, medal.stat .. medal.step)
		ctx.Bus:Publish("Earned", player, medal)
	end
end

-- ─── What only we count ──────────────────────────────────────────────────────────────

local function add(player, stat: string, amount: number)
	local save = ctx:Section(player)
	if save and amount > 0 then
		save.count[stat] = (save.count[stat] or 0) + amount
		ctx:Dirty(player, "count")
		due[player] = true
	end
end

local function most(player, stat: string, value: number)
	local save = ctx:Section(player)
	if save and value > (save.count[stat] or 0) then
		save.count[stat] = value
		ctx:Dirty(player, "count")
		due[player] = true
	end
end

local HEARS: { [string]: (any, any) -> () } = {
	["Flight.Landed"] = function(player, result)
		add(player, "stars", result.stars)
		due[player] = true
		if result.by == "opening" then
			return -- Big Mama did that
		end
		add(player, "flights", 1)
		most(player, "run", result.run)
		add(player, "fevers", result.fevers)
		add(player, "eyes", if result.bullseye then 1 else 0)
		add(player, "duets", #result.duets)
	end,
	["Seesaw.Launched"] = function(player, launch)
		if launch.by ~= "opening" and #launch.jumpers > 0 then
			for _, grade in launch.grades do
				if grade ~= 1 then
					return
				end
			end
			add(player, "beats", if #launch.grades >= #launch.jumpers then 1 else 0)
		end
	end,
	["Eggs.Drawn"] = function(player, shell)
		add(player, "legends", if shell.rarity >= LEGENDARY then 1 else 0)
		add(player, "giants", if shell.size >= GIANT then 1 else 0)
	end,
	["Worlds.Medal"] = function(player, detail)
		local save = ctx:Section(player)
		if save and not save.rules[detail.rule] then
			save.rules[detail.rule] = true
			ctx:Dirty(player, "rules")
			add(player, "skies", 1)
		end
	end,
	["Ranch.WishGranted"] = function(player)
		add(player, "wishes", 1)
	end,
	["Ranch.MamaJumped"] = function(player)
		add(player, "mama", 1)
	end,
	["Ranch.Collected"] = function(player, detail)
		add(player, "stars", detail.stars)
	end,
	["Decor.Placed"] = function(player)
		add(player, "toys", 1)
	end,
	["Decor.Loved"] = function(player)
		add(player, "loved", 1)
	end,
	["Postcards.Taken"] = function(player, detail)
		most(player, "photos", detail.places)
	end,
	["Together.Helped"] = function(player)
		add(player, "helps", 1)
	end,
	["Together.GreatOver"] = function(player)
		add(player, "great", 1)
	end,
	["Together.StickerLeft"] = function(player)
		add(player, "stickers", 1)
	end,
	["Band.BandPlayed"] = function(player)
		add(player, "band", 1)
	end,
}

-- These only say that it is worth a look.
local STIRS =
	{ "Pets.Changed", "Pets.Grown", "Worlds.Opened", "Worlds.PageDone", "Seesaw.Bought", "Starbirth.Born" }

-- ─── Codes ───────────────────────────────────────────────────────────────────────────

local function code(player, args)
	local save = ctx:Section(player)
	local plain = Rules.code(args.text)
	local row = plain and Codes[plain]
	local now = ctx:Now()
	if not row or row.from and now < row.from or row.to and now > row.to then
		return ctx:Fail("No such code.")
	elseif save.codes[plain] then
		return ctx:Fail("You have this one already.")
	elseif not ctx:HasSystem(row.system) then
		return ctx:Fail("Try again later.")
	end
	-- Written down first: whatever happens in Give, nobody gets it twice.
	save.codes[plain] = true
	ctx:Dirty(player, "codes")
	if (ctx:GetSystem(row.system):Give(player, row.id, 1, "code") or 0) <= 0 then
		save.codes[plain] = nil
		return ctx:Fail("Try again later.")
	end
	ctx:RequestSave(player)
	return { system = row.system, id = row.id }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Milestones:Count(player): number
	local save = ctx:Section(player)
	return if save then Rules.count(save.got) else 0
end

function Milestones.Init(context)
	ctx = context
	Pets, Worlds = ctx:GetSystem("Pets"), ctx:GetSystem("Worlds")
	ctx.Net:Handle("Code", code)
	ctx:Every(1, function()
		local now = due
		due = {}
		for player in now do
			check(player)
		end
	end)
end

-- Only here: whoever is optional may be made after us.
function Milestones.Start()
	-- A system that is not in has no topics.
	local function hear(topic: string, fn)
		if ctx:HasSystem(string.split(topic, ".")[1]) then
			ctx.Bus:Subscribe(topic, fn)
		end
	end
	for topic, fn in HEARS do
		hear(topic, fn)
	end
	for _, topic in STIRS do
		hear(topic, function(player)
			due[player] = true
		end)
	end
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("cups", function(player)
			local save = ctx:Section(player)
			return save and Rules.cups(save.got)
		end)
	end
end

function Milestones.PlayerAdded(player)
	due[player] = true
end

function Milestones.PlayerRemoving(player)
	check(player) -- what the last landing brought is still written down
	due[player] = nil
end

return Milestones
