--[[
	Gift: something she can put on or use has come to her. It comes down on a patch of its own, with its picture, its name and one button; one after the
	other, and only when nothing else has the screen (a fight, a film, a page). Nobody has to answer: after a while it goes by itself.

		Gift.Show{ Art = fn(side) -> gui, Text, Raw?, Do, Icon?, Seconds?, Key? }      Art: the picture, side points square. Text: its name
		        Do: what the button does (put it on). Icon of the button, default "check". Key: the same thing twice is one
]]

local HIGH, ART = 78, 62
local STAYS, PAUSE = 7, 0.35 -- seconds
local CENTRE = Vector2.new(0.5, 0.5)

return function(env: any): any
	local Make, Motion, Kit, Env = env.Make, env.Motion, env.Kit, env.Env
	local Gift = {}
	local waiting: { any } = {}
	local now: any = nil

	local function show(one: any)
		now = one
		one.left = one.Seconds or STAYS
		env.free(function()
			one.destroy = Make.mount(env.layer(), function()
				local wide = 264
				one.frame = Kit.Patch({
					Name = "Gift",
					Tone = "page",
					Round = 14,
					Seed = 6,
					Size = UDim2.fromOffset(wide, HIGH),
					AnchorPoint = Vector2.new(0.5, 0),
					ZIndex = 11,
					Children = {
						Make("Frame", {
							Name = "Art",
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(9, (HIGH - ART) / 2),
							Size = UDim2.fromOffset(ART, ART),
							ZIndex = 2,
							Children = { one.Art and one.Art(ART) or nil },
						}),
						Kit.Text({
							Name = "Called",
							Text = one.Text,
							Raw = one.Raw,
							Align = "left",
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, ART + 18, 0.5, 0),
							Size = UDim2.fromOffset(wide - ART - 92, HIGH - 16),
							ZIndex = 2,
						}),
						Kit.Button({
							Name = "PutOn",
							Icon = one.Icon or "check",
							Tone = "main",
							Size = 54,
							Wants = true,
							AnchorPoint = CENTRE,
							Position = UDim2.new(1, -38, 0.5, 0),
							ZIndex = 3,
							Do = function()
								if not one.done then
									one.done = true
									one.left = 0.25
									Env.sound("unlock")
									one.Do()
								end
							end,
						}),
					},
				})
				one.spring = Motion.spring(0, 2.6, 0.55, function(p)
					one.frame.Position = UDim2.new(0.5, 0, 0, -HIGH - 20 + p * (HIGH + 32))
					one.frame.Rotation = (1 - p) * -7
				end)
				return one.frame
			end)
			one.spring:To(1)
		end)
	end

	function Gift.Show(one: any)
		for _, other in waiting do
			if one.Key ~= nil and other.Key == one.Key then
				return
			end
		end
		if not (now and one.Key ~= nil and now.Key == one.Key) then
			table.insert(waiting, one)
		end
	end

	function Gift.Open(): boolean
		return now ~= nil
	end

	-- 8 times a second. busy: something else has the screen
	function Gift.step(dt: number, busy: boolean)
		if now then
			now.left -= dt
			if (now.left <= 0 or busy) and not now.goes then
				now.goes = PAUSE
				if busy and not now.done then -- it had not its time: once more afterwards
					table.insert(waiting, 1, table.clone(now))
					local again = waiting[1]
					again.goes, again.destroy, again.frame, again.spring = nil, nil, nil, nil
				end
				now.spring:To(-0.1)
			elseif now.goes then
				now.goes -= dt
				if now.goes <= 0 then
					now.destroy()
					now = nil
				end
			end
		elseif not busy and waiting[1] then
			show(table.remove(waiting, 1))
		end
	end

	return Gift
end
