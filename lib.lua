--[[ 
	Premium Executor UI Library
	UI ONLY • Single File • Animated • Configs • Theme • Notifications
]]

-- =====================
-- SERVICES
-- =====================
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer

-- =====================
-- CONFIG
-- =====================
local TOGGLE_KEY = Enum.KeyCode.RightShift

-- =====================
-- STATE
-- =====================
local Flags = {}
local Configs = {}

-- =====================
-- THEME
-- =====================
local Theme = {
	Background = Color3.fromRGB(18,18,18),
	Secondary = Color3.fromRGB(28,28,28),
	Accent = Color3.fromRGB(0,170,255),
	Text = Color3.fromRGB(240,240,240)
}

-- =====================
-- HELPERS
-- =====================
local function tween(obj, props, t)
	TweenService:Create(
		obj,
		TweenInfo.new(t or 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		props
	):Play()
end

local function round(n,d)
	local p = 10^(d or 0)
	return math.floor(n*p+0.5)/p
end

-- =====================
-- GUI SETUP
-- =====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PremiumExecutorUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

-- Blur
local Blur = Instance.new("BlurEffect")
Blur.Size = 0
Blur.Parent = Lighting

-- =====================
-- PHONE BUTTON
-- =====================
local Phone = Instance.new("TextButton")
Phone.Size = UDim2.fromOffset(52,52)
Phone.Position = UDim2.fromScale(0.05,0.8)
Phone.Text = "📱"
Phone.TextSize = 24
Phone.BackgroundColor3 = Theme.Secondary
Phone.TextColor3 = Theme.Text
Phone.Parent = ScreenGui
Instance.new("UICorner",Phone).CornerRadius = UDim.new(1,0)

-- =====================
-- MAIN WINDOW
-- =====================
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(620,430)
Main.Position = UDim2.fromScale(0.5,0.6)
Main.AnchorPoint = Vector2.new(0.5,0.5)
Main.BackgroundColor3 = Theme.Background
Main.BackgroundTransparency = 1
Main.Visible = false
Main.Parent = ScreenGui
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,12)

-- Drag
do
	local drag, sp, si
	Main.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			drag = true
			sp = Main.Position
			si = i.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - si
			Main.Position = sp + UDim2.fromOffset(d.X,d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
	end)
end

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,42)
Title.Text = "  Premium Executor"
Title.TextXAlignment = Left
Title.BackgroundTransparency = 1
Title.TextColor3 = Theme.Text
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Main

-- Tabs
local Tabs = Instance.new("Frame")
Tabs.Size = UDim2.new(0,160,1,-42)
Tabs.Position = UDim2.fromOffset(0,42)
Tabs.BackgroundColor3 = Theme.Secondary
Tabs.BackgroundTransparency = 0.15
Tabs.Parent = Main
Instance.new("UICorner",Tabs)

local TabLayout = Instance.new("UIListLayout",Tabs)
TabLayout.Padding = UDim.new(0,6)

local Pages = Instance.new("Frame")
Pages.Size = UDim2.new(1,-170,1,-42)
Pages.Position = UDim2.fromOffset(170,42)
Pages.BackgroundTransparency = 1
Pages.Parent = Main

-- =====================
-- NOTIFICATIONS
-- =====================
local NotifyFrame = Instance.new("Frame")
NotifyFrame.Size = UDim2.new(0,320,1,0)
NotifyFrame.Position = UDim2.fromScale(1,0)
NotifyFrame.BackgroundTransparency = 1
NotifyFrame.Parent = ScreenGui

local NotifyLayout = Instance.new("UIListLayout",NotifyFrame)
NotifyLayout.Padding = UDim.new(0,10)

local function Notify(text)
	local N = Instance.new("TextLabel")
	N.Size = UDim2.new(1,-10,0,50)
	N.TextWrapped = true
	N.Text = text
	N.BackgroundColor3 = Theme.Secondary
	N.BackgroundTransparency = 0.1
	N.TextColor3 = Theme.Text
	N.Font = Enum.Font.Gotham
	N.TextSize = 14
	N.Parent = NotifyFrame
	Instance.new("UICorner",N)

	N.Position = UDim2.fromOffset(40,0)
	tween(N,{Position = UDim2.new(0,0,0,0)},0.25)

	task.delay(3,function()
		tween(N,{BackgroundTransparency=1,Position=UDim2.fromOffset(40,0)},0.3)
		task.delay(0.3,function() N:Destroy() end)
	end)
end

-- =====================
-- OPEN / CLOSE
-- =====================
local open = false
local function ToggleUI()
	open = not open
	Main.Visible = true
	tween(Main,{
		BackgroundTransparency = open and 0.1 or 1,
		Position = open and UDim2.fromScale(0.5,0.5) or UDim2.fromScale(0.5,0.6)
	},0.35)
	tween(Blur,{Size = open and 14 or 0},0.35)
	task.delay(0.35,function()
		if not open then Main.Visible = false end
	end)
end

Phone.MouseButton1Click:Connect(ToggleUI)
UIS.InputBegan:Connect(function(i,gp)
	if not gp and i.KeyCode == TOGGLE_KEY then
		ToggleUI()
	end
end)

-- =====================
-- LIBRARY API
-- =====================
local Library = {}

function Library:CreateTab(name)
	local Tab = {}

	local TabBtn = Instance.new("TextButton")
	TabBtn.Size = UDim2.new(1,-12,0,38)
	TabBtn.Text = name
	TabBtn.BackgroundColor3 = Theme.Secondary
	TabBtn.TextColor3 = Theme.Text
	TabBtn.Font = Enum.Font.Gotham
	TabBtn.TextSize = 14
	TabBtn.Parent = Tabs
	Instance.new("UICorner",TabBtn)

	local Page = Instance.new("Frame")
	Page.Size = UDim2.fromScale(1,1)
	Page.Visible = false
	Page.Parent = Pages

	local Layout = Instance.new("UIListLayout",Page)
	Layout.Padding = UDim.new(0,10)

	TabBtn.MouseButton1Click:Connect(function()
		for _,p in ipairs(Pages:GetChildren()) do
			if p:IsA("Frame") then p.Visible = false end
		end
		Page.Visible = true
		Page.Position = UDim2.fromOffset(20,0)
		tween(Page,{Position=UDim2.new(0,0,0,0)},0.25)
	end)

	-- =====================
	-- ELEMENTS
	-- =====================
	function Tab:AddToggle(text,flag,default,callback)
		Flags[flag] = default or false

		local B = Instance.new("TextButton")
		B.Size = UDim2.new(1,-10,0,42)
		B.Text = text
		B.BackgroundColor3 = Theme.Secondary
		B.TextColor3 = Theme.Text
		B.Parent = Page
		Instance.new("UICorner",B)

		local C = Instance.new("Frame")
		C.Size = UDim2.fromOffset(22,22)
		C.Position = Flags[flag] and UDim2.new(1,-30,0.5,-11) or UDim2.new(1,-52,0.5,-11)
		C.BackgroundColor3 = Flags[flag] and Theme.Accent or Color3.fromRGB(120,120,120)
		C.Parent = B
		Instance.new("UICorner",C).CornerRadius = UDim.new(1,0)

		B.MouseButton1Click:Connect(function()
			Flags[flag] = not Flags[flag]
			tween(C,{
				Position = Flags[flag] and UDim2.new(1,-30,0.5,-11) or UDim2.new(1,-52,0.5,-11),
				BackgroundColor3 = Flags[flag] and Theme.Accent or Color3.fromRGB(120,120,120)
			},0.2)
			if callback then callback(Flags[flag]) end
		end)
	end

	function Tab:AddSlider(text,flag,min,max,default,callback)
		Flags[flag] = default or min

		local H = Instance.new("Frame")
		H.Size = UDim2.new(1,-10,0,52)
		H.BackgroundColor3 = Theme.Secondary
		H.Parent = Page
		Instance.new("UICorner",H)

		local L = Instance.new("TextLabel")
		L.Size = UDim2.new(1,0,0,20)
		L.Text = text.." : "..Flags[flag]
		L.BackgroundTransparency = 1
		L.TextColor3 = Theme.Text
		L.Parent = H

		local Bar = Instance.new("Frame")
		Bar.Size = UDim2.new(1,-20,0,6)
		Bar.Position = UDim2.fromOffset(10,32)
		Bar.BackgroundColor3 = Color3.fromRGB(60,60,60)
		Bar.Parent = H
		Instance.new("UICorner",Bar)

		local Fill = Instance.new("Frame")
		Fill.Size = UDim2.new((Flags[flag]-min)/(max-min),0,1,0)
		Fill.BackgroundColor3 = Theme.Accent
		Fill.Parent = Bar
		Instance.new("UICorner",Fill)

		local drag=false
		Bar.InputBegan:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true end
		end)
		UIS.InputEnded:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
		end)
		UIS.InputChanged:Connect(function(i)
			if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
				local pct=math.clamp((i.Position.X-Bar.AbsolutePosition.X)/Bar.AbsoluteSize.X,0,1)
				Flags[flag]=round(min+(max-min)*pct,2)
				Fill.Size=UDim2.new(pct,0,1,0)
				L.Text=text.." : "..Flags[flag]
				if callback then callback(Flags[flag]) end
			end
		end)
	end

	return Tab
end

-- =====================
-- CONFIGS
-- =====================
function Library:SaveConfig(name)
	Configs[name]=HttpService:JSONEncode(Flags)
	Notify("Saved config: "..name)
end

function Library:LoadConfig(name)
	if Configs[name] then
		Flags=HttpService:JSONDecode(Configs[name])
		Notify("Loaded config: "..name)
	end
end

-- =====================
-- THEME EDIT
-- =====================
function Library:SetAccent(color)
	Theme.Accent=color
	Notify("Accent color updated")
end

Notify("UI Loaded")

return Library
