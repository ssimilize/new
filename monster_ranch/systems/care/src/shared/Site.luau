--[[
	Site: the two frames of a care, the same on both sides.

		Site.of(key) -> site       { key, row = its row in Hills.Config, form, x, z, y, cf }
		    cf      the pan (or the tub): its middle on the ground, +z away from the giant's nose, where everybody stands
		    y       the highest of the ground under it, never below the water
		Site.into(site, x, z) -> x, z          from the world into that frame          Site.out(site, x, z) -> x, z      and back
		Site.hill(site, x, z) -> x, z          from the world into the frame of the giant    Site.world(site, x, z) -> x, z
		Site.tops(Land, see, clock)            what stands there is ground, on both sides; see(land) -> global.Care[land] | nil
		Site.ground(x, z) -> studs             what stands there stands so high
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Forms = require(ReplicatedStorage.Systems.Hills.Forms) :: any
local Hills = require(ReplicatedStorage.Systems.Hills.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Config = require(script.Parent.Config)

local Site = {}
local made: { [string]: any } = {}

function Site.ground(x: number, z: number): number
	return math.max(Ground.Floor(x, z), 0)
end

local function turned(row: any, x: number, z: number): (number, number)
	local a = math.rad(row.turn)
	local c, s = math.cos(a), math.sin(a)
	return row.x + x * c + z * s, row.z - x * s + z * c
end

function Site.of(key: string): any
	local have = made[key]
	if have then
		return have
	end
	local row = Hills.ByKey[key]
	local form, place = Forms[row.form], Config.PLACE[key]
	local x, z = turned(row, place[1], place[2])
	local nx, nz = turned(row, form.head[1], form.head[3] + 40)
	local high = Site.ground(x, z)
	for n = 0, 15 do
		local a = n * math.pi / 8
		high = math.max(high, Site.ground(x + math.sin(a) * 30, z + math.cos(a) * 30))
	end
	local yaw = math.atan2(x - nx, z - nz)
	local site = {
		key = key,
		row = row,
		form = form,
		x = x,
		z = z,
		y = high,
		yaw = yaw,
		cf = CFrame.new(x, high, z) * CFrame.Angles(0, yaw, 0),
	}
	made[key] = site
	return site
end

function Site.into(site: any, x: number, z: number): (number, number)
	local c, s = math.cos(site.yaw), math.sin(site.yaw)
	local dx, dz = x - site.x, z - site.z
	return dx * c - dz * s, dx * s + dz * c
end

function Site.out(site: any, x: number, z: number): (number, number)
	local c, s = math.cos(site.yaw), math.sin(site.yaw)
	return site.x + x * c + z * s, site.z - x * s + z * c
end

function Site.hill(site: any, x: number, z: number): (number, number)
	local a = math.rad(site.row.turn)
	local c, s = math.cos(a), math.sin(a)
	local dx, dz = x - site.row.x, z - site.row.z
	return dx * c - dz * s, dx * s + dz * c
end

function Site.world(site: any, x: number, z: number): (number, number)
	return turned(site.row, x, z)
end

function Site.tops(Land: any, see: (string) -> any, clock: () -> number)
	local Kinds = require(script.Parent.Kinds) :: any
	for key in Config.PLACE do
		local site = Site.of(key)
		local land = site.row.land
		Land:RegisterTop("care_" .. key, function(x, z)
			local now = see(land)
			if not now or now.key ~= key then
				return nil
			end
			local sx, sz = Site.into(site, x, z)
			local up = Kinds[now.kind].top(sx, sz, now.play)
			return if up then site.y + up else nil
		end, site.x, site.z, 100)
		Land:RegisterTop("care_on_" .. key, function(x, z)
			local now = see(land)
			local fn = now and now.key == key and Kinds[now.kind].hill
			if not fn then
				return nil
			end
			local hx, hz = Site.hill(site, x, z)
			local up = fn(hx, hz, now.play, clock(), site)
			return if up then (site.row.y or 0) + up else nil
		end, site.row.x, site.row.z, 170)
	end
end

return Site
