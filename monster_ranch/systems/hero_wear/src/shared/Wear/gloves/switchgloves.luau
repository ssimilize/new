--!native
-- Switch Gloves: slate gloves over her own round fingers, so she can still wave, point and hold things. On the back of each hand a cream plate with
-- a golden and a mint button and one tiny lever that has always been up. A cream ring at the wrist. Measures: design/hero/anime/pilotzero.md.
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Stud = require(Build.Stud)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)
local V = Vector3.new

local rad, max = math.rad, math.max

return {
	id = "switchgloves",
	slot = "gloves",
	name = "Switch Gloves",
	set = "pilotzero",
	tier = 2,
	channels = { "main", "accent", "metal", "glow" },
	make = function(w, look)
		local Loft, Field = w.Loft, w.Field
		local far = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)
		-- ── The ring at the wrist, and the slate shaft that ends in the sleeve ──
		local ROWS = {
			{ -1.25, 0.168 },
			{ -1.215, 0.236, 0.242 },
			{ -1.185, 0.248, 0.255 },
			{ -1.115, 0.25, 0.257 },
			{ -1.085, 0.19 },
		}
		if far then
			ROWS = { ROWS[1], ROWS[3], ROWS[4], ROWS[5] }
		end
		local cuff = Loft.make(ROWS, {
			sides = if far then 7 else 12,
			bottom = false,
			top = false,
			crisp = 60,
			colour = function(row)
				return if not far and row == 1 then p.slate else p.cream
			end,
		})
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			finish = "satin",
			line = 0.032,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(-1.185 - y, -x - 0.12)
				end),
			},
		})
		if not far then
			-- ── The plate on the back of the hand, turned as the hand hangs ──
			local AT = CFrame.Angles(0, rad(34), 0)
				* CFrame.new(0.163, -1.34, 0.0)
				* CFrame.Angles(0, 0, rad(-90 + 7))
			local plate = Loft.make({
				{ -0.05, 0.095, 0.115, 0.115, 0, 0, 3.6 },
				{ 0.022, 0.095, 0.115, 0.115, 0, 0, 3.6 },
				{ 0.042, 0.075, 0.095, 0.095, 0, 0, 3.6 },
			}, { sides = 12, bottom = false, crisp = 60, colour = p.cream })
			w:Put(Puff.at(plate, AT), {
				name = "plate",
				on = "arm",
				bind = "limb",
				finish = "satin",
				line = 0.026,
				thin = false,
				tones = { tint = tint, shine = 0 },
			})
			local function button(x: number, z: number, colour: number, finish: string)
				w:Put(
					Stud.make(
						w,
						{ { at = AT * V(x, 0.04, z), out = AT.YVector, r = 0.034, high = 0.026 } },
						{ colour = colour, sides = 6 }
					),
					{
						name = "button",
						on = "arm",
						bind = "limb",
						finish = finish,
						line = 0.018,
						thin = false,
						tones = false,
					}
				)
			end
			button(-0.032, -0.048, p.gold, "gold")
			button(-0.032, 0.048, p.mint, "glow")
			-- The lever: a thin rod with a dark foot, a gold knob on it.
			local lever = w.Shape.new()
			lever:Add(
				Loft.make(
					{ { 0.035, 0.03 }, { 0.05, 0.022 }, { 0.052, 0.011 }, { 0.1, 0.011 } },
					{ sides = 6, bottom = false, colour = p.slate }
				),
				CFrame.new(0.04, 0, 0) * CFrame.Angles(rad(16), 0, 0)
			)
			lever:Add(
				w.Shape.ball(0.024, 1):Paint(p.gold),
				CFrame.new(0.04, 0, 0) * CFrame.Angles(rad(16), 0, 0) * CFrame.new(0, 0.115, 0)
			)
			lever:Touch()
			w:Put(Puff.at(lever, AT), {
				name = "lever",
				on = "arm",
				bind = "limb",
				line = 0.016,
				thin = false,
				tones = false,
			})
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, -0.98, 0 }, { 0, -1.12, 0 }, 0.27, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
		look.body = look.body or {}
		look.body.glove, look.body.tip = p.slate, p.slate
	end,
}
