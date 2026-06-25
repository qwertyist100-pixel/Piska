-- Tsum Beta ESP v3 (оптимизированный)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local ESPEnabled = false
local SelectedRarity = "All"
local ESPObjects = {}

local RarityColors = {
    All       = Color3.fromRGB(255, 255, 255),
    Common    = Color3.fromRGB(180, 180, 180),
    Rare      = Color3.fromRGB(80, 140, 255),
    Epic      = Color3.fromRGB(180, 50, 255),
    Legendary = Color3.fromRGB(255, 190, 0),
}

-- Папки где РЕАЛЬНО лежат предметы в Tsum Beta
-- Открой Explorer в Delta и проверь эти имена!
local ITEM_FOLDERS = {
    "Items", "Drops", "Clothes", "Collectibles",
    "Spawned", "Map", "DroppedItems", "Loot"
}

-- Ключевые слова для определения что объект - предмет одежды/итем
local ITEM_KEYWORDS = {
    "shirt", "pants", "tshirt", "jacket", "hat", "cap",
    "hoodie", "dress", "shoes", "boots", "item", "drop",
    "cloth", "wear", "outfit", "chest", "bag", "collect"
}

-- ========================
-- GUI
-- ========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TsumESP_v3"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 110, 0, 34)
OpenBtn.Position = UDim2.new(0, 12, 0.5, -17)
OpenBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 38)
OpenBtn.TextColor3 = Color3.fromRGB(200, 200, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 13
OpenBtn.Text = "☰ ESP Menu"
OpenBtn.AutoButtonColor = false
OpenBtn.ZIndex = 10
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 8)
local OStroke = Instance.new("UIStroke", OpenBtn)
OStroke.Color = Color3.fromRGB(90, 90, 160)
OStroke.Thickness = 1.5

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 370)
Frame.Position = UDim2.new(0, 140, 0.5, -185)
Frame.BackgroundColor3 = Color3.fromRGB(14, 14, 24)
Frame.BackgroundTransparency = 0.08
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.ZIndex = 5
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 14)
local FStroke = Instance.new("UIStroke", Frame)
FStroke.Color = Color3.fromRGB(80, 80, 150)
FStroke.Thickness = 1.8

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(26, 26, 46)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 6
TitleBar.Parent = Frame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)

local Fix = Instance.new("Frame")
Fix.Size = UDim2.new(1, 0, 0.5, 0)
Fix.Position = UDim2.new(0, 0, 0.5, 0)
Fix.BackgroundColor3 = Color3.fromRGB(26, 26, 46)
Fix.BorderSizePixel = 0
Fix.ZIndex = 6
Fix.Parent = TitleBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -44, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "✦ Tsum Beta ESP"
TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 255)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 15
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 7
TitleLbl.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 8
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

local Div = Instance.new("Frame")
Div.Size = UDim2.new(1, -24, 0, 1)
Div.Position = UDim2.new(0, 12, 0, 50)
Div.BackgroundColor3 = Color3.fromRGB(70, 70, 120)
Div.BorderSizePixel = 0
Div.ZIndex = 6
Div.Parent = Frame

local function makeRow(parent, y, text)
    local Row = Instance.new("TextButton")
    Row.Size = UDim2.new(1, -24, 0, 40)
    Row.Position = UDim2.new(0, 12, 0, y)
    Row.BackgroundColor3 = Color3.fromRGB(24, 24, 40)
    Row.BackgroundTransparency = 0.2
    Row.Text = ""
    Row.AutoButtonColor = false
    Row.ZIndex = 6
    Row.Parent = parent
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 10)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -50, 1, 0)
    Lbl.Position = UDim2.new(0, 12, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.TextColor3 = Color3.fromRGB(210, 210, 255)
    Lbl.Font = Enum.Font.GothamSemibold
    Lbl.TextSize = 13
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 7
    Lbl.Parent = Row

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 14, 0, 14)
    Dot.Position = UDim2.new(1, -26, 0.5, -7)
    Dot.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    Dot.BorderSizePixel = 0
    Dot.ZIndex = 7
    Dot.Parent = Row
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local DotGlow = Instance.new("UIStroke", Dot)
    DotGlow.Color = Color3.fromRGB(200, 50, 50)
    DotGlow.Thickness = 2

    return Row, Dot, DotGlow
end

local ESPRow, ESPDot, ESPDotGlow = makeRow(Frame, 60, "🔍 ESP Toggle")

local RLbl = Instance.new("TextLabel")
RLbl.Size = UDim2.new(1, -24, 0, 22)
RLbl.Position = UDim2.new(0, 12, 0, 112)
RLbl.BackgroundTransparency = 1
RLbl.Text = "RARITY FILTER"
RLbl.TextColor3 = Color3.fromRGB(110, 110, 170)
RLbl.Font = Enum.Font.GothamBold
RLbl.TextSize = 10
RLbl.TextXAlignment = Enum.TextXAlignment.Left
RLbl.ZIndex = 6
RLbl.Parent = Frame

local rarities = {"All", "Common", "Rare", "Epic", "Legendary"}
local rarityData = {}
local icons = {All="⬡", Common="◈", Rare="◈", Epic="◈", Legendary="★"}

for i, r in ipairs(rarities) do
    local col = RarityColors[r]
    local yPos = 136 + (i - 1) * 44

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -24, 0, 36)
    Btn.Position = UDim2.new(0, 12, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(20, 20, 36)
    Btn.BackgroundTransparency = r == "All" and 0.1 or 0.5
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.ZIndex = 6
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 9)

    local BStroke = Instance.new("UIStroke", Btn)
    BStroke.Color = col
    BStroke.Thickness = r == "All" and 2 or 1

    local BLbl = Instance.new("TextLabel")
    BLbl.Size = UDim2.new(1, -36, 1, 0)
    BLbl.Position = UDim2.new(0, 10, 0, 0)
    BLbl.BackgroundTransparency = 1
    BLbl.Text = icons[r] .. "  " .. r
    BLbl.TextColor3 = col
    BLbl.Font = Enum.Font.GothamSemibold
    BLbl.TextSize = 13
    BLbl.TextXAlignment = Enum.TextXAlignment.Left
    BLbl.ZIndex = 7
    BLbl.Parent = Btn

    local BDot = Instance.new("Frame")
    BDot.Size = UDim2.new(0, 10, 0, 10)
    BDot.Position = UDim2.new(1, -20, 0.5, -5)
    BDot.BackgroundColor3 = r == "All" and Color3.fromRGB(50, 220, 90) or Color3.fromRGB(50, 50, 70)
    BDot.BorderSizePixel = 0
    BDot.ZIndex = 7
    BDot.Parent = Btn
    Instance.new("UICorner", BDot).CornerRadius = UDim.new(1, 0)

    rarityData[r] = {btn=Btn, stroke=BStroke, dot=BDot}
end

-- ========================
-- ФИЛЬТРЫ (ключ к фиксу лагов)
-- ========================

-- Все персонажи игроков в Set для быстрой проверки
local function buildPlayerSet()
    local set = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            set[p.Character] = true
        end
    end
    return set
end

local function isPlayerDescendant(obj, playerSet)
    local cur = obj.Parent
    while cur do
        if playerSet[cur] then return true end
        cur = cur.Parent
    end
    return false
end

-- Проверяем что объект - реальный item, а не terrain/baseplate/UI/texture
local function isValidItem(obj, playerSet)
    -- Только Model или BasePart
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then
        return false
    end
    -- Не игрок
    if isPlayerDescendant(obj, playerSet) then
        return false
    end
    -- Не Terrain
    if obj:IsA("Terrain") then return false end
    -- Не baseplate и не Map geometry (без Rarity атрибута/чайлда = пропуск)
    local hasRarity = obj:FindFirstChild("Rarity")
        or obj:GetAttribute("Rarity")
        or obj:GetAttribute("ItemRarity")

    -- Проверяем ключевые слова в имени только если нет явного тега редкости
    if not hasRarity then
        local n = obj.Name:lower()
        local matched = false
        for _, kw in ipairs(ITEM_KEYWORDS) do
            if n:find(kw) then
                matched = true
                break
            end
        end
        if not matched then return false end
    end

    return true
end

local function getRarity(obj)
    local rv = obj:FindFirstChild("Rarity")
    if rv and rv:IsA("StringValue") then return rv.Value end
    local attr = obj:GetAttribute("Rarity") or obj:GetAttribute("ItemRarity")
    if attr then return tostring(attr) end
    local n = obj.Name:lower()
    if n:find("legendary") then return "Legendary"
    elseif n:find("epic") then return "Epic"
    elseif n:find("rare") then return "Rare"
    end
    return "Common"
end

local function getLabel(obj)
    for _, childName in ipairs({"ClothingName","ItemName","DisplayName"}) do
        local c = obj:FindFirstChild(childName)
        if c and c:IsA("StringValue") then return c.Value end
    end
    for _, attrName in ipairs({"ItemName","ClothingName","DisplayName"}) do
        local a = obj:GetAttribute(attrName)
        if a then return tostring(a) end
    end
    return obj.Name
end

local function getPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
    return nil
end

-- ========================
-- ESP BUILD (только нужные папки)
-- ========================
local function clearESP()
    for _, v in ipairs(ESPObjects) do
        pcall(function() v:Destroy() end)
    end
    ESPObjects = {}
end

local function buildESP()
    clearESP()
    if not ESPEnabled then return end

    local playerSet = buildPlayerSet()
    local processed = {} -- чтобы не дублировать

    -- Сначала ищем в известных папках
    for _, folderName in ipairs(ITEM_FOLDERS) do
        local folder = workspace:FindFirstChild(folderName)
        if folder then
            for _, obj in ipairs(folder:GetDescendants()) do
                if not processed[obj] and isValidItem(obj, playerSet) then
                    processed[obj] = true
                    local rarity = getRarity(obj)
                    if SelectedRarity == "All" or rarity == SelectedRarity then
                        local part = getPart(obj)
                        if part then
                            local color = RarityColors[rarity] or RarityColors.Common
                            local label = getLabel(obj)

                            local BB = Instance.new("BillboardGui")
                            BB.Adornee = part
                            BB.Size = UDim2.new(0, 130, 0, 44)
                            BB.StudsOffset = Vector3.new(0, 3.5, 0)
                            BB.AlwaysOnTop = true
                            BB.MaxDistance = 9999
                            BB.Parent = part

                            local TL = Instance.new("TextLabel")
                            TL.Size = UDim2.new(1, 0, 1, 0)
                            TL.BackgroundColor3 = Color3.fromRGB(8, 8, 16)
                            TL.BackgroundTransparency = 0.25
                            TL.Text = label .. "\n[" .. rarity .. "]"
                            TL.TextColor3 = color
                            TL.Font = Enum.Font.GothamBold
                            TL.TextSize = 11
                            TL.TextStrokeTransparency = 0.3
                            TL.Parent = BB
                            Instance.new("UICorner", TL).CornerRadius = UDim.new(0, 6)

                            local HL = Instance.new("SelectionBox")
                            HL.Adornee = part
                            HL.Color3 = color
                            HL.LineThickness = 0.04
                            HL.SurfaceTransparency = 0.88
                            HL.SurfaceColor3 = color
                            HL.Parent = workspace

                            table.insert(ESPObjects, BB)
                            table.insert(ESPObjects, HL)
                        end
                    end
                end
            end
        end
    end
end

-- ========================
-- ПЕРЕТАСКИВАНИЕ
-- ========================
local dragging, dragStart, frameStart = false, nil, nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStart = Frame.Position
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            frameStart.X.Scale,
            frameStart.X.Offset + delta.X,
            frameStart.Y.Scale,
            frameStart.Y.Offset + delta.Y
        )
    end
end)

-- ========================
-- КНОПКИ
-- ========================
ESPRow.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    local c = ESPEnabled
        and Color3.fromRGB(50, 220, 90)
        or  Color3.fromRGB(200, 50, 50)
    ESPDot.BackgroundColor3 = c
    ESPDotGlow.Color = c
    buildESP()
end)

local function selectRarity(r)
    SelectedRarity = r
    for name, data in pairs(rarityData) do
        local active = (name == r)
        data.btn.BackgroundTransparency = active and 0.1 or 0.5
        data.stroke.Thickness = active and 2 or 1
        data.dot.BackgroundColor3 = active
            and Color3.fromRGB(50, 220, 90)
            or  Color3.fromRGB(50, 50, 70)
    end
    if ESPEnabled then buildESP() end
end

for r, data in pairs(rarityData) do
    data.btn.MouseButton1Click:Connect(function()
        selectRarity(r)
    end)
end

OpenBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
end)
CloseBtn.MouseButton1Click:Connect(function()
    Frame.Visible = false
end)

-- Обновление раз в 3 секунды (не каждый кадр!)
local ticker = 0
RunService.Heartbeat:Connect(function(dt)
    ticker += dt
    if ticker >= 3 then
        ticker = 0
        if ESPEnabled then buildESP() end
    end
end)

print("[TsumESP v3] Загружено!")
