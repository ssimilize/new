--!strict
--[[
	Quilt: what the two halves of her quilt do about the zip, as pure numbers (places of the page, heights over the grass there).

	  Quilt.parts(out) -> { a, b }        how far each of the two lengths stands open, 0..1: the east one first
	  Quilt.shift(open) -> studs          so far each half goes aside
	  Quilt.lift(x, z) -> studs           as high she stands who pulls the zip as a house: on the quilt, for between the halves she does not fit.
	                                      A hill wades through it, a kitten and a horse walk in the seam
]]

local Config = require(script.Parent.Config)

local Quilt = {}

local TOP = 20 -- the padding beside the seam
local EAST, WEST = -78, -304 -- both lengths together
local WIDE, RAMP = 60, 16 -- from the seam to where it goes down; as long is the way up
local ASIDE = 7
local LENGTHS = { { 0, 60 }, { 95, 50 } } -- from so many studs of open zip on, and over so many

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Quilt.parts(out: number): { number }
	local pulled = out * Config.ById.zip.give
	return { soft((pulled - LENGTHS[1][1]) / LENGTHS[1][2]), soft((pulled - LENGTHS[2][1]) / LENGTHS[2][2]) }
end

function Quilt.shift(open: number): number
	return ASIDE * open
end

function Quilt.lift(x: number, z: number): number
	local along = math.min(EAST + RAMP - x, x - WEST + RAMP) / RAMP
	local across = (WIDE + RAMP - math.abs(z - Config.ById.zip.z)) / RAMP
	return TOP * soft(along) * soft(across)
end

return Quilt
