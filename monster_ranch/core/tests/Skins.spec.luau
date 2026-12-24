-- The pictures on the things of the kit: smooth ones everywhere, relief only near the camera, and nothing left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C, V = t.Roblox.CFrame.new, t.Roblox.Vector3.new
	t.Loader.mount("core/tests/fixtures")
	local serverKit = require("./lib/ServerKit")

	-- With the server's kit: the client gets its things as they are in the game. One game for all cases, for the server
	-- bakes for half a minute; every case takes its things away again.
	local c, Kit
	local function client()
		if c then
			for instance in table.clone(Kit._put) do
				Kit:Drop(instance)
			end
			c.kernel.Prefs.Quality(3)
			return c, Kit
		end
		local h = t.TestKernel.new({ systems = { "things" } })
		c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		serverKit(c, h)
		c:Boot()
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		Kit = c.kernel.Core.World.Kit
		return c, Kit
	end
	-- The server of a spec bakes the things of every system, those of the old worlds, too, which no built place ships.
	local function problems(): { string }
		local out = {}
		for _, text in c:Problems() do
			if not string.find(text, "tag:Kit at 15%d%.%d MB is over its 150.0 MB") then
				table.insert(out, text)
			end
		end
		return out
	end
	local function look(c, from, at)
		c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.lookAt(from, at)
	end
	local function parts(thing): { any }
		local out = if thing:IsA("MeshPart") then { thing } else {}
		for _, one in thing:GetDescendants() do
			if one:IsA("MeshPart") then
				table.insert(out, one)
			end
		end
		return out
	end
	local function skins(thing): number
		local n = 0
		for _, part in parts(thing) do
			n += if part:FindFirstChild("Skin") then 1 else 0
		end
		return n
	end
	local function pictured(thing): boolean
		local all = false
		for _, part in parts(thing) do
			if part:GetAttribute("Tile") then
				all = part.TextureContent.SourceType ~= t.Roblox.Enum.ContentSourceType.None
				if not all then
					return false
				end
			end
		end
		return all
	end

	describe("Skins", function()
		it("lie on what is near, come off when it is far, and are not there on a weak device", function()
			client()
			look(c, V(0, 12, 14), V(0, 12, 0))
			local rock = Kit:Put("clay/fx_rock", C(0, 10, 0))
			local far = Kit:Put("clay/fx_rock", C(0, 10, -900))
			c:Advance(8, 1 / 30)
			expect(skins(rock)).toBe(1)
			expect(skins(far)).toBe(0)
			expect(pictured(rock) and pictured(far)).toBe(true)
			expect(Kit:Bare()).toBe(0)
			look(c, V(0, 12, 400), V(0, 12, 0))
			c:Advance(1, 1 / 30)
			expect(skins(rock)).toBe(0)
			look(c, V(0, 12, 14), V(0, 12, 0))
			c:Advance(1, 1 / 30)
			expect(skins(rock)).toBe(1)
			c.kernel.Prefs.Quality(1)
			c:Advance(1, 1 / 30)
			expect(skins(rock)).toBe(0)
			expect(pictured(rock)).toBe(true)
			expect(problems()).toEqual({})
		end)

		it("leave the colour to a thing that is tinted, and give it back clean", function()
			client()
			look(c, V(0, 12, 400), V(0, 12, 0))
			local first = Kit:Put("clay/fx_rock", C(0, 10, 0))
			c:Advance(8, 1 / 30)
			expect(pictured(first)).toBe(true)
			local rock = Kit:Put("clay/fx_rock", C(9, 10, 0), { colour = t.Roblox.Color3.new(0.5, 1, 1) })
			expect(pictured(rock)).toBe(false) -- the engine would ignore the tint under a picture
			Kit:Drop(rock)
			local next = Kit:Put("clay/fx_rock", C(0, 10, 0))
			expect(next == rock).toBe(true)
			expect(pictured(next)).toBe(true)
		end)

		it("are at most three at a time; the one nobody needs makes room", function()
			client()
			look(c, V(0, 12, 14), V(0, 12, 0))
			local crafts = { "clay", "plush", "foil", "moon" }
			local made = {}
			for i, craft in crafts do
				made[i] = Kit:Put(craft .. "/fx_rock", C(i * 6 - 15, 10, 0))
			end
			c:Advance(14, 1 / 30)
			local dressed = 0
			for _, one in made do
				dressed += math.min(1, skins(one))
			end
			local _, live = Kit._skins:Megabytes()
			expect(live).toBe(3)
			expect(dressed).toBe(3)
			for _, one in made do
				if skins(one) > 0 then
					Kit:Drop(one)
					break
				end
			end
			c:Advance(12, 1 / 30)
			dressed = 0
			for _, one in made do
				dressed += if one.Parent and skins(one) > 0 then 1 else 0
			end
			expect(dressed).toBe(3)
			expect(problems()).toEqual({})
		end)

		it("are all on at once for a picture", function()
			client()
			look(c, V(0, 12, 14), V(0, 12, 0))
			local rock = Kit:Put("clay/fx_rock", C(0, 10, 0))
			look(c, V(0, 12, 900), V(0, 12, 0))
			c:Advance(8, 1 / 30)
			expect(skins(rock)).toBe(0)
			look(c, V(0, 12, 14), V(0, 12, 0))
			c.world:Run(function()
				Kit:Coat()
			end)
			expect(skins(rock)).toBe(1)
			expect(pictured(rock)).toBe(true)
			Kit:Destroy()
			expect(skins(rock)).toBe(0)
		end)
	end)
end
