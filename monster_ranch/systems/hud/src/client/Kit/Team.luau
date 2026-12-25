--[[
	Team: the three who are with you, as pennants on a thread across the upper left corner. The first is the one you ride.
	Under each hang the lights it has in it now, so one sees where they went. A pin in it: this one stands
	somewhere by itself (away); it keeps its colours, for grey looks as if it had been sent off. A tap sets it down or fetches it. Letter(n): the key that does the same for the n-th, shown on it.

		Kit.Team{ Rows = fn -> { { id, line, size, away } } (Live), Do = fn(id), Hold = fn(id), Letter = fn(n) -> string? (Live) } -> gui
]]

local Team = {}

local WIDE = { 58, 46, 46 }

function Team.build(Kit: any, tools: any, props: any): any
	local Live, Make, Big = tools.Live, tools.Make, tools.Big
	local children: any = {}
	local x = 8
	local rows = Live.Map(function()
		return props.Rows() or {}
	end)
	for index = 1, 3 do
		local wide = WIDE[index]
		local high = wide * 1.2
		local function row(): any
			return rows()[index]
		end
		local left = x
		x += wide + 7
		table.insert(children, function()
			if not row() then
				return nil
			end
			return Live.Untrack(function()
				return Kit.Pressable({
					New = props.New,
					Hold = props.Hold and function()
						local one = Live.Untrack(row)
						if one then
							props.Hold(one.id)
						end
					end,
					Do = function()
						local one = Live.Untrack(row)
						if one and props.Do then
							props.Do(one.id)
						end
					end,
				}, function(on)
					local art = Make("Frame", {
						Name = "Art",
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(wide, high),
						Children = {
							Kit.Pennant({
								Width = wide,
								Height = high,
								Tone = "page",
								ZIndex = 1,
							}),
							Kit.Outline({
								Line = function()
									local one = row()
									return one and one.line
								end,
								Form = function()
									local one = row()
									return one and one.size + 1 or 1
								end,
								State = function()
									local one = row()
									return if one and one.away then "can" else "now"
								end,
								Size = math.floor(wide * 0.74),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.44),
								ZIndex = 2,
							}),
							function()
								local one = row()
								if not one or not one.away then
									return nil
								end
								return Kit.Pin({
									Name = "Set",
									Size = 24,
									Position = UDim2.fromScale(0.86, 0.66),
									ZIndex = 4,
								})
							end,
						},
					})
					local root = Make("TextButton", {
						Name = "Friend" .. index,
						Position = UDim2.fromOffset(left, 5),
						Size = UDim2.fromOffset(wide, math.max(44, high)),
						SelectionImageObject = tools.Env.ClothRing,
						On = on,
						ZIndex = 3,
						Children = {
							art,
							function()
								local letter = props.Letter and props.Letter(index)
								return letter
										and Kit.Label({
											Name = "Key",
											Text = letter,
											Raw = true,
											Tall = 8,
											AnchorPoint = Vector2.new(0.5, 0.5),
											Position = UDim2.new(0, 6, 1, if index == 1 then -8 else 4), -- never on a face
											ZIndex = 6,
										})
									or nil
							end,
							function() -- its lights
								local one = row()
								local lights = one and Big.cost(one.size) or 0
								local beads = {}
								for n = 1, lights do
									local across = (n - (lights + 1) / 2) * math.min(9, (wide + 4) / lights)
									beads[n] = Kit.Bead({
										Size = 8,
										Free = false,
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.new(0.5, across, 1, 1 - math.abs(across) * 0.22),
										ZIndex = 5,
									})
								end
								return beads
							end,
						},
					})
					return root, art
				end)
			end)
		end)
	end
	table.insert(children, function()
		if #rows() == 0 then
			return nil
		end
		return Kit.Line({
			Name = "String",
			From = Vector2.new(-30, 3),
			To = Vector2.new(
				8 + 65 * math.min(1, #rows()) + 53 * math.max(0, math.min(3, #rows()) - 1) + 8,
				5
			),
			Bend = -4,
			Sewn = true,
			ZIndex = 4,
		})
	end)
	return Make("Frame", {
		Name = "Team",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(x, 84),
		Children = children,
	})
end

return Team
