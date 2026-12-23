--[[
	World: the things the worlds are made of. Get it as ctx.World. How to write recipes and use all of this: README.md.

		World.Kit      the things that recipes make: :Put(name, cframe, options) :Get :Ready :Drop     Kit
		World.Life     makes them move a little: :Add(instance, { bob, sway, spin, ... })              Life
		World.Stack    the tower of worlds (LAYERS.md 7.5), when Stack.luau is there: Stack.new(kernel, World)
]]

local Kit = require(script.Kit)
local Life = require(script.Life)

local World = {}

function World.Attach(kernel: any)
	World.Kit = Kit.new(kernel)
	World.Life = Life.new(kernel, World.Kit)
	local stack = script:FindFirstChild("Stack")
	if stack then
		World.Stack = (require :: any)(stack).new(kernel, World)
	end
end

return World
