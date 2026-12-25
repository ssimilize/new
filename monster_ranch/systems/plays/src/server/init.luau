--[[
	Plays, server: short rounds on a lawn in every land, with equal lights for everybody (design/wild/MORE.md 2). The lawns know
	when they begin and who stands on them (Lawn), what is played is one module each (Games/), folk fill the empty places (Folk).

	Save      paid = { [land] = { day, n } }     so many stars this game day        ribbons = { [game] = how often she was the best }
	Global    lawns = { [land] = row }         see Lawn                ribbons = { [u<id>] = { game, till } }     in the fur until sunrise
	Events    Go, Paid                         Topics  Began, Done     (Contract)

	API
	  Plays:In(player) -> land | nil           she plays there just now
	  Plays:Row(land) -> row | nil
	  Plays:Wake(land, game?)                  it calls now (specs, scenes)
	Bodies    l_<land>                         the ball of sock football       l_<land>_<n>   what floats in the soup

	Cheats: nobody sends anything. Where she is and how large is known by the server; in a round nobody wishes for a size.
	Who has not run gets nothing, and a lawn pays once a game day.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)
local Lawn = require(script.Lawn)

local Plays = {
	Name = "Plays",
	Dependencies = { "Big", "Land", "Mount", "Bag", "Friends" },
	OptionalDependencies = { "Caps" },
	Profile = {
		Version = 1,
		Default = function()
			return { paid = {}, ribbons = {} }
		end,
	},
}

local TICK = 0.1

local ctx: any
local env: any
local lawns: { [string]: any } = {}
local inside: { [any]: any } = {} -- [player] = the lawn she plays on
local owed: { [any]: boolean } = {} -- fetched out of a round by somebody else: it ends when she is free again
local awake: { [string]: number } = {} -- [land] = when to look at it again

function Plays:In(player: any): string?
	return inside[player] and inside[player].at.land or nil
end

function Plays:Row(land: string): any
	return lawns[land] and lawns[land].row
end

function Plays:Wake(land: string, id: string?)
	local lawn = lawns[land]
	if lawn and id and (lawn.row.phase == "idle" or lawn.row.phase == "call") then
		lawn.row.game = id
		lawn:Say()
	end
	if lawn and lawn.row.phase == "idle" then
		lawn:_phase("call", Config.SOON)
	end
end

function Plays:_lawn(land: string): any -- specs
	return lawns[land]
end

local function ribbon(player: any, id: string)
	local save, all = ctx:Section(player), ctx:Global().ribbons
	if save then
		save.ribbons[id] = (save.ribbons[id] or 0) + 1
		ctx:Dirty(player, "ribbons")
	end
	all["u" .. player.UserId] = { game = id, till = Rules.sunrise(ctx:Now()) }
	ctx:DirtyGlobal("ribbons")
end

local function step()
	local now = ctx:Exact()
	for player in owed do
		if not env.Mount:Busy(player) then
			owed[player] = nil
			env.Big:Play(player, nil, "plays")
		end
	end
	for land, lawn in lawns do
		local due = awake[land]
		if not due or now >= due then
			local busy = lawn:Step(math.clamp(now - (lawn.last or now), 0, 0.5), now)
			lawn.last = now
			awake[land] = if busy then nil else now + 0.4
		end
	end
end

function Plays.Init(context)
	ctx = context
	lawns, inside, awake, owed = {}, {}, {}, {}
	local global = ctx:Global()
	global.lawns, global.ribbons = {}, {}
	env = {
		ctx = ctx,
		Big = ctx:GetSystem("Big"),
		Mount = ctx:GetSystem("Mount"),
		Bag = ctx:GetSystem("Bag"),
		Friends = ctx:GetSystem("Friends"),
		inside = inside,
		owed = owed,
		ribbon = ribbon,
	}
	for _, at in Rules.lawns() do
		local lawn = Lawn.new(env, at)
		lawns[at.land] = lawn
		global.lawns[at.land] = lawn.row
	end
	-- In a round nobody wishes for a size, but where that is the game: then for her own body and for the ball.
	env.Big:RegisterBlock("plays", function(player, key, wish)
		local lawn = inside[player]
		if not wish or not lawn then
			return false
		end
		local own = key == env.Mount:Lead(player) or string.match(key, "^l_(%a+)") == lawn.at.land
		return not (lawn.game.LADDER and own and lawn.row.phase == "play")
	end)
	env.Big:RegisterKind("l", {
		Look = function(key, player)
			local lawn = lawns[string.match(key, "^l_(%a+)")]
			return lawn and lawn.game and lawn.game.Look and lawn.game.Look(lawn, player, key)
		end,
	})
	ctx:Every(TICK, step)
end

function Plays.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps and Firsts.ById and Firsts.ById.plays then
		Caps:Register("plays", function(_player, land)
			local at = Config.LAWNS[land] and lawns[land] and lawns[land].at
			return at and { x = at.x, z = at.z } or nil
		end)
	end
end

function Plays.PlayerRemoving(player)
	for _, lawn in lawns do
		lawn:Out(player)
		lawn.stands[player] = nil
	end
	owed[player] = nil
	local global = ctx:Global()
	if global.ribbons["u" .. player.UserId] then
		global.ribbons["u" .. player.UserId] = nil
		ctx:DirtyGlobal("ribbons")
	end
end

return Plays
