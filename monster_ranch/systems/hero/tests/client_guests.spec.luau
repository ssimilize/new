-- Others come and go (src/client/init): whoever leaves takes everything along, and whoever changes clothes ten times a second is
-- dressed here every other second, in the last ones. A studio and walkers made of tables.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "hero" } })
		local b: any = { c = c, looks = {}, sewn = {}, gone = {}, made = 0, walkers = {}, did = {} }
		c:require(c.core.Hero).Walker = function(options)
			b.made += 1
			local walker = {
				Hero = {
					Own = options.own,
					_k = 1,
					_mover = {},
					As = function() end,
					Ready = function()
						return b.at ~= nil
					end,
					Feet = function()
						return b.at[options.character]
					end,
					Head = function()
						return b.at[options.character]
					end,
					Deeds = function() end,
				},
				Mind = {
					Notice = function(_, at)
						if options.own then
							b.looked = at
						end
					end,
					React = function(_, name)
						table.insert(b.did, { if options.own then "me" else "guest", name })
					end,
				},
				Doing = "stand",
				character = options.character,
			}
			b.walkers[options.character] = walker
			function walker:Pose(name)
				table.insert(b.did, { if options.own then "me" else "guest", name })
			end
			function walker:Look(wears)
				table.insert(b.sewn, wears.code)
			end
			function walker:Destroy()
				table.insert(b.gone, options.character)
			end
			function walker:Hang(piece, others)
				self.hangs, self.others = piece and piece.id, others and #others or 0
			end
			function walker:Riding()
				return b.rides == true
			end
			for _, name in
				{
					"Step",
					"Carry",
					"Carried",
					"Shows",
					"Hopping",
					"Rests",
					"Leaps",
					"Arrive",
					"Awaken",
				}
			do
				walker[name] = function() end
			end
			function walker:Due()
				return true
			end
			function walker:Glide()
				return "wings", false
			end
			function walker:Lend(on)
				self.lent = on
			end
			function walker:Away()
				return if b.at and not self.lent then 10 else nil
			end
			return walker
		end
		c.kernel._systems.HeroStudio = {
			state = "ready",
			module = {
				Look = function(_, user)
					return { code = b.looks[user or 0] or "first" }
				end,
			},
		}
		c:Advance(0.2)
		local Players = c.world.game:GetService("Players")
		function b.join(user: number): any
			local guest = RobloxMock.newInstance(c.world, "Player")
			RobloxMock.rawSet(guest, "Name", "Guest" .. user)
			RobloxMock.rawSet(guest, "UserId", user)
			RobloxMock.rawSet(guest, "Parent", Players)
			local character = c.Instance.new("Model")
			character.Parent = c.world.workspace
			RobloxMock.rawSet(guest, "Character", character)
			c.world:Run(function()
				RobloxMock.fire(Players, "PlayerAdded", guest)
			end)
			c:Advance(0.1)
			return guest
		end
		function b.leave(guest: any)
			c.world:Run(function()
				RobloxMock.fire(Players, "PlayerRemoving", guest)
			end)
			c:Advance(0.1)
		end
		function b.wears(user: number, code: string)
			b.looks[user] = code
			c.world:Run(function()
				c.kernel:_cue("HeroStudio.Changed"):Fire(user, { code = code })
			end)
		end
		return b
	end

	describe("Hero: others come and go", function()
		it("keeps nothing of whoever has left", function()
			local b = bench()
			expect(b.made).toBe(1) -- me
			local bin = b.c.kernel._systems.Hero.ctx.Bin
			local before = bin:Count()
			for user = 501, 506 do
				local guest = b.join(user)
				expect(b.c.kernel:Get("Hero"):Of(user) ~= nil).toBe(true)
				b.leave(guest)
				expect(b.c.kernel:Get("Hero"):Of(user)).toBe(nil)
			end
			expect(#b.gone).toBe(6)
			expect(bin:Count()).toBe(before)
			expect(b.c:Problems()).toEqual({})
		end)

		it(
			"greets whoever comes near, on foot and from the back of a monster, and not again at once",
			function()
				local b = bench()
				local CF = b.c.globals.CFrame
				local guest = b.join(501)
				local me, other = b.c.character, guest.Character
				-- Twenty studs before me: too far for two on foot.
				b.at = { [me] = CF.new(0, 0, 0), [other] = CF.new(0, 0, -20) }
				b.c:Advance(3)
				expect(b.did).toEqual({})
				-- On a horse one sees the other from there. Both wave, the other one a moment later.
				b.walkers[me].Doing = "horsesit"
				b.walkers[me].Riding = function()
					return true
				end
				b.walkers[me].Carried = function()
					return { ride = { size = 1, critter = {} } }
				end
				b.c:Advance(3)
				expect(b.did).toEqual({ { "me", "hello" }, { "guest", "hello" } })
				b.c:Advance(30)
				expect(#b.did).toBe(2)
				b.c:Advance(70)
				expect(#b.did).toBe(4)
				-- Behind her back, or busy: nothing.
				b.at[other] = CF.new(0, 0, 20)
				b.c:Advance(100)
				b.at[other] = CF.new(0, 0, -20)
				b.walkers[me].Shows = function()
					return true
				end
				b.c:Advance(100)
				expect(#b.did).toBe(4)
				expect(b.c:Problems()).toEqual({})
			end
		)

		it(
			"greets when the noses of two monsters touch, once, and nobody whom one does not want to see",
			function()
				local b = bench()
				local CF, V3 = b.c.globals.CFrame, b.c.globals.Vector3
				local guest = b.join(501)
				local me = b.c.localPlayer.UserId
				-- Behind her back: by themselves they would not greet.
				b.at = { [b.c.character] = CF.new(0, 0, 0), [guest.Character] = CF.new(0, 0, 9) }
				b.rides = true
				local function touch(other: any)
					b.c.world:Run(function()
						b.c.kernel:_cue("Mount.Nosed"):Fire(me, other, V3.new(0, 1, 4))
					end)
					b.c:Advance(3)
				end
				touch(501)
				expect(b.did).toEqual({ { "me", "hello" }, { "guest", "hello" } })
				-- A rider of the land greets by itself.
				b.did = {}
				touch("camp_toon")
				expect(b.did).toEqual({ { "me", "love" }, { "me", "hello" } })
				b.did = {}
				b.c.kernel._systems.Hud = {
					state = "ready",
					module = {
						Hidden = function(_, _, other)
							return other == guest
						end,
					},
				}
				touch(501)
				expect(b.did).toEqual({})
				b.c.kernel._systems.Hud = nil
				expect(b.c:Problems()).toEqual({})
			end
		)

		it(
			"wears the scarf of wins as long as the longest row, and has it round the neck of who is near",
			function()
				local b = bench()
				local CF = b.c.globals.CFrame
				local guest = b.join(501)
				local me, other = b.walkers[b.c.character], b.walkers[guest.Character]
				b.at = { [b.c.character] = CF.new(0, 0, 0), [guest.Character] = CF.new(0, 0, -4) }
				local rows = { ["u" .. b.c.localPlayer.UserId] = 1, u501 = 7 }
				local Rows = b.c:require(b.c.systems.Hero.Rows)
				local Players = b.c.world.game:GetService("Players")
				local walkers = { [Players.LocalPlayer] = me, [guest] = other }
				local ctx = {
					Player = Players.LocalPlayer,
					Store = {
						Get = function(_, path)
							return rows[string.match(path, "u%d+$")]
						end,
					},
				}
				local function look()
					b.c.world:Run(function()
						Rows.step(ctx, walkers)
					end)
					return { me.hangs or false, me.others, other.hangs or false, other.others }
				end
				-- Nobody wears it.
				me.Hero._look, other.Hero._look = { pieces = {} }, { pieces = {} }
				expect(look()).toEqual({ false, 0, false, 0 })
				-- One hand is the roll by itself.
				me.Hero._look, other.Hero._look =
					{ pieces = { "neck/onemore" } }, { pieces = { "neck/onemore" } }
				expect(look()).toEqual({ false, 0, "onemore", 0 })
				rows["u" .. b.c.localPlayer.UserId] = 24
				expect(look()).toEqual({ "onemore", 1, "onemore", 0 })
				expect(b.c:Problems()).toEqual({})
			end
		)

		it("is not in a picture in which Mount does not show their monster", function()
			local b = bench()
			local guest, hidden = b.join(501), false
			b.c.kernel._systems.Mount = {
				state = "ready",
				module = {
					Hidden = function(_, user)
						return hidden and user == 501
					end,
				},
			}
			b.c:Advance(0.2)
			expect(b.walkers[guest.Character].lent).toBe(false)
			hidden = true
			b.c:Advance(0.2)
			expect(b.walkers[guest.Character].lent).toBe(true)
			expect(b.walkers[b.c.character].lent).toBe(false)
			hidden = false
			b.c:Advance(0.2)
			expect(b.walkers[guest.Character].lent).toBe(false)
			expect(b.c:Problems()).toEqual({})
		end)

		it("answers what happens in the land: the dog, a cloud, a pile that laughs near by", function()
			local b = bench()
			local V3, CF = b.c.globals.Vector3, b.c.globals.CFrame
			b.at = { [b.c.character] = CF.new(0, 0, 0) }
			local function cue(name: string, ...)
				local list = { ... }
				b.did, b.looked = {}, nil
				b.c.world:Run(function()
					b.c.kernel:_cue(name):Fire(table.unpack(list))
				end)
				return b.did[1] and b.did[1][2]
			end
			expect(cue("Land.Cloud")).toBe("laugh")
			b.c.kernel._systems.Land = {
				state = "ready",
				module = {
					Hound = function()
						return CF.new(0, 40, 0)
					end,
				},
			}
			expect(cue("Land.Hound", "lies")).toBe("tired")
			expect(cue("Land.Hound", "wakes")).toBe("awe")
			if b.looked then -- (only where the land's files are)
				expect(b.looked().Y).toBe(90)
			end
			local yard = { plot = { Position = V3.new(40, 0, 0) } }
			b.c.kernel._systems.Home = {
				state = "ready",
				module = {
					Yard = function()
						return yard
					end,
				},
			}
			expect(cue("Chain.Laugh", { user = 501, seconds = 4 })).toBe("laugh")
			expect(b.looked.X).toBe(40)
			yard.plot.Position = V3.new(400, 0, 0)
			expect(cue("Chain.Laugh", { user = 501, seconds = 4 })).toBe(nil)
			expect(b.c:Problems()).toEqual({})
		end)

		it("sews for others every other second, the last ones they put on, and mine at once", function()
			local b = bench()
			local guest = b.join(501)
			b.c:Advance(3)
			for n = 1, 10 do
				b.wears(501, "look" .. n)
				b.c:Advance(0.1)
			end
			expect(b.sewn).toEqual({ "look1" })
			b.c:Advance(2.6)
			expect(b.sewn).toEqual({ "look1", "look10" })
			-- To and fro, and at the end it is what they wear already: nothing to sew.
			b.wears(501, "look1")
			b.wears(501, "look10")
			b.c:Advance(4)
			expect(b.sewn).toEqual({ "look1", "look10" })
			-- They leave with something still to sew.
			b.wears(501, "a")
			b.wears(501, "b")
			b.leave(guest)
			b.c:Advance(4)
			expect(b.sewn[#b.sewn]).toBe("a")
			b.sewn = {}
			for n = 1, 3 do
				b.wears(b.c.localPlayer.UserId, "mine" .. n)
			end
			expect(b.sewn).toEqual({ "mine1", "mine2", "mine3" })
			expect(b.c:Problems()).toEqual({})
		end)
	end)
end
