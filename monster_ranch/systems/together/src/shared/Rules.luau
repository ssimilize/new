--!strict
--[[
	Together, the rules both sides use: when the Great Launch goes, what the course of a week is, who passed a ring
	with whom, and the way of a ghost as a short text.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

export type Course =
	{ week: number, seed: number, base: number, crew: { { line: string, strength: number } } }

local Rules = {}

-- ─── The Great Launch ────────────────────────────────────────────────────────────────

-- The next one that has not gone yet.
function Rules.great(now: number): number
	return (math.floor(now / Config.GREAT_EVERY) + 1) * Config.GREAT_EVERY
end

function Rules.joining(now: number): boolean
	return Rules.great(now) - now <= Config.GREAT_JOIN
end

-- The same rings at the same moment for the whole server.
function Rules.greatSeed(at: number): number
	return Rng.seed("great", at) % 2 ^ 31 + 1
end

-- How high a rider of the Great Launch is thrown before the beat.
function Rules.greatRuler(best: number): number
	return Laws.metres(math.max(Laws.z(math.max(best, 1)), 0) + Config.GREAT_UP)
end

-- Rings of `mine` that somebody else passed within half a second. Times are hundredths of a course second.
function Rules.together(mine: { number }, others: { { number } }): number
	local count, near = 0, Config.RING_NEAR * 100
	for _, at in mine do
		for _, list in others do
			local found = false
			for _, other in list do
				if math.abs(other - at) <= near then
					found = true
					break
				end
			end
			if found then
				count += 1
				break
			end
		end
	end
	return count
end

-- ─── The course of a week ────────────────────────────────────────────────────────────

function Rules.week(now: number): number
	return math.floor((now - Config.WEEK_FROM) / Config.WEEK)
end

function Rules.weekEnds(week: number): number
	return Config.WEEK_FROM + (week + 1) * Config.WEEK
end

local NO = { updraft = true, copy = true } -- they change how high it goes, or are nobody without a neighbour

-- The same for everybody in the world: height, stars and the two friends who fly along.
function Rules.course(week: number): Course
	local rng = Rng.new(Rng.seed("course", week))
	local fit = {}
	for _, line in Lines.List do
		if not NO[line.trick] and table.find({ "toon", "jelly", "clay", "plush" }, line.world) then
			table.insert(fit, line)
		end
	end
	local first = rng:Pick(fit)
	local second = first
	while second.trick == first.trick do
		second = rng:Pick(fit)
	end
	return {
		week = week,
		seed = rng:Int(1, 2 ^ 31),
		base = math.floor(Laws.metres(rng:Float(Config.WEEK_LOW, Config.WEEK_HIGH))),
		crew = { { line = first.id, strength = 2 }, { line = second.id, strength = 2 } },
	}
end

function Rules.medal(share: number): number
	local medal = 0
	for index, from in Config.MEDALS do
		if share >= from - 1e-9 then
			medal = index
		end
	end
	return medal
end

-- ─── The way of a ghost ──────────────────────────────────────────────────────────────

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local NUMBER: { [number]: number } = {}
for index = 1, #LETTERS do
	NUMBER[string.byte(LETTERS, index)] = index - 1
end
local ACROSS, UP = 14, 8
Rules.WAY_LETTERS = 2 * (math.floor(Config.WEEK_CLIMB / Config.WAY_STEP) + 1)

-- Two letters for each half second: across and up.
function Rules.pack(places: { { x: number, y: number } }): string
	local out = {}
	for index, place in places do
		local x = math.clamp(math.floor((place.x / ACROSS + 1) * 31.5 + 0.5), 0, 63) + 1
		local y = math.clamp(math.floor((place.y / UP + 1) * 31.5 + 0.5), 0, 63) + 1
		out[index] = string.sub(LETTERS, x, x) .. string.sub(LETTERS, y, y)
	end
	return table.concat(out)
end

function Rules.isWay(way: any): boolean
	return type(way) == "string"
		and #way <= Rules.WAY_LETTERS
		and #way % 2 == 0
		and string.match(way, "^[%w_%-]*$") ~= nil
end

-- Where the ghost is at second `t`.
function Rules.at(way: string, t: number): (number, number)
	local last = #way // 2 - 1
	if last < 0 then
		return 0, 0
	end
	local step = math.clamp(t / Config.WAY_STEP, 0, last)
	local from = math.min(math.floor(step), math.max(last - 1, 0))
	local share = step - from
	local function read(index: number, offset: number): number
		local letter = string.byte(way, math.min(index, last) * 2 + offset)
		return (NUMBER[letter] or 31.5) / 31.5 - 1
	end
	local x = read(from, 1) + (read(from + 1, 1) - read(from, 1)) * share
	local y = read(from, 2) + (read(from + 1, 2) - read(from, 2)) * share
	return x * ACROSS, y * UP
end

return Rules
