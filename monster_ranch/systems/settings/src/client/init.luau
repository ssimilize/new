--[[
	Settings, client: what the save holds goes into ctx.Prefs once; from then on every change of Prefs is sent, whoever made it.
	And the round button More with its fan (Screens/More): in the old game only. The open world has its page in systems/hud
	(Hud.Settings, behind the gear on the map) and no round button; this system keeps the numbers for it.

	Reads     profile.Settings        Actions   Set
	Screens   More, Settings
	The fan: Config.FAN. A system of that list needs nothing but a client; OpenMore() opens it, else its first screen does;
	MoreNew() -> boolean, Live-aware, says that there is something to see.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Release = require(ReplicatedStorage.Content.Release)
local Config = require(ReplicatedStorage.Systems.Settings.Config)
local Rules = require(ReplicatedStorage.Systems.Settings.Rules)

local Settings = { Name = "Settings", Screens = { "Settings", "More" } }

local ctx: any
local sent: any = {} -- what the server knows
local turn = 0
local busy = false

-- ─── Sending ─────────────────────────────────────────────────────────────────────────

local function send()
	turn += 1
	local mine = turn
	local wait = Config.WAIT
	while true do
		task.wait(wait)
		if mine ~= turn then
			return -- somebody still turns the knob
		end
		local changes = Rules.changes(
			sent,
			Live.Untrack(function()
				return Rules.read(ctx.Prefs)
			end)
		)
		if not changes then
			return
		end
		if not busy then
			busy = true
			local ok = ctx.Net:Request("Set", changes)
			busy = false
			if ok then
				for key, value in changes do
					sent[key] = value
				end
			end
		end
		wait = if mine ~= turn then 0 else Config.AGAIN
	end
end

-- ─── The fan ─────────────────────────────────────────────────────────────────────────

-- The rows of Config.FAN that can be opened now.
function Settings:Fan(): { any }
	local list = {}
	for _, row in Config.FAN do
		local module = if row.system == "Settings" then Settings else ctx:Get(row.system)
		if module and (module.OpenMore or module.Screens and module.Screens[1]) then
			table.insert(list, {
				id = row.system,
				icon = row.icon,
				text = row.text,
				new = module.MoreNew and function()
					return module:MoreNew()
				end,
				open = function()
					if module.OpenMore then
						ctx.Router:Close()
						module:OpenMore()
					else
						ctx.Router:Open(row.system .. "." .. module.Screens[1])
					end
				end,
			})
		end
	end
	return list
end

local function button()
	return ctx.UI.Make("Frame", {
		Name = "MorePlace", -- with air above it, for the name under the button over it
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(48, 62),
		Children = ctx.UI.Round({
			Icon = "list",
			Name = "More",
			Text = "More",
			Position = UDim2.fromOffset(0, 14),
			New = function()
				for _, row in Settings:Fan() do
					if row.new and row.new() then
						return true
					end
				end
				return false
			end,
			Do = function()
				ctx.Router:Open("More")
			end,
		}),
	})
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Settings.Init(context)
	ctx = context
	-- Two wishes any system may read (Prefs.X and Prefs.X()); each asks for them where it holds or waits:
	--   Taps     true: a first tap begins what others hold, a second one ends it
	--   Gentle   true: where she plays alone, windows of time are wider
	ctx.Prefs.Taps = ctx.Prefs.Taps or Live.Value(false)
	ctx.Prefs.Gentle = ctx.Prefs.Gentle or Live.Value(false)
end

function Settings.Start()
	if Release.Set ~= "wild" then
		ctx.Bin:Add(ctx.UI.Hud:Add({
			id = "settings_more",
			slot = "left",
			order = 4,
			modes = { "ranch" },
			build = button,
		}))
	end
	ctx.Store:WhenReady(function()
		local save = ctx.Store:Get("profile.Settings") or {}
		Live.Batch(function()
			Rules.apply(ctx.Prefs, save)
			return nil
		end)
		sent = Live.Untrack(function()
			return Rules.read(ctx.Prefs)
		end)
		local first = true
		ctx.Bin:Add(Live.Effect(function()
			Rules.read(ctx.Prefs) -- listens to all of them
			if first then
				first = false
				return
			end
			task.spawn(send)
		end))
	end)
end

return Settings
