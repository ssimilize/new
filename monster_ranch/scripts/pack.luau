--[[
	Makes a built place smaller without touching anything in it. Rojo writes the blocks of a place in LZ4, which cannot make
	text smaller; Studio itself writes them in zstd, and that reads both.

		lune run scripts/pack -- build/game.rbxl [build/game_small.rbxl]     without a second name over the first

	A file: 32 bytes of head, then blocks of { name 4, packed size 4 (0 = not packed), size 4, zeros 4, data }. A block of zstd
	begins with its own mark, 28 B5 2F FD. Every block is unpacked again and compared before it is written.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local packed = require("./lib/packed")

local args = table.clone(process.args)
if args[1] == "--" then
	table.remove(args, 1)
end
local from = assert(args[1], "which place?")
local to = args[2] or from

local place = fs.readFile(from)
local made = packed(place)
fs.writeFile(to, made)
print(string.format("%s: %.1f MB, was %.1f", to, #made / 1e6, #place / 1e6))
