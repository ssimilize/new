--[[
	Make-up: a row has name, tier, set? and any of: lid(b, c, e) painted on the lid before the eye comes (e = the eye, see
	Features/Eye), skin(b, c, look) painted on the skin before the marks, lips = colour of the lips.
]]
local Brush = require(script.Parent.Parent.Brush)
local Shape = require(script.Parent.Parent.Parent.Shape)
local Shapes = require(script.Parent.Shapes)

type Any = any
local mix = Shape.Colour.mix
local smooth, oval = Brush.smooth, Brush.oval

-- The band over the lash: from the lid up by `high`, out past the corner by `out`.
local function band(e: Any, high: number, out: number, low: number?): { number }
	local upper = e.upper
	local many, path = #upper, {}
	local side = e.side
	for i = 1, many do
		path[i] = { upper[i][1], upper[i][2] - (low or 0) }
	end
	local last = upper[many]
	table.insert(path, { last[1] + out * side, last[2] + 0.06 + out * 0.5 })
	for i = many, 1, -1 do
		local t = (i - 1) / (many - 1)
		local p = upper[i]
		table.insert(path, {
			e.cu + (p[1] - e.cu) * (1.04 + 0.1 * t),
			p[2] + high * (0.32 + 0.8 * math.sin(math.pi * (0.16 + 0.72 * t))),
		})
	end
	return Shapes.wound(smooth(path, true, 5))
end

-- Colour over the lid that fades out above and past the corner.
local STEPS = 7
local function shadow(high: number, out: number, colours: { number }): any
	return function(b: Any, _: Any, e: Any)
		local v = e.upper[3][2]
		for i = STEPS, 1, -1 do
			local t = i / STEPS
			b:Fill(
				band(e, high * (0.34 + 0.76 * t), out * (0.3 + 0.7 * t), 0.03),
				{ colours = colours, from = v + high * 0.9, to = v },
				{ alpha = 0.2 + 0.34 * (1 - t) }
			)
		end
	end
end

local function wing(b: Any, e: Any, reach: number, lift: number, wide: number, colour: number)
	local many = #e.upper
	local a, z = e.upper[many - 1], e.upper[many]
	b:Fill(
		Shapes.wound(Shapes.curve({
			{
				{ a[1], a[2] + wide * 0.5 },
				{ (a[1] + z[1]) / 2 + 0.03 * e.side, (a[2] + z[2]) / 2 + wide * 0.6 },
				{ z[1] + reach * e.side, z[2] + lift },
			},
			{
				{ z[1] + reach * e.side, z[2] + lift },
				{ z[1] + 0.03 * e.side, z[2] - wide * 0.1 },
				{ a[1], a[2] - wide * 0.3 },
			},
			{ { a[1], a[2] - wide * 0.3 }, { a[1], a[2] + wide * 0.5 } },
		}, 6)),
		colour
	)
end

-- Along the upper lid, a line that stands over the lash.
local function liner(b: Any, e: Any, up: number, wide: number, colour: number)
	local points, widths = {}, {}
	local many = #e.upper
	for i = 1, many do
		local p = e.upper[i]
		local t = (i - 1) / (many - 1)
		points[i] = { e.cu + (p[1] - e.cu) * 1.05, p[2] + up }
		widths[i] = wide * (0.3 + 0.7 * math.sin(math.pi * (0.1 + 0.6 * t)))
	end
	local last = e.upper[many]
	table.insert(points, { last[1] + 0.13 * e.side, last[2] + up + 0.075 })
	table.insert(widths, 0.004)
	b:Stroke(points, widths, colour)
end

return {
	rose = { name = "Rose Lids", tier = 1, lid = shadow(0.145, 0.11, { 0xFF9CB4, 0xF0668C, 0xD8446E }) },
	blush = {
		name = "Blush and Red Lips",
		tier = 1,
		lips = 0xE8324E,
		skin = function(b)
			for s = -1, 1, 2 do
				b:Glow(0.62 * s, -0.46, 0.3, 0.17, 0xFF4F6E, 0.75)
			end
		end,
	},
	sunkissed = {
		name = "Sunkissed",
		tier = 1,
		skin = function(b)
			b:Glow(0, -0.4, 0.62, 0.12, 0xFF6A55, 0.62)
			for s = -1, 1, 2 do
				b:Glow(0.52 * s, -0.45, 0.32, 0.15, 0xFF6A55, 0.6)
			end
			b:Fill(oval(-0.012, -0.345, 0.018, 0.012, 20), 0xFFFFFF, { alpha = 0.6 })
		end,
	},
	wings = {
		name = "Sharp Wings",
		tier = 1,
		lid = function(b, c, e)
			wing(b, e, 0.24, 0.17, 0.1, c.lash)
		end,
	},
	gold = {
		name = "Gold Liner",
		tier = 2,
		lid = function(b, c, e)
			liner(b, e, 0.058, 0.066, mix(0xB86E10, c.lash, 0.35))
			liner(b, e, 0.06, 0.044, 0xFFCF45)
		end,
	},
	smoky = {
		name = "Smoky",
		tier = 2,
		lid = function(b, c, e)
			b:Glow(e.cu + 0.02 * e.side, e.cv + 0.02, 0.42, 0.42, 0x2A1A30, 0.95)
			shadow(0.12, 0.1, { 0x6A4A6E, 0x3E2A48, 0x241830 })(b, c, e)
		end,
	},
	ice = {
		name = "Ice Shimmer",
		tier = 2,
		lid = function(b, c, e)
			shadow(0.155, 0.12, { 0xC6F2FF, 0x6CC6FF, 0x3A8DF0 })(b, c, e)
			local p, q = e.upper[3], e.upper[5]
			b:Fill(Shapes.glint(p[1], p[2] + 0.1, 0.05), 0xFFFFFF)
			b:Fill(Shapes.glint(q[1] + 0.05 * e.side, q[2] + 0.1, 0.066), 0xFFFFFF)
		end,
	},
	sunset = {
		name = "Sunset",
		tier = 2,
		lid = function(b, c, e)
			shadow(0.16, 0.14, { 0xFF5FA2, 0xFF7E5A, 0xFFC93C })(b, c, e)
		end,
	},
	royal = {
		name = "Royal Purple",
		tier = 3,
		lips = 0x8A3AD0,
		lid = shadow(0.16, 0.14, { 0xB07CFF, 0x7A3CE0, 0x4A1E9A }),
	},
	neon = {
		name = "Neon Lines",
		tier = 3,
		lid = function(b, _, e)
			liner(b, e, 0.125, 0.05, 0xFF4FC8)
			liner(b, e, 0.066, 0.05, 0x5CFF6E)
		end,
	},
	pearls = {
		name = "Pearls",
		tier = 3,
		lid = function(b, c, e)
			local many = #e.upper
			for i = 0, 5 do
				local t = 0.26 + i * 0.145
				local where = 1 + t * (many - 1)
				local k = math.min(math.floor(where), many - 1)
				local p, q = e.upper[k], e.upper[k + 1]
				local f = where - k
				local u = e.cu + (p[1] + (q[1] - p[1]) * f - e.cu) * 1.16
				local v = p[2] + (q[2] - p[2]) * f + 0.108 - 0.02 * i / 5
				local r = 0.037 - math.abs(i - 2) * 0.003
				b:Fill(oval(u, v, r + 0.01, r + 0.01), mix(0x8C7FB8, c.lash, 0.45))
				b:Fill(
					oval(u, v, r, r),
					{ colours = { 0xFFFFFF, 0xF6EEFF, 0xD9CCF2 }, from = v + r, to = v - r }
				)
				b:Fill(oval(u - r * 0.3, v + r * 0.34, r * 0.3, r * 0.24), 0xFFFFFF)
			end
		end,
	},
	frost = {
		name = "Frost Lashes",
		tier = 4,
		lid = function(b, c, e)
			local many = #e.upper
			for pass = 1, 2 do
				for i = 0, 6 do
					local t = 0.2 + i * 0.13
					local where = 1 + math.min(t, 1) * (many - 1)
					local k = math.min(math.floor(where), many - 1)
					local p, q = e.upper[k], e.upper[k + 1]
					local f = where - k
					local u, v = p[1] + (q[1] - p[1]) * f, p[2] + (q[2] - p[2]) * f
					local far = (0.12 + 0.02 * i) * (if i % 2 == 0 then 1 else 0.72)
					local a = math.rad(100 - i * 13)
					local s, w = math.sin(a), math.cos(a) * e.side
					local more = if pass == 1 then 0.02 else 0
					b:Fill(
						Shapes.wound({
							u - 0.036 - more,
							v,
							u + w * (far + more * 1.6),
							v + s * (far + more * 1.6),
							u + 0.036 + more,
							v,
						}),
						if pass == 1
							then mix(0x3E86D8, c.lash, 0.25)
							elseif i % 2 == 0 then 0xEAFBFF
							else 0xAEE6FF
					)
				end
			end
		end,
	},
}
