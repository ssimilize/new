--[[
	Chain, client: whoever touches a thing at a home sets off what stands behind it. The own touch plays at once, those of others when
	the server says so; the row itself every phone works out from its own list (shared/Chain) and Row plays it.

	Hears     Chain (event), Home.Placing
	Asks      Home: Yard Act Rows Placing      Land: Height
	Cue       Laugh { user, seconds }
	API
	  Chain:Laugh(user, seconds)       the one underneath laughs: every body hops, the ground heaves (home, walk)
	  Chain:Playing(user) -> boolean
]]

local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local Shared = require(replicated.Systems.Chain.Chain)

local Brick = require(script.Brick)
local Row = require(script.Row)

local Chain = { Name = "Chain", Dependencies = { "Home" } }

local ctx: any, Home: any
local rows: { [any]: any } = {} -- [yard] = Row
local known: { [any]: boolean } = {} -- yards that tell me when something is played with
local laughs: { any } = {}
local acting = false -- a chain is playing with things itself just now
local ROSE = Color3.fromRGB(255, 150, 190)

local function begin(yard: any, slot: string, links: { any }, sum: any, first: string?): any
	local row = Row.new({
		stage = ctx.Stage,
		say = ctx.UI.Say,
		first = first,
		piece = function(which)
			return yard.pieces[which]
		end,
		plot = function()
			return yard.plot
		end,
		act = function(which)
			acting = true
			yard:Act(which)
			acting = false
		end,
		laugh = function(seconds)
			Chain:Laugh(yard.user, seconds)
		end,
	}, links, sum)
	row.slot = slot
	rows[yard] = row
	return row
end

-- She walked into it, or tapped it: it has answered already. What it sets off starts now, and the server tells the others.
local function touched(yard: any, piece: any, how: string)
	local slot = piece.Slot
	if acting or how == "pet" or not slot or rows[yard] or Home:Placing() then
		return
	end
	local links = Shared.run(yard.want, slot)
	if #links == 0 or #links == 1 and links[1].verb ~= "fall" then
		return
	end
	local row = begin(yard, slot, links, Shared.sum(yard.want, links), slot)
	task.spawn(function()
		local ok = ctx.Net:Request("Tickle", { site = yard.site.id, slot = slot })
		if not ok and rows[yard] == row then
			row:Up() -- it thinks better of it
		end
	end)
end

local function onChain(told: any)
	local yard = Home:Yard(told.user)
	if not yard or told.by == ctx.Player.UserId and rows[yard] or Home:Placing() then
		return
	end
	if rows[yard] then
		rows[yard]:Stop()
	end
	local links = Shared.run(yard.want, told.slot)
	if #links > 0 then
		begin(yard, told.slot, links, Shared.sum(yard.want, links))
	end
end

function Chain:Playing(user: number): boolean
	local yard = Home:Yard(user)
	return yard ~= nil and rows[yard] ~= nil
end

function Chain:Laugh(user: number, seconds: number)
	local yard = Home:Yard(user)
	if yard then
		table.insert(laughs, { yard = yard, t = 0, next = 0, seconds = seconds })
		ctx.Cue:Publish("Laugh", { user = user, seconds = seconds })
	end
end

local function laugh(one: any, dt: number): boolean
	one.t += dt
	if one.t >= one.next then
		one.next += 0.55
		local at = one.yard.plot.Position
		local Land = ctx:Get("Land")
		at = Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
		local strong = 1 - 0.6 * one.t / one.seconds
		ctx.Stage.Ground:Jolt(at, strong)
		ctx.Stage.Camera:Shake(0.35 * strong, at)
		ctx.Stage.Sound:Play("giggle", { at = at, pitch = 0.35, volume = strong })
		if not one.said then
			one.said = true
			ctx.Stage.Fx:Pop(
				ctx.UI.Say("HA HA HA!"),
				at + Vector3.new(0, 14, 0),
				{ colour = ROSE, size = 3, life = 1.8 }
			)
		end
	end
	return one.t < one.seconds
end

local function watch()
	for _, player in Players:GetPlayers() do
		local yard = Home:Yard(player.UserId)
		if yard and not known[yard] then
			known[yard] = true
			yard:Extra("chain", {
				Played = function(_, piece, how)
					touched(yard, piece, how)
				end,
				Step = function(_, dt)
					local row = rows[yard]
					if row and not row:Step(dt * ctx.Stage.Time()) then
						rows[yard] = nil
					end
				end,
				Destroy = function()
					known[yard], rows[yard] = nil, nil
				end,
			})
		end
	end
end

function Chain.Init(context)
	ctx = context
	Home = ctx:Get("Home")
	Home:Rows(function(id)
		return if id == "home_brick" then Brick.row else nil
	end)
	ctx.Net:On("Chain", onChain)
end

function Chain.Start()
	ctx:OnStep(watch, { name = "Yards", hz = 2 })
	ctx:OnStep(function(dt)
		for index = #laughs, 1, -1 do
			if not laugh(laughs[index], dt) then
				table.remove(laughs, index)
			end
		end
	end, { name = "Laugh" })
end

return Chain
