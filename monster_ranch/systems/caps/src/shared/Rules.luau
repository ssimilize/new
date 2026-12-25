--!strict
--[[
	Caps, rules: when the next cap flies, where a kind of play is, and how large a cap must be to be seen. Pure.

	  Rules.due(save, sun, day, out) -> boolean, boolean      a sunrise has come since the last one; and: she is out for the first time this real
	                                                 day. sun = Firsts.sun(now), day = Calendar.day(now), out = she is not on her ranch
	  Rules.nearest(places, kind, x, z, land?) -> place | nil       the nearest one of this kind, in that land if there is one
	  Rules.opened(list, state, lacks, new) -> row | nil       what has opened since she first came (new) and has not hung yet: it goes before all
	                                                 older sleepers. state and lacks as in content/Firsts
	  Rules.lands(list, x, z, first?) -> { id }      all lands, the nearest first; the one the row wants before all others
	  Rules.proves(row, news) -> boolean             this topic says that the row was done
	  Rules.share(high) -> n                         how much of a screen of so many pixels a cap fills at least
	  Rules.tall(far, lens, high) -> studs           so tall it is then from so far away; lens = degrees, top to bottom
	  Rules.lift(far) -> studs                       so high over the eye it hangs at least, that a hill does not hide it
	  Rules.band(pattern) -> name                    which of the bands of shared/Kit shows it; one nobody knows is dots
]]

export type Save = {
	woken: { [string]: number },
	been: { [string]: boolean },
	up: any,
	sun: number,
	day: number,
}

local Rules = {}

Rules.NEAR = 40 -- studs from its place, and the half of her body on top: she has come
Rules.PIXELS = 30 -- the promise is 28; a little more, because it sways
Rules.SHARE = 0.05 -- of a tall screen
Rules.CLOSE = 320 -- studs: what is farther away is drawn here, as much smaller as it is nearer. The eye sees no difference, the haze takes nothing

local BANDS: { [string]: { string } } = {
	stripes = { "stripes", "lanterns", "candles", "houses", "steps", "pegs" },
	twist = { "ropes", "swirl", "flames", "halves" },
	zigzag = { "zigzag", "arrows", "bolts", "crowns", "zips" },
	waves = { "waves", "boats", "hills", "wobbles", "clouds" },
	checks = { "checks", "bricks", "patches" },
	quilt = { "quilt", "diamonds", "stitches" },
	rings = { "rings", "knots", "bubbles", "buttons", "eyes" },
	drops = { "drops", "petals", "leaves", "rain", "spoons", "bells" },
	paws = { "paws", "prints", "toes", "ears", "sheep" },
	hearts = { "hearts" },
	stars = { "stars", "sparks", "suns" },
	moons = { "moons" },
	dots = { "dots", "balloons", "cherries", "lamps" },
}

local of: { [string]: string } = {}
Rules.Bands = {} :: { string }
for band, names in BANDS do
	table.insert(Rules.Bands, band)
	for _, name in names do
		of[name] = band
	end
end
table.sort(Rules.Bands)

function Rules.band(pattern: string): string
	return of[pattern] or "dots"
end

function Rules.due(save: Save, sun: number, day: number, out: boolean): (boolean, boolean)
	return sun > save.sun, day > save.day and out
end

function Rules.nearest(places: { any }, kind: string, x: number, z: number, land: string?): any
	local best, far, home = nil, math.huge, false
	for _, place in places do
		if place.kind == kind and not place.later then
			local d, own = (place.x - x) ^ 2 + (place.z - z) ^ 2, place.land == land
			if own and not home or own == home and d < far then
				best, far, home = place, d, own
			end
		end
	end
	return best
end

function Rules.opened(list: { any }, state: any, lacks: (any, any) -> string?, new: (any) -> boolean): any
	for _, row in list do
		if row.opens and not state.been[row.id] and new(row) and lacks(row, state) == nil then
			return row
		end
	end
	return nil
end

function Rules.lands(list: { any }, x: number, z: number, first: string?): { string }
	local far, names = {} :: { [string]: number }, {} :: { string }
	for _, land in list do
		far[land.id] = if land.id == first then -1 else (land.x - x) ^ 2 + (land.z - z) ^ 2
		table.insert(names, land.id)
	end
	table.sort(names, function(a, b)
		return far[a] < far[b]
	end)
	return names
end

function Rules.proves(row: any, news: any): boolean
	for name, value in row.with or {} do
		if (news or {})[name] ~= value then
			return false
		end
	end
	return true
end

function Rules.share(high: number): number
	return math.max(Rules.PIXELS / math.max(high, 1), Rules.SHARE)
end

function Rules.tall(far: number, lens: number, high: number): number
	return 2 * far * math.tan(math.rad(lens) / 2) * Rules.share(high)
end

function Rules.lift(far: number): number
	return far * 0.15
end

return Rules
