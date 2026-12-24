--[[
	Copy the rocks, server. Everybody plays her own; the notes are the pops of the body she rides, as the ledger reports them.

	session.now   seed, top, round, since = when this turn began, mine = it is my turn, step = notes right so far
	A wrong one, or none for a while: they sing the same row once more. Nothing is lost, ever.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Plan = require(Shared.Kinds.Copy)

local Copy = {}

local function sing(shelf: any, player: any, this: any)
	this.mine, this.step, this.since = false, 0, shelf.Now()
	shelf.ShowMine(player)
end

function Copy.Begin(shelf: any, place: any, _now: any, player: any): any
	shelf.Join(player, place, {
		seed = Rng.seed(player.UserId, place.id, math.floor(shelf.Now())),
		top = if shelf.Big:Pool(player) >= 3 then 2 else 1,
		round = 1,
		mine = false,
		step = 0,
		since = shelf.Now(),
	})
	return {}
end

local function right(shelf: any, place: any, player: any, this: any)
	this.step += 1
	this.since = shelf.Now()
	if this.step < Plan.LONG[this.round] then
		shelf.ShowMine(player)
	elseif this.round < #Plan.LONG then
		this.round += 1
		sing(shelf, player, this)
	else
		shelf.Free(player)
		shelf.Finish(player, place.id)
	end
end

function Copy.Sized(shelf: any, place: any, _now: any, player: any, this: any, size: number)
	if not this.mine then
		return -- they are still singing
	elseif size == Plan.row(this.seed, this.round, this.top)[this.step + 1] then
		right(shelf, place, player, this)
	else
		shelf.Oops(player, place.id, "note")
		sing(shelf, player, this)
	end
end

function Copy.Tick(shelf: any, place: any, _now: any)
	local time = shelf.Now()
	for player, this in shelf.In(place.id) do
		if not shelf.Mount:Near(player, place.x, place.z, Plan.FAR) or time - this.at > Config.LOST then
			shelf.Free(player)
		elseif not this.mine and time >= Plan.over(this.round, this.since) then
			this.mine, this.since = true, time
			if shelf.Size(player) == Plan.row(this.seed, this.round, this.top)[1] then
				right(shelf, place, player, this) -- she stands there in it already
			else
				shelf.ShowMine(player)
			end
		elseif this.mine and time - this.since > Plan.WAIT then
			sing(shelf, player, this)
		end
	end
end

function Copy.Hint(_shelf: any, place: any, _now: any, _player: any, this: any): any
	if not this then
		return { x = place.x, z = place.z }
	end
	return if this.mine then { size = Plan.row(this.seed, this.round, this.top)[this.step + 1] } else {}
end

return Copy
