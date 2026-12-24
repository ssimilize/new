--[[
	Chain, client: whoever touches a thing at a home sets off what stands behind it. The own touch plays at once, those of others when
	the server says so; the row itself every phone works out from its own list (shared/Chain) and Row plays it.

	Hears     Chain (event), Home.Placing
	Asks      Home: Yard Act Rows Placing      Land: Height      state global.Chain.best: the bow and the flags of a home (Honours)
	Cue       Laugh { user, seconds }
	API
	  Chain:Laugh(user, seconds)       the one underneath laughs: every body hops, the ground heaves (home, walk)
	  Chain:Playing(user) -> boolean
	My own row is filmed from beside its falling edge (Follow), as soon as I let go of the stick; walking or looking around ends that.
]]

local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local Shared = require(replicated.Systems.Chain.Chain)

local Brick = require(script.Brick)
local Follow = require(script.Follow)
local Honours = require(script.Honours)
local Row = require(script.Row)

local Chain = { Name = "Chain", Dependencies = { "Home" } }

local ctx: any, Home: any
local rows: { [any]: any } = {} -- [yard] = Row
local known: { [any]: boolean } = {} -- yards that tell me when something is played with
local laughs: { any } = {}
local LATER = 0.4 -- seconds: first the BOMM, then the laugh
local WALL = 6 -- studs: what is lower the eye sees over
local honours: any = nil
local film: any = nil -- { row, eye, handle?, t } of my own row
local acting = false -- a chain is playing with things itself just now
local ROSE = Color3.fromRGB(255, 150, 190)

local function begin(yard: any, slot: string, links: { any }, sum: any, first: string?): any
	local row = Row.new({
		stage = ctx.Stage,
		kit = ctx.World.Kit,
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

local function ground(x: number, z: number): number
	local Land = ctx:Get("Land")
	return if Land then Land:Height(x, z) else 0
end

local function cut()
	if film then
		if film.handle then
			film.handle:Release(0.8)
		end
		film = nil
	end
end

local function follow(yard: any, row: any, links: { any })
	cut()
	if not Follow.wants(links) then
		return
	end
	local stops = {}
	for _, link in links do
		local piece = yard.pieces[link.slot]
		if piece and link.verb == "fall" and not link.base then
			table.insert(stops, { at = link.at, spot = piece.At.Position, tall = link.tall })
		end
	end
	if #stops < 2 then
		return
	end
	-- On the side I stand on, so that the picture does not jump over the row.
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	local way, me =
		stops[2].spot - stops[1].spot, if root then root.Position - stops[1].spot else Vector3.zero
	local walls, falling, falls = {}, {}, {}
	for _, link in links do
		falling[link.slot] = true
		local spot = yard.want[link.slot]
		if spot then
			falls[spot.recipe] = true
		end
	end
	for slot, piece in yard.pieces do
		local spot = yard.want[slot]
		if spot and not falling[slot] and Shared.falls(spot.recipe) then
			local tall, wide, deep = Shared.shape(spot.recipe, yard:Drawn(slot))
			if tall > WALL then
				table.insert(walls, { at = piece.At, tall = tall, wide = wide, deep = deep })
			end
		end
	end
	local eye = Follow.new(stops, if way.X * me.Z - way.Z * me.X >= 0 then 1 else -1, ground, walls)
	if eye then
		film = { row = row, eye = eye, yard = yard, falls = falls }
	end
end

local function filming()
	if not film then
		return
	end
	local row = film.row
	if rows[film.yard] ~= row or row.up then
		return cut()
	end
	local character = ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local moves = human ~= nil and human.MoveDirection.Magnitude > 0.1
	local Mount = ctx:Get("Mount")
	local eye = Mount and Mount.Eye and Mount:Eye()
	if film.handle then
		if moves or eye and eye.free then
			cut()
		end
	elseif not moves then
		local taken = film
		film.handle = ctx.Stage.Camera:Take({
			name = "Chain",
			priority = 5,
			blend = 0.5,
			step = function(dt)
				return taken.eye:Step(taken.row.t, dt)
			end,
			subject = function()
				return taken.eye:About()
			end,
			through = function(thing) -- the row itself: it is falling, and the eye runs among it
				return taken.falls[thing.recipe] == true
			end,
		})
	elseif row.t > row.sum.seconds * 0.4 then
		cut() -- she runs on: it is her picture
	end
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
	honours:Hail(yard)
	follow(yard, row, links)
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

-- For specs and scenes: the eye that films my own row now.
function Chain:Film(): any
	return film and film.eye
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
		if not one.said and one.t >= LATER then
			one.said = true
			local lens = workspace.CurrentCamera.CFrame
			local side = lens.RightVector * (at - lens.Position).Magnitude * -0.28
			ctx.Stage.Fx:Pop(
				ctx.UI.Say("HA HA HA!"),
				at + side + Vector3.new(0, 1, 0), -- it is the ground that laughs; what lies on it stays to be seen
				{ colour = ROSE, size = 1.3, life = 1.6 }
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
					honours:Follow(yard)
					local row = rows[yard]
					if row and not row:Step(dt * ctx.Stage.Time()) then
						rows[yard] = nil
					end
				end,
				Destroy = function()
					honours:Drop(yard)
					if rows[yard] then
						rows[yard]:Stop()
					end
					known[yard], rows[yard] = nil, nil
				end,
			})
		end
		if yard then
			honours:Look(yard)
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
	honours = Honours.new(ctx)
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
	ctx:OnStep(filming, { name = "Follow" })
	ctx.Bin:Add(cut)
	ctx.Bin:Add(function()
		honours:Destroy()
	end)
end

return Chain
