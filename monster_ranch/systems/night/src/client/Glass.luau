--[[
	Glass: what of a night stands on the glass. As little as there can be: a bead for each light in my hand, a seam that is sewn from wave to
	wave, and what the machine wants, in the four silhouettes of the ladder. All else is in the world.

	  Glass.sign(ctx, live) -> gui        live = { hand, wave, of, asks, waits }: Live values; waits = seconds until the first wave | 0
	  Glass.stop(ctx, fn) -> gui          enough for tonight: only on the owner's glass
	  Glass.dawn(ctx, got)                got = event Dawn
]]

local Glass = {}

function Glass.sign(ctx: any, live: any): any
	local Kit = ctx:Get("Hud").Kit
	local wants = {}
	for index = 1, 4 do
		wants[index] = Kit.Outline({
			Name = "Want" .. index,
			LayoutOrder = index,
			Line = function()
				return live.line() or "cometkit"
			end,
			Form = 1,
			-- As large on the glass as it is among the four of the ladder.
			Size = function()
				local asks = live.asks()
				return ({ 18, 26, 36, 48 })[(asks and asks[index] or 0) + 1]
			end,
			State = "now",
			Visible = function()
				local asks = live.asks()
				return asks ~= false and asks[index] ~= nil
			end,
		})
	end
	return ctx.UI.Column({
		Name = "Night",
		Gap = 4,
		Children = {
			Kit.Label({
				Name = "Wave",
				Icon = "moon",
				Text = function()
					local waits = live.waits()
					if waits > 0 then
						return { "Put your light where you want it! %d", waits }
					end
					return { "%d of %d", live.wave(), live.of() }
				end,
			}),
			Kit.Thread({
				Width = 120,
				Value = function()
					return live.wave() / math.max(live.of(), 1)
				end,
			}),
			Kit.Label({
				Name = "Hand",
				Icon = "sparkle",
				Visible = function()
					return live.hand() > 0
				end,
				Text = function()
					return tostring(live.hand())
				end,
			}),
			ctx.UI.Row({ Name = "Wants", Gap = 2, Children = wants }),
		},
	})
end

function Glass.stop(ctx: any, fn: () -> ()): any
	return ctx:Get("Hud").Kit.Button({ Name = "Stop", Icon = "home", Size = 46, Do = fn })
end

function Glass.dawn(ctx: any, got: any)
	local UI = ctx.UI
	if got.won then
		UI.Toast({ Text = { "Night %d is won.", got.night }, Icon = "moon" })
	else
		UI.Toast({ Text = "The Baron has it all. In the morning it rolls home again.", Icon = "moon" })
	end
	if got.home then
		UI.Toast({ Text = { "The home of %s is safe.", got.home }, Icon = "friends" })
	end
	if got.stars > 0 then
		UI.Toast({ Text = { "%d stars", got.stars }, Icon = "star" })
	end
	if got.stuffs > 0 then
		UI.Toast({ Text = "They left something in the hedge.", Icon = "gift" })
	end
end

return Glass
