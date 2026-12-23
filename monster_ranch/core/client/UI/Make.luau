--[[
	Make: builds instances that belong to the Live scope around them.

		Make("Frame", {
			Size = UDim2.fromOffset(80, 20),
			BackgroundColor3 = colour,                 a Live value or a function: the property follows it
			On = { Activated = fn },                   events
			Changed = { AbsoluteSize = fn },           property changes; also called once now
			Ref = function(instance) end,              called when it is complete
			Children = { a, b, false, { c }, function() return open() and Card() or nil end },
		})

	A function among the children is a part that is built again whenever what it reads changes.
	Everything ends with the scope: Make.mount(parent, build) -> destroy starts one.
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local WHITE = Color3.new(1, 1, 1)

local DEFAULTS: { [string]: { [string]: any } } = {
	Frame = { BorderSizePixel = 0, BackgroundColor3 = WHITE },
	CanvasGroup = { BorderSizePixel = 0, BackgroundColor3 = WHITE },
	ScrollingFrame = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		Selectable = false,
	},
	TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, Text = "", AutoLocalize = false },
	TextButton = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		AutoLocalize = false,
	},
	ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	ViewportFrame = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	ScreenGui = { ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, AutoLocalize = false },
}

local SPECIAL = { Children = true, On = true, Changed = true, Ref = true, Parent = true }

local function owned(instance: Instance)
	if Live.IsOwned() then
		Live.Cleanup(function()
			instance:Destroy()
		end)
	end
end

local function follow(instance: any, key: string, value: any)
	Live.Effect(function()
		local now = value()
		if now ~= nil then
			instance[key] = now
		end
	end)
end

local adopt
function adopt(parent: Instance, child: any)
	if child == nil or child == false then
		return
	elseif type(child) == "function" then
		Live.Effect(function()
			adopt(parent, child())
		end)
	elseif typeof(child) == "Instance" then
		child.Parent = parent
	elseif type(child) == "table" then
		for index = 1, table.maxn(child) do -- there may be holes: `condition and part or nil`
			adopt(parent, child[index])
		end
	else
		error("UI.Make: a child must be an instance, a list or a function, got " .. typeof(child), 3)
	end
end

local function make(class: string, props: { [any]: any }?): any
	local instance: any = Instance.new(class)
	owned(instance)
	for key, value in DEFAULTS[class] or {} do
		instance[key] = value
	end
	if props then
		for key, value in props do
			if SPECIAL[key] then
				continue
			elseif type(value) == "function" or Live.IsLive(value) then
				follow(instance, key, value)
			else
				instance[key] = value
			end
		end
		adopt(instance, props.Children)
		for event, fn in props.On or {} do
			instance[event]:Connect(fn)
		end
		for property, fn in props.Changed or {} do
			instance:GetPropertyChangedSignal(property):Connect(fn)
			fn()
		end
		if props.Parent then
			instance.Parent = props.Parent
		end
		if props.Ref then
			props.Ref(instance)
		end
	end
	return instance
end

-- Runs build in a scope of its own and shows what it returns in `parent`. It ends when what comes back is called,
-- or with the scope around it, if there is one.
local function mount(parent: Instance?, build: () -> any): () -> ()
	local _, destroy = Live.Scope(function()
		local result = build()
		if parent then
			adopt(parent, result)
		end
		return result
	end)
	return destroy
end

return setmetatable({ mount = mount, adopt = adopt }, {
	__call = function(_, class: string, props: any)
		return make(class, props)
	end,
}) :: any
