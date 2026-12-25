--!strict
--[[
	Mirror: a fight between two people is written down once, seen from the one who began it. For the other one it is turned
	round, so that everybody is on the left of her own picture and no screen needs to know of it. Pure.

		Mirror.row(row, uid) -> row         a row of `fights`; what is not a duel comes back as it is
		Mirror.beat(event, row, uid) -> event
		Mirror.nose(event, row, uid) -> event          a tie
]]

local Mirror = {}

type Any = { [string]: any }

local function other(row: Any, uid: string): string?
	if not row.foe.user then
		return nil
	end
	local mine = uid
	if not row.sides[uid] then
		mine = "" -- somebody who watches: as the one who began it
		for name in row.sides do
			if name ~= "u" .. row.foe.user then
				mine = name
			end
		end
	end
	for name in row.sides do
		if name ~= mine then
			return name
		end
	end
	return nil
end

local WORDS: Any = { won = "lost", lost = "won", us = "foe", foe = "us" }

function Mirror.row(row: Any, uid: string): Any
	local whose = other(row, uid)
	if not whose then
		return row
	end
	local side = row.sides[whose]
	local new = table.clone(row)
	local turned = uid == "u" .. row.foe.user
	new.foe = {
		key = false,
		line = side.line,
		stuff = side.stuff,
		coat = side.coat,
		name = side.name or row.foe.name,
		body = math.max(0, side.body),
		turn = 0,
		max = row.foe.max,
		stars = side.stars,
		need = row.foe.need,
		brain = false,
		user = side.user,
		cup = row.foe.cup,
		act = side.act,
		answered = side.answered,
		team = side.team,
	}
	new.sides = {}
	for name, one in row.sides do
		if name ~= whose then
			new.sides[name] = one
		end
	end
	if turned and row.over then
		new.over = WORDS[row.over] or row.over
	end
	return new
end

-- The clash as the second one sees it: her body is the one the first calls foe.
function Mirror.beat(event: Any, row: Any, uid: string): Any
	if not row.foe.user or uid ~= "u" .. row.foe.user then
		return event
	end
	local whose, one = next(event.sides)
	if not whose then
		return event
	end
	local new = table.clone(event)
	new.foe = one.body
	new.foeStars, new.foeIndex = one.stars, one.monster
	new.power, new.with = one.power or false, one.with
	new.lost = one.got
	new.shows, new.slid, new.sprung = one.shows, one.slid, one.sprung
	new.sides = {
		[uid] = {
			body = event.foe,
			won = -one.won,
			tie = one.tie,
			even = one.even,
			spared = one.spared,
			power = event.power or nil,
			with = event.with,
			gain = one.got,
			got = event.lost,
			stars = event.foeStars,
			monster = event.foeIndex,
			shows = event.shows,
			slid = event.slid,
			sprung = event.sprung,
		},
	}
	new.rests = {}
	for name, index in event.rests do
		new.rests[if name == "foe" then uid else "foe"] = index
	end
	new.over = WORDS[event.over] or event.over
	return new
end

function Mirror.nose(event: Any, row: Any, uid: string): Any
	local _, one = next(event.sides)
	if not one or not row.foe.user or uid ~= "u" .. row.foe.user then
		return event
	end
	local new = table.clone(event)
	new.foe, new.foeIndex = one.body, one.monster
	new.sides = { [uid] = { body = event.foe, monster = event.foeIndex } }
	return new
end

return Mirror
