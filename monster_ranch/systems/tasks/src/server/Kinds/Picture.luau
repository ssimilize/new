--[[
	The wrong-size picture, server. The pal is a body of the ledger ("p"); the other outline is for whatever rides, or was set down there.

	open[task].now = { seed, n = which picture, key, x, z = where the pal stands, held = false | time since when both are right }
	session.now    nothing of its own: whoever has begun looks through the camera, all of them at the same picture
	A finger may change the pal only while somebody plays.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Bodies = require(script.Parent.Parent.Bodies)
local Plan = require(Shared.Kinds.Picture)

local Picture = {}

local function play(shelf: any, place: any): { any }
	local list = {}
	for player in shelf.In(place.id) do
		table.insert(list, player)
	end
	return list
end

function Picture.Open(shelf: any, place: any, seed: number): any
	local plan = Plan.make(seed)
	local x, z = Plan.at(place, plan.pictures[1].pal)
	local now = { seed = seed, n = 1, x = x, z = z, held = false } :: any
	now.key = shelf.Piece(place, 1, function()
		return {
			natural = Plan.NATURAL,
			cap = Plan.NATURAL,
			owner = false,
			may = next(shelf.In(place.id)) ~= nil,
			x = now.x,
			z = now.z,
		}
	end)
	return now
end

function Picture.Close(shelf: any, _place: any, now: any)
	shelf.DropPiece(now.key)
end

-- Everybody has left in the middle: the pal is a house again for whoever comes next.
function Picture.Idle(shelf: any, place: any, now: any)
	if now.n > 1 or shelf.Big:Size(now.key) ~= Plan.NATURAL then
		shelf.Again(place.id)
	end
end

function Picture.Begin(shelf: any, place: any, _now: any, player: any): any
	shelf.Join(player, place)
	return {}
end

function Picture.Tick(shelf: any, place: any, now: any)
	for player in shelf.In(place.id) do
		if not shelf.Mount:Near(player, place.x, place.z, Plan.FAR) or shelf.Lost(player) then
			shelf.Free(player)
		end
	end
	local players = play(shelf, place)
	local picture = Plan.make(now.seed).pictures[now.n]
	local right = #players > 0 and shelf.Big:Size(now.key) == picture.pal.size
	if right then
		right = false
		for _, body in Bodies.at(shelf, place, Plan.FAR) do
			right = right
				or not body.wild
					and Plan.fits(place, picture.me, body.x + place.x, body.z + place.z, body.size)
		end
	end
	if not right then
		if now.held then
			now.held = false
			shelf.Show(place.id)
		end
	elseif not now.held then
		now.held = shelf.Now()
		shelf.Show(place.id)
		for _, player in players do
			shelf.Did(player)
		end
	elseif shelf.Now() - now.held >= Plan.HOLD then
		now.held = false
		if now.n < #Plan.make(now.seed).pictures then
			now.n += 1
			now.x, now.z = Plan.at(place, Plan.make(now.seed).pictures[now.n].pal)
			shelf.Show(place.id)
		else
			shelf.Solve(place.id, players)
			for _, player in players do
				shelf.Free(player)
			end
		end
	end
end

function Picture.Hint(shelf: any, place: any, now: any, player: any, this: any): any
	if not this then
		return { x = place.x, z = place.z }
	end
	local picture = Plan.make(now.seed).pictures[now.n]
	local x, z = Plan.at(place, picture.me)
	local want, size = picture.pal.size, shelf.Big:Size(now.key)
	-- first whatever gives lights back
	if size > want then
		return { x = x, z = z, key = now.key, to = want }
	elseif shelf.Size(player) ~= picture.me.size then
		return { x = x, z = z, size = picture.me.size }
	end
	return { x = x, z = z, key = now.key, to = want }
end

return Picture
