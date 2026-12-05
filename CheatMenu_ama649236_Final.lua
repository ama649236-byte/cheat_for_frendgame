local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local InsertService = game:GetService("InsertService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local ADMINS = {"ama649236", "DRVDEVSky"}
local EXECUTOR_NAME = ...

local SCREAMER_SOUND_ID = "rbxassetid://129556228296689"
local SCREAMER_VOLUME = 0.9
local SCREAMER_DURATION = 1
local SCREAMER_SOUND_DURATION = 3.5

local activeScreamers = {}

local WHITE = Color3.fromRGB(255, 255, 255)

-- Более светлая палитра
local C = {
    background = Color3.fromRGB(31, 29, 48),
    panel1 = Color3.fromRGB(49, 39, 72),
    panel2 = Color3.fromRGB(39, 52, 82),
    card1 = Color3.fromRGB(62, 51, 91),
    card2 = Color3.fromRGB(47, 65, 98),

    purple = Color3.fromRGB(202, 157, 255),
    blue = Color3.fromRGB(135, 195, 255),

    button1 = Color3.fromRGB(155, 125, 225),
    button2 = Color3.fromRGB(95, 160, 230),

    green = Color3.fromRGB(75, 175, 140),
    red = Color3.fromRGB(190, 85, 110)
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

    local function tweenObject(object, duration, properties, style, direction)
        local tween = TweenService:Create(
            object,
            TweenInfo.new(
                duration or 0.18,
                style or Enum.EasingStyle.Quad,
                direction or Enum.EasingDirection.Out
            ),
            properties
        )
        tween:Play()
        return tween
    end

    local function corner(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 10)
        c.Parent = obj
    end

    local function gradient(obj, color1, color2, rotation)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(color1 or C.purple, color2 or C.blue)
        g.Rotation = rotation or 0
        g.Parent = obj
        return g
    end

    local function outline(obj, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or C.purple
        s.Thickness = thickness or 1.5
        s.Transparency = 0.08
        s.Parent = obj
        return s
    end

    local function addHover(button)
        local scale = Instance.new("UIScale")
        scale.Parent = button

        button.MouseEnter:Connect(function()
            tweenObject(scale, 0.12, {Scale = 1.035})
        end)

        button.MouseLeave:Connect(function()
            tweenObject(scale, 0.12, {Scale = 1})
        end)

        button.MouseButton1Down:Connect(function()
            tweenObject(scale, 0.07, {Scale = 0.96})
        end)

        button.MouseButton1Up:Connect(function()
            tweenObject(scale, 0.1, {Scale = 1.035})
        end)
    end

    local function makeLabel(parent, text, size, pos, fontSize, alignment)
        local label = Instance.new("TextLabel")
        label.Size = size
        label.Position = pos
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = WHITE
        label.TextSize = fontSize or 14
        label.Font = Enum.Font.GothamBold
        label.TextWrapped = true
        label.TextXAlignment = alignment or Enum.TextXAlignment.Left
        label.Parent = parent
        return label
    end

    local function makeButton(parent, text, position, size, callback, color)
        local button = Instance.new("TextButton")
        button.Size = size
        button.Position = position
        button.BackgroundColor3 = color or C.button1
        button.BorderSizePixel = 0
        button.Text = text
        button.TextColor3 = WHITE
        button.TextSize = 13
        button.TextWrapped = true
        button.Font = Enum.Font.GothamBold
        button.AutoButtonColor = false
        button.Parent = parent

        corner(button, 9)
        gradient(button, color or C.button1, C.button2)
        outline(button, C.blue, 1.3)
        addHover(button)

        button.MouseButton1Click:Connect(callback)
        return button
    end

    -- Главное окно

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(54, 54)
    toggle.Position = UDim2.new(1, -70, 0.5, -27)
    toggle.BackgroundColor3 = C.panel1
    toggle.Text = "A"
    toggle.TextColor3 = WHITE
    toggle.TextSize = 29
    toggle.Font = Enum.Font.GothamBold
    toggle.AutoButtonColor = false
    toggle.Parent = gui
    corner(toggle, 27)
    gradient(toggle, C.purple, C.blue, 45)
    outline(toggle, C.blue, 2)
    addHover(toggle)

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(470, 650)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.BackgroundColor3 = C.panel1
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = gui
    corner(panel, 18)
    gradient(panel, C.panel1, C.panel2, 35)
    outline(panel, C.purple, 2)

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

            tweenObject(panelScale, 0.25, {
                Scale = 1
            }, Enum.EasingStyle.Back)

            tweenObject(toggle, 0.15, {
                Rotation = 90
            })
        else
            tweenObject(panelScale, 0.16, {
                Scale = 0.88
            })

            tweenObject(toggle, 0.15, {
                Rotation = 0
            })

            task.delay(0.18, function()
                if animationToken == token and not menuOpen then
                    panel.Visible = false
                    panelScale.Scale = 1
                end
            end)
        end
    end

    -- Шапка и приветствие

    makeLabel(
        panel,
        "♛  AMA649236 ADMIN",
        UDim2.new(1, -30, 0, 35),
        UDim2.fromOffset(18, 12),
        21
    )

    makeLabel(
        panel,
        "CONTROL CENTER  •  ADMINISTRATION",
        UDim2.new(1, -30, 0, 20),
        UDim2.fromOffset(19, 45),
        10
    )

    local greeting = Instance.new("Frame")
    greeting.Size = UDim2.new(1, -24, 0, 65)
    greeting.Position = UDim2.fromOffset(12, 75)
    greeting.BackgroundColor3 = C.card1
    greeting.BorderSizePixel = 0
    greeting.Parent = panel
    corner(greeting, 12)
    gradient(greeting, C.card1, C.card2)
    outline(greeting, C.blue, 1.2)

    makeLabel(
        greeting,
        "WELCOME BACK, " .. player.DisplayName .. "!",
        UDim2.new(1, -20, 0, 28),
        UDim2.fromOffset(12, 7),
        15
    )

    makeLabel(
        greeting,
        "Добро пожаловать в панель управления",
        UDim2.new(1, -20, 0, 20),
        UDim2.fromOffset(12, 36),
        11
    )

    -- Переключение вкладок

    local tabs = Instance.new("Frame")
    tabs.Size = UDim2.new(1, -24, 0, 42)
    tabs.Position = UDim2.fromOffset(12, 150)
    tabs.BackgroundTransparency = 1
    tabs.Parent = panel

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -24, 1, -207)
    content.Position = UDim2.fromOffset(12, 198)
    content.BackgroundTransparency = 1
    content.Parent = panel

    local pages = {}

    local function createPage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name
        page.Size = UDim2.fromScale(1, 1)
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
    local playerPage = createPage("PLAYER INFO")
    local serverPage = createPage("SERVER INFO")
    local itemsPage = createPage("ITEMS")

    local activePage = nil

    local function showPage(name)
        activePage = name

        for pageName, page in pairs(pages) do
            page.Visible = pageName == name
        end
    end

    local tabNames = {"MAIN", "PLAYER", "SERVER", "ITEMS"}

    for i, name in ipairs(tabNames) do
        local button = makeButton(
            tabs,
            name,
            UDim2.new((i - 1) * 0.25, 3, 0, 0),
            UDim2.new(0.25, -6, 1, 0),
            function()
                showPage(name == "PLAYER" and "PLAYER INFO"
                    or name == "SERVER" and "SERVER INFO"
                    or name == "ITEMS" and "ITEMS"
                    or "MAIN")
            end
        )
        button.TextSize = 10
    end

    -- Карточки информации

    local function makeInfoCard(parent, title, icon)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -5, 0, 105)
        card.BackgroundColor3 = C.card1
        card.BorderSizePixel = 0
        card.Parent = parent
        corner(card, 11)
        gradient(card, C.card1, C.card2)
        outline(card, C.purple, 1.2)

        makeLabel(
            card,
            icon .. "  " .. title,
            UDim2.new(1, -18, 0, 25),
            UDim2.fromOffset(10, 5),
            14
        )

        local value = makeLabel(
            card,
            "Загрузка...",
            UDim2.new(1, -20, 1, -34),
            UDim2.fromOffset(10, 32),
            12
        )
        value.Font = Enum.Font.Gotham
        value.TextYAlignment = Enum.TextYAlignment.Top

        return value
    end

    -- Выбор игрока

    local target = player

    local targetButton = makeButton(
        mainPage,
        "♟  TARGET: " .. target.Name .. "  ▼",
        UDim2.new(),
        UDim2.new(1, -5, 0, 42),
        function()
            local list = Players:GetPlayers()
            if #list == 0 then return end

            local index = table.find(list, target) or 0
            target = list[index % #list + 1]

            targetButton.Text = "♟  TARGET: " .. target.Name .. "  ▼"
        end
    )

    local playerInfoValue = makeInfoCard(
        playerPage,
        "PLAYER INFORMATION",
        "♟"
    )

    local serverInfoValue = makeInfoCard(
        serverPage,
        "SERVER INFORMATION",
        "◆"
    )

    local function updatePlayerInfo()
        if not target or target.Parent ~= Players then
            playerInfoValue.Text = "Игрок не найден"
            return
        end

        local character = target.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        local health = humanoid and math.floor(humanoid.Health) or "нет персонажа"
        local maxHealth = humanoid and math.floor(humanoid.MaxHealth) or "-"

        local stats = target:FindFirstChild("leaderstats")
        local cash = stats and stats:FindFirstChild("Cash")
        local gifts = stats and stats:FindFirstChild("Gifts")

        playerInfoValue.Text =
            "Ник: " .. target.Name ..
            "\nDisplayName: " .. target.DisplayName ..
            "\nUserId: " .. target.UserId ..
            "\nВозраст аккаунта: " .. target.AccountAge .. " дней" ..
            "\nЗдоровье: " .. health .. " / " .. maxHealth ..
            "\nCash: " .. (cash and tostring(cash.Value) or "нет данных") ..
            "\nGifts: " .. (gifts and tostring(gifts.Value) or "нет данных")
    end

    local serverStart = os.clock()

    local function updateServerInfo()
        local elapsed = math.floor(os.clock() - serverStart)
        local hours = math.floor(elapsed / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = elapsed % 60

        serverInfoValue.Text =
            "Игроков: " .. #Players:GetPlayers() ..
            "\nМаксимум игроков: " .. Players.MaxPlayers ..
            "\nPlaceId: " .. game.PlaceId ..
            "\nJobId: " .. (game.JobId ~= "" and game.JobId or "Studio / локальный сервер") ..
            "\nВремя работы скрипта: " ..
            string.format("%02d:%02d:%02d", hours, minutes, seconds) ..
            "\nТип сервера: " .. (RunService:IsStudio() and "Studio" or "Live")
    end

    -- MAIN: управление балансом

    local function makeSection(parent, title)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -5, 0, 32)
        label.BackgroundColor3 = C.card1
        label.Text = title
        label.TextColor3 = WHITE
        label.TextSize = 14
        label.Font = Enum.Font.GothamBold
        label.BorderSizePixel = 0
        label.Parent = parent
        corner(label, 8)
        return label
    end

    makeSection(mainPage, "BALANCE CONTROL")

    local selectedStat = "Cash"
    local enteredDigits = ""

    local display = Instance.new("TextLabel")
    display.Size = UDim2.new(1, -5, 0, 42)
    display.BackgroundColor3 = C.background
    display.Text = "0"
    display.TextColor3 = WHITE
    display.TextSize = 21
    display.Font = Enum.Font.GothamBold
    display.Parent = mainPage
    corner(display, 8)
    outline(display, C.blue, 1)

    local function updateDisplay()
        display.Text = enteredDigits == "" and "0" or enteredDigits
    end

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
        if not value or not value:IsA("NumberValue") then
            warn(stat .. " должен быть NumberValue")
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

        print("Изменён " .. stat .. " игрока " .. target.Name)
        updatePlayerInfo()
    end

    local function smallButton(text, callback)
        return makeButton(
            mainPage,
            text,
            UDim2.new(),
            UDim2.new(1, -5, 0, 37),
            callback
        )
    end

    smallButton("CASH", function()
        selectedStat = "Cash"
    end)

    smallButton("GIFTS", function()
        selectedStat = "Gifts"
    end)

    local keys = {
        "1", "2", "3", "4", "5", "6",
        "7", "8", "9", ".", "0", "⌫"
    }

    local keypad = Instance.new("Frame")
    keypad.Size = UDim2.new(1, -5, 0, 165)
    keypad.BackgroundTransparency = 1
    keypad.Parent = mainPage

    for i, key in ipairs(keys) do
        local index = i - 1
        local col = index % 3
        local row = math.floor(index / 3)

        makeButton(
            keypad,
            key,
            UDim2.fromOffset(col * 145, row * 42),
            UDim2.fromOffset(135, 36),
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

    smallButton("＋ ADD " .. selectedStat, function()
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

    smallButton("CLEAR INPUT", function()
        enteredDigits = ""
        updateDisplay()
    end)

    smallButton("RESET CASH", function()
        balanceAction("Cash", "RESET")
    end)

    smallButton("RESET GIFTS", function()
        balanceAction("Gifts", "RESET")
    end)

    -- ITEMS: список предметов

    local itemList = Instance.new("ScrollingFrame")
    itemList.Size = UDim2.new(1, -5, 0, 300)
    itemList.BackgroundColor3 = C.background
    itemList.BorderSizePixel = 0
    itemList.ScrollBarThickness = 4
    itemList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    itemList.CanvasSize = UDim2.new()
    itemList.Parent = itemsPage
    corner(itemList, 9)

    local itemLayout = Instance.new("UIListLayout")
    itemLayout.Padding = UDim.new(0, 5)
    itemLayout.Parent = itemList

    local itemPadding = Instance.new("UIPadding")
    itemPadding.PaddingTop = UDim.new(0, 6)
    itemPadding.PaddingLeft = UDim.new(0, 6)
    itemPadding.PaddingRight = UDim.new(0, 6)
    itemPadding.Parent = itemList

    local selectedTool = nil
    local folderGroups = {}

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -5, 0, 38)
    searchBox.BackgroundColor3 = C.card1
    searchBox.PlaceholderText = "Поиск предметов..."
    searchBox.PlaceholderColor3 = WHITE
    searchBox.Text = ""
    searchBox.TextColor3 = WHITE
    searchBox.TextSize = 13
    searchBox.Font = Enum.Font.Gotham
    searchBox.ClearTextOnFocus = false
    searchBox.Parent = itemsPage
    corner(searchBox, 8)

    local selectedLabel = makeLabel(
        itemsPage,
        "SELECTED: NONE",
        UDim2.new(1, -5, 0, 30),
        UDim2.new(),
        12
    )

    local function giveTool(source)
        local recipient = target

        if not recipient or recipient.Parent ~= Players then
            warn("TARGET не найден")
            return
        end

        if not source or not source:IsA("Tool")
            or not source:IsDescendantOf(ServerStorage) then
            warn("Предмет не найден в ServerStorage")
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

    local function getFolderPath(tool)
        local folders = {}
        local current = tool.Parent

        while current and current ~= ServerStorage do
            if current:IsA("Folder") then
                table.insert(folders, 1, current.Name)
            end
            current = current.Parent
        end

        return #folders > 0 and table.concat(folders, " / ") or "БЕЗ ПАПКИ"
    end

    local function clearItemList()
        for _, child in ipairs(itemList:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then
                child:Destroy()
            end
        end
    end

    local function renderTools()
        clearItemList()

        local query = searchBox.Text:lower()
        local folderNames = {}

        for folderName in pairs(folderGroups) do
            table.insert(folderNames, folderName)
        end

        table.sort(folderNames)

        for _, folderName in ipairs(folderNames) do
            local matching = {}

            for _, tool in ipairs(folderGroups[folderName]) do
                if tool.Parent and tool:IsDescendantOf(ServerStorage)
                    and tool.Name:lower():find(query, 1, true) then
                    table.insert(matching, tool)
                end
            end

            if #matching > 0 then
                local header = Instance.new("TextLabel")
                header.Size = UDim2.new(1, -4, 0, 28)
                header.BackgroundColor3 = C.panel2
                header.Text = "📁  " .. folderName
                header.TextColor3 = WHITE
                header.TextSize = 11
                header.Font = Enum.Font.GothamBold
                header.Parent = itemList
                header.LayoutOrder = 0
                corner(header, 6)

                for _, tool in ipairs(matching) do
                    local capturedTool = tool

                    local button = makeButton(
                        itemList,
                        "◆  " .. capturedTool.Name,
                        UDim2.new(),
                        UDim2.new(1, -4, 0, 34),
                        function()
                            selectedTool = capturedTool
                            selectedLabel.Text = "SELECTED: " .. capturedTool.Name
                        end
                    )
                    button.TextXAlignment = Enum.TextXAlignment.Left
                end
            end
        end

        if #itemList:GetChildren() <= 2 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, -5, 0, 35)
            empty.BackgroundTransparency = 1
            empty.Text = "NO TOOLS FOUND"
            empty.TextColor3 = WHITE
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
            local key = tool.Name:lower()

            if not seenNames[key] then
                seenNames[key] = true

                local folderName = getFolderPath(tool)
                folderGroups[folderName] = folderGroups[folderName] or {}
                table.insert(folderGroups[folderName], tool)
            end
        end

        selectedTool = nil
        selectedLabel.Text = "SELECTED: NONE"
        renderTools()

        local count = 0
        for _, group in pairs(folderGroups) do
            count += #group
        end

        print("Найдено уникальных Tool: " .. count)
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(renderTools)

    makeButton(
        itemsPage,
        "GIVE SELECTED ITEM",
        UDim2.new(),
        UDim2.new(1, -5, 0, 40),
        function()
            if not selectedTool then
                warn("Сначала выбери предмет")
                return
            end
            giveTool(selectedTool)
        end
    )

    makeButton(
        itemsPage,
        "REFRESH ITEM LIST",
        UDim2.new(),
        UDim2.new(1, -5, 0, 40),
        scanTools
    )

    makeButton(
        itemsPage,
        "GIVE SPELL BOOK",
        UDim2.new(),
        UDim2.new(1, -5, 0, 40),
        function()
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
        end
    )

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

        local overlay = Instance.new("ScreenGui")
        overlay.Name = "AmaScreamerEffect"
        overlay.IgnoreGuiInset = true
        overlay.DisplayOrder = 10000
        overlay.ResetOnSpawn = false
        overlay.Parent = recipientGui

        local bg = Instance.new("Frame")
        bg.Size = UDim2.fromScale(1, 1)
        bg.BackgroundColor3 = Color3.fromRGB(12, 7, 22)
        bg.BorderSizePixel = 0
        bg.Parent = overlay

        local face = Instance.new("TextLabel")
        face.Size = UDim2.fromScale(1, 1)
        face.BackgroundTransparency = 1
        face.Text = "☠"
        face.TextColor3 = WHITE
        face.TextSize = 250
        face.Font = Enum.Font.GothamBlack
        face.Parent = bg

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

    makeButton(
        itemsPage,
        "SCREAMER",
        UDim2.new(),
        UDim2.new(1, -5, 0, 40),
        triggerScreamer,
        C.red
    )

    -- Обновление информации

    Players.PlayerRemoving:Connect(function(leaving)
        if leaving == target then
            target = player
            targetButton.Text = "♟  TARGET: " .. target.Name .. "  ▼"
        end
    end)

    task.spawn(function()
        while gui.Parent do
            updatePlayerInfo()
            updateServerInfo()
            task.wait(1)
        end
    end)

    scanTools()
    showPage("MAIN")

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
