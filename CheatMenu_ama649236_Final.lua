local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local InsertService = game:GetService("InsertService")
local TweenService = game:GetService("TweenService")

local ADMINS = {"ama649236", "DRVDEVSky"}
local EXECUTOR_NAME = ...

local SCREAMER_SOUND_ID = "rbxassetid://129556228296689"
local SCREAMER_VOLUME = 0.9
local SCREAMER_DURATION = 1
local SCREAMER_SOUND_DURATION = 3.5

local activeScreamers = {}

local WHITE = Color3.fromRGB(255, 255, 255)

local C = {
    background = Color3.fromRGB(8, 7, 15),
    panel1 = Color3.fromRGB(22, 16, 38),
    panel2 = Color3.fromRGB(16, 24, 43),
    card1 = Color3.fromRGB(31, 23, 49),
    card2 = Color3.fromRGB(23, 32, 52),

    purple = Color3.fromRGB(190, 135, 255),
    blue = Color3.fromRGB(120, 190, 255),

    button1 = Color3.fromRGB(155, 115, 225),
    button2 = Color3.fromRGB(85, 155, 225),

    selected1 = Color3.fromRGB(180, 125, 245),
    selected2 = Color3.fromRGB(105, 175, 245),

    text = WHITE,
    muted = WHITE,

    green = Color3.fromRGB(55, 145, 115),
    red = Color3.fromRGB(155, 55, 85)
}

local function createMenu(player)
    local playerGui = player:WaitForChild("PlayerGui", 10)
    if not playerGui then return end

    local old = playerGui:FindFirstChild("CheatMenuByAma649236")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "CheatMenuByAma649236"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui

    -- АНИМАЦИИ

    local function tweenObject(object, duration, properties, style, direction)
        local info = TweenInfo.new(
            duration or 0.18,
            style or Enum.EasingStyle.Quad,
            direction or Enum.EasingDirection.Out
        )

        local tween = TweenService:Create(object, info, properties)
        tween:Play()

        return tween
    end

    local function addHoverAnimation(button)
        local scale = Instance.new("UIScale")
        scale.Scale = 1
        scale.Parent = button

        local stroke = button:FindFirstChildOfClass("UIStroke")

        button.MouseEnter:Connect(function()
            tweenObject(scale, 0.12, {
                Scale = 1.035
            })

            if stroke then
                tweenObject(stroke, 0.12, {
                    Thickness = 2.5,
                    Transparency = 0
                })
            end
        end)

        button.MouseLeave:Connect(function()
            tweenObject(scale, 0.15, {
                Scale = 1
            })

            if stroke then
                tweenObject(stroke, 0.15, {
                    Thickness = 1.5,
                    Transparency = 0.05
                })
            end
        end)

        button.MouseButton1Down:Connect(function()
            tweenObject(scale, 0.07, {
                Scale = 0.96
            })
        end)

        button.MouseButton1Up:Connect(function()
            tweenObject(scale, 0.1, {
                Scale = 1.035
            })
        end)

        return scale
    end

    local function forceWhiteText(obj)
        if obj:IsA("TextLabel")
            or obj:IsA("TextButton")
            or obj:IsA("TextBox") then

            obj.TextColor3 = WHITE
            obj.TextTransparency = 0
            obj.TextStrokeTransparency = 1

            if obj:IsA("TextBox") then
                obj.PlaceholderColor3 = WHITE
            end
        end
    end

    gui.DescendantAdded:Connect(forceWhiteText)

    local function corner(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius)
        c.Parent = obj
    end

    local function gradient(obj, color1, color2, rotation)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, color1 or C.purple),
            ColorSequenceKeypoint.new(1, color2 or C.blue)
        })
        g.Rotation = rotation or 0
        g.Parent = obj
        return g
    end

    local function outline(obj, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or C.purple
        s.Thickness = thickness or 1.5
        s.Transparency = 0.05
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = obj
        return s
    end

    local function makeLabel(parent, text, size, pos, fontSize, color)
        local l = Instance.new("TextLabel")
        l.Size = size
        l.Position = pos
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = WHITE
        l.TextTransparency = 0
        l.TextSize = fontSize or 14
        l.Font = Enum.Font.GothamBold
        l.TextStrokeTransparency = 1
        l.Parent = parent
        return l
    end

    local function makeButton(parent, text, icon, position, size, callback, danger)
        local b = Instance.new("TextButton")
        b.Size = size
        b.Position = position
        b.BackgroundColor3 = C.button1
        b.BorderSizePixel = 0
        b.Text = ""
        b.AutoButtonColor = false
        b.Parent = parent
        corner(b, 10)

        gradient(b, C.button1, C.button2, 0)
        outline(b, danger and C.purple or C.blue, 1.6)
        addHoverAnimation(b)

        makeLabel(
            b,
            icon or "",
            UDim2.fromOffset(35, 35),
            UDim2.new(0, 7, 0.5, -17),
            21,
            WHITE
        )

        local title = makeLabel(
            b,
            text,
            UDim2.new(1, -48, 1, 0),
            UDim2.fromOffset(43, 0),
            12,
            WHITE
        )
        title.TextXAlignment = Enum.TextXAlignment.Center

        b.MouseButton1Click:Connect(callback)
        return b
    end

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(52, 52)
    toggle.Position = UDim2.new(1, -65, 0.5, -26)
    toggle.BackgroundColor3 = C.panel1
    toggle.Text = "A"
    toggle.TextColor3 = WHITE
    toggle.TextTransparency = 0
    toggle.TextSize = 29
    toggle.TextStrokeTransparency = 1
    toggle.Font = Enum.Font.GothamBold
    toggle.AutoButtonColor = false
    toggle.Parent = gui
    corner(toggle, 26)
    gradient(toggle, C.purple, C.blue, 45)
    outline(toggle, C.blue, 2)
    addHoverAnimation(toggle)

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(430, 620)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.new(0.5, -225, 0.5, 0)
    panel.BackgroundColor3 = C.panel1
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = gui
    corner(panel, 19)
    gradient(panel, C.panel1, C.panel2, 35)
    outline(panel, C.purple, 2)

    local panelScale = Instance.new("UIScale")
    panelScale.Scale = 1
    panelScale.Parent = panel

    local extraPanel = Instance.new("Frame")
    extraPanel.Name = "ItemsWindow"
    extraPanel.Size = UDim2.fromOffset(430, 620)
    extraPanel.AnchorPoint = Vector2.new(0.5, 0.5)
    extraPanel.Position = UDim2.new(0.5, 225, 0.5, 0)
    extraPanel.BackgroundColor3 = C.panel1
    extraPanel.BorderSizePixel = 0
    extraPanel.Visible = false
    extraPanel.Parent = gui
    corner(extraPanel, 19)
    gradient(extraPanel, C.panel1, C.panel2, 35)
    outline(extraPanel, C.blue, 2)

    local extraPanelScale = Instance.new("UIScale")
    extraPanelScale.Scale = 1
    extraPanelScale.Parent = extraPanel

    local menuOpen = false
    local animationToken = 0

    local function setMenuVisible(visible)
        animationToken += 1
        local currentToken = animationToken

        menuOpen = visible

        if visible then
            panel.Visible = true
            extraPanel.Visible = true

            panelScale.Scale = 0.88
            extraPanelScale.Scale = 0.88

            tweenObject(panelScale, 0.22, {
                Scale = 1
            }, Enum.EasingStyle.Back)

            tweenObject(extraPanelScale, 0.25, {
                Scale = 1
            }, Enum.EasingStyle.Back)

            tweenObject(toggle, 0.15, {
                Rotation = 90
            })
        else
            tweenObject(panelScale, 0.16, {
                Scale = 0.88
            }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

            tweenObject(extraPanelScale, 0.16, {
                Scale = 0.88
            }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

            tweenObject(toggle, 0.15, {
                Rotation = 0
            })

            task.delay(0.18, function()
                if animationToken == currentToken and not menuOpen then
                    panel.Visible = false
                    extraPanel.Visible = false

                    panelScale.Scale = 1
                    extraPanelScale.Scale = 1
                end
            end)
        end
    end

    local function header(parent, title, subtitle, icon)
        makeLabel(
            parent, icon,
            UDim2.fromOffset(45, 45),
            UDim2.fromOffset(12, 8),
            29, WHITE
        )

        local t = makeLabel(
            parent, title,
            UDim2.new(1, -70, 0, 32),
            UDim2.fromOffset(58, 8),
            19, WHITE
        )
        t.TextXAlignment = Enum.TextXAlignment.Left

        local s = makeLabel(
            parent, subtitle,
            UDim2.new(1, -70, 0, 20),
            UDim2.fromOffset(58, 38),
            11, WHITE
        )
        s.TextXAlignment = Enum.TextXAlignment.Left

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, -24, 0, 2)
        line.Position = UDim2.fromOffset(12, 62)
        line.BorderSizePixel = 0
        line.BackgroundColor3 = C.purple
        line.Parent = parent
        gradient(line, C.purple, C.blue, 0)
    end

    header(panel, "AMA649236 MENU", "PLAYER CONTROL", "♛")
    header(extraPanel, "ITEM SELECTOR", "SERVER STORAGE", "◆")

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -12, 1, -76)
    scroll.Position = UDim2.fromOffset(6, 68)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = C.purple
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new()
    scroll.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 12)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 6)
    padding.PaddingBottom = UDim.new(0, 10)
    padding.Parent = scroll

    local target = player

    local choose = Instance.new("TextButton")
    choose.Size = UDim2.new(1, -18, 0, 42)
    choose.BackgroundColor3 = C.button1
    choose.TextColor3 = WHITE
    choose.TextTransparency = 0
    choose.TextSize = 14
    choose.TextStrokeTransparency = 1
    choose.Font = Enum.Font.GothamBold
    choose.Text = "♟   TARGET: " .. target.Name .. "   ▼"
    choose.LayoutOrder = 1
    choose.AutoButtonColor = false
    choose.Parent = scroll
    corner(choose, 10)
    gradient(choose, C.button1, C.button2, 0)
    outline(choose, C.blue, 1.5)
    addHoverAnimation(choose)

    choose.MouseButton1Click:Connect(function()
        local list = Players:GetPlayers()
        if #list == 0 then return end

        local index = table.find(list, target) or 0
        target = list[index % #list + 1]
        choose.Text = "♟   TARGET: " .. target.Name .. "   ▼"
    end)

    local order = 2

    local function makeCard(name, icon, height)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -18, 0, height)
        card.BackgroundColor3 = C.card1
        card.BorderSizePixel = 0
        card.LayoutOrder = order
        card.Parent = scroll
        corner(card, 13)
        gradient(card, C.card1, C.card2, 0)
        outline(card, C.purple, 1.4)

        makeLabel(
            card, icon,
            UDim2.fromOffset(30, 30),
            UDim2.fromOffset(9, 3),
            21, WHITE
        )

        local title = makeLabel(
            card, name,
            UDim2.new(1, -48, 0, 30),
            UDim2.fromOffset(43, 3),
            15, WHITE
        )
        title.TextXAlignment = Enum.TextXAlignment.Left

        order += 1
        return card
    end

    -- ИЗМЕНЕНИЕ БАЛАНСА

    local function balanceAction(stat, amount)
        if not target or target.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        local stats = target:FindFirstChild("leaderstats")
        if not stats then
            warn("leaderstats не найдены")
            return
        end

        local value = stats:FindFirstChild(stat)
        if not value then
            warn(stat .. " не найден")
            return
        end

        if stat == "Cash" and not value:IsA("NumberValue") then
            warn("Cash должен быть NumberValue")
            return
        end

        if stat == "Gifts" and not value:IsA("NumberValue") then
            warn("Gifts должен быть NumberValue")
            return
        end

        if amount == "RESET" then
            value.Value = 0
        else
            if typeof(amount) ~= "number" then return end

            if stat == "Gifts" then
                amount = math.floor(amount)
            end

            value.Value += amount
        end

        print("Изменён " .. stat .. " игрока " .. target.Name)
    end

    local balanceCard = makeCard("BALANCE CONTROL", "$", 380)
    local selectedStat = "Cash"
    local enteredDigits = ""

    local display = Instance.new("TextLabel")
    display.Size = UDim2.new(1, -20, 0, 42)
    display.Position = UDim2.fromOffset(10, 48)
    display.BackgroundColor3 = C.background
    display.TextColor3 = WHITE
    display.TextTransparency = 0
    display.TextSize = 21
    display.TextStrokeTransparency = 1
    display.Font = Enum.Font.GothamBold
    display.Text = "0"
    display.Parent = balanceCard
    corner(display, 8)
    outline(display, C.blue, 1.2)

    local function updateDisplay()
        display.Text = enteredDigits == "" and "0" or enteredDigits
    end

    local function padButton(text, x, y, width, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(width, 38)
        b.Position = UDim2.fromOffset(x, y)
        b.BackgroundColor3 = C.button1
        b.BorderSizePixel = 0
        b.TextColor3 = WHITE
        b.TextTransparency = 0
        b.TextSize = 15
        b.TextStrokeTransparency = 1
        b.Font = Enum.Font.GothamBold
        b.Text = text
        b.AutoButtonColor = false
        b.Parent = balanceCard
        corner(b, 8)
        gradient(b, C.button1, C.button2, 0)
        outline(b, C.blue, 1.2)
        addHoverAnimation(b)

        b.MouseButton1Click:Connect(callback)
        return b
    end

    padButton("◉  CASH", 10, 98, 180, function()
        selectedStat = "Cash"
        updateDisplay()
    end)

    padButton("GIFTS", 204, 98, 180, function()
        selectedStat = "Gifts"
        updateDisplay()
    end)

    local keys = {
        "1", "2", "3",
        "4", "5", "6",
        "7", "8", "9",
        ".", "0", "⌫"
    }

    for i, key in ipairs(keys) do
        local index = i - 1
        local column = index % 3
        local row = math.floor(index / 3)

        padButton(
            key,
            10 + column * 128,
            150 + row * 43,
            116,
            function()
                if key == "⌫" then
                    enteredDigits = enteredDigits:sub(1, -2)
                elseif key == "." then
                    if selectedStat == "Cash"
                        and not enteredDigits:find("%.") then
                        enteredDigits = enteredDigits == ""
                            and "0." or enteredDigits .. "."
                    end
                else
                    enteredDigits ..= key
                end
                updateDisplay()
            end
        )
    end

    padButton("▤  CLEAR", 10, 324, 180, function()
        enteredDigits = ""
        updateDisplay()
    end)

    padButton("＋  ADD", 204, 324, 180, function()
        local amount = tonumber(enteredDigits)

        if not amount or amount < 0
            or amount ~= amount or amount == math.huge then
            warn("Введите корректное число")
            return
        end

        balanceAction(selectedStat, amount)
        enteredDigits = ""
        updateDisplay()
    end)

    local reset = makeCard("RESET BALANCE", "↻", 85)

    makeButton(
        reset, "RESET CASH", "▤",
        UDim2.fromOffset(10, 40),
        UDim2.new(0.5, -15, 0, 38),
        function()
            balanceAction("Cash", "RESET")
        end, true
    )

    makeButton(
        reset, "RESET GIFTS", "🎁",
        UDim2.new(0.5, 5, 0, 40),
        UDim2.new(0.5, -15, 0, 38),
        function()
            balanceAction("Gifts", "RESET")
        end, true
    )

    -- СПИСОК ПРЕДМЕТОВ ПО ПАПКАМ

    local itemList = Instance.new("ScrollingFrame")
    itemList.Size = UDim2.new(1, -24, 0, 281)
    itemList.Position = UDim2.fromOffset(12, 72)
    itemList.BackgroundColor3 = C.background
    itemList.BorderSizePixel = 0
    itemList.ScrollBarThickness = 4
    itemList.ScrollBarImageColor3 = C.blue
    itemList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    itemList.CanvasSize = UDim2.new()
    itemList.Parent = extraPanel
    corner(itemList, 10)
    outline(itemList, C.purple, 1.3)

    local itemLayout = Instance.new("UIListLayout")
    itemLayout.Padding = UDim.new(0, 6)
    itemLayout.SortOrder = Enum.SortOrder.LayoutOrder
    itemLayout.Parent = itemList

    local itemPadding = Instance.new("UIPadding")
    itemPadding.PaddingTop = UDim.new(0, 7)
    itemPadding.PaddingBottom = UDim.new(0, 7)
    itemPadding.PaddingLeft = UDim.new(0, 7)
    itemPadding.PaddingRight = UDim.new(0, 7)
    itemPadding.Parent = itemList

    local selectedTool = nil
    local folderGroups = {}

    local selectedLabel = Instance.new("TextLabel")
    selectedLabel.Size = UDim2.new(1, -24, 0, 38)
    selectedLabel.Position = UDim2.fromOffset(12, 365)
    selectedLabel.BackgroundColor3 = C.card1
    selectedLabel.TextColor3 = WHITE
    selectedLabel.TextTransparency = 0
    selectedLabel.TextSize = 13
    selectedLabel.TextStrokeTransparency = 1
    selectedLabel.Font = Enum.Font.GothamBold
    selectedLabel.Text = "◆  SELECTED: NONE"
    selectedLabel.Parent = extraPanel
    corner(selectedLabel, 8)
    gradient(selectedLabel, C.card1, C.card2, 0)
    outline(selectedLabel, C.blue, 1.2)

    local function giveTool(source)
        local recipient = target

        if not recipient or recipient.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        if not source or not source:IsA("Tool")
            or not source:IsDescendantOf(ServerStorage) then
            warn("Предмет больше не найден в ServerStorage")
            return
        end

        local backpack = recipient:FindFirstChildOfClass("Backpack")
        if not backpack then
            warn("Backpack не найден")
            return
        end

        local item = source:Clone()
        item.Parent = backpack

        print("Выдан предмет " .. item.Name .. " игроку " .. recipient.Name)
    end

    local function clearItemList()
        for _, child in ipairs(itemList:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end
    end

    local function getFolderPath(tool)
        local folders = {}
        local current = tool.Parent

        while current and current ~= ServerStorage do
            if current:IsA("Folder") then
                table.insert(folders, 1, current.Name)
            end

            current = current.Parent
        end

        if #folders == 0 then
            return "БЕЗ ПАПКИ"
        end

        return table.concat(folders, " / ")
    end

    local function renderTools()
        clearItemList()

        local folderNames = {}

        for folderName in pairs(folderGroups) do
            table.insert(folderNames, folderName)
        end

        table.sort(folderNames)

        local order = 0

        for _, folderName in ipairs(folderNames) do
            order += 1

            local headerLabel = Instance.new("TextLabel")
            headerLabel.Size = UDim2.new(1, -4, 0, 30)
            headerLabel.BackgroundColor3 = C.panel2
            headerLabel.BorderSizePixel = 0
            headerLabel.Text = "📁  " .. folderName
            headerLabel.TextColor3 = WHITE
            headerLabel.TextSize = 12
            headerLabel.TextStrokeTransparency = 1
            headerLabel.Font = Enum.Font.GothamBold
            headerLabel.TextXAlignment = Enum.TextXAlignment.Left
            headerLabel.LayoutOrder = order
            headerLabel.Parent = itemList
            corner(headerLabel, 7)
            outline(headerLabel, C.purple, 1)

            for _, tool in ipairs(folderGroups[folderName]) do
                if tool.Parent and tool:IsDescendantOf(ServerStorage) then
                    order += 1

                    local capturedTool = tool

                    local button = Instance.new("TextButton")
                    button.Size = UDim2.new(1, -4, 0, 36)
                    button.BackgroundColor3 = C.button1
                    button.BorderSizePixel = 0
                    button.Text = "◆   " .. capturedTool.Name
                    button.TextColor3 = WHITE
                    button.TextTransparency = 0
                    button.TextSize = 12
                    button.TextStrokeTransparency = 1
                    button.Font = Enum.Font.GothamBold
                    button.TextXAlignment = Enum.TextXAlignment.Left
                    button.LayoutOrder = order
                    button.AutoButtonColor = false
                    button.Parent = itemList
                    corner(button, 7)
                    gradient(button, C.button1, C.button2, 0)
                    outline(button, C.blue, 1)
                    addHoverAnimation(button)

                    button.MouseButton1Click:Connect(function()
                        selectedTool = capturedTool
                        selectedLabel.Text = "◆  SELECTED: " .. capturedTool.Name

                        for _, other in ipairs(itemList:GetChildren()) do
                            if other:IsA("TextButton") then
                                local otherGradient = other:FindFirstChildOfClass("UIGradient")

                                if otherGradient then
                                    otherGradient.Color =
                                        ColorSequence.new(C.button1, C.button2)
                                end
                            end
                        end

                        local selectedGradient =
                            button:FindFirstChildOfClass("UIGradient")

                        if selectedGradient then
                            selectedGradient.Color =
                                ColorSequence.new(C.selected1, C.selected2)
                        end
                    end)
                end
            end
        end

        if #folderNames == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, -4, 0, 38)
            empty.BackgroundTransparency = 1
            empty.Text = "NO TOOLS FOUND"
            empty.TextColor3 = WHITE
            empty.TextSize = 12
            empty.Font = Enum.Font.Gotham
            empty.Parent = itemList
        end
    end

    local function scanTools()
        folderGroups = {}

        local allTools = {}

        for _, object in ipairs(ServerStorage:GetDescendants()) do
            if object:IsA("Tool") then
                table.insert(allTools, object)
            end
        end

        table.sort(allTools, function(a, b)
            return a:GetFullName():lower() < b:GetFullName():lower()
        end)

        local seenNames = {}

        for _, tool in ipairs(allTools) do
            local nameKey = tool.Name:lower()

            if not seenNames[nameKey] then
                seenNames[nameKey] = true

                local folderName = getFolderPath(tool)

                if not folderGroups[folderName] then
                    folderGroups[folderName] = {}
                end

                table.insert(folderGroups[folderName], tool)
            end
        end

        selectedTool = nil
        selectedLabel.Text = "◆  SELECTED: NONE"

        renderTools()

        local count = 0

        for _, tools in pairs(folderGroups) do
            count += #tools
        end

        print("Найдено уникальных Tool: " .. count)
    end

    local function makeItemActionButton(text, icon, y, callback, danger)
        return makeButton(
            extraPanel,
            text,
            icon,
            UDim2.fromOffset(12, y),
            UDim2.new(1, -24, 0, 42),
            callback,
            danger
        )
    end

    makeItemActionButton("GIVE SELECTED ITEM", "🎁", 413, function()
        if not selectedTool then
            warn("Сначала выбери предмет")
            return
        end

        giveTool(selectedTool)
    end)

    makeItemActionButton("REFRESH ITEM LIST", "↻", 461, scanTools)

    makeItemActionButton("GIVE SPELL BOOK", "▤", 509, function()
        local recipient = target

        if not recipient or recipient.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        local success, asset = pcall(function()
            return InsertService:LoadAsset(49491736)
        end)

        if not success or not asset then
            warn("Не удалось загрузить предмет 49491736")
            return
        end

        local item = asset:GetChildren()[1]

        if item then
            item.Parent = recipient:WaitForChild("Backpack")
            print("Предмет выдан игроку: " .. recipient.Name)
        end

        asset:Destroy()
    end)

    -- SCREAMER

    local function triggerScreamer()
        local recipient = target

        if not recipient or recipient.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        if activeScreamers[recipient] then
            warn("SCREAMER уже запущен")
            return
        end

        local recipientGui = recipient:FindFirstChildOfClass("PlayerGui")
        if not recipientGui then return end

        activeScreamers[recipient] = true

        local character = recipient.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.Health = 0
        end

        local overlay = Instance.new("ScreenGui")
        overlay.Name = "AmaScreamerEffect"
        overlay.IgnoreGuiInset = true
        overlay.DisplayOrder = 10000
        overlay.ResetOnSpawn = false
        overlay.Parent = recipientGui

        local bg = Instance.new("Frame")
        bg.Size = UDim2.fromScale(1, 1)
        bg.BackgroundColor3 = Color3.fromRGB(3, 2, 8)
        bg.BorderSizePixel = 0
        bg.Parent = overlay

        local head = Instance.new("Frame")
        head.Size = UDim2.fromScale(0.43, 0.88)
        head.Position = UDim2.fromScale(0.285, 0.06)
        head.Rotation = -3
        head.BackgroundColor3 = Color3.fromRGB(80, 68, 91)
        head.BorderSizePixel = 0
        head.Parent = bg
        corner(head, 100)

        gradient(
            head,
            Color3.fromRGB(105, 91, 119),
            Color3.fromRGB(24, 18, 34),
            90
        )

        local function facePart(parent, size, pos, color, rotation, radius)
            local p = Instance.new("Frame")
            p.Size = size
            p.Position = pos
            p.Rotation = rotation or 0
            p.BackgroundColor3 = color
            p.BorderSizePixel = 0
            p.Parent = parent
            corner(p, radius or 10)
            return p
        end

        facePart(
            head,
            UDim2.fromScale(0.72, 0.13),
            UDim2.fromScale(0.14, 0.08),
            Color3.fromRGB(39, 29, 49),
            -4,
            40
        )

        facePart(
            head,
            UDim2.fromScale(0.27, 0.23),
            UDim2.fromScale(0.02, 0.43),
            Color3.fromRGB(42, 30, 53),
            12,
            35
        )

        facePart(
            head,
            UDim2.fromScale(0.27, 0.23),
            UDim2.fromScale(0.71, 0.43),
            Color3.fromRGB(35, 25, 48),
            -12,
            35
        )

        local socket1 = facePart(
            head,
            UDim2.fromScale(0.37, 0.19),
            UDim2.fromScale(0.07, 0.24),
            Color3.fromRGB(12, 7, 19),
            -10,
            45
        )

        local socket2 = facePart(
            head,
            UDim2.fromScale(0.37, 0.19),
            UDim2.fromScale(0.56, 0.24),
            Color3.fromRGB(9, 5, 16),
            10,
            45
        )

        facePart(
            socket1,
            UDim2.fromScale(0.84, 0.68),
            UDim2.fromScale(0.08, 0.16),
            Color3.fromRGB(3, 2, 8),
            0,
            40
        )

        facePart(
            socket2,
            UDim2.fromScale(0.84, 0.68),
            UDim2.fromScale(0.08, 0.16),
            Color3.fromRGB(3, 2, 8),
            0,
            40
        )

        facePart(
            socket1,
            UDim2.fromScale(0.09, 0.17),
            UDim2.fromScale(0.47, 0.39),
            WHITE,
            0,
            100
        )

        facePart(
            socket2,
            UDim2.fromScale(0.09, 0.17),
            UDim2.fromScale(0.43, 0.39),
            WHITE,
            0,
            100
        )

        facePart(
            head,
            UDim2.fromScale(0.16, 0.27),
            UDim2.fromScale(0.42, 0.39),
            Color3.fromRGB(35, 25, 45),
            3,
            20
        )

        facePart(
            head,
            UDim2.fromScale(0.23, 0.08),
            UDim2.fromScale(0.37, 0.59),
            Color3.fromRGB(19, 12, 27),
            0,
            20
        )

        local mouthShadow = facePart(
            head,
            UDim2.fromScale(0.76, 0.25),
            UDim2.fromScale(0.12, 0.66),
            Color3.fromRGB(25, 5, 17),
            2,
            35
        )

        local mouth = facePart(
            mouthShadow,
            UDim2.fromScale(0.91, 0.76),
            UDim2.fromScale(0.045, 0.12),
            Color3.fromRGB(3, 1, 6),
            0,
            35
        )

        facePart(
            mouth,
            UDim2.fromScale(0.84, 0.55),
            UDim2.fromScale(0.08, 0.35),
            Color3.fromRGB(24, 3, 14),
            0,
            30
        )

        for i = 1, 11 do
            local tooth = Instance.new("Frame")
            tooth.Size = UDim2.fromScale(0.065, 0.32)
            tooth.Position = UDim2.fromScale(
                0.015 + (i - 1) * 0.092,
                0.02
            )
            tooth.Rotation = (i % 2 == 0) and 7 or -6
            tooth.BackgroundColor3 = Color3.fromRGB(225, 220, 230)
            tooth.BorderSizePixel = 0
            tooth.Parent = mouth
            corner(tooth, 5)
        end

        for i = 1, 9 do
            local tooth = Instance.new("Frame")
            tooth.Size = UDim2.fromScale(0.07, 0.25)
            tooth.Position = UDim2.fromScale(
                0.07 + (i - 1) * 0.105,
                0.73
            )
            tooth.Rotation = (i % 2 == 0) and -5 or 5
            tooth.BackgroundColor3 = Color3.fromRGB(190, 182, 199)
            tooth.BorderSizePixel = 0
            tooth.Parent = mouth
            corner(tooth, 4)
        end

        for i = 1, 10 do
            local mark = Instance.new("Frame")
            mark.Size = UDim2.fromScale(
                0.018,
                0.07 + (i % 3) * 0.025
            )
            mark.Position = UDim2.fromScale(
                0.06 + (i * 0.091) % 0.86,
                0.08 + (i * 0.13) % 0.77
            )
            mark.Rotation = i * 19
            mark.BackgroundColor3 = Color3.fromRGB(24, 15, 34)
            mark.BorderSizePixel = 0
            mark.Parent = head
        end

        local sound = Instance.new("Sound")
        sound.Name = "AmaScreamerSound"
        sound.SoundId = SCREAMER_SOUND_ID
        sound.Volume = SCREAMER_VOLUME
        sound.Parent = recipientGui

        local success, err = pcall(function()
            sound:Play()
        end)

        if not success then
            warn("Не удалось запустить звук: " .. tostring(err))
        end

        task.delay(SCREAMER_DURATION, function()
            if overlay and overlay.Parent then
                overlay:Destroy()
            end
        end)

        task.delay(SCREAMER_SOUND_DURATION, function()
            if sound and sound.Parent then
                sound:Stop()
                sound:Destroy()
            end

            activeScreamers[recipient] = nil
        end)

        print("SCREAMER запущен для " .. recipient.Name)
    end

    makeItemActionButton("SCREAMER", "☠", 557, triggerScreamer, true)

    scanTools()

    toggle.MouseButton1Click:Connect(function()
        setMenuVisible(not menuOpen)
    end)

    print("AMA649236 MENU LOADED FOR " .. player.Name)
end

local executor = Players:FindFirstChild(EXECUTOR_NAME)

if executor and table.find(ADMINS, EXECUTOR_NAME) then
    task.spawn(createMenu, executor)
else
    warn("Неверный ник или нет прав администратора")
end

print("AMA649236 ADMIN MENU LOADED!")
