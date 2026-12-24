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

-- raster = core/client/UI/Shapes.raster; colours = { own, light, line }
function Forms.icon(parts: { any }, colours: { Color3 }, raster: any): any
	local side = Forms.SIDE
	local a, b, c = raster(parts, side, 5)
	local cells, cover = table.create(side * side, 0), table.create(side * side, 0)
	for cell = 1, side * side do
		local at = cell * 4 - 1
		local one, two, three = buffer.readu8(a, at), buffer.readu8(b, at), buffer.readu8(c, at)
		local all = 255 - (255 - one) * (255 - two) * (255 - three) / 65025
		if all > 20 then
			cells[cell] = if three >= one and three >= two then 3 elseif two > one then 2 else 1
			cover[cell] = all / 255
		end
	end
	return { side = side, cells = cells, colours = colours, cover = cover }
end

return Forms
