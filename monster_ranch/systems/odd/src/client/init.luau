--[[
	Odd, client: what there is to see of the five ways. Each has its own module here with the same name as on the server; nothing is decided here.

	Hears     Told (goes to the module of its way), Found      Store   session.Odd, global.Odd
	A module: new(shelf) -> { Step(dt), Told(news)?, Destroy() }
	Its shelf: { ctx, Mount(), Land(), Hud(), Thing(name, options?, parent?), Guest(row) -> guest, Sound(name, at, how?) }
]]

local Guest = require(script.Guest)

local MODULES: { [string]: ModuleScript } = {
	onYourBack = script.Back,
	extraPlayer = script.Copy,
	shadow = script.Shadow,
	photo = script.Photo,
	extraLamp = script.Lamp,
}

local Odd = { Name = "Odd", Dependencies = { "Mount", "Land", "Folk" } }

local ctx: any
local shelf: any
local ways: { [string]: any } = {}

local function step(real: number)
	local dt = math.min(0.1, real)
	for _, way in ways do
		way:Step(dt)
	end
end

function Odd.Init(context)
	ctx = context
	table.clear(ways)
	shelf = {
		ctx = ctx,
		Mount = function(): any
			return ctx:Get("Mount")
		end,
		Land = function(): any
			return ctx:Get("Land")
		end,
		Hud = function(): any
			return ctx:Get("Hud")
		end,
		Thing = function(name: string, options: any?, parent: Instance?): any
			return ctx:Get("Folk"):Thing(name, parent or workspace, options)
		end,
		Guest = function(row: any): any
			return Guest.new(ctx, row)
		end,
		Sound = function(name: string, at: Vector3, how: any?)
			local options = how or {}
			options.at = at
			ctx.Stage.Sound:Play(name, options)
		end,
	}
	ctx.Net:On("Told", function(news)
		local way = ways[news.way]
		if way and way.Told then
			way:Told(news)
		end
	end)
	ctx.Net:On("Found", function(news)
		local critter = ctx:Get("Mount"):Body()
		if critter then
			local at = critter.place.Position + Vector3.new(0, critter.height, 0)
			ctx.Stage.Fx:Burst("hearts", at, { size = 1.6 })
			ctx.Stage.Sound:Play(if news.egg then "unwrap" else "duet", { at = at })
		end
	end)
	ctx.Bin:Add(function()
		for _, way in ways do
			way:Destroy()
		end
		table.clear(ways)
	end)
end

function Odd.Start()
	ctx.Store:WhenReady(function()
		for name, module in MODULES do
			ways[name] = (require :: any)(module).new(shelf)
		end
		ctx:OnStep(step, { name = "Odd" })
	end)
end

return Odd
