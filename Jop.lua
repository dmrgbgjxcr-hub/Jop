--// DEV TEST MENU
--// Помести этот LocalScript в StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

--==================================================
-- НАСТРОЙКИ
--==================================================

local WALK_SPEED = 16
local NORMAL_GRAVITY = 196.2

local noclip = false
local speedEnabled = false
local superJump = false
local infiniteJump = false
local flyEnabled = false

local flyConnection
local noclipConnection

--==================================================
-- GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "DevTestMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Чёрный круг
local button = Instance.new("TextButton")
button.Name = "OpenButton"
button.Size = UDim2.fromOffset(65, 65)
button.Position = UDim2.new(0, 25, 0.5, -30)
button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
button.Text = "≡"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 30
button.Font = Enum.Font.GothamBold
button.BorderSizePixel = 0
button.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = button

-- Меню
local menu = Instance.new("Frame")
menu.Name = "Menu"
menu.Size = UDim2.fromOffset(500, 350)
menu.Position = UDim2.new(0.5, -250, 0.5, -175)
menu.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = gui

local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(0, 12)
menuCorner.Parent = menu

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 45)
title.Position = UDim2.fromOffset(15, 5)
title.BackgroundTransparency = 1
title.Text = "DEV TEST MENU"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 22
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = menu

-- Закрыть
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -42, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255, 255, 255)
close.TextSize = 16
close.Font = Enum.Font.GothamBold
close.BorderSizePixel = 0
close.Parent = menu

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = close

-- Вкладки
local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -20, 0, 40)
tabs.Position = UDim2.fromOffset(10, 50)
tabs.BackgroundTransparency = 1
tabs.Parent = menu

local tabNames = {
	"Movement",
	"Player",
	"World",
	"Fun"
}

local pages = {}

--==================================================
-- СОЗДАНИЕ СТРАНИЦ
--==================================================

for i, tabName in ipairs(tabNames) do

	local tab = Instance.new("TextButton")
	tab.Size = UDim2.new(0.25, -5, 1, 0)
	tab.Position = UDim2.new((i - 1) * 0.25, 0, 0, 0)
	tab.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	tab.Text = tabName
	tab.TextColor3 = Color3.fromRGB(255, 255, 255)
	tab.TextSize = 14
	tab.Font = Enum.Font.GothamBold
	tab.BorderSizePixel = 0
	tab.Parent = tabs

	local tabCorner = Instance.new("UICorner")
	tabCorner.CornerRadius = UDim.new(0, 7)
	tabCorner.Parent = tab

	local page = Instance.new("ScrollingFrame")
	page.Name = tabName
	page.Size = UDim2.new(1, -20, 1, -105)
	page.Position = UDim2.fromOffset(10, 100)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 5
	page.Visible = i == 1
	page.Parent = menu

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 7)
	layout.Parent = page

	pages[tabName] = page

	tab.MouseButton1Click:Connect(function()
		for _, otherPage in pairs(pages) do
			otherPage.Visible = false
		end

		page.Visible = true
	end)
end

--==================================================
-- КНОПКИ
--==================================================

local function addButton(page, text, callback)

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -5, 0, 42)
	b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 15
	b.Font = Enum.Font.Gotham
	b.BorderSizePixel = 0
	b.Parent = page

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b

	b.MouseButton1Click:Connect(callback)

	return b
end

--==================================================
-- PLAYER / CHARACTER
--==================================================

local function getCharacter()
	return player.Character or player.CharacterAdded:Wait()
end

local function getHumanoid()
	local character = getCharacter()
	return character:FindFirstChildOfClass("Humanoid")
end

--==================================================
-- MOVEMENT
--==================================================

local movement = pages["Movement"]

addButton(movement, "Noclip: OFF", function(buttonObject)
	noclip = not noclip

	buttonObject.Text = "Noclip: " .. (noclip and "ON" or "OFF")

	if noclipConnection then
		noclipConnection:Disconnect()
	end

	if noclip then
		noclipConnection = RunService.Stepped:Connect(function()
			local character = player.Character

			if character then
				for _, part in ipairs(character:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end)
	end
end)

addButton(movement, "Speed: OFF", function(buttonObject)
	speedEnabled = not speedEnabled

	buttonObject.Text = "Speed: " .. (speedEnabled and "ON" or "OFF")

	local humanoid = getHumanoid()

	if humanoid then
		humanoid.WalkSpeed = speedEnabled and 50 or WALK_SPEED
	end
end)

addButton(movement, "Super Jump: OFF", function(buttonObject)
	superJump = not superJump

	buttonObject.Text = "Super Jump: " .. (superJump and "ON" or "OFF")

	local humanoid = getHumanoid()

	if humanoid then
		humanoid.JumpPower = superJump and 100 or 50
	end
end)

addButton(movement, "Infinite Jump: OFF", function(buttonObject)
	infiniteJump = not infiniteJump

	buttonObject.Text = "Infinite Jump: " .. (infiniteJump and "ON" or "OFF")
end)

UserInputService.JumpRequest:Connect(function()
	if infiniteJump then
		local humanoid = getHumanoid()

		if humanoid then
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

--==================================================
-- PLAYER
--==================================================

local playerPage = pages["Player"]

addButton(playerPage, "Heal", function()
	local humanoid = getHumanoid()

	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
end)

addButton(playerPage, "Reset Character", function()
	local humanoid = getHumanoid()

	if humanoid then
		humanoid.Health = 0
	end
end)

addButton(playerPage, "Normal Speed", function()
	local humanoid = getHumanoid()

	if humanoid then
		humanoid.WalkSpeed = WALK_SPEED
	end
end)

addButton(playerPage, "Normal Jump", function()
	local humanoid = getHumanoid()

	if humanoid then
		humanoid.JumpPower = 50
	end
end)

--==================================================
-- WORLD
--==================================================

local world = pages["World"]

addButton(world, "Gravity: LOW", function()
	workspace.Gravity = 50
end)

addButton(world, "Gravity: NORMAL", function()
	workspace.Gravity = NORMAL_GRAVITY
end)

addButton(world, "Gravity: HIGH", function()
	workspace.Gravity = 300
end)

addButton(world, "Teleport Spawn", function()
	local character = getCharacter()
	local root = character:FindFirstChild("HumanoidRootPart")
	local spawnLocation = workspace:FindFirstChildOfClass("SpawnLocation")

	if root and spawnLocation then
		root.CFrame = spawnLocation.CFrame + Vector3.new(0, 5, 0)
	end
end)

--==================================================
-- FUN
--==================================================

local fun = pages["Fun"]

addButton(fun, "FOV: 70", function()
	workspace.CurrentCamera.FieldOfView = 70
end)

addButton(fun, "FOV: 100", function()
	workspace.CurrentCamera.FieldOfView = 100
end)

addButton(fun, "FOV: 120", function()
	workspace.CurrentCamera.FieldOfView = 120
end)

addButton(fun, "Reset FOV", function()
	workspace.CurrentCamera.FieldOfView = 70
end)

--==================================================
-- ОТКРЫТИЕ МЕНЮ
--==================================================

button.MouseButton1Click:Connect(function()
	menu.Visible = not menu.Visible
end)

close.MouseButton1Click:Connect(function()
	menu.Visible = false
end)

--==================================================
-- ПЕРЕТАСКИВАНИЕ КРУГЛЯШКА
--==================================================

local dragging = false
local dragStart
local startPosition

button.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true
		dragStart = input.Position
		startPosition = button.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)

	if not dragging then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		local delta = input.Position - dragStart

		button.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

--==================================================
-- RESPAWN
--==================================================

player.CharacterAdded:Connect(function(character)

	task.wait(1)

	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.WalkSpeed = speedEnabled and 50 or WALK_SPEED
		humanoid.JumpPower = superJump and 100 or 50
	end
end)
