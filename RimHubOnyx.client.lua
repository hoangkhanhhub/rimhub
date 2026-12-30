--[[
    RimHub Onyx | Blox Fruits-inspired Studio Menu
    Safe Roblox Studio LocalScript. No executor APIs, exploit remotes,
    anti-cheat bypass, automated combat, or third-party game manipulation.

    Install:
      Put this LocalScript in StarterPlayer > StarterPlayerScripts.
    Optional:
      Set IMAGE_ASSET_ID to an image/decal you own.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local IMAGE_ASSET_ID = "" -- Optional: "rbxassetid://YOUR_IMAGE_ID"

local old = playerGui:FindFirstChild("RimHubOnyxMenu")
if old then old:Destroy() end

local COLORS = {
    background = Color3.fromRGB(20, 18, 27),
    panel = Color3.fromRGB(31, 27, 40),
    panel2 = Color3.fromRGB(40, 35, 51),
    accent = Color3.fromRGB(68, 202, 186),
    accentDark = Color3.fromRGB(38, 125, 119),
    text = Color3.fromRGB(245, 242, 250),
    muted = Color3.fromRGB(170, 163, 183),
    danger = Color3.fromRGB(225, 91, 105),
    good = Color3.fromRGB(100, 207, 145),
}

local gui = Instance.new("ScreenGui")
gui.Name = "RimHubOnyxMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = object
    return c
end

local function stroke(object, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.accent
    s.Transparency = transparency or 0.75
    s.Thickness = 1
    s.Parent = object
    return s
end

local function makeLabel(parent, text, size, position, font, color)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = size
    label.Position = position
    label.Font = font or Enum.Font.Gotham
    label.Text = text
    label.TextColor3 = color or COLORS.text
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.new(0, 680, 0, 470)
panel.Position = UDim2.new(0.5, -340, 0.5, -235)
panel.BackgroundColor3 = COLORS.background
panel.BorderSizePixel = 0
panel.Parent = gui
corner(panel, 16)
stroke(panel, COLORS.accent, 0.55)

if IMAGE_ASSET_ID ~= "" then
    local bg = Instance.new("ImageLabel")
    bg.Name = "MenuBackground"
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundTransparency = 1
    bg.Image = IMAGE_ASSET_ID
    bg.ImageTransparency = 0.82
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 0
    bg.Parent = panel
    corner(bg, 16)
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, -24, 0, 62)
header.Position = UDim2.fromOffset(12, 10)
header.BackgroundColor3 = COLORS.panel
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 12)

local title = makeLabel(header, "RIMHUB ONYX", UDim2.new(1, -130, 0, 27), UDim2.fromOffset(17, 8), Enum.Font.GothamBold)
title.TextSize = 20
local subtitle = makeLabel(header, "BLOX FRUITS  •  STUDIO CONTROL PANEL", UDim2.new(1, -130, 0, 17), UDim2.fromOffset(18, 35), Enum.Font.GothamMedium, COLORS.muted)
subtitle.TextSize = 10

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 34)
close.Position = UDim2.new(1, -48, 0, 14)
close.BackgroundColor3 = Color3.fromRGB(76, 39, 52)
close.Text = "×"
close.TextColor3 = COLORS.text
close.TextSize = 23
close.Font = Enum.Font.GothamBold
close.BorderSizePixel = 0
close.Parent = header
corner(close, 9)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 150, 1, -92)
sidebar.Position = UDim2.fromOffset(12, 82)
sidebar.BackgroundColor3 = COLORS.panel
sidebar.BorderSizePixel = 0
sidebar.Parent = panel
corner(sidebar, 12)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 7)
sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
sideLayout.Parent = sidebar

local sidePadding = Instance.new("UIPadding")
sidePadding.PaddingTop = UDim.new(0, 12)
sidePadding.PaddingLeft = UDim.new(0, 9)
sidePadding.PaddingRight = UDim.new(0, 9)
sidePadding.Parent = sidebar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -176, 1, -92)
content.Position = UDim2.fromOffset(164, 82)
content.BackgroundColor3 = COLORS.panel
content.BorderSizePixel = 0
content.Parent = panel
corner(content, 12)

local pageHolder = Instance.new("Frame")
pageHolder.Size = UDim2.new(1, -22, 1, -22)
pageHolder.Position = UDim2.fromOffset(11, 11)
pageHolder.BackgroundTransparency = 1
pageHolder.Parent = content

local pages, tabButtons = {}, {}
local activeTab = nil

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = COLORS.accent
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = pageHolder
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local function showTab(name)
    activeTab = name
    for tabName, page in pairs(pages) do page.Visible = tabName == name end
    for tabName, button in pairs(tabButtons) do
        button.BackgroundColor3 = tabName == name and COLORS.accentDark or COLORS.panel2
        button.TextColor3 = tabName == name and Color3.new(1,1,1) or COLORS.muted
    end
end

local function makeTab(name, icon)
    local b = Instance.new("TextButton")
    b.Name = name .. "Tab"
    b.Size = UDim2.new(1, 0, 0, 39)
    b.BackgroundColor3 = COLORS.panel2
    b.BorderSizePixel = 0
    b.Text = icon .. "   " .. name
    b.TextColor3 = COLORS.muted
    b.TextSize = 12
    b.Font = Enum.Font.GothamSemibold
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = sidebar
    corner(b, 8)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 11)
    pad.Parent = b
    b.MouseButton1Click:Connect(function() showTab(name) end)
    tabButtons[name] = b
    return makePage(name)
end

local function section(parent, heading, detail)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -2, 0, detail and 76 or 48)
    box.BackgroundColor3 = COLORS.panel2
    box.BorderSizePixel = 0
    box.Parent = parent
    corner(box, 9)
    makeLabel(box, heading, UDim2.new(1, -22, 0, 22), UDim2.fromOffset(11, 7), Enum.Font.GothamBold)
    if detail then
        local d = makeLabel(box, detail, UDim2.new(1, -22, 0, 30), UDim2.fromOffset(11, 34), Enum.Font.Gotham, COLORS.muted)
        d.TextSize = 11
        d.TextWrapped = true
    end
    return box
end

local function statusRow(parent, heading, description, initial, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, 58)
    row.BackgroundColor3 = COLORS.panel2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 9)
    makeLabel(row, heading, UDim2.new(1, -125, 0, 22), UDim2.fromOffset(11, 7), Enum.Font.GothamSemibold)
    local desc = makeLabel(row, description, UDim2.new(1, -125, 0, 18), UDim2.fromOffset(11, 30), Enum.Font.Gotham, COLORS.muted)
    desc.TextSize = 10

    local enabled = initial == true
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(82, 30)
    button.Position = UDim2.new(1, -94, 0.5, -15)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Parent = row
    corner(button, 8)

    local function render()
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and COLORS.accentDark or Color3.fromRGB(72, 65, 79)
        button.TextColor3 = COLORS.text
    end
    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        render()
        if callback then callback(enabled) end
    end)
    render()
    return function() return enabled end, function(value)
        enabled = value == true
        render()
        if callback then callback(enabled) end
    end
end

local function actionButton(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -2, 0, 38)
    b.BackgroundColor3 = COLORS.accentDark
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = COLORS.text
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    corner(b, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- Auto Farm: safe practice-target tracker only; it never attacks or moves the player.
local farmPage = makeTab("Auto Farm", "⚔")
section(farmPage, "Practice tracker", "Finds a nearby NPC or training dummy and displays its distance. It does not attack, teleport, or automate gameplay.")
local farmStatus = section(farmPage, "Tracker: OFF", "Press the toggle below to monitor the nearest eligible practice target.")
local targetLabel = makeLabel(farmStatus, "Target: none", UDim2.new(1, -22, 0, 18), UDim2.fromOffset(11, 51), Enum.Font.Gotham, COLORS.muted)
targetLabel.TextSize = 10
local trackerOn = false
statusRow(farmPage, "Enable practice tracker", "Read-only target detection in your own Studio place.", false, function(v)
    trackerOn = v
    farmStatus:FindFirstChildWhichIsA("TextLabel").Text = v and "Tracker: ON" or "Tracker: OFF"
    targetLabel.Text = v and "Target: scanning Workspace..." or "Target: none"
end)

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function nearestPracticeTarget()
    local root = getRoot(player.Character)
    if not root then return nil end
    local best, bestDistance
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= player.Character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local targetRoot = obj:FindFirstChild("HumanoidRootPart")
            if hum and targetRoot and hum.Health > 0 then
                local name = string.lower(obj.Name)
                if string.find(name, "dummy") or string.find(name, "npc") or obj:GetAttribute("PracticeTarget") == true then
                    local distance = (targetRoot.Position - root.Position).Magnitude
                    if not bestDistance or distance < bestDistance then best, bestDistance = obj, distance end
                end
            end
        end
    end
    return best, bestDistance
end

-- Boss: read-only boss health monitor. Add the BossTarget attribute to NPC models in your own place.
local bossPage = makeTab("Boss", "☠")
section(bossPage, "Boss monitor", "Scans your own Workspace for living NPC models tagged with the BossTarget attribute.")
local bossInfo = section(bossPage, "No boss selected", "Boss status will appear here when a tagged NPC exists.")
local bossName = makeLabel(bossInfo, "Name: --", UDim2.new(1, -22, 0, 18), UDim2.fromOffset(11, 48), Enum.Font.Gotham, COLORS.muted)
local bossHealth = makeLabel(bossInfo, "Health: --", UDim2.new(1, -22, 0, 18), UDim2.fromOffset(11, 66), Enum.Font.Gotham, COLORS.muted)
local bossRefresh = actionButton(bossPage, "Refresh boss list", function()
    local found = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:GetAttribute("BossTarget") == true then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum then table.insert(found, {model = obj, humanoid = hum}) end
        end
    end
    table.sort(found, function(a,b) return a.model.Name < b.model.Name end)
    if #found == 0 then
        bossName.Text = "Name: no tagged boss NPC found"
        bossHealth.Text = "Tip: set BossTarget = true on an NPC Model."
    else
        local item = found[1]
        bossName.Text = "Name: " .. item.model.Name
        bossHealth.Text = string.format("Health: %d / %d  •  %d boss(es)", math.floor(item.humanoid.Health), math.floor(item.humanoid.MaxHealth), #found)
    end
end)

-- Player utilities: local character properties for a place you own/control.
local playerPage = makeTab("Player", "♟")
section(playerPage, "Character settings", "These controls change your character locally in your own Roblox Studio experience.")
local speedValue, jumpValue = 16, 50
local function setCharacterStat(property, value)
    local character = player.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum then
        if property == "WalkSpeed" then hum.WalkSpeed = value end
        if property == "JumpPower" then
            hum.UseJumpPower = true
            hum.JumpPower = value
        end
    end
end
local function sliderRow(parent, labelText, minValue, maxValue, initial, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -2, 0, 66)
    row.BackgroundColor3 = COLORS.panel2
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 9)
    makeLabel(row, labelText, UDim2.new(0.7, 0, 0, 22), UDim2.fromOffset(11, 5), Enum.Font.GothamSemibold)
    local valueLabel = makeLabel(row, tostring(initial), UDim2.new(0.2, 0, 0, 22), UDim2.new(0.78, 0, 0, 5), Enum.Font.GothamBold, COLORS.accent)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(1, -22, 0, 8)
    slider.Position = UDim2.fromOffset(11, 42)
    slider.BackgroundColor3 = Color3.fromRGB(75, 68, 86)
    slider.Text = ""
    slider.BorderSizePixel = 0
    slider.Parent = row
    corner(slider, 5)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initial-minValue)/(maxValue-minValue), 0, 1, 0)
    fill.BackgroundColor3 = COLORS.accent
    fill.BorderSizePixel = 0
    fill.Parent = slider
    corner(fill, 5)
    local current = initial
    local function update(x)
        local alpha = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        current = math.floor(minValue + alpha * (maxValue-minValue) + 0.5)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = tostring(current)
        callback(current)
    end
    slider.MouseButton1Down:Connect(function() update(UserInputService:GetMouseLocation().X) end)
    slider.MouseButton1Up:Connect(function() end)
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            local mouse = UserInputService:GetMouseLocation()
            if mouse.Y >= slider.AbsolutePosition.Y - 12 and mouse.Y <= slider.AbsolutePosition.Y + 20 then update(mouse.X) end
        end
    end)
end
sliderRow(playerPage, "WalkSpeed", 8, 32, 16, function(v) speedValue = v; setCharacterStat("WalkSpeed", v) end)
sliderRow(playerPage, "JumpPower", 25, 100, 50, function(v) jumpValue = v; setCharacterStat("JumpPower", v) end)
actionButton(playerPage, "Reset character movement", function()
    speedValue, jumpValue = 16, 50
    setCharacterStat("WalkSpeed", 16)
    setCharacterStat("JumpPower", 50)
end)

-- Fruit inventory: reads Tool names in the local Backpack and Character.
local fruitPage = makeTab("Fruit", "✦")
section(fruitPage, "Fruit inventory", "Displays Tool names containing 'fruit' from your Backpack and equipped Character. No inventory remotes are called.")
local fruitList = section(fruitPage, "Inventory", "Press refresh to scan your local tools.")
local fruitText = makeLabel(fruitList, "No scan yet.", UDim2.new(1, -22, 0, 18), UDim2.fromOffset(11, 48), Enum.Font.Gotham, COLORS.muted)
fruitText.TextSize = 11
fruitText.TextYAlignment = Enum.TextYAlignment.Top
local function refreshFruits()
    local names, seen = {}, {}
    local containers = {player:FindFirstChildOfClass("Backpack"), player.Character}
    for _, container in ipairs(containers) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and string.find(string.lower(tool.Name), "fruit") and not seen[tool.Name] then
                    seen[tool.Name] = true
                    table.insert(names, tool.Name)
                end
            end
        end
    end
    table.sort(names)
    fruitText.Text = #names > 0 and table.concat(names, "\n") or "No fruit-named Tool found in Backpack/Character."
    fruitList.Size = UDim2.new(1, -2, 0, math.max(82, 55 + #names * 18))
end
actionButton(fruitPage, "Refresh fruit inventory", refreshFruits)

-- Settings
local settingsPage = makeTab("Settings", "⚙")
section(settingsPage, "Interface", "Customize this menu. Settings apply only to this LocalScript session.")
statusRow(settingsPage, "Show menu on start", "Current menu is already visible.", true, function() end)
statusRow(settingsPage, "Compact layout", "Reduce the panel size for smaller screens.", false, function(enabled)
    panel.Size = enabled and UDim2.new(0, 590, 0, 420) or UDim2.new(0, 680, 0, 470)
    panel.Position = UDim2.new(0.5, -panel.Size.X.Offset/2, 0.5, -panel.Size.Y.Offset/2)
end)
actionButton(settingsPage, "Close menu", function() gui:Destroy() end)
section(settingsPage, "About", "RimHub Onyx • Safe Studio build\nNo exploit executor, remote abuse, automated attacks, or anti-cheat bypass.")

-- Footer status
local footer = makeLabel(panel, "STATUS: READY  •  SAFE STUDIO MODE", UDim2.new(1, -24, 0, 14), UDim2.new(0, 14, 1, -18), Enum.Font.GothamMedium, COLORS.muted)
footer.TextSize = 9

-- Drag from the header.
local dragging, dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

-- Keep the practice target display current without changing gameplay.
local scanElapsed = 0
RunService.Heartbeat:Connect(function(dt)
    if not gui.Parent then return end
    if trackerOn then
        scanElapsed += dt
        if scanElapsed >= 0.75 then
            scanElapsed = 0
            local target, distance = nearestPracticeTarget()
            if target then
                targetLabel.Text = string.format("Target: %s  •  %.0f studs", target.Name, distance)
            else
                targetLabel.Text = "Target: none (tag a dummy with PracticeTarget = true)"
            end
        end
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    setCharacterStat("WalkSpeed", speedValue)
    setCharacterStat("JumpPower", jumpValue)
end)

showTab("Auto Farm")
