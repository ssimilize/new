--[[
	Cloth: the screens of this system are written once and sewn in two ways. In the open world every control is made of the kit of
	systems/hud; in the old game it is the control of core/client/UI it always was.

		local UI = Cloth(ctx)       what the screens use instead of ctx.UI: the same names, the same options
		UI.Kit                      the cloth kit, or nil in the old game: a screen asks it where a place looks different

	What means what follows the kit: main = the one that is chosen or wanted, everything else is soft; words over the world are a
	woven label; what one does not have yet is chalk.
]]

local Players = game:GetService("Players")
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)
local Core = Players.LocalPlayer.PlayerScripts:WaitForChild("Core") :: any
local Env = require(Core.UI.Env) :: any
local Make = require(Core.UI.Make) :: any
local now = Env.read -- what a value, a Live value or a function gives

local CENTRE = Vector2.new(0.5, 0.5)
local MIDDLE = UDim2.fromScale(0.5, 0.5)

-- What it lies on, in the words of the kit.
local ON = { paper = "page", card = "page", dark = "tag", sky = "page", main = "main", soft = "soft" }
local TONE = { main = "main", good = "main", dark = "tag" }
local STYLE = { huge = "head", title = "head", head = "head", body = "body", small = "small" }
local WOVEN = { huge = 20, title = 15, head = 11 } -- capitals of a label, points

local PLACE = { "Name", "Position", "AnchorPoint", "LayoutOrder", "ZIndex", "Visible", "Rotation" }
local function place(props: any, own: any): any
	for _, key in PLACE do
		if own[key] == nil then
			own[key] = props[key]
		end
	end
	return own
end

local made: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any

local function sew(ctx: any, Kit: any): any
	local UI = setmetatable({ Kit = Kit }, { __index = ctx.UI }) :: any
	local function tone(kind: any, rest: string): () -> string
		return function()
			return TONE[now(kind)] or rest
		end
	end

	-- ─── Pressed ─────────────────────────────────────────────────────────────────────

	function UI.Round(props: any): any
		return Kit.Button(place(props, {
			Icon = props.Icon,
			Size = props.Size or 48,
			Tone = tone(props.Kind, "soft"),
			Off = props.Off,
			Wants = props.Wants,
			New = props.New,
			Do = props.Do,
		}))
	end

	function UI.Button(props: any): any
		local size = props.Size
		return Kit.Button(place(props, {
			Text = props.Text,
			Raw = props.Raw,
			Icon = props.Icon,
			Width = if size then size.X.Offset else props.Width or 160,
			Size = if props.Big == "large" then 56 elseif props.Big == "small" then 38 else 46,
			Tone = tone(props.Kind, "soft"),
			Off = props.Off,
			Wants = props.Wants,
			Do = props.Do,
		}))
	end

	function UI.Tabs(props: any): any
		local rows = {}
		for i, tab in props.Tabs do
			rows[i] = { id = tab.id, text = tab.text }
		end
		return Kit.Pick(place(props, { Value = props.Value, Width = props.Wide or 300, Rows = rows }))
	end

	-- ─── Surfaces ────────────────────────────────────────────────────────────────────

	function UI.Card(props: any): any
		local pad = props.Pad or 8
		local function patch(own: any): any
			own.Size = props.Size
			own.Round = 12
			own.Seed = props.Seed or 2
			own.Tone = function()
				local kind = now(props.Kind)
				return if kind == "main" then "main" elseif kind == "dark" then "tag" else "page"
			end
			own.Children = if pad == 0
				then props.Children
				else Make("Frame", {
					Name = "Inner",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(pad, pad),
					Size = UDim2.new(1, -pad * 2, 1, -pad * 2),
					Children = props.Children,
				})
			return Kit.Patch(own)
		end
		if not props.Do then
			return patch(place(props, {}))
		end
		return Kit.Pressable(props, function(on)
			local art = patch({ Name = "Art", AnchorPoint = CENTRE, Position = MIDDLE })
			return Make(
				"TextButton",
				place(props, {
					BackgroundTransparency = 1,
					Text = "",
					Size = props.Size,
					SelectionImageObject = Env.ClothRing,
					On = on,
					Children = { art },
				})
			),
				art
		end)
	end

	function UI.Sticker(props: any): (any, any)
		local art = Kit.Patch({
			Name = "Art",
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Size = props.Size,
			Round = 14,
			Seed = 4,
			Tone = if props.Kind == "dark" then "tag" else "page",
			Children = props.Children,
		})
		local scale = Make("UIScale", { Parent = art })
		local root =
			Make("Frame", place(props, { BackgroundTransparency = 1, Size = props.Size, Children = { art } }))
		return root,
			{
				swell = function(size: number, turn: number?)
					scale.Scale = math.max(0.01, size)
					art.Rotation = turn or 0
				end,
			}
	end

	-- ─── Words and signs ─────────────────────────────────────────────────────────────

	function UI.Text(props: any): any
		local woven = props.On == "sky" and WOVEN[props.Style]
		if woven then
			local side = if props.Align == "left" then 0 elseif props.Align == "right" then 1 else 0.5
			return Make(
				"Frame",
				place(props, {
					BackgroundTransparency = 1,
					Size = props.Size,
					Children = Kit.Label({
						Name = "Words",
						Text = props.Text,
						Raw = props.Raw,
						Tall = woven,
						AnchorPoint = Vector2.new(side, 0.5),
						Position = UDim2.fromScale(side, 0.5),
					}),
				})
			)
		end
		return Kit.Text(place(props, {
			Text = props.Text,
			Raw = props.Raw,
			Style = STYLE[props.Style or "body"],
			On = ON[props.On or "paper"] or "page",
			Align = props.Align,
			Wrap = props.Wrap,
			Size = props.Size,
			Transparency = if props.Muted then 0.22 else nil,
		}))
	end

	function UI.Icon(name: any, props: any?): any
		local p = props or {}
		if p.Colour then -- a sign of an effect, in the colour the effect has on her
			return ctx.UI.Icon(name, p)
		end
		return Kit.Icon(
			name,
			place(p, { Size = p.Size, On = ON[p.On or "paper"] or "page", Chalk = p.Shadow })
		)
	end

	-- A seam that is being sewn, and beside or over it the words. Wide = points, when the bar is as wide as what is around it.
	function UI.Bar(props: any): any
		local size = props.Size
		local wide = if size.X.Scale == 0 then size.X.Offset else props.Wide or 150
		local over = props.Text ~= nil and size.Y.Offset >= 24
		local words = if props.Text and not over then 46 else 0
		return Make(
			"Frame",
			place(props, {
				BackgroundTransparency = 1,
				Size = size,
				Children = {
					-- (Untrack: Motion.follow reads its own value while it is made, and a list with a seam in it would be built
					-- again with every step of the thread; a finger on a card in that moment touched nothing.)
					Live.Untrack(function()
						return Kit.Thread({
							Value = props.Value,
							Width = wide - words,
							Needle = wide > 90,
							AnchorPoint = Vector2.new(0, 1),
							Position = UDim2.fromScale(0, 1),
						})
					end),
					props.Text and Kit.Text({
						Text = props.Text,
						Raw = props.Raw,
						Style = "small",
						Align = if over then "left" else "right",
						AnchorPoint = Vector2.new(if over then 0 else 1, 0),
						Position = UDim2.new(if over then 0 else 1, 0, 0, if over then -5 else 0),
						Size = if over then UDim2.fromOffset(wide, 21) else UDim2.new(0, words, 1, 0),
						Wrap = false,
					}) or nil,
				},
			})
		)
	end

	function UI.Toast(one: any)
		ctx:Get("Hud"):Toast({ Text = one.Text, Icon = one.Icon })
	end

	return UI
end

return function(ctx: any): any
	local hud = ctx:Get("Hud")
	if not hud then
		return ctx.UI
	end
	made[hud] = made[hud] or sew(ctx, hud.Kit)
	return made[hud]
end
