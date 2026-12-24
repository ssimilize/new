--[[
	World: the things the worlds are made of. Get it as ctx.World. How to write recipes and use all of this: README.md.

		World.Kit      the things that recipes make: :Put(name, cframe, options) :Get :Ready :Drop     Kit
		World.Life     makes them move a little: :Add(instance, { bob, sway, spin, ... })              Life
		World.Stack    the tower of worlds (LAYERS.md 7.5), of the old game only; nil in the open world
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Release = require(ReplicatedStorage.Content.Release)

local Kit = require(script.Kit)
local Life = require(script.Life)

local World = {}

function World.Attach(kernel: any)
	World.Kit = Kit.new(kernel)
	World.Life = Life.new(kernel, World.Kit)
	World.Stack = if Release.Set == "sky" then (require(script.Stack) :: any).new(kernel, World) else nil
end

return World
