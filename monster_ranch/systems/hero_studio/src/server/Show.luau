--[[
	Show: the round stage on the plaza. One hero at a time turns in the light, the others wait their turn, everybody near may
	give a heart. Hearts here are kind words: they buy nothing, nobody is ranked by them, and there is no way to give a bad one.

	Global    stage = false | { user, name, code, at, hearts, awake = time, line = how many wait,
	          from = who gave the last heart }
	Save      loved = hearts ever got here, given = { day, users = { [text of user] = true } }
	Actions   Show { on }, Love { user }, Shine {}
]]

local replicated = game:GetService("ReplicatedStorage")
local shared = replicated.Systems.HeroStudio
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Calendar = require(replicated.Content.Calendar)

return function(ctx: any, code: (any) -> string?)
	local Show = {}
	local queue: { any } = {}
	local on: any = nil -- the player up there

	local function tell()
		local stage = ctx:Global().stage
		if stage then
			stage.line = #queue
		end
		ctx:DirtyGlobal("stage")
	end
	local function up(player: any?)
		on = player
		ctx:Global().stage = if player
			then {
				user = player.UserId,
				code = code(player),
				at = ctx:Now(),
				hearts = 0,
				awake = 0,
				line = #queue,
			}
			else false
		tell()
	end
	local function next_()
		local player = table.remove(queue, 1)
		while player and not ctx:IsReady(player) do
			player = table.remove(queue, 1)
		end
		up(player)
	end

	function Show.Leave(player: any)
		local at = table.find(queue, player)
		if at then
			table.remove(queue, at)
			tell()
		elseif on == player then
			next_()
		end
	end
	function Show.Changed(player: any)
		if on == player then
			ctx:Global().stage.code = code(player)
			tell()
		end
	end
	-- Called every second: whoever has stood long enough makes room, if somebody waits.
	function Show.Tick()
		local stage = ctx:Global().stage
		if stage then
			local stood = ctx:Now() - stage.at
			if stood >= Config.SHOW and #queue > 0 or stood >= Config.SHOW_MOST then
				next_()
			end
		end
	end

	function Show.show(player: any, args: any): any
		if not args.on then
			Show.Leave(player)
			return { place = 0 }
		end
		if on == player then
			return { place = 1 }
		end
		if not on then
			up(player)
			return { place = 1 }
		end
		local at = table.find(queue, player)
		if not at then
			table.insert(queue, player)
			at = #queue
			tell()
		end
		return { place = at + 1 }
	end

	function Show.love(player: any, args: any): any
		if not on or on.UserId ~= args.user then
			ctx:Fail("The stage is empty now.")
		end
		if on == player then
			ctx:Fail("Hearts come from the others!")
		end
		local own, day = ctx:Section(player), Calendar.day(ctx:Now())
		if own.given.day ~= day then
			own.given = { day = day, users = {} }
		end
		local who = "u" .. args.user
		if own.given.users[who] then
			ctx:Fail("Your heart is there already. A new one tomorrow!")
		end
		own.given.users[who] = true
		ctx:Dirty(player, "given")
		local loved = ctx:Section(on)
		loved.loved += 1
		ctx:Dirty(on, "loved")
		local stage = ctx:Global().stage
		stage.hearts += 1
		stage.from = player.UserId
		tell()
		return { hearts = stage.hearts }
	end

	function Show.shine(player: any): any
		if on ~= player then
			ctx:Fail("The stage is empty now.")
		end
		if not Rules.look(ctx:Section(player)).wear.awakening then
			ctx:Fail("Put on an awakening first.")
		end
		local stage = ctx:Global().stage
		if ctx:Now() - stage.awake < Config.SHINE then
			ctx:Fail("Breathe first. Again in a moment!")
		end
		stage.awake = ctx:Now()
		tell()
		return { awake = stage.awake }
	end
	return Show
end
