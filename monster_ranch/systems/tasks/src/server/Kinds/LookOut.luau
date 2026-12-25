--[[
	Look-out, server. On two huge painted footprints one stands up as a hill, turns the view and finds three things that are really
	there; they stay marked for ten minutes. Everybody has her own: open[task].now stays empty.

	session.now   sights = { { id, kind, icon, x, z, up } }, found = { [n as "s1"] = true }, count
	Begin         only as a hill -> { fit = "short" | "fits" }        Act "find", n = which of the sights
	Growing small again (the loan flew home) ends it; what she has found stays hers.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Pick = require(ReplicatedStorage.Systems.Tasks.Kinds.LookOut)

local LookOut = {}
LookOut.SIZE = 3

local function sights(shelf: any, place: any, player: any): { any }
	local list = {}
	for id, state in shelf.All() do
		if id ~= place.id and not state.till and not shelf.Still(player, state.kind) then
			local icon = Config.KINDS[state.kind].icon
			table.insert(
				list,
				{ id = id, kind = "task", icon = icon or "question", x = state.x, z = state.z, up = 8 }
			)
		end
	end
	local land = Lands.at(place.x, place.z)
	for kind, icon in { hill = "moon", champion = "crown" } do
		for _, spot in shelf.Land:Spots(land, kind) do
			local up = if kind == "hill" then 60 else 8
			table.insert(list, { id = spot.id, kind = kind, icon = icon, x = spot.x, z = spot.z, up = up })
		end
	end
	if shelf.Wild then
		-- One of each herd: the nearest of its line in this direction.
		local seen = {}
		for _, one in shelf.Wild:Near(place.x, place.z, Pick.FAR) do
			local herd = `{one.line}_{math.floor(one.x / 160)}_{math.floor(one.z / 160)}`
			if not seen[herd] then
				seen[herd] = true
				table.insert(list, {
					id = one.key,
					kind = "wild",
					icon = "paw",
					x = one.x,
					z = one.z,
					up = 6 + (one.size or 0) * 12,
				})
			end
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

function LookOut.Begin(shelf: any, place: any, _now: any, player: any): any
	if shelf.Size(player) < LookOut.SIZE then
		shelf.Oops(player, place.id, "low")
		return { fit = "short" }
	end
	local list =
		Pick.pick(Rng.seed(player.UserId, math.floor(shelf.Now() / 60)), place, sights(shelf, place, player))
	if #list < Pick.FINDS then
		shelf.Fail("Not just now.")
	end
	shelf.Join(player, place, { sights = list, found = {}, count = 0, last = shelf.Now() }, true)
	shelf.Mount:Put(player, place.x, shelf.Height(place.x, place.z), place.z, "lookout")
	return { fit = "fits" }
end

function LookOut.Act(shelf: any, place: any, _now: any, player: any, what: string, n: number?): any
	local this = shelf.Mine(player)
	if what ~= "find" or not this or this.task ~= place.id or not this.sights[n] or this.found["s" .. n] then
		shelf.Fail("Not just now.")
	elseif shelf.Now() - this.last < Pick.PAUSE then
		shelf.Fail("Slow down a little.")
	end
	this.found["s" .. n], this.last = true, shelf.Now()
	shelf.Did(player)
	this.count += 1
	if this.count >= Pick.FINDS then
		shelf.Free(player)
		shelf.Finish(player, place.id)
	else
		shelf.ShowMine(player)
	end
	return { count = this.count }
end

function LookOut.Tick(shelf: any, place: any, _now: any)
	for player in shelf.In(place.id) do
		if shelf.Size(player) < LookOut.SIZE or shelf.Lost(player) then
			shelf.Free(player)
			shelf.Oops(player, place.id, "home")
		end
	end
end

function LookOut.Hint(_shelf: any, place: any, _now: any, _player: any, this: any?): any
	if not this or not this.sights then
		return { x = place.x, z = place.z, size = LookOut.SIZE }
	end
	for n in this.sights do
		if not this.found["s" .. n] then
			return { what = "find", n = n }
		end
	end
	return nil
end

return LookOut
