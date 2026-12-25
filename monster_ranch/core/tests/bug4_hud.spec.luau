-- Faults of the clients of hud, story, mount and big that somebody else has found by reading (previews/reports/bugs_client_hud.md,
-- 25 Dec). Each case says what should be true, so it is red until the fault is mended; the ones called "control" are green and show
-- that the case itself is sound. Seen red on 25 Dec: map, photo, thread, moving mark. Not run yet: lambs, window, passenger, openings.
local RobloxMock = require("../../scripts/runtime/RobloxMock")

return function(t)
	local describe, all, expect = t.describe, t.it, t.expect
	local ONLY: string? = nil -- a piece of a name: only these cases run (all of them take longer than 170 s)
	local function it(name: string, fn: () -> ())
		if not ONLY or string.find(name, ONLY, 1, true) then
			all(name, fn)
		end
	end
	local V2, V3, CF = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30
	local ALL = { "hud", "big", "land", "friends", "mount", "wild", "hold", "bag", "ring" }

	local function find(c, name: string)
		return c.playerGui:FindFirstChild(name, true)
	end

	-- Only the hud, as in systems/hud/tests.
	local function glass(viewport)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "hud" }, viewport = viewport })
		c:Advance(1)
		return c, c.kernel:Get("Hud")
	end

	-- The real systems, two friends side by side, and the glass of the first.
	local function two(lights: boolean?)
		local h = t.TestKernel.new({ systems = ALL })
		local a, b = h:Join(), h:Join()
		local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
		for _, p in { a, b } do
			for _, reason in if lights then { "friend", "toon", "jelly" } else { "friend" } do
				Big:Grant(p, reason)
			end
			Mount:Put(p, 300, Land:Height(300, 300), 300, "scene", 0)
		end
		h:Advance(1)
		return h, a, b, Mount
	end

	-- The Roblox body of another player, which the engine brings a moment after the first news of the server (as in bug2_mount).
	local function arrives(c, q, at)
		c.world:Run(function()
			local make = c.Instance.new
			local model, root = make("Model"), make("Part")
			root.Name, root.Size, root.Anchored = "HumanoidRootPart", V3.new(2, 2, 1), true
			root.CFrame = CF.new(at.x, at.y + 3, at.z)
			root.Parent = model
			make("Humanoid").Parent = model
			model.PrimaryPart = root
			model.Parent = c.world.workspace
			local other = RobloxMock.newInstance(c.world, "Player")
			RobloxMock.rawSet(other, "Name", "Friend")
			RobloxMock.rawSet(other, "UserId", q.UserId)
			RobloxMock.rawSet(other, "Character", model)
			RobloxMock.rawSet(other, "Parent", c.world.game:GetService("Players"))
		end)
	end

	describe("Hud, faults of the client", function()
		-- Row 1. She has asked a friend for a fight; he has 25 seconds to say yes, and meanwhile she opens something.
		for _, page in { "none", "Hud.Map", "Hud.Photo", "Friends.Album" } do
			it(
				if page == "none"
					then "control: a fight has its ladder"
					else "a fight that begins while " .. page .. " is open has its ladder",
				function()
					local h, a, b = two(true)
					local c = t.ClientHarness.new(h, a, { viewport = V2.new(568, 320) })
					c:Advance(2)
					if page ~= "none" then
						c.world:Run(function()
							c.kernel.Router:Open(page)
						end)
						c:Advance(1)
						expect(c.kernel.Router:IsOpen(page)).toBe(true)
					end
					local id, why = h:System("Ring"):Duel(b, a, 3)
					assert(id, why)
					c:Advance(3, FRAME)
					expect(c.kernel:Get("Ring"):Show() ~= nil).toBe(true)
					local ladder = c.kernel:Get("Hud"):Find("ladder")
					expect(ladder ~= nil and ladder.Visible).toBe(true)
				end
			)
		end

		-- Row 2. She sits behind a friend and takes a photo; he rides on.
		for _, open in { false, true } do
			it(
				if open
					then "the photo of who sits behind a friend goes along with him"
					else "control: the camera of who sits behind a friend goes along with him",
				function()
					local h, a, b, Mount = two()
					h:Call(b, "Big.Size", { key = Mount:Lead(b), size = 2 })
					h:Advance(1)
					h:Call(a, "Mount.Climb", { user = b.UserId })
					expect(Mount:Behind(a)).toBe(b)
					local c = t.ClientHarness.new(h, a)
					c:Advance(1)
					arrives(c, b, Mount:Where(b))
					c:Advance(1, FRAME)
					if open then
						c.world:Run(function()
							c.kernel.Router:Open("Hud.Photo")
						end)
					end
					c:Advance(1, FRAME)
					local at = Mount:Where(b)
					for n = 1, 10 do
						h:Call(b, "Mount.Walk", { x = at.x + n * 12, y = at.y, z = at.z, r = 0 })
						c:Advance(0.5, FRAME)
					end
					local gone = Mount:Where(b).x - at.x
					expect(gone > 100).toBe(true)
					local me = c.kernel:Get("Mount"):Place().Position
					expect(math.abs(me.X - Mount:Where(b).x) < 20).toBe(true)
					local eye = c.world.workspace.CurrentCamera.CFrame
					local off = me - eye.Position
					local ahead = off:Dot(eye.LookVector)
					expect((off - eye.LookVector * ahead).Magnitude < 40).toBe(true)
				end
			)
		end

		-- Row 3. A pin whose place is told by a function (chords: the twin egg and the cloud with ears).
		it("a mark that says where it is with a function lies there on the map too", function()
			local c, Hud = glass()
			local there = V3.new(1300, 0, 1300)
			for _, how in { "fixed", "moving" } do
				local stop
				c.world:Run(function()
					stop = Hud:Mark(
						"spec",
						if how == "fixed"
							then { icon = "twin", x = there.X, z = there.Z }
							else {
								icon = "twin",
								x = 0,
								z = 0,
								at = function()
									return there
								end,
							}
					)
					c.kernel.Router:Open("Hud.Map")
				end)
				c:Advance(1)
				local pin, map = find(c, "Pin1"), c.kernel.Router:Root("Hud.Map")
				local share = pin.Position.X.Offset / map.Size.X.Offset
				expect({ how, share > 0.7 }).toEqual({ how, true })
				c.world:Run(function()
					c.kernel.Router:Close()
					stop()
				end)
				c:Advance(1)
			end
		end)

		-- Row 4. On a PC: the map was open once in a large window, then the window is made small.
		for _, first in { false, true } do
			it(
				if first
					then "the buttons beside the map lie on the glass when the window has become smaller"
					else "control: the buttons beside the map lie on the glass of a small window",
				function()
					local small = V2.new(800, 600)
					local c = glass(if first then V2.new(1920, 1080) else small)
					local function look()
						c.world:Run(function()
							c.kernel.Router:Open("Hud.Map")
						end)
						c:Advance(1)
					end
					if first then
						look()
						c.world:Run(function()
							c.kernel.Router:Close()
						end)
						c:Advance(1)
						c.world.viewport = small
						c.world:Run(function()
							for _, gui in c.playerGui:GetDescendants() do
								if gui:IsA("GuiBase2d") then
									RobloxMock.rawSet(gui, "AbsoluteSize", nil) -- the engine says so by itself
								end
							end
						end)
						c:Advance(1)
					end
					look()
					for _, name in { "Book", "Photo", "Settings" } do
						local map = c.kernel.Router:Root("Hud.Map")
						local button = map:FindFirstChild(name)
						expect(button.AbsolutePosition.X + button.AbsoluteSize.X <= small.X).toBe(true)
					end
				end
			)
		end

		-- Not a fault as long as it is green: what stays behind after many openings.
		it("control: fifty openings of a screen leave nothing behind", function()
			local h, a = two()
			local c = t.ClientHarness.new(h, a)
			c:Advance(2)
			local function count(): number
				return #c.playerGui:GetDescendants()
			end
			local function round(name: string)
				c.world:Run(function()
					c.kernel.Router:Open(name)
				end)
				c:Advance(0.6)
				c.world:Run(function()
					c.kernel.Router:Close(name)
				end)
				c:Advance(0.8)
			end
			local grown = {}
			for _, name in { "Hud.Map", "Hud.Settings", "Hud.Photo", "Friends.Album", "Friends.Book" } do
				for _ = 1, 2 do
					round(name)
				end
				local before = count()
				for _ = 1, 48 do
					round(name)
				end
				if count() > before + 5 then
					table.insert(grown, `{name}: {before} to {count()}`)
				end
			end
			expect(grown).toEqual({})
		end)
	end)

	describe("Story, faults of the client", function()
		local Phone = require("../../systems/story/tests/Phone")
		local C = t.Shared("Story", "Config")
		local SLOW = 1 / 20

		-- Row 5. Three lambs on her back, a ride to another land, and back: the server still has them on her, her own screen not.
		for _, away in { false, true } do
			it(
				if away
					then "lambs: the pen takes them after a ride to another land"
					else "control: lambs: the pen takes them",
				function()
					local at, pen = C.FLUFF.PLACES.tail, C.FLUFF.PLACES.pen
					local phone = Phone.start(t, { x = at.x + 4, z = at.z + 2, friend = true, unfold = true })
					local c, Story = phone.c, phone.h:System("Story")
					phone:Be(0)
					c:Advance(1, SLOW)
					-- She stands there and takes what is offered, at most so many seconds (the fur opens every eight).
					local function takes(place, seconds: number): boolean
						phone:Go(place.x + 3, place.z + 2)
						for _ = 1, seconds do
							c:Advance(1, 1 / 10)
							local prompt = find(c, "Prompt")
							if prompt and prompt.Visible then
								c:Press("E")
								c:Advance(0.5, 1 / 10)
								return true
							end
						end
						return false
					end
					expect(takes(at, 12)).toBe(true)
					if away then
						phone:Go(0, 200)
						c:Advance(2, 1 / 10)
						takes(at, 12) -- they stand in the fur again: she takes them again
					end
					takes(pen, 4)
					expect(Story:Land(phone.p, "fluff").done.tail).toBe(true)
				end
			)
		end

		-- Row 6. The thread in her hand, a step over the border into Toon (her ranch may stand there), and back.
		for _, away in { false, true } do
			it(
				if away
					then "thread: the paw comes after a step over the border"
					else "control: thread: the paw comes",
				function()
					local P = C.PLUSH
					local phone =
						Phone.start(t, { friend = true, poured = true, x = P.END.x + 40, z = P.END.z + 40 })
					local c = phone.c
					local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Seam")
					phone:Be(1)
					c:Advance(1, SLOW)
					phone:Go(P.END.x, P.END.z)
					c:Advance(0.6, SLOW)
					phone:Tap()
					c:Advance(1.2, SLOW)
					expect(shelf:FindFirstChild("plush/seam_bump") ~= nil).toBe(true)
					if away then
						phone:Go(-600, 0)
						c:Advance(2, SLOW)
						phone:Go(P.END.x, P.END.z)
						c:Advance(2, SLOW)
						phone:Tap() -- if it lies there again, she takes it again
						c:Advance(1.2, SLOW)
					end
					phone:Go(P.TEARS[1].x, P.TEARS[1].z)
					c:Advance(1, SLOW)
					expect(shelf:FindFirstChild("plush/paw") ~= nil).toBe(true)
				end
			)
		end
	end)
end
