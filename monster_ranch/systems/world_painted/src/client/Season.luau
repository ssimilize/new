--[[
	Season: which time of the year it is at which height, and what is a drawing and what is already painted.

	Every thing with a season stands here in a list. As long as nobody has been near it is a pencil drawing; when the flyer
	comes it is painted (paint splashes, it jumps), and it stays painted. A picture that is flown through turns the year for
	everything above it, one thing after the other. A blot washes the colour off again for a while.
]]

type Any = any

local V = Vector3.new

local Season = {}

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

Season.Names = { "spring", "summer", "autumn", "winter" }
-- Pale things take these.
Season.Tint = {
	leaves = { 0xFF9CC4, 0x5FC258, 0xFF9A3A, 0xF2F7FF },
	ground = { 0xFFC2DC, 0xA8E07A, 0xFFC05A, 0xD6E6FF },
	cloud = { 0xFFE0EC, 0xFFFFFF, 0xFFD9A8, 0xCFE0FF },
}
Season.Splash = { 0xFF7FB0, 0x5FC258, 0xFF8A2A, 0x9DC4FF }

local WASHED = 5 -- seconds without colour after a blot
local PER = 0.05 -- seconds between two changes: each costs a little

-- share 0 to 1 of the height -> 1 to 4
function Season.at(place: Any, share: number): number
	local index = math.clamp(math.floor(share * 4) + 1, 1, 4)
	return (index - 1 + (place.Data.year or 0)) % 4 + 1
end

--[[
	row = { sketch = recipe, { four recipes } or nil, real = recipe or { four recipes }, tint = "leaves" ..., share, cframe, scale, live, reach,
	watch = options of Place:Watch, done = true: painted from the start }
]]
function Season.Put(place: Any, row: Any): Any
	local data = place.Data
	data.rows = data.rows or {}
	table.insert(data.rows, row)
	row.season = Season.at(place, row.share)
	row.drawn = not row.done and row.sketch ~= nil
	row.reach = row.reach or 150
	Season._show(place, row)
	return row
end

function Season._show(place: Any, row: Any)
	if row.thing then
		place:Drop(row.thing)
	end
	local real = row.real
	local from = if row.drawn then row.sketch else real
	local name = if type(from) == "table" then from[row.season] else from
	row.thing, row.life = place:Put(name, row.cframe, {
		scale = row.scale,
		shadow = false,
		colour = if row.tint and not row.drawn then colour(Season.Tint[row.tint][row.season]) else nil,
		live = row.live,
	})
	if row.watch then
		local options = table.clone(row.watch)
		options.life = row.life
		place:Watch(row.thing, options)
	end
end

-- Takes things out of the list that a moment has cleared away.
local function gone(row: Any): boolean
	return row.thing == nil or row.thing.Parent == nil
end

function Season.Step(place: Any, dt: number)
	local data = place.Data
	local rows = data.rows
	if not rows then
		return
	end
	data.clock = (data.clock or 0) + dt
	data.wait = (data.wait or 0) - dt
	if data.wait > 0 then
		return
	end
	local eye = place:Eye()
	local best, first = nil, math.huge
	for index = #rows, 1, -1 do
		local row = rows[index]
		if gone(row) then
			table.remove(rows, index)
			continue
		end
		-- Whatever is nearest to the flyer goes first.
		local far = (row.cframe.Position - eye).Magnitude
		local due
		if row.washed then
			due = data.clock > row.washed
		elseif row.drawn then
			-- The flyer paints upwards too: what is above, a little later than what is beside.
			due = far < row.reach or eye.Y > row.cframe.Position.Y
		else
			due = (row.tint or type(row.real) == "table")
				and row.season ~= Season.at(place, row.share)
				and data.turned
				and data.clock > data.turned + far / 420
		end
		if due and far < first then
			best, first = row, far
		end
	end
	if not best then
		return
	end
	-- Who comes from above gets it finished.
	data.wait = if eye.Y > best.cframe.Position.Y then PER / 2 else PER
	best.drawn, best.washed = false, nil
	best.season = Season.at(place, best.share)
	Season._show(place, best)
	if first < 420 then
		local tone = colour(Season.Splash[best.season])
		local at = best.cframe.Position + V(0, 8 * (best.scale or 1), 0)
		place.Stage.Fx:Burst("paint", at, { colour = tone, size = 3 + 3 * (best.scale or 1) })
		if data.clock - (data.said or -1) > 0.16 then
			data.said = data.clock
			data.note = (data.note or 0) % 5 + 1
			-- A small tune while the picture grows.
			place.Stage.Sound:Play(
				"splat",
				{ at = at, pitch = ({ 0.8, 0.9, 1, 1.2, 1.35 })[data.note], volume = 0.5 }
			)
		end
	end
end

-- Another time of the year for everything that stands higher than `share`.
function Season.Turn(place: Any, by: number)
	local data = place.Data
	data.year = (data.year or 0) + by
	data.turned = data.clock or 0
end

-- Ink over everything within `reach`: back to pencil, for a while.
function Season.Wash(place: Any, at: Vector3, reach: number)
	local data = place.Data
	local count = 0
	for _, row in data.rows or {} do
		if row.sketch and not row.drawn and not gone(row) and count < 6 then
			local far = (row.cframe.Position - at).Magnitude
			if far < reach then
				count += 1
				row.drawn = true
				row.washed = (data.clock or 0) + WASHED + 0.3 * count
				Season._show(place, row)
				place.Stage.Fx:Burst("splash", row.cframe.Position, { colour = colour(0x2A2470), size = 5 })
			end
		end
	end
end

return Season
