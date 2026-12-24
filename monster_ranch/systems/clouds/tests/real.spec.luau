-- The three laws of clouds in the real land, with the real big, mount and friends: nothing here is a stand-in.
return function(t)
	local it, expect = t.it, t.expect
	local Laws, Config = t.Shared("Clouds", "Laws"), t.Shared("Clouds", "Config")

	local h, p, Big, Mount, Land, Clouds
	local dry: any
	local function game()
		if not h then
			h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "clouds" } })
			p = h:Join()
			Big, Mount = h:System("Big"), h:System("Mount")
			Land, Clouds = h:System("Land"), h:System("Clouds")
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do -- seven lights: one too few for a hill
				Big:Grant(p, land)
			end
			for x = 200, 600, 20 do -- somewhere dry
				if Land:Water(x, 200) < Land:Floor(x, 200) - 1 then
					dry = { x = x, y = Land:Floor(x, 200), z = 200 }
					break
				end
			end
			Mount:Put(p, dry.x, dry.y, dry.z, "test")
			h:Advance(1)
		end
	end
	local function rain(coat: string)
		game()
		h:Advance(Config.RAIN + Config.REST + 5) -- the last one is over and forgotten
		expect((Clouds:Rain("toon", coat, { p }))).toBe(true)
		h:Advance(12) -- its front has passed
	end
	local function used(coat: string): boolean
		return h:Section(p, "Clouds").used[coat] == true
	end
	-- The deepest water of the land, of those a kitten is wet in.
	local function lake(): (number, number)
		local best, bx, bz = 0, nil, nil
		for x = -640, 640, 40 do
			for z = -640, 640, 40 do
				local deep = Land:Water(x, z) - Land:Floor(x, z)
				if deep > best then
					best, bx, bz = deep, x, z
				end
			end
		end
		expect(best > Laws.WET).toBe(true)
		return bx, bz
	end

	it("comet: two lights more as long as it lasts, and it is told when they are of use", function()
		game()
		expect(Big:SetSize(p, Mount:Lead(p), 0)).toBe(true)
		local before = Big:Free(p)
		expect((Big:SetSize(p, Mount:Lead(p), 3))).toBe(false)
		rain("comet")
		h:Advance(1.1)
		expect(Big:Free(p)).toBe(before + Config.COMET)
		expect(used("comet")).toBe(false)
		expect(Big:SetSize(p, Mount:Lead(p), 3)).toBe(true)
		expect(used("comet")).toBe(true)
		Big:SetSize(p, Mount:Lead(p), 0)
		h:Advance(Config.RAIN + 2)
		expect(Big:Free(p)).toBe(before)
	end)

	it("rainbow: in the lake she is made of something else, and stays so when she comes out", function()
		rain("rainbow")
		local x, z = lake()
		local own = Mount:Stuff(p)
		Mount:Put(p, x, Land:Floor(x, z), z, "test")
		h:Advance(1.1)
		local wet = Mount:Stuff(p)
		expect(wet ~= own).toBe(true)
		h:Advance(3)
		expect(Mount:Stuff(p)).toBe(wet)
		expect(used("rainbow")).toBe(true)
		Mount:Put(p, dry.x, dry.y, dry.z, "test")
		h:Advance(20)
		expect(Mount:Stuff(p)).toBe(wet)
	end)

	it("prism: the hill she was stands there for ten seconds and carries her", function()
		rain("prism")
		for _, land in { "foil", "painted", "film" } do
			Big:Grant(p, land)
		end
		expect(Big:SetSize(p, Mount:Lead(p), 3)).toBe(true)
		expect(#Clouds:Glass(dry.x, dry.z, 30)).toBe(1) -- the kitten she was
		h:Advance(11)
		expect(#Clouds:Glass(dry.x, dry.z, 30)).toBe(0)
		expect(Big:SetSize(p, Mount:Lead(p), 0)).toBe(true)
		local glass = Clouds:Glass(dry.x, dry.z, 30)
		expect(#glass).toBe(1)
		expect(glass[1].size).toBe(3)
		expect(used("prism")).toBe(false)
		Mount:Put(p, dry.x, glass[1].y + Laws.back(3), dry.z, "test")
		h:Advance(1.1)
		expect(used("prism")).toBe(true)
		h:Advance(10)
		expect(#Clouds:Glass(dry.x, dry.z, 30)).toBe(0)
	end)
end
