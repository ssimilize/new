--[[
	Play, server: the tower of pets and the bubble tag (rules: shared/Play).

	Global    tower = { rows = { { user, name, line, kg, x } }, state = "up" | "fell" | "full", best = pets }
	          tag = false | { players[u<id>] = { user, name }, it = user | false, last = user | false, since, ends, round }

	Nothing is won here, so a phone that lies about its thumb wins nothing. What is guarded is the fun of the others:
	who has just knocked the tower over cannot do it again for a minute (a balloon sets the pet down where it holds), and
	a bubble nobody gives on floats to somebody else.
]]

local shared = game:GetService("ReplicatedStorage").Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Play)

return function(ctx: any, Pets: any, Flight: any)
	local Play = {}
	local clumsy: { [number]: number } = {} -- by user: until when a balloon helps
	local touched, number = 0, 0
	local global = ctx:Global()
	global.tower = { rows = {}, state = "up", best = 0 }
	global.tag = false

	local function grounded(player)
		if Flight:Running(player) then
			ctx:Fail("You are still in the air.")
		end
	end

	-- ─── The tower ───────────────────────────────────────────────────────────────────

	local function tower(rows: any, state: string)
		global.tower = { rows = rows, state = state, best = global.tower.best }
		ctx:DirtyGlobal("tower")
	end

	local function over(state: string, seconds: number)
		number += 1
		local mine = number
		tower(global.tower.rows, state)
		ctx:After(seconds, function()
			if number == mine then
				tower({}, "up")
			end
		end)
	end

	function Play.Stack(player, args)
		grounded(player)
		local now = global.tower
		if now.state ~= "up" then
			ctx:Fail("They are still climbing down.")
		elseif not Pets:Has(player, args.line) then
			ctx:Fail("Choose one of your own pets.")
		end
		for _, row in now.rows do
			if row.user == player.UserId and row.line == args.line then
				ctx:Fail("She is up there already.")
			end
		end
		local row = {
			user = player.UserId,
			name = player.DisplayName,
			line = args.line,
			kg = math.floor(Pets:Kg(player, args.line)),
			x = args.x,
		}
		local time = ctx:Exact()
		if (clumsy[player.UserId] or 0) > time then
			row.x = Rules.kind(now.rows, row)
		end
		local rows = table.clone(now.rows)
		table.insert(rows, row)
		touched = time
		tower(rows, "up")
		if Rules.falls(rows) then
			clumsy[player.UserId] = time + Config.TOWER_KIND
			over("fell", Config.TOWER_FELL)
			return { x = row.x }
		end
		if #rows > global.tower.best then
			global.tower.best = #rows
			ctx:DirtyGlobal("tower", "best")
		end
		if #rows >= Config.TOWER_MOST then
			for _, one in rows do
				local owner = ctx:PlayerByUserId(one.user)
				if owner then
					ctx.Bus:Publish("TowerBuilt", owner, { pets = #rows })
				end
			end
			over("full", Config.TOWER_FULL)
		end
		return { x = row.x }
	end

	-- ─── The bubble ──────────────────────────────────────────────────────────────────

	local function tell()
		ctx:DirtyGlobal("tag")
	end

	local function count(): number
		local n = 0
		for _ in global.tag and global.tag.players or {} do
			n += 1
		end
		return n
	end

	local function anybody(but: number?): number?
		local list = {}
		for _, row in global.tag.players do
			if row.user ~= but then
				table.insert(list, row.user)
			end
		end
		table.sort(list)
		return if #list > 0 then ctx.Rng:Pick(list) else nil
	end

	local function give(user: number?, last: number?)
		local tag = global.tag
		tag.it, tag.last, tag.since = user or false, last or false, ctx:Exact()
		tell()
	end

	local function start()
		local now = ctx:Exact()
		local tag = global.tag
		tag.round += 1
		tag.ends = now + Config.TAG_LASTS
		give(anybody(), nil)
	end

	local function leaveTag(player)
		local tag, who = global.tag, "u" .. player.UserId
		if not tag or not tag.players[who] then
			return
		end
		tag.players[who] = nil
		if count() == 0 then
			global.tag = false
		elseif count() == 1 then
			tag.it, tag.ends = false, 0
		elseif tag.it == player.UserId then
			give(anybody(), nil)
		end
		tell()
	end

	function Play.Tag(player, args)
		if not args.on then
			leaveTag(player)
			return
		end
		grounded(player)
		if not global.tag then
			global.tag = { players = {}, it = false, last = false, since = 0, ends = 0, round = 0 }
		end
		global.tag.players["u" .. player.UserId] = { user = player.UserId, name = player.DisplayName }
		if count() == 2 and global.tag.ends == 0 then
			start()
		end
		tell()
	end

	function Play.Pass(player, args)
		if Rules.passes(global.tag, player.UserId, args.user, ctx:Exact()) then
			give(args.user, player.UserId)
		end
	end

	local function watch()
		local now = ctx:Exact()
		if #global.tower.rows > 0 and global.tower.state == "up" and now - touched > Config.TOWER_IDLE then
			tower({}, "up")
		end
		local tag = global.tag
		if not tag or count() < 2 then
			return
		elseif tag.it and now >= tag.ends then
			local lucky = tag.players["u" .. tag.it]
			for _, player in ctx:Players() do
				if ctx:IsReady(player) then
					ctx.Net:Fire(player, "Popped", { user = lucky.user, name = lucky.name })
				end
			end
			for _, row in tag.players do
				local player = ctx:PlayerByUserId(row.user)
				if player then
					ctx.Bus:Publish("TagPlayed", player, { players = count() })
				end
			end
			give(nil, nil)
		elseif not tag.it and now >= tag.since + Config.TAG_AGAIN then
			start()
		elseif tag.it and now - tag.since > Config.TAG_FLOATS then
			give(anybody(tag.it), tag.it)
		end
	end

	-- Whoever flies is not on the plaza any more; their pets stay in the tower.
	function Play.Up(player)
		leaveTag(player)
	end

	function Play.Gone(player)
		leaveTag(player)
		clumsy[player.UserId] = nil
		local rows, left = global.tower.rows, {}
		for _, row in rows do
			if row.user ~= player.UserId then
				table.insert(left, row)
			end
		end
		if #left < #rows then
			-- The others come down a little and stand straight again.
			for index, row in left do
				left[index] = table.clone(row)
				left[index].x = math.floor(row.x * 0.5)
			end
			tower(if Rules.falls(left) then {} else left, global.tower.state)
		end
	end

	ctx:Every(0.5, watch)
	return Play
end
