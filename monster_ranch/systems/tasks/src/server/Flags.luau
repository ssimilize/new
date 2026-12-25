--[[
	Flags, server: three flags at every place with a clock or a score (Config.KINDS well; design/wild/NUMBERS.md 21.6): done, well done
	(so many seconds or fewer), without one bump. They stay where they were won. No stars for them.

	Save      flags = { [task] = { won = 1 done + 2 well + 4 clean, s = her best seconds } }
	Global    quick = { [task] = { user, name, s } }      the quickest one on this server

		Flags.Near(task, state, player)      she stands around there: her clock begins with the first step near it
		Flags.Slip(player, task)             a bump: this time there is no third flag
		Flags.Began(player, task, at)        a kind with a start of its own
		Flags.Done(player, place, now) -> { won, new, s } | nil       nil: a kind without flags
		Flags.Fresh(task)                    the next one happens here: all clocks at zero
]]
local Config = require(game:GetService("ReplicatedStorage").Systems.Tasks.Config)

local Flags = {}
Flags.DONE, Flags.WELL, Flags.CLEAN = 1, 2, 4

local NEAR, FAR = 45, 150 -- studs at which her clock begins, and up to which it runs on
local GENTLE = 1.5 -- times the seconds of the second flag for who has asked for more time
local AWAY = 5 -- seconds away from it: she has left

local ctx, shelf, kinds
local clocks: { [string]: { [any]: any } } = {} -- [task][player] = { at, seen, slips }

function Flags.Init(context: any, theShelf: any, theKinds: any)
	ctx, shelf, kinds = context, theShelf, theKinds
	table.clear(clocks)
	ctx:Global().quick = {}
end

function Flags.Fresh(task: string)
	clocks[task] = nil
end

local function clock(player: any, task: string): any
	clocks[task] = clocks[task] or {}
	return clocks[task][player]
end

function Flags.Began(player: any, task: string, at: number)
	clock(player, task)
	clocks[task][player] = { at = at, seen = at, slips = 0 }
end

function Flags.Near(task: string, state: any, player: any)
	local now, mine = shelf.Now(), clock(player, task)
	if mine and now - mine.seen < AWAY then
		if shelf.Mount:Near(player, state.x, state.z, FAR) then
			mine.seen = now
		end
	elseif shelf.Mount:Near(player, state.x, state.z, NEAR) then
		Flags.Began(player, task, now)
	end
end

function Flags.Slip(player: any, task: string)
	local mine = clock(player, task)
	if mine then
		mine.slips += 1
	end
end

function Flags.Done(player: any, place: any, now: any): any
	local kind = Config.KINDS[place.kind]
	if not kind.well then
		return nil
	end
	local mine = clock(player, place.id)
	local all = ctx:Section(player).flags
	local had = all[place.id]
	local won, seconds = Flags.DONE, nil
	if mine then
		local par = kinds[place.kind].Par
		seconds = math.floor((shelf.Now() - mine.at) * 10 + 0.5) / 10
		local quick = if par then par(shelf, place, now) else kind.well
		if seconds <= quick * (if shelf.Gentle({ player }) then GENTLE else 1) then
			won += Flags.WELL
		end
		if mine.slips == 0 then
			won += Flags.CLEAN
		end
		clocks[place.id][player] = nil -- the next time counts anew
	end
	local before = if had then had.won else 0
	local best = if had and had.s and seconds then math.min(had.s, seconds) else seconds or had and had.s
	all[place.id] = { won = bit32.bor(before, won), s = best }
	ctx:Dirty(player, "flags", place.id)

	local quick = ctx:Global().quick
	if seconds and (not quick[place.id] or seconds < quick[place.id].s) then
		quick[place.id] = { user = player.UserId, name = player.DisplayName, s = seconds }
		ctx:DirtyGlobal("quick", place.id)
	end
	return { won = all[place.id].won, new = bit32.band(won, bit32.bnot(before)), s = seconds }
end

function Flags.Gone(player: any)
	for _, list in clocks do
		list[player] = nil
	end
end

return Flags
