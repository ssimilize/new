--[[
	Care, client: the thought over the head of a giant that needs something, seen from far away. Everything else stands in Breakfast, Bath, Thorn
	and is read and built only when somebody comes near.

	API
	  Care:View(land) -> { s, kind } | nil      scenes and specs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Care.Config)
local Site = require(ReplicatedStorage.Systems.Care.Site)

local Care =
	{ Name = "Care", Dependencies = { "Folk", "Land", "Mount" }, OptionalDependencies = { "Hills", "Hud" } }

local SIGN = { breakfast = "care/stack", bath = "care/wash", thorn = "care/sore" }
local ICON = { breakfast = "bowl", bath = "bubble", thorn = "paw" }

local ctx: any
local signs: { [string]: any } = {}
local views: { [string]: any } = {}

local function see(land: string): any
	return ctx.Store:Get("global.Care." .. land) or nil
end

function Care:View(land: string): any
	return views[land]
end

local function unsign(land: string)
	local sign = signs[land]
	if sign then
		for _, thing in sign.things do
			thing:Destroy()
		end
		if sign.pin then
			sign.pin()
		end
		signs[land] = nil
	end
end

-- A cloud with a picture in it, three small ones that lead up to it, over its head.
local function sign(land: string, now: any, site: any, me: Vector3, time: number)
	local far = math.sqrt((me.X - site.x) ^ 2 + (me.Z - site.z) ^ 2)
	local on = now.stage == "asks" and far < Config.SIGN and far > 95
	local have = signs[land]
	if have and (not on or have.key ~= now.key .. now.kind) then
		unsign(land)
		have = nil
	end
	if not on or not have and not ctx.World.Kit:Expect({ "care/bubble", "care/puff", SIGN[now.kind] }) then
		return
	end
	if not have then
		local Folk, Hud = ctx:Get("Folk"), ctx:Get("Hud")
		have = { key = now.key .. now.kind, things = {}, born = time }
		for _, name in { "care/bubble", SIGN[now.kind], "care/puff", "care/puff" } do
			table.insert(have.things, Folk:Thing(name, workspace, {}))
		end
		have.pin = Hud
			and Hud:Mark(
				"care_" .. land,
				{ icon = ICON[now.kind], x = site.x, z = site.z, up = 40, when = "today", order = 3 }
			)
		signs[land] = have
	end
	local head = site.form.head
	local x, z = Site.world(site, head[1], head[3])
	local root = Vector3.new(x, site.row.y or 0, z)
	local eyes = workspace.CurrentCamera.CFrame.Position
	local face = CFrame.lookAt(root, Vector3.new(eyes.X, root.Y, eyes.Z)) * CFrame.Angles(0, math.pi, 0)
	local pop = math.min((time - have.born) * 2.5, 1)
	local bob = 2.5 * math.sin(time * 1.4)
	local top = head[2] + 118
	local rows = {
		{ 34, top + 30 + bob, 0, 1.35 },
		{ 34, top + 14 + bob, 8, 1.5 },
		{ 8, top - 4 + bob * 0.6, 0, 1.3 },
		{ -4, top - 15, 0, 0.8 },
	}
	if now.kind ~= "breakfast" then
		rows[2][2] += 15
	end
	for n, thing in have.things do
		local row = rows[n]
		thing:At(
			face
				* CFrame.new(row[1], row[2], row[3])
				* CFrame.Angles(0, if n == 2 then 0.35 * math.sin(time) else 0, 0),
			row[4] * pop
		)
	end
end

local function drop(land: string)
	local view = views[land]
	if view then
		views[land] = nil
		if view.kind.Destroy then
			view.kind:Destroy()
		end
		view.s:Destroy()
	end
end

local function view(land: string, now: any, site: any, me: Vector3, dt: number)
	local far = math.sqrt((me.X - site.x) ^ 2 + (me.Z - site.z) ^ 2)
	local have = views[land]
	if have and (have.key ~= now.key .. now.kind or have.gone > Config.LEFT) then
		drop(land)
		have = nil
	end
	if not have then
		if far > Config.NEAR then
			return
		end
		local name = string.upper(string.sub(now.kind, 1, 1)) .. string.sub(now.kind, 2)
		local s = (require :: any)(script.Scene).new(ctx, now, site)
		have = { key = now.key .. now.kind, gone = 0, s = s, kind = (require :: any)(script[name]).new(s) }
		views[land] = have
	end
	have.gone = if far > Config.FAR then have.gone + dt else 0
	if not have.built then
		if not ctx.World.Kit:Expect(have.s.names) then
			return
		end
		have.built = true
		have.kind:Build()
	end
	have.kind:Step(dt, ctx:Now(), now)
	have.s:Step(dt)
end

local clock = 0
local function step(dt: number)
	clock += dt
	local at = ctx:Get("Mount"):Place()
	if not at then
		return
	end
	for _, id in Lands.FIRST do
		local now = see(id)
		if now then
			local site = Site.of(now.key)
			sign(id, now, site, at.Position, clock)
			view(id, now, site, at.Position, dt)
		else
			unsign(id)
			drop(id)
		end
	end
end

function Care.Init(context)
	ctx = context
	ctx.Net:On("Fact", function(fact)
		local one = views[fact.land]
		if one and one.built then
			one.kind:Fact(fact)
		end
	end)
	ctx.Net:On("Thanks", function(thanks)
		ctx.Stage.Sound:Play("cheer")
		if thanks.stars > 0 then
			ctx.Stage.Fx:Confetti()
		end
	end)
end

function Care.Start()
	ctx.Store:WhenReady(function()
		Site.tops(ctx:Get("Land"), see, function()
			return ctx:Now()
		end)
		local Hills = ctx:Get("Hills")
		if Hills then
			Hills:Moods("care", function(key, now)
				for land, one in views do
					local mine = see(land)
					if mine and mine.key == key and one.built then
						return one.s:Answer(one.kind:Mood(mine.play, now), one.kind.sore)
					end
				end
				return nil
			end)
		end
		ctx:OnStep(step, { name = "Care" })
		ctx.Bin:Add(function()
			for _, id in Lands.FIRST do
				unsign(id)
				drop(id)
			end
		end)
	end)
end

return Care
