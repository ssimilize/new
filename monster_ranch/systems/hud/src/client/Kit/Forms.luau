--!native
--[[
	Forms: outlines and the pieces inside them, for the Painter: monsters (baked by labs/hud/outlines.py from their real
	bodies) and the icons of the old kit.

		Forms.monster(row) -> form          row = one form of Outlines/<line>: { colours = { 0xRRGGBB }, cells = "...", eyes = { { x, y, half width, half height, 0xRRGGBB } } }, in thousandths
		Forms.icon(parts, colours, raster) -> form
		form = { side, cells = { number }, colours = { Color3 }, cover = { number 0..1 } }
]]

local Forms = { SIDE = 64 }

local CODE: { [number]: number } = {}
do
	local n = 0
	for i = 35, 125 do
		if i ~= 92 and i ~= 96 then
			n += 1
			CODE[i] = n
		end
	end
end

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

function Forms.monster(row: any): any
	local side = Forms.SIDE
	local cells, cover = table.create(side * side, 0), table.create(side * side, 0)
	local at = 0
	for i = 1, #row.cells, 2 do
		local id, count = string.byte(row.cells, i) - 48, CODE[string.byte(row.cells, i + 1)]
		if id > 0 then
			for cell = at + 1, at + count do
				cells[cell], cover[cell] = id, 1
			end
		end
		at += count
	end
	local colours = {}
	for i, hex in row.colours do
		colours[i] = rgb(hex)
	end
	local eyes = {}
	for i, eye in row.eyes or {} do -- the far one first, so the near one lies over it
		eyes[i] = { eye[1] / 1000, eye[2] / 1000, eye[3] / 1000, eye[4] / 1000, rgb(eye[5]) }
	end
	return { side = side, cells = cells, colours = colours, cover = cover, eyes = eyes }
end

-- The same body, asleep: low and wide on its feet, the eyes shut.
function Forms.asleep(form: any): any
	local side = form.side
	local low, wide = 0.72, 1.12
	local foot = Forms.foot(form) * side
	local cells, cover = table.create(side * side, 0), table.create(side * side, 0)
	for y = 0, side - 1 do
		local row = math.floor(foot - (foot - y - 0.5) / low)
		if row >= 0 and row < side then
			for x = 0, side - 1 do
				local column = math.floor((x + 0.5 - side / 2) / wide + side / 2)
				if column >= 0 and column < side then
					local from, to = row * side + column + 1, y * side + x + 1
					cells[to], cover[to] = form.cells[from], form.cover[from]
				end
			end
		end
	end
	local eyes = {}
	for i, eye in form.eyes or {} do
		eyes[i] = {
			0.5 + (eye[1] - 0.5) * wide,
			(foot - (foot - eye[2] * side) * low) / side,
			math.max(eye[3], 0.035) * wide,
			math.max(eye[4], 0.03),
			eye[5],
			true, -- shut
		}
	end
	return { side = side, cells = cells, colours = form.colours, cover = cover, eyes = eyes }
end

-- The same out of a row that is not unpacked: the empty cells are at its end.
function Forms.low(row: any): number
	local side, left = Forms.SIDE, Forms.SIDE * Forms.SIDE
	for i = #row.cells - 1, 1, -2 do
		if string.byte(row.cells, i) ~= 48 then
			break
		end
		left -= CODE[string.byte(row.cells, i + 1)]
	end
	return math.ceil(left / side) / side
end

-- How far down its feet are, 0 to 1.
function Forms.foot(form: any): number
	local side = form.side
	for cell = side * side, 1, -1 do
		if form.cover[cell] > 0.5 then
			return math.ceil(cell / side) / side
		end
	end
	return 1
end

-- raster = core/client/UI/Shapes.raster; colours = { own, light, line }
function Forms.icon(parts: { any }, colours: { Color3 }, raster: any): any
	local side = Forms.SIDE
	local a, b, c = raster(parts, side, 3) -- the cloth has an edge of its own: a wide line closed the gaps at 44 px
	local cells, cover = table.create(side * side, 0), table.create(side * side, 0)
	for cell = 1, side * side do
		local at = cell * 4 - 1
		local one, two, three = buffer.readu8(a, at), buffer.readu8(b, at), buffer.readu8(c, at)
		local all = 255 - (255 - one) * (255 - two) * (255 - three) / 65025
		if all > 20 then
			-- the lines lie over the light pieces, those over the own colour: what covers half a cell has it
			cells[cell] = if three > 127 or (three >= one and three >= two)
				then 3
				elseif two > 127 or two > one then 2
				else 1
			cover[cell] = all / 255
		end
	end
	return { side = side, cells = cells, colours = colours, cover = cover }
end

return Forms
