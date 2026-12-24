-- A hero by herself in a client, for the specs of core/client/Hero.
return function(t)
	local lib = {}
	function lib.client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(1)
		return c, c:require(c.core.Hero), t.Shared("Hero", "Looks")
	end
	-- She is made at once: in slices of 4 ms it takes a hundred frames and more, and the change of clothes in the
	-- background has specs of its own. Say now = false for slices.
	function lib.make(c, Hero, options): any
		local hero
		options.now = options.now ~= false
		c.world:Run(function()
			hero = Hero.New(options)
			hero:Place(c.globals.CFrame.new(0, 0, 0))
		end)
		for _ = 1, 400 do
			if hero and hero:Ready() then
				break
			end
			c:Advance(0.1)
		end
		assert(hero and hero:Ready(), "the hero is not there after forty seconds")
		return hero
	end
	function lib.run(c, hero, seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			c:Advance(1 / 30, 1 / 30)
			c.world:Run(function()
				hero:Step(1 / 30)
			end)
		end
	end
	function lib.things(c): number
		return #c.world.game:GetService("Workspace"):GetDescendants()
	end
	return lib
end
