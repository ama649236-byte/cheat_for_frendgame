
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local InsertService = game:GetService("InsertService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local ADMINS = {"ama649236", "DRVDEVSky"}
local EXECUTOR_NAME = "ama649236"

local SCREAMER_SOUND_ID = "rbxassetid://129556228296689"
local SCREAMER_VOLUME = 0.9
local SCREAMER_DURATION = 1
local SCREAMER_SOUND_DURATION = 3.5

local activeScreamers = {}
local WHITE = Color3.fromRGB(255, 255, 255)

local C = {
    background = Color3.fromRGB(17, 20, 43),
    panel1 = Color3.fromRGB(75, 43, 145),
    panel2 = Color3.fromRGB(30, 95, 175),
    card1 = Color3.fromRGB(57, 43, 112),
    card2 = Color3.fromRGB(31, 83, 145),
    purple = Color3.fromRGB(195, 145, 255),
    blue = Color3.fromRGB(110, 185, 255),
    button1 = Color3.fromRGB(135, 80, 225),
    button2 = Color3.fromRGB(48, 125, 225),
    red = Color3.fromRGB(135, 80, 225)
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

    local function tween(obj, duration, props, style)
        local t = TweenService:Create(
            obj,
            TweenInfo.new(
                duration or 0.18,
                style or Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            ),
            props
        )
        t:Play()
        return t
    end

    local function corner(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 10)
        c.Parent = obj
    end

    local function stroke(obj, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or C.blue
        s.Thickness = thickness or 1.5
        s.Transparency = 0.08
        s.Parent = obj
        return s
    end

    local function addGradient(obj, first, second, rotation)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(first, second)
        g.Rotation = rotation or 35
        g.Parent = obj
        return g
    end

    local function surfaceGradient(obj, first, second, rotation)
        return addGradient(obj, first, second, rotation)
    end

    local function label(parent, text, size, pos, fontSize, alignment)
        local l = Instance.new("TextLabel")
        l.Size = size
        l.Position = pos
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = WHITE
        l.TextSize = fontSize or 13
        l.Font = Enum.Font.GothamBold
        l.TextWrapped = true
        l.TextXAlignment = alignment or Enum.TextXAlignment.Left
        l.TextStrokeTransparency = 1
        l.Parent = parent
        return l
    end

    local function hover(button)
        local scale = Instance.new("UIScale")
        scale.Parent = button

        button.MouseEnter:Connect(function()
            tween(scale, 0.12, {Scale = 1.035})
        end)

        button.MouseLeave:Connect(function()
            tween(scale, 0.12, {Scale = 1})
        end)

        button.MouseButton1Down:Connect(function()
            tween(scale, 0.07, {Scale = 0.96})
        end)

        button.MouseButton1Up:Connect(function()
            tween(scale, 0.1, {Scale = 1.035})
        end)
    end

    -- КНОПКА: ГРАДИЕНТ НА ФОНЕ, ТЕКСТ ОТДЕЛЬНО

    local function makeButton(parent, text, size, pos, callback, color)
        local b = Instance.new("TextButton")
        b.Size = size
        b.Position = pos
        b.BackgroundTransparency = 1
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = WHITE
        b.TextSize = 12
        b.TextWrapped = true
        b.TextStrokeTransparency = 1
        b.Font = Enum.Font.GothamBold
        b.AutoButtonColor = false
        b.ClipsDescendants = true
        b.Parent = parent

        corner(b, 9)

        local background = Instance.new("Frame")
        background.Name = "GradientBackground"
        background.Size = UDim2.fromScale(1, 1)
        background.Position = UDim2.fromScale(0, 0)
        background.BackgroundColor3 = C.button1
        background.BorderSizePixel = 0
        background.ZIndex = b.ZIndex - 1
        background.Parent = b

        corner(background, 9)
        addGradient(background, C.button1, C.button2, 0)
        stroke(background, C.blue, 1.3)

        hover(b)
        b.MouseButton1Click:Connect(callback)

        return b
    end

    -- КНОПКА ОТКРЫТИЯ A: НЕ ИЗМЕНЕНА

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(54, 54)
    toggle.Position = UDim2.new(1, -70, 0.5, -27)
    toggle.BackgroundColor3 = C.panel1
    toggle.Text = "A"
    toggle.TextColor3 = WHITE
    toggle.TextSize = 29
    toggle.TextStrokeTransparency = 1
    toggle.Font = Enum.Font.GothamBold
    toggle.AutoButtonColor = false
    toggle.Parent = gui

    corner(toggle, 27)
    addGradient(toggle, C.purple, C.blue, 45)
    stroke(toggle, C.blue, 2)
    hover(toggle)

    -- ОСНОВНАЯ ПАНЕЛЬ

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(700, 620)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.BackgroundColor3 = C.background
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = gui

    corner(panel, 18)
    surfaceGradient(panel, C.panel1, C.panel2, 35)
    stroke(panel, C.blue, 1.5)

    local panelScale = Instance.new("UIScale")
    panelScale.Parent = panel

    local menuOpen = false
    local animationToken = 0

    local function setMenuVisible(visible)
        animationToken += 1
        local token = animationToken
        menuOpen = visible

        if visible then
            panel.Visible = true
            panelScale.Scale = 0.88
            tween(panelScale, 0.23, {Scale = 1}, Enum.EasingStyle.Back)
            tween(toggle, 0.15, {Rotation = 90})
        else
            tween(panelScale, 0.16, {Scale = 0.88})
            tween(toggle, 0.15, {Rotation = 0})

            task.delay(0.18, function()
                if animationToken == token and not menuOpen then
                    panel.Visible = false
                    panelScale.Scale = 1
                end
            end)
        end
    end

    -- БОКОВАЯ ПАНЕЛЬ

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 155, 1, -20)
    sidebar.Position = UDim2.fromOffset(10, 10)
    sidebar.BackgroundColor3 = C.panel1
    sidebar.BorderSizePixel = 0
    sidebar.Parent = panel

    corner(sidebar, 13)
    surfaceGradient(sidebar, C.panel1, C.panel2, 90)
    stroke(sidebar, C.purple, 1)

    label(
        sidebar,
        "AMA649236",
        UDim2.new(1, -16, 0, 32),
        UDim2.fromOffset(10, 13),
        17
    )

    label(
        sidebar,
        "CONTROL PANEL",
        UDim2.new(1, -16, 0, 20),
        UDim2.fromOffset(10, 42),
        9
    )

    local sidebarLine = Instance.new("Frame")
    sidebarLine.Size = UDim2.new(1, -20, 0, 2)
    sidebarLine.Position = UDim2.fromOffset(10, 70)
    sidebarLine.BorderSizePixel = 0
    sidebarLine.BackgroundColor3 = C.blue
    sidebarLine.Parent = sidebar

    surfaceGradient(sidebarLine, C.purple, C.blue, 0)

    -- ПРАВАЯ ОБЛАСТЬ

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -185, 1, -20)
    content.Position = UDim2.fromOffset(175, 10)
    content.BackgroundTransparency = 1
    content.Parent = panel

    label(
        content,
        "WELCOME BACK, " .. player.DisplayName .. "!",
        UDim2.new(1, -10, 0, 35),
        UDim2.fromOffset(5, 5),
        19
    )

    label(
        content,
        "Добро пожаловать в панель управления",
        UDim2.new(1, -10, 0, 22),
        UDim2.fromOffset(5, 37),
        11
    )

    local pages = {}

    local function createPage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name
        page.Size = UDim2.new(1, -5, 1, -82)
        page.Position = UDim2.fromOffset(3, 75)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 4
        page.ScrollBarImageColor3 = C.blue
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new()
        page.Visible = false
        page.Parent = content

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 9)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page

        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 5)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.Parent = page

        pages[name] = page
        return page
    end

    local mainPage = createPage("MAIN")
    local playerPage = createPage("PLAYER")
    local serverPage = createPage("SERVER")
    local itemsPage = createPage("ITEMS")

    local function showPage(name)
        for pageName, page in pairs(pages) do
            page.Visible = pageName == name
        end
    end

    -- НАВИГАЦИЯ

    local navButtons = {}

    local function navButton(text, icon, y, pageName)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -12, 0, 42)
        b.Position = UDim2.fromOffset(6, y)
        b.BackgroundTransparency = 1
        b.BorderSizePixel = 0
        b.Text = icon .. "   " .. text
        b.TextColor3 = WHITE
        b.TextSize = 12
        b.TextStrokeTransparency = 1
        b.Font = Enum.Font.GothamBold
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.Parent = sidebar

        corner(b, 9)

        local background = Instance.new("Frame")
        background.Name = "GradientBackground"
        background.Size = UDim2.fromScale(1, 1)
        background.BackgroundColor3 = C.button1
        background.BackgroundTransparency = 0
        background.BorderSizePixel = 0
        background.ZIndex = b.ZIndex - 1
        background.Parent = b

        corner(background, 9)
        addGradient(background, C.button1, C.button2, 0)
        stroke(background, C.blue, 1)

        local scale = Instance.new("UIScale")
        scale.Parent = b

        b.MouseEnter:Connect(function()
            tween(scale, 0.12, {Scale = 1.04})
        end)

        b.MouseLeave:Connect(function()
            tween(scale, 0.12, {Scale = 1})
        end)

        b.MouseButton1Click:Connect(function()
            showPage(pageName)

            for name, button in pairs(navButtons) do
                local bg = button:FindFirstChild("GradientBackground")
                if bg then
                    bg.BackgroundTransparency = name == pageName and 0 or 0.25
                end
            end
        end)

        navButtons[pageName] = b
        return b
    end

    navButton("Главная", "⌂", 90, "MAIN")
    navButton("Игрок", "♟", 140, "PLAYER")
    navButton("Сервер", "◆", 190, "SERVER")
    navButton("Предметы", "▤", 240, "ITEMS")

    label(
        sidebar,
        "AMA MENU  •  v2",
        UDim2.new(1, -15, 0, 25),
        UDim2.fromOffset(10, 550),
        9
    )

    -- ВЫБОР ИГРОКА

    local target = player
    local targetButton
    local updatePlayerInfo

    targetButton = makeButton(
        mainPage,
        "♟  TARGET: " .. target.Name .. "  ▼",
        UDim2.new(1, -5, 0, 42),
        UDim2.new(),
        function()
            local list = Players:GetPlayers()
            if #list == 0 then return end

            local index = table.find(list, target) or 0
            target = list[index % #list + 1]

            targetButton.Text = "♟  TARGET: " .. target.Name .. "  ▼"

            if updatePlayerInfo then
                updatePlayerInfo()
            end
        end
    )
    targetButton.LayoutOrder = 1

    -- ИНФОРМАЦИОННЫЕ КАРТОЧКИ

    local function infoCard(parent, title)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -5, 0, 155)
        card.BackgroundColor3 = C.card1
        card.BorderSizePixel = 0
        card.Parent = parent

        corner(card, 11)
        surfaceGradient(card, C.card1, C.card2, 35)
        stroke(card, C.blue, 1)

        label(
            card,
            title,
            UDim2.new(1, -20, 0, 27),
            UDim2.fromOffset(10, 7),
            14
        )

        local value = label(
            card,
            "Загрузка...",
            UDim2.new(1, -20, 1, -40),
            UDim2.fromOffset(10, 38),
            12
        )

        value.Font = Enum.Font.Gotham
        value.TextYAlignment = Enum.TextYAlignment.Top

        return value
    end

    local playerInfo = infoCard(playerPage, "♟  PLAYER INFORMATION")
    local serverInfo = infoCard(serverPage, "◆  SERVER INFORMATION")

    updatePlayerInfo = function()
        if not target or target.Parent ~= Players then
            playerInfo.Text = "Игрок не найден"
            return
        end

        local character = target.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        local health = humanoid and math.floor(humanoid.Health) or "нет персонажа"
        local maxHealth = humanoid and math.floor(humanoid.MaxHealth) or "-"

        local stats = target:FindFirstChild("leaderstats")
        local cash = stats and stats:FindFirstChild("Cash")
        local gifts = stats and stats:FindFirstChild("Gifts")

        playerInfo.Text =
            "Ник: " .. target.Name ..
            "\nИмя: " .. target.DisplayName ..
            "\nUserId: " .. target.UserId ..
            "\nВозраст аккаунта: " .. target.AccountAge .. " дней" ..
            "\nЗдоровье: " .. health .. " / " .. maxHealth ..
            "\nCash: " .. (cash and tostring(cash.Value) or "нет данных") ..
            "\nGifts: " .. (gifts and tostring(gifts.Value) or "нет данных")
    end

    local serverStart = os.clock()

    local function updateServerInfo()
        local elapsed = math.floor(os.clock() - serverStart)
        local h = math.floor(elapsed / 3600)
        local m = math.floor((elapsed % 3600) / 60)
        local s = elapsed % 60

        serverInfo.Text =
            "Игроков: " .. #Players:GetPlayers() ..
            "\nМаксимум: " .. Players.MaxPlayers ..
            "\nPlaceId: " .. game.PlaceId ..
            "\nJobId: " .. (game.JobId ~= "" and game.JobId or "Studio") ..
            "\nВремя работы скрипта: " ..
            string.format("%02d:%02d:%02d", h, m, s) ..
            "\nТип сервера: " .. (RunService:IsStudio() and "Studio" or "Live")
    end

    -- КАЛЬКУЛЯТОР

    local selectedStat = "Cash"
    local enteredDigits = ""

    local display = Instance.new("TextLabel")
    display.Size = UDim2.new(1, -5, 0, 43)
    display.BackgroundColor3 = C.card1
    display.Text = "0"
    display.TextColor3 = WHITE
    display.TextSize = 21
    display.TextStrokeTransparency = 1
    display.Font = Enum.Font.GothamBold
    display.LayoutOrder = 2
    display.Parent = mainPage

    corner(display, 8)
    surfaceGradient(display, C.card1, C.card2, 0)
    stroke(display, C.blue, 1)

    local statLabel = label(
        mainPage,
        "ВЫБРАНО: CASH",
        UDim2.new(1, -5, 0, 22),
        UDim2.new(),
        11
    )
    statLabel.LayoutOrder = 3

    local function updateDisplay()
        display.Text = enteredDigits == "" and "0" or enteredDigits
        statLabel.Text = "ВЫБРАНО: " .. string.upper(selectedStat)
    end

    local function balanceAction(stat, amount)
        if not target or target.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        local stats = target:FindFirstChild("leaderstats")
        local value = stats and stats:FindFirstChild(stat)

        if not value
            or not (value:IsA("NumberValue") or value:IsA("IntValue")) then
            warn(stat .. " должен быть NumberValue или IntValue")
            return
        end

        if amount == "RESET" then
            value.Value = 0
        elseif typeof(amount) == "number" then
            if stat == "Gifts" then
                amount = math.floor(amount)
            end

            value.Value += amount
        end

        updatePlayerInfo()
    end

    local function mainButton(text, order, callback, color)
        local button = makeButton(
            mainPage,
            text,
            UDim2.new(1, -5, 0, 38),
            UDim2.new(),
            callback,
            color
        )

        button.LayoutOrder = order
        return button
    end

    mainButton("CASH", 4, function()
        selectedStat = "Cash"
        updateDisplay()
    end)

    mainButton("GIFTS", 5, function()
        selectedStat = "Gifts"
        updateDisplay()
    end)

    -- ЦИФРОВАЯ КЛАВИАТУРА

    local keypad = Instance.new("Frame")
    keypad.Size = UDim2.new(1, -5, 0, 165)
    keypad.BackgroundTransparency = 1
    keypad.LayoutOrder = 6
    keypad.Parent = mainPage

    local keys = {
        "1", "2", "3",
        "4", "5", "6",
        "7", "8", "9",
        ".", "0", "⌫"
    }

    for i, key in ipairs(keys) do
        local index = i - 1
        local col = index % 3
        local row = math.floor(index / 3)

        makeButton(
            keypad,
            key,
            UDim2.fromOffset(135, 36),
            UDim2.fromOffset(col * 145, row * 42),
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
                    if #enteredDigits < 12 then
                        enteredDigits ..= key
                    end
                end

                updateDisplay()
            end
        )
    end

    mainButton("＋ ADD " .. selectedStat, 7, function()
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

    mainButton("CLEAR INPUT", 8, function()
        enteredDigits = ""
        updateDisplay()
    end)

    mainButton("RESET CASH", 9, function()
        balanceAction("Cash", "RESET")
    end, C.red)

    mainButton("RESET GIFTS", 10, function()
        balanceAction("Gifts", "RESET")
    end, C.red)

    -- ПРЕДМЕТЫ

    local itemList = Instance.new("ScrollingFrame")
    itemList.Size = UDim2.new(1, -5, 0, 290)
    itemList.BackgroundColor3 = C.background
    itemList.BorderSizePixel = 0
    itemList.ScrollBarThickness = 4
    itemList.ScrollBarImageColor3 = C.blue
    itemList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    itemList.CanvasSize = UDim2.new()
    itemList.LayoutOrder = 1
    itemList.Parent = itemsPage

    corner(itemList, 9)
    surfaceGradient(itemList, C.background, C.card2, 35)
    stroke(itemList, C.blue, 1)

    local itemLayout = Instance.new("UIListLayout")
    itemLayout.Padding = UDim.new(0, 5)
    itemLayout.SortOrder = Enum.SortOrder.LayoutOrder
    itemLayout.Parent = itemList

    local itemPadding = Instance.new("UIPadding")
    itemPadding.PaddingTop = UDim.new(0, 6)
    itemPadding.PaddingLeft = UDim.new(0, 6)
    itemPadding.PaddingRight = UDim.new(0, 6)
    itemPadding.PaddingBottom = UDim.new(0, 6)
    itemPadding.Parent = itemList

    local selectedTool
    local folderGroups = {}

    local selectedLabel = label(
        itemsPage,
        "SELECTED: NONE",
        UDim2.new(1, -5, 0, 27),
        UDim2.new(),
        12
    )
    selectedLabel.LayoutOrder = 2

    local function giveTool(source)
        if not target or target.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        if not source or not source:IsA("Tool")
            or not source:IsDescendantOf(ServerStorage) then

            warn("Предмет не найден")
            return
        end

        local backpack = target:FindFirstChildOfClass("Backpack")
        if not backpack then return end

        source:Clone().Parent = backpack
        print("Предмет выдан игроку " .. target.Name)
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
            table.insert(folders, 1, current.Name)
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

        table.sort(folderNames, function(a, b)
            return a:lower() < b:lower()
        end)

        local order = 0
        local renderedCount = 0

        for _, folderName in ipairs(folderNames) do
            local matching = {}

            for _, tool in ipairs(folderGroups[folderName]) do
                if tool.Parent and tool:IsDescendantOf(ServerStorage) then
                    table.insert(matching, tool)
                end
            end

            table.sort(matching, function(a, b)
                return a.Name:lower() < b.Name:lower()
            end)

            if #matching > 0 then
                order += 1

                local header = Instance.new("TextLabel")
                header.Size = UDim2.new(1, -4, 0, 28)
                header.BackgroundColor3 = C.panel2
                header.Text = "📁  " .. folderName
                header.TextColor3 = WHITE
                header.TextSize = 11
                header.TextStrokeTransparency = 1
                header.Font = Enum.Font.GothamBold
                header.LayoutOrder = order
                header.Parent = itemList

                corner(header, 6)
                surfaceGradient(header, C.purple, C.blue, 0)

                renderedCount += 1

                for _, tool in ipairs(matching) do
                    order += 1

                    local capturedTool = tool

                    local button = makeButton(
                        itemList,
                        "◆  " .. capturedTool.Name,
                        UDim2.new(1, -4, 0, 34),
                        UDim2.new(),
                        function()
                            selectedTool = capturedTool
                            selectedLabel.Text =
                                "SELECTED: " .. capturedTool.Name
                        end
                    )

                    button.LayoutOrder = order
                    button.TextXAlignment = Enum.TextXAlignment.Left

                    renderedCount += 1
                end
            end
        end

        if renderedCount == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, -5, 0, 35)
            empty.BackgroundTransparency = 1
            empty.Text = "NO TOOLS FOUND"
            empty.TextColor3 = WHITE
            empty.TextStrokeTransparency = 1
            empty.Font = Enum.Font.GothamBold
            empty.LayoutOrder = 1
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

        for _, tool in ipairs(allTools) do
            local folderName = getFolderPath(tool)

            folderGroups[folderName] = folderGroups[folderName] or {}
            table.insert(folderGroups[folderName], tool)
        end

        selectedTool = nil
        selectedLabel.Text = "SELECTED: NONE"

        renderTools()
    end

    makeButton(
        itemsPage,
        "GIVE SELECTED ITEM",
        UDim2.new(1, -5, 0, 40),
        UDim2.new(),
        function()
            if selectedTool then
                giveTool(selectedTool)
            else
                warn("Сначала выбери предмет")
            end
        end
    ).LayoutOrder = 3

    makeButton(
        itemsPage,
        "REFRESH ITEM LIST",
        UDim2.new(1, -5, 0, 40),
        UDim2.new(),
        scanTools
    ).LayoutOrder = 4

    makeButton(
        itemsPage,
        "GIVE SPELL BOOK",
        UDim2.new(1, -5, 0, 40),
        UDim2.new(),
        function()
            if not target or target.Parent ~= Players then return end

            local success, asset = pcall(function()
                return InsertService:LoadAsset(49491736)
            end)

            if not success or not asset then
                warn("Не удалось загрузить предмет")
                return
            end

            local item = asset:GetChildren()[1]

            if item then
                item.Parent = target:WaitForChild("Backpack")
            end

            asset:Destroy()
        end
    ).LayoutOrder = 5

    -- SCREAMER

    makeButton(
        itemsPage,
        "SCREAMER",
        UDim2.new(1, -5, 0, 40),
        UDim2.new(),
        function()
            if not target or target.Parent ~= Players then return end
            if activeScreamers[target] then return end

            local screamTarget = target
            local recipientGui = screamTarget:FindFirstChildOfClass("PlayerGui")
            if not recipientGui then return end

            activeScreamers[screamTarget] = true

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

            -- ГРАДИЕНТ ЛИЦА ОСТАВЛЕН БЕЗ ИЗМЕНЕНИЙ
            surfaceGradient(
                head,
                Color3.fromRGB(125, 91, 150),
                Color3.fromRGB(35, 42, 75),
                35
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
                UDim2.fromScale(0.47, 0.39),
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
                facePart(
                    mouth,
                    UDim2.fromScale(0.065, 0.32),
                    UDim2.fromScale(0.015 + (i - 1) * 0.092, 0.02),
                    Color3.fromRGB(225, 220, 230),
                    i % 2 == 0 and 7 or -6,
                    5
                )
            end

            for i = 1, 9 do
                facePart(
                    mouth,
                    UDim2.fromScale(0.07, 0.25),
                    UDim2.fromScale(0.07 + (i - 1) * 0.105, 0.73),
                    Color3.fromRGB(190, 182, 199),
                    i % 2 == 0 and -5 or 5,
                    4
                )
            end

            for i = 1, 10 do
                facePart(
                    head,
                    UDim2.fromScale(0.018, 0.07 + (i % 3) * 0.025),
                    UDim2.fromScale(
                        0.06 + (i * 0.091) % 0.86,
                        0.08 + (i * 0.13) % 0.77
                    ),
                    Color3.fromRGB(24, 15, 34),
                    i * 19,
                    3
                )
            end

            local sound = Instance.new("Sound")
            sound.SoundId = SCREAMER_SOUND_ID
            sound.Volume = SCREAMER_VOLUME
            sound.Parent = recipientGui
            sound:Play()

            task.delay(SCREAMER_DURATION, function()
                if overlay.Parent then
                    overlay:Destroy()
                end
            end)

            task.delay(SCREAMER_SOUND_DURATION, function()
                if sound.Parent then
                    sound:Stop()
                    sound:Destroy()
                end

                activeScreamers[screamTarget] = nil
            end)
        end,
        C.red
    ).LayoutOrder = 6

    -- ЕСЛИ ИГРОК ВЫХОДИТ

    Players.PlayerRemoving:Connect(function(leaving)
        if leaving == target then
            target = player
            targetButton.Text = "♟  TARGET: " .. target.Name .. "  ▼"
            updatePlayerInfo()
        end

        if activeScreamers[leaving] then
            activeScreamers[leaving] = nil
        end
    end)

    -- ОБНОВЛЕНИЕ ИНФОРМАЦИИ

    task.spawn(function()
        while gui.Parent do
            updatePlayerInfo()
            updateServerInfo()
            task.wait(1)
        end
    end)

    scanTools()
    showPage("MAIN")
    updateDisplay()

    toggle.MouseButton1Click:Connect(function()
        setMenuVisible(not menuOpen)
    end)

    print("AMA MENU LOADED FOR " .. player.Name)
end

local executor = Players:FindFirstChild(EXECUTOR_NAME)

if executor and table.find(ADMINS, EXECUTOR_NAME) then
    task.spawn(createMenu, executor)
else
    warn("Неверный ник или нет прав администратора")
end

print("AMA649236 ADMIN MENU LOADED!")
