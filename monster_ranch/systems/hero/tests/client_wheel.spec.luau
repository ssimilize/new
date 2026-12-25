-- The eight feelings round her (src/client/Wheel): opened by a finger on her or a key, closed by a choice, a tap beside it, her first step, or by itself.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- The wheel alone: a hero on a monster eight studs high, a camera that looks at them, a glass that keeps what is put on it.
	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(
			h,
			h:Join(),
			{ noBoot = true, clients = { "hero" }, viewport = t.Roblox.Vector2.new(568, 320) }
		)
		local V3, CF = c.globals.Vector3, c.globals.CFrame
		local Wheel = c:require(c.systems.Hero.Wheel)
		local b: any = { c = c, felt = {}, V3 = V3, human = { MoveDirection = V3.zero } }
		local walker = {
			Hero = {
				Ready = function()
					return true
				end,
				Head = function()
					return CF.new(0, 11, 0)
				end,
				Feet = function()
					return CF.new(0, 7, 0)
				end,
				Tall = function()
					return 5
				end,
			},
		}
		local others: any = {
			Mount = {
				Body = function()
					return { place = CF.new(0, 0, 0), height = 8 }
				end,
				Busy = function()
					return b.busy
				end,
				Afoot = function()
					return b.afoot
				end,
				Foot = function(_, off)
					b.hops = b.hops or {}
					table.insert(b.hops, off)
					return true
				end,
				Lead = function()
					return "m_1_1"
				end,
			},
			Big = {
				Under = function()
					return b.thing
				end,
			},
			Hud = {
				Kit = {
					Button = function(props)
						b.buttons = b.buttons or {}
						b.buttons[props.Name] = props
						return c.globals.Instance.new("TextButton")
					end,
					Icon = function(name)
						local picture = c.globals.Instance.new("Frame")
						picture.Name = name
						return picture
					end,
					Stuff = function()
						local tone = { base = c.globals.Color3.new(1, 0, 0), text = c.globals.Color3.new() }
						return { main = tone, soft = tone }
					end,
				},
				Put = function(_, id, build, how)
					b.at, b.buttons, b.back = id, {}, how.Back
					build()
					return function()
						b.at = nil
					end
				end,
			},
		}
		b.others = others
		b.wheel = Wheel.new({
			Bin = {
				Add = function(_, one)
					return one
				end,
			},
			Get = function(_, name)
				return others[name]
			end,
			Player = {
				Character = {
					FindFirstChildOfClass = function()
						return b.human
					end,
				},
			},
			Router = {
				Current = function()
					return nil
				end,
			},
			UI = {
				Make = function(kind)
					return c.globals.Instance.new(kind)
				end,
			},
			Stage = { Sound = { Play = function() end } },
		}, {
			Of = function()
				return walker
			end,
			Feels = function()
				return b.now
			end,
			Feel = function(_, id)
				table.insert(b.felt, id)
			end,
			Beside = function()
				return b.near or {}
			end,
			Do = function(_, name, how)
				b.did = name .. " " .. how.id
			end,
		})
		c.globals.workspace.CurrentCamera.CFrame = CF.lookAt(V3.new(0, 10, 30), V3.new(0, 6, 0))
		return b
	end

	describe("Hero: the wheel of feelings", function()
		it("opens around her with all eight, gives the one that is touched, and closes", function()
			local b = bench()
			b.wheel:Toggle(true)
			expect(b.at).toBe("feel")
			local n = 0
			for _ in b.buttons do
				n += 1
			end
			expect(n).toBe(8)
			expect(b.buttons.Feel_more).toBe(nil) -- no studio, no strip of dances
			b.buttons.Feel_dance.Do()
			expect(b.felt).toEqual({ "dance" })
			expect(b.at).toBe(nil)
			-- Hud's way back (Backspace, B) closes it without a choice.
			b.wheel:Toggle(true)
			b.back()
			expect({ b.wheel.Open, b.at or "gone", #b.felt }).toEqual({ false, "gone", 1 })
			b.now = "dance"
			b.wheel:Toggle(true)
			expect(b.buttons.Feel_dance.Tone).toBe("main")
			expect(b.buttons.Feel_wave.Tone).toBe("soft")
			for _ = 1, 70 do
				b.wheel:Step(0.1)
			end
			expect(b.wheel.Open).toBe(false)
			-- With a studio there is a ninth at the end: her own dances and poses.
			local strips = 0
			b.others.HeroStudio = {
				Moves = {
					Toggle = function()
						strips += 1
					end,
				},
			}
			b.wheel:Toggle(true)
			b.buttons.Feel_more.Do()
			expect(strips).toBe(1)
			expect(b.wheel.Open).toBe(false)
			-- Nine thumbs side by side, none over another, all on a phone; and none on a face of the two.
			b.wheel:Toggle(true)
			for _ = 1, 30 do
				b.wheel:Step(1 / 30)
			end
			local places, camera = {}, b.c.globals.workspace.CurrentCamera
			local faces = {}
			for _, high in { 11, 7 } do
				local point = camera:WorldToViewportPoint(b.V3.new(0, high, 0))
				table.insert(faces, b.V3.new(point.X - 284, point.Y - 160, 0))
			end
			for _, props in b.buttons do
				local at = props.Position()
				expect(math.abs(at.Y.Offset) + props.Size / 2 <= 160).toBe(true)
				for _, face in faces do
					expect((face - b.V3.new(at.X.Offset, at.Y.Offset, 0)).Magnitude > props.Size / 2 + 20).toBe(
						true
					)
				end
				for _, other in places do
					expect((other - b.V3.new(at.X.Offset, at.Y.Offset, 0)).Magnitude >= props.Size).toBe(true)
				end
				table.insert(places, b.V3.new(at.X.Offset, at.Y.Offset, 0))
			end
		end)

		it("holds up the paw on key 6 and in a fight, and asks whom she does not want to see", function()
			local b = bench()
			local Key = b.c.globals.Enum.KeyCode
			b.c:Press(Key.Six)
			expect(b.felt).toEqual({ "help" })
			-- The others only while the wheel is there: 5 and 7 are no signs of their own.
			b.c:Press(Key.Seven)
			expect(#b.felt).toBe(1)
			b.wheel:Toggle(true)
			b.c:Press(Key.Seven)
			expect(b.felt).toEqual({ "help", "thank" })
			expect(b.wheel.Open).toBe(false)
			-- Nobody is near: the ear is a sign like the others.
			b.wheel:Toggle(true)
			b.buttons.Feel_hide.Do()
			expect(b.felt[3]).toBe("hide")
			-- Two are near: the wheel shows them, and only she knows whom she chose.
			b.near = { { UserId = 501 }, { UserId = 502 } }
			b.others.Hud.Hide = function(_, user)
				b.hidden = user
			end
			b.wheel:Toggle(true)
			b.buttons.Feel_hide.Do()
			expect(b.wheel.Open).toBe(true)
			expect(b.buttons.Hide_501 ~= nil and b.buttons.Hide_502 ~= nil and b.buttons.Feel_wave == nil).toBe(
				true
			)
			b.buttons.Hide_502.Do()
			expect({ b.hidden, b.did, #b.felt, b.wheel.Open }).toEqual({ 502, "feel hide", 3, false })
			-- The next time all eight are back.
			b.wheel:Toggle(true)
			expect(b.buttons.Feel_wave ~= nil).toBe(true)
			expect(b.c:Problems()).toEqual({})
		end)

		it("knows a tap on her from one on an animal, and leaves a fight alone", function()
			local b = bench()
			local camera = b.c.globals.workspace.CurrentCamera
			local inset = b.c.world.game:GetService("GuiService"):GetGuiInset()
			-- right: points beside that place
			local function tap(x, y, z, right)
				local at = camera:WorldToViewportPoint(b.V3.new(x, y, z))
				return b.wheel:_hits(b.V3.new(at.X - inset.X + (right or 0), at.Y - inset.Y, 0))
			end
			expect(tap(0, 10, 0)).toBe(true)
			expect(tap(1, 2, 0)).toBe(false) -- the monster under her
			expect(tap(12, 3, 0)).toBe(false)
			-- A mushroom in front of her is touched first, one behind her is not.
			b.thing = { key = "t_toon_1", at = b.V3.new(0, 9, 10) }
			expect(tap(0, 9, 0)).toBe(false)
			b.thing.at = b.V3.new(0, 9, -40)
			expect(tap(0, 9, 0)).toBe(true)
			-- Beside her, within a thumb: hers when nothing is there; the elephant's behind her when it is.
			expect(tap(0, 9, 0, 18)).toBe(false)
			b.thing = nil
			expect(tap(0, 9, 0, 18)).toBe(true)
			-- Her own: she sits on it, so it is she; on foot the kitten beside her is not.
			b.thing = { key = "m_1_1", at = b.V3.new(0, 4, 0) }
			expect(tap(0, 9, 0, 18)).toBe(true)
			b.afoot = true
			expect(tap(0, 9, 0, 18)).toBe(false)
			b.afoot, b.thing = nil, nil
			b.busy = "ring"
			b.wheel:Toggle(true)
			expect(b.wheel.Open).toBe(false)
			b.busy = nil
			b.wheel:Toggle(true)
			b.busy = "film"
			b.wheel:Step(0.1)
			expect(b.wheel.Open).toBe(false)
		end)

		it("goes with her first step, and does not come while she walks", function()
			local b = bench()
			b.wheel:Toggle(true)
			b.wheel:Step(0.1)
			expect(b.wheel.Open).toBe(true)
			b.human.MoveDirection = b.V3.new(0, 0, -1)
			b.wheel:Step(0.1)
			expect({ b.wheel.Open, b.at or "gone" }).toEqual({ false, "gone" })
			b.wheel:Toggle(true)
			expect(b.wheel.Open).toBe(false)
			b.human.MoveDirection = b.V3.zero
			b.wheel:Toggle(true)
			expect(b.wheel.Open).toBe(true)
			-- Somebody whose figure is not there yet may have it as well.
			b.human = nil
			b.wheel:Step(0.1)
			expect(b.wheel.Open).toBe(true)
		end)

		it("stands round the thumb that opened it, and the two step aside", function()
			local b = bench()
			local asides = {}
			b.others.Mount.Aside = function(_, share)
				table.insert(asides, share or "back")
			end
			b.wheel:Toggle(true, b.c.globals.Vector2.new(330, 150))
			for _ = 1, 30 do
				b.wheel:Step(1 / 30)
			end
			local wave, thank = b.buttons.Feel_wave.Position(), b.buttons.Feel_thank.Position()
			expect(math.abs(wave.X.Offset + thank.X.Offset) / 2 > 20).toBe(true) -- no longer around them
			local share = asides[#asides]
			-- They stand to the left of the whole ring, and still in the picture.
			local least = math.huge
			for _, props in b.buttons do
				least = math.min(least, props.Position().X.Offset - props.Size / 2)
			end
			expect(share * 160 < least).toBe(true)
			expect(share * 160 > -284 + 30).toBe(true)
			b.wheel:Toggle(false)
			expect(asides[#asides]).toBe("back")
			-- With a mouse nothing steps anywhere.
			local n = #asides
			b.wheel:Toggle(true)
			b.wheel:Step(0.1)
			b.wheel:Toggle(false)
			expect(#asides).toBe(n)
		end)
	end)
end
