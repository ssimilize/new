--!native
--[[
	Streak: lines of light behind what shines on her head when she is fast: the lamps of a visor, the corners of a mask, two
	antennas. Thin and long, and gone as soon as she is slow.

		live = Streak({ spot = "streak", colour = "glow", tip = "accent", width = 0.12, life = 0.45, from = 16 })
]]

return function(o: any): any
	local live = { budget = { particles = 0 } }

	function live.start(kit: any): any
		local c = kit.colours
		local colour = c[o.colour or "glow"] or 0xFFFFFF
		local s: any = { list = {} }
		for i, spot in kit:Spots(o.spot) do
			local point = kit:Point()
			s.list[i] = {
				spot = spot,
				point = point,
				trail = kit:Trail(point, {
					width = o.width or 0.12,
					life = o.life or 0.45,
					colour = kit.mix(colour, 0xFFFFFF, 0.35),
					tip = c[o.tip or "accent"] or colour,
				}),
			}
			s.list[i].trail.Enabled = false
		end
		return s
	end

	function live.step(s: any, _: number)
		local kit = s.kit
		local speed, fall, lift = kit:Feel()
		local pace = math.max(speed, math.abs(fall))
		local on = pace > (o.from or 16) or lift > 0.5
		-- Never longer than she is tall: in a dive it would be a beam across the sky.
		local life = math.floor(math.min(o.life or 0.45, (o.long or 4.5) / math.max(pace, 1)) * 50) / 50
		for _, one in s.list do
			kit:Put(one.point, kit:Frame(one.spot))
			if one.trail.Enabled ~= on then
				one.trail.Enabled = on
			end
			if on and s.life ~= life then
				one.trail.Lifetime = math.max(life, 0.04)
			end
		end
		s.life = life
	end

	return live
end
