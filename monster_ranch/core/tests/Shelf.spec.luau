-- Shelves: what is not sent at joining comes when it is asked for, to its old place, after all it requires; and whoever waits for
-- something that never comes does not wait for ever (packages/Shelf, core/server/Shelves, scripts/lib/shelves).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Loader = t.Loader
	local RobloxMock = require("../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 60

	-- One machine that is server and phone at once: three hats, one sewn with Felt, which needs Thread; and a painter in her own scripts.
	local function build(index: any?)
		local now = 100
		local world = RobloxMock.newWorld({
			clock = function()
				return now
			end,
		})
		local env = world:Globals()
		env.os = {
			clock = function()
				return now
			end,
		}
		local warned, read = {}, {}
		env.warn = function(text)
			table.insert(warned, text)
		end
		env.require = function(module)
			if module.Name == "Broken" then
				error("it is broken", 0)
			end
			table.insert(read, module.Name)
			return module.Name
		end
		local function run(path: string): any
			local again = table.clone(env)
			return Loader.chunk(t.Root .. "/" .. path, again)()
		end
		local function folder(name: string, parent: any): any
			local one = env.Instance.new("Folder")
			one.Name = name
			one.Parent = parent
			return one
		end
		local function module(name: string, parent: any): any
			local one = env.Instance.new("ModuleScript")
			one.Name = name
			one.Parent = parent
			return one
		end
		local shared = env.game:GetService("ReplicatedStorage")
		local wear = folder("Wear", folder("Hero", folder("Systems", shared)))
		local build_ = folder("Build", shared.Systems.Hero)
		for _, name in { "crown", "cap", "Broken" } do
			module(name, wear)
		end
		module("Felt", build_)
		module("Thread", build_)
		module("Small", module("Pack", wear)) -- a module with something in it
		local player = RobloxMock.newInstance(world, "Player")
		RobloxMock.rawSet(player, "Parent", env.game:GetService("Players"))
		world.localPlayer = player
		RobloxMock.rawSet(env.game:GetService("Players"), "LocalPlayer", player)
		local gui = RobloxMock.newInstance(world, "PlayerGui")
		RobloxMock.rawSet(gui, "Name", "PlayerGui")
		RobloxMock.rawSet(gui, "Parent", player)
		local scripts = RobloxMock.newInstance(world, "PlayerScripts")
		RobloxMock.rawSet(scripts, "Name", "PlayerScripts")
		RobloxMock.rawSet(scripts, "Parent", player)
		local sky = folder("Sky", folder("Core", scripts))
		module("deep", sky)

		local it_ = {
			world = world,
			wear = wear,
			build = build_,
			sky = sky,
			player = player,
			gui = gui,
			warned = warned,
			read = read,
		}
		local Shelves = run("core/server/Shelves.luau")
		function it_.add(name: string)
			module(name, wear)
		end
		function it_.open()
			it_.server = Shelves.new(index or {
				["Systems.Hero.Wear.crown"] = { needs = { "Systems.Hero.Build.Felt" } },
				["Systems.Hero.Wear.Pack"] = { needs = {} },
				["Systems.Hero.Build.Felt"] = { needs = { "Systems.Hero.Build.Thread" } },
				["Systems.Hero.Build.Thread"] = { needs = {} },
				["~Core.Sky.deep"] = { needs = {} },
			}, { [""] = shared, ["~"] = scripts })
			return it_.server
		end
		it_.Shelf = run("packages/Shelf.luau")
		it_.asked = {}
		it_.lag = 0.1
		it_.Shelf.Ask = function(keys)
			table.insert(it_.asked, keys)
			if it_.lag and it_.server then
				world.task.delay(it_.lag, function()
					it_.server:Ask(player, keys)
				end)
			end
		end
		function it_.wait(seconds: number)
			for _ = 1, math.ceil(seconds / FRAME) do
				now += FRAME
				world:Frame(FRAME)
				if it_.server then
					it_.server:Step()
				end
			end
		end
		-- What Shelf.need answers a caller of its own, and when.
		function it_.ask(at: any, name: string): any
			local out = { done = false }
			local began = now
			world:Run(function()
				env.task.spawn(function()
					out.got = it_.Shelf.need(at, name)
					out.done, out.after = true, now - began
				end)
			end)
			return out
		end
		return it_
	end

	describe("A shelf", function()
		it("says loudly, and once, what this place does not have", function()
			local w = build()
			w.open()
			expect(w.Shelf.load(w.wear, "neversewn")).toBe(nil)
			expect(w.Shelf.load(w.wear, "neversewn")).toBe(nil)
			expect(#w.warned).toBe(1)
			expect(string.find(w.warned[1], "Systems.Hero.Wear.neversewn", 1, true) ~= nil).toBe(true)
		end)

		it("gives back what was taken, to its old place, after all it requires", function()
			local one = build()
			one.open()
			expect(one.wear:FindFirstChild("crown")).toBeNil()
			expect(one.wear:FindFirstChild("cap") ~= nil).toBe(true)
			expect(one.build:FindFirstChild("Felt")).toBeNil()
			expect(one.Shelf.has(one.wear, "crown")).toBe(true)
			expect(one.Shelf.names(one.wear)).toEqual({ "Broken", "Pack", "cap", "crown" })

			-- Never the hat without its felt, nor the felt without its thread, in any frame.
			local got = one.ask(one.wear, "crown")
			for _ = 1, 60 do
				one.wait(FRAME)
				if one.wear:FindFirstChild("crown") then
					expect(one.build:FindFirstChild("Felt") ~= nil).toBe(true)
				end
				if one.build:FindFirstChild("Felt") then
					expect(one.build:FindFirstChild("Thread") ~= nil).toBe(true)
				end
			end
			expect(got.done).toBe(true)
			expect(got.after < 0.3).toBe(true)
			expect(got.got == one.wear.crown).toBe(true)
			expect(one.wear.crown.Parent == one.wear).toBe(true)
			expect(#one.asked).toBe(1)
			expect(one.warned).toEqual({})
			-- The second time nobody waits, and nobody asks.
			local again = one.ask(one.wear, "crown")
			expect(again.done).toBe(true)
			expect(#one.asked).toBe(1)
		end)

		it("keeps what is in a module together, and finds the scripts of a player as well", function()
			local one = build()
			one.open()
			local pack, deep = one.ask(one.wear, "Pack"), one.ask(one.sky, "deep")
			one.wait(0.4)
			expect(pack.got:FindFirstChild("Small") ~= nil).toBe(true)
			expect(deep.got == one.sky.deep).toBe(true)
		end)

		it("waits for all of a thing when it comes in pieces", function()
			local one = build()
			one.open()
			one.lag = nil
			local pack = one.ask(one.wear, "Pack")
			one.wait(FRAME)
			one.server:Ask(one.player, one.asked[1])
			one.server:Step()
			local small = one.gui.Shelf["Systems.Hero.Wear.Pack"].Small
			small.Parent = nil
			one.wait(0.3)
			expect(pack.done).toBe(false)
			small.Parent = one.gui.Shelf["Systems.Hero.Wear.Pack"]
			one.wait(0.1)
			expect(pack.got == one.wear.Pack).toBe(true)
		end)

		it("sends a thing once, however many wait for it", function()
			local one = build()
			one.open()
			local a, b = one.ask(one.wear, "crown"), one.ask(one.wear, "crown")
			one.wait(0.5)
			expect(a.got ~= nil and a.got == b.got).toBe(true)
			expect(#one.asked).toBe(1)
			expect(#one.gui.Shelf:GetChildren()).toBe(0)
		end)

		it("asks for a whole crowd in a few questions, so that the server reads them all", function()
			local index, names = {}, {}
			local one
			for i = 1, 250 do
				table.insert(names, "hat" .. i)
				index["Systems.Hero.Wear.hat" .. i] = { needs = {} }
			end
			one = build(index)
			for _, name in names do
				one.add(name)
			end
			one.open()
			one.world:Run(function()
				for _, name in names do
					one.Shelf.soon(one.wear, { name })
				end
			end)
			one.wait(1.5)
			expect(#one.asked).toBe(3)
			expect(one.ask(one.wear, "hat250").got ~= nil).toBe(true)
			expect(one.ask(one.wear, "hat1").got ~= nil).toBe(true)
		end)

		it("answers at once where nothing was taken, or where there is none", function()
			local one = build()
			local crown = one.ask(one.wear, "crown")
			expect(crown.done and crown.got == one.wear.crown).toBe(true)
			local none = one.ask(one.wear, "nobody")
			expect(none.done).toBe(true)
			expect(none.got).toBeNil()
			expect(one.asked).toEqual({})
			-- The light tree of the server's specs, where a folder has no attributes.
			local content = Loader.game:GetService("ReplicatedStorage").Content
			expect(Loader.get("Packages.Shelf").has(content, "Release")).toBe(true)
			expect(Loader.get("Packages.Shelf").has(content, "Nothing")).toBe(false)
		end)

		it("asks again when the question or the server was late", function()
			local one = build()
			one.open()
			one.lag = nil -- the first question is lost
			local got = one.ask(one.wear, "crown")
			one.wait(3)
			expect(got.done).toBe(false)
			one.lag = 0.1
			one.wait(2)
			expect(got.got == one.wear.crown).toBe(true)
			expect(one.warned).toEqual({})
		end)

		it("gives up after a while, says so once, and lets nobody wait for it again soon", function()
			local one = build()
			one.open()
			one.lag = nil
			local got = one.ask(one.wear, "crown")
			one.wait(one.Shelf.SECONDS + 0.5)
			expect(got.done).toBe(true)
			expect(got.got).toBeNil()
			expect(#one.warned).toBe(1)
			for _ = 1, 100 do -- a loop that wants it in every frame
				local again = one.ask(one.wear, "crown")
				expect(again.done).toBe(true)
				one.wait(FRAME)
			end
			expect(#one.warned).toBe(1)
			expect(#one.asked < 7).toBe(true)
			-- It comes after all: then it is simply there.
			one.lag = 0.1
			one.wait(one.Shelf.AGAIN)
			one.ask(one.wear, "crown")
			one.wait(0.3)
			expect(one.ask(one.wear, "crown").got == one.wear.crown).toBe(true)
		end)

		it("only sends for it when the caller may not wait", function()
			local one = build()
			one.open()
			one.world:Run(function()
				one.Shelf.soon(one.wear, { "crown", "cap", "nobody" })
				one.Shelf.soon(one.wear, { "Pack" })
			end)
			one.wait(FRAME)
			expect(one.asked).toEqual({ { "Systems.Hero.Wear.crown", "Systems.Hero.Wear.Pack" } }) -- one question
			one.wait(0.3)
			one.Shelf.soon(one.wear, { "crown" }) -- it has come; this puts it in its place
			expect(one.wear:FindFirstChild("crown") ~= nil).toBe(true)
			expect(#one.asked).toBe(1)
		end)
	end)

	describe("The server's shelves", function()
		local function player(): any
			local made = build()
			return {
				Parent = true,
				gui = made.gui,
				FindFirstChildOfClass = function(_, class)
					return if class == "PlayerGui" then made.gui else nil
				end,
			}
		end

		it("gives each player her own, once, and forgets who has left", function()
			local one = build()
			local server = one.open()
			local a, b = player(), player()
			server:Ask(a, { "Systems.Hero.Wear.crown" })
			server:Step()
			expect(#a.gui.Shelf:GetChildren()).toBe(3)
			expect(b.gui:FindFirstChild("Shelf")).toBeNil()
			server:Ask(b, { "Systems.Hero.Wear.crown" })
			server:Ask(a, { "Systems.Hero.Wear.crown", "Systems.Hero.Build.Felt" })
			server:Step()
			expect(#a.gui.Shelf:GetChildren()).toBe(3)
			expect(#b.gui.Shelf:GetChildren()).toBe(3)
			server:Gone(a)
			b.Parent = nil
			server:Step()
			expect(next(server.players)).toBeNil()
		end)

		it("sends by itself what she meets soon, slowly, once, and never before what she asks for", function()
			local index = {
				["Systems.Hero.Wear.crown"] = { needs = {}, soon = true },
				["Systems.Hero.Wear.cap"] = { needs = { "Systems.Hero.Build.Felt" }, soon = true },
				["Systems.Hero.Build.Felt"] = { needs = {} },
				["Systems.Hero.Build.Thread"] = { needs = {} },
			}
			local one = build(index)
			local server = one.open()
			local a = player()
			server:Came(a)
			one.wait(4.5)
			expect(a.gui:FindFirstChild("Shelf")).toBeNil()
			one.wait(2)
			local names = {}
			for _, thing in a.gui.Shelf:GetChildren() do
				table.insert(names, thing.Name)
			end
			expect(names).toEqual({
				"Systems.Hero.Build.Felt",
				"Systems.Hero.Wear.cap",
				"Systems.Hero.Wear.crown",
			})
			local b = player()
			server:Ask(b, { "Systems.Hero.Wear.crown" }) -- before anything is said about her
			server:Came(b)
			one.wait(7)
			expect(#b.gui.Shelf:GetChildren()).toBe(3)
		end)

		it("finds a place for what comes by itself", function()
			local one = build({ ["Systems.Hero.Wear.crown"] = { needs = {}, soon = true } })
			one.open():Came(one.player)
			one.wait(6)
			expect(one.wear:FindFirstChild("crown")).toBeNil()
			one.Shelf.settle()
			expect(one.wear:FindFirstChild("crown") ~= nil).toBe(true)
			expect(one.asked).toEqual({})
		end)

		it("reads nonsense as nothing, and not more than some questions a second", function()
			local one = build()
			local server = one.open()
			local a = player()
			for _, keys in
				{ 5, "Systems.Hero.Wear.crown", {}, { {} }, { "nobody", "", "~", "Systems" }, { [3] = "x" } } :: { any }
			do
				server:Ask(a, keys)
			end
			server:Ask(a, nil)
			server:Step()
			expect(a.gui:FindFirstChild("Shelf")).toBeNil()
			for _ = 1, 40 do
				server:Ask(a, {})
			end
			server:Ask(a, { "Systems.Hero.Wear.crown" })
			server:Step()
			expect(a.gui:FindFirstChild("Shelf")).toBeNil()
			one.wait(1.1)
			server:Ask(a, { "Systems.Hero.Wear.crown" })
			server:Step()
			expect(#a.gui.Shelf:GetChildren()).toBe(3)
		end)

		it("reads what it uses itself before that goes, and one broken file is one less", function()
			local one = build({
				["Systems.Hero.Wear.crown"] = { needs = {}, read = true },
				["Systems.Hero.Wear.Broken"] = { needs = {}, read = true },
				["Systems.Hero.Wear.gone"] = { needs = {} },
			})
			local server = one.open()
			expect(one.read).toEqual({ "crown" })
			expect(#one.warned).toBe(1)
			expect(server.missing).toEqual({ "Systems.Hero.Wear.gone" })
			expect(server:Take("Systems.Hero.Wear.crown").Name).toBe("crown")
			expect(one.wear:FindFirstChild("crown")).toBeNil()
		end)
	end)

	describe("The list of a built place", function()
		it(
			"takes nothing that a module at the start requires, and knows all that a shelved one needs",
			function()
				local index, about = require("../../scripts/lib/shelves")(Loader)
				expect(about.count > 500).toBe(true)
				for unit in index do
					for _, need in index[unit].needs do
						expect(index[need] ~= nil).toBe(true)
					end
				end
				-- What a newcomer wears, the sky over her, and what those are made of, are there from the start or come together.
				for _, key in
					{
						"Systems.HeroHair.Wear.hair.straightcut",
						"Systems.HeroWear.Wear.top.matchshirt",
						"Systems.HeroWear.Build.Lay",
						"Systems.HeroFx.Build.Toon",
						"~Core.Stage.Sky.Painters.toon",
						"~Core.Stage.Sky.Painters.night",
					}
				do
					expect(about.files[key] ~= nil).toBe(true)
					if index[key] then
						error(key .. " is on a shelf")
					end
				end
				expect(index["~Core.Stage.Sky.Painters.academy"] ~= nil).toBe(true)
			end
		)

		it("finds each place of the first clothes by the files a new hero wears", function()
			local Rows = t.Shared("HeroStudio", "Rows")
			local index = require("../../scripts/lib/shelves")(Loader)
			for _, row in Rows.List do
				if row.first and index["Systems.HeroWear.Wear." .. string.gsub(row.path, "/", ".")] then
					local slot = string.match(row.path, "^%w+")
					if slot == "top" or slot == "bottom" or slot == "shoes" then
						error(row.path .. " is worn by a newcomer and lies on a shelf: core/server/ShelfList")
					end
				end
			end
		end)
	end)
end
