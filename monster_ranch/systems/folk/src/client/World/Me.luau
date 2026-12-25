--[[
	Me: where somebody is and how large, whatever they ride. Every file of this system asks here, so that nobody else's work is
	needed twice.

		Me.feet(ctx, user?) -> CFrame | nil       where the feet stand (the ground under the monster one rides)
		Me.hero(ctx, user?) -> hero | nil         the body of the hero, when there is one
		Me.scale(hero) -> 0.25..1                 how large she is now
		Me.floor(ctx, x, z) -> y                  the ground there
		Me.studs(ctx) -> height of what I ride    Me.land(at) -> land id | nil (a dream, beyond the map)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)

type Any = any

local Me = {}
local TALL = 5.2 -- a hero of size 1

local function root(player: Any): Any
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

function Me.hero(ctx: Any, user: number?): Any
	local Hero = ctx:Get("Hero")
	local walker = Hero and Hero:Of(user)
	local hero = walker and walker.Hero
	return if hero and hero:Ready() then hero else nil
end

function Me.scale(hero: Any): number
	return if hero then hero:Tall() / TALL else 1
end

function Me.feet(ctx: Any, user: number?): CFrame?
	if not user or user == ctx.Player.UserId then
		local Mount = ctx:Get("Mount")
		local place = Mount and Mount:Place()
		if place and place ~= CFrame.identity then
			return place
		end
	end
	local hero = Me.hero(ctx, user)
	if hero then
		return hero:Feet()
	end
	local player = if user then Players:GetPlayerByUserId(user) else ctx.Player
	local part = root(player)
	return part and part.CFrame * CFrame.new(0, -3, 0)
end

function Me.floor(ctx: Any, x: number, z: number): number
	local Land = ctx:Get("Land")
	return if Land then Land:Height(x, z) else 0
end

-- 0..1: night, rain or a shadow over us (Land:Dark), for everything that glows.
function Me.dark(ctx: Any): number
	local Land = ctx:Get("Land")
	return if Land and Land.Dark then Land:Dark() else 0
end

function Me.studs(ctx: Any): number
	local Mount = ctx:Get("Mount")
	if not Mount or not Mount:Lead() then
		return 0
	end
	return Big.SIZES[Mount:Size() + 1].studs
end

function Me.land(at: Vector3): string?
	if math.max(math.abs(at.X), math.abs(at.Z)) > Lands.HALF then
		return nil
	end
	return Lands.at(at.X, at.Z)
end

return Me
