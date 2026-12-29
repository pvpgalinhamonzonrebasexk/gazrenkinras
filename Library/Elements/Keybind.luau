-- // Services
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local env = getgenv and getgenv() or _G

-- // Themes
local Default = {
    Active = Color3.fromRGB(240, 240, 240),
    Inactive = Color3.fromRGB(165, 165, 165),
    Dim = Color3.fromRGB(115, 115, 115),
    Accent = Color3.fromRGB(42, 42, 42),
    Border = Color3.fromRGB(55, 55, 55),
    BorderHover = Color3.fromRGB(88, 88, 88),
    Palette = Color3.fromRGB(28, 28, 28),
    Background = Color3.fromRGB(24, 24, 24),
    GradientTop = Color3.fromRGB(38, 38, 38),
}

local THEME_KEYS = {
    "Active",
    "Inactive",
    "Dim",
    "Accent",
    "Border",
    "BorderHover",
    "Palette",
    "Background",
    "GradientTop",
}

-- // Config
local NOTIFY_TITLE = "Sistema"
local WORD_MAX = 20
local THEME_INTERVAL = 0.25
local LISTEN_DELAY = 0.15
local WHEEL_PULSE = 0.12
local TWEEN_INFO = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- // ThemeHub
local hubs = {}
local activeHubs = {}
local noPanel = {}
local themeConnection

local function startThemeWatcher()
    if themeConnection then
        return
    end

    local elapsed = 0

    themeConnection = runService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt

        if elapsed < THEME_INTERVAL then
            return
        end

        elapsed = 0

        for hub in pairs(activeHubs) do
            hub.check()
        end
    end)
end

local function stopThemeWatcher()
    if themeConnection and next(activeHubs) == nil then
        themeConnection:Disconnect()
        themeConnection = nil
    end
end

local function getHub(panel)
    local id = panel or noPanel
    local hub = hubs[id]

    if hub then
        return hub
    end

    hub = {
        listeners = {},
        count = 0,
    }

    hub.colors = setmetatable({}, {
        __index = function(_, key)
            local theme = panel and panel.Theme
            local live = type(theme) == "table" and theme[key] or nil

            if typeof(live) == "Color3" then
                return live
            end

            return Default[key]
        end
    })

    local function signature()
        local parts = {}

        for index, key in ipairs(THEME_KEYS) do
            parts[index] = tostring(hub.colors[key])
        end

        return table.concat(parts, "|")
    end

    local lastSignature = signature()

    function hub.check()
        local current = signature()

        if current == lastSignature then
            return
        end

        lastSignature = current

        for apply in pairs(hub.listeners) do
            pcall(apply)
        end
    end

    function hub.watch(apply)
        if not hub.listeners[apply] then
            hub.listeners[apply] = true
            hub.count = hub.count + 1
        end

        activeHubs[hub] = true
        startThemeWatcher()

        return function()
            if hub.listeners[apply] then
                hub.listeners[apply] = nil
                hub.count = hub.count - 1
            end

            if hub.count <= 0 then
                activeHubs[hub] = nil
            end

            stopThemeWatcher()
        end
    end

    hubs[id] = hub

    return hub
end

-- // Fonts
local function getFonts()
    return FONT_BOLD or Enum.Font.SourceSansSemibold, FONT or Enum.Font.SourceSans
end

-- // Emoji
local function buildEmoji()
    local list = {
        fire = "\u{1F525}",
        star = "\u{2B50}",
        heart = "\u{2764}\u{FE0F}",
        check = "\u{2705}",
        cross = "\u{274C}",
        warning = "\u{26A0}\u{FE0F}",
        lock = "\u{1F512}",
        unlock = "\u{1F513}",
        gear = "\u{2699}\u{FE0F}",
        bolt = "\u{26A1}",
        eye = "\u{1F441}\u{FE0F}",
        target = "\u{1F3AF}",
        sword = "\u{2694}\u{FE0F}",
        shield = "\u{1F6E1}\u{FE0F}",
        gun = "\u{1F52B}",
        skull = "\u{1F480}",
        crown = "\u{1F451}",
        rocket = "\u{1F680}",
        gem = "\u{1F48E}",
        fish = "\u{1F41F}",
        sparkles = "\u{2728}",
        bell = "\u{1F514}",
        key = "\u{1F511}",
        globe = "\u{1F310}",
        music = "\u{1F3B5}",
        moon = "\u{1F319}",
        sun = "\u{2600}\u{FE0F}",
        pumpkin = "\u{1F383}",
        ghost = "\u{1F47B}",
        candy = "\u{1F36C}",
        car = "\u{1F697}",
        run = "\u{1F3C3}",
        wrench = "\u{1F527}",
        trophy = "\u{1F3C6}",
        flag = "\u{1F3C1}",
        wave = "\u{1F30A}",
        home = "\u{1F3E0}",
        clock = "\u{1F552}",
        diamond = "\u{1F537}",
    }

    local Emoji = {}

    local function emojiKey(name)
        return (tostring(name or ""):lower():gsub("^:", ""):gsub(":$", ""))
    end

    local function isJoiner(codepoint)
        return codepoint == 0xFE0F
            or codepoint == 0xFE0E
            or codepoint == 0x200D
            or (codepoint >= 0x1F3FB and codepoint <= 0x1F3FF)
            or (codepoint >= 0x0300 and codepoint <= 0x036F)
            or (codepoint >= 0xE0020 and codepoint <= 0xE007F)
    end

    function Emoji.Get(name)
        return list[emojiKey(name)]
    end

    function Emoji.Add(name, value)
        local key = emojiKey(name)

        if key == "" or type(value) ~= "string" or value == "" then
            return false
        end

        list[key] = value

        return true
    end

    function Emoji.Remove(name)
        list[emojiKey(name)] = nil
    end

    function Emoji.List()
        local copy = {}

        for key, value in pairs(list) do
            copy[key] = value
        end

        return copy
    end

    function Emoji.Sanitize(text)
        text = tostring(text or "")

        if utf8.len(text) then
            return text
        end

        local result = {}

        for char in text:gmatch(utf8.charpattern) do
            if utf8.len(char) then
                result[#result + 1] = char
            end
        end

        return table.concat(result)
    end

    function Emoji.Parse(text)
        text = Emoji.Sanitize(text)

        return (text:gsub(":([%w_]+):", function(name)
            return list[name:lower()]
        end))
    end

    function Emoji.Units(text)
        text = Emoji.Sanitize(text)

        local units = {}
        local joinNext = false
        local flagOpen = false

        for _, codepoint in utf8.codes(text) do
            local char = utf8.char(codepoint)
            local isFlag = codepoint >= 0x1F1E6 and codepoint <= 0x1F1FF

            if #units > 0 and (joinNext or isJoiner(codepoint) or (isFlag and flagOpen)) then
                units[#units] = units[#units] .. char
                flagOpen = false
            else
                units[#units + 1] = char
                flagOpen = isFlag
            end

            joinNext = codepoint == 0x200D
        end

        return units
    end

    function Emoji.Length(text)
        return #Emoji.Units(text)
    end

    return Emoji
end

local Emoji = env.EcoHubEmoji

if type(Emoji) ~= "table" or type(Emoji.Parse) ~= "function" or type(Emoji.Units) ~= "function" then
    Emoji = buildEmoji()
    env.EcoHubEmoji = Emoji
end

-- // Notify
local function notify(msg, duration)
    pcall(function()
        Notify({
            Title = Emoji.Parse(NOTIFY_TITLE),
            Description = Emoji.Parse(msg),
            Duration = duration
        })
    end)
end

-- // Animation
local function play(instance, props, animate)
    if animate then
        tweenService:Create(instance, TWEEN_INFO, props):Play()
    else
        for property, value in pairs(props) do
            instance[property] = value
        end
    end
end

-- // Text
local function breakLongWords(text, maxLen)
    text = Emoji.Parse(text)
    local lines = {}

    for line in (text .. "\n"):gmatch("(.-)\n") do
        local result = {}

        for word in line:gmatch("%S+") do
            if #word <= maxLen then
                result[#result + 1] = word
            else
                local units = Emoji.Units(word)

                if #units > maxLen then
                    for index = 1, #units, maxLen do
                        result[#result + 1] = table.concat(units, "", index, math.min(index + maxLen - 1, #units))
                    end
                else
                    result[#result + 1] = word
                end
            end
        end

        lines[#lines + 1] = table.concat(result, " ")
    end

    return table.concat(lines, "\n")
end

-- // Keys
local KEY_ALIASES = {
    { "KeyCode", "LeftShift", "LShift" },
    { "KeyCode", "RightShift", "RShift" },
    { "KeyCode", "LeftControl", "LCtrl" },
    { "KeyCode", "RightControl", "RCtrl" },
    { "KeyCode", "LeftAlt", "LAlt" },
    { "KeyCode", "RightAlt", "RAlt" },
    { "KeyCode", "LeftMeta", "LMeta" },
    { "KeyCode", "RightMeta", "RMeta" },
    { "KeyCode", "LeftSuper", "LWin" },
    { "KeyCode", "RightSuper", "RWin" },
    { "KeyCode", "CapsLock", "Caps" },
    { "KeyCode", "Return", "Enter" },
    { "KeyCode", "Backspace", "Back" },
    { "KeyCode", "Delete", "Del" },
    { "KeyCode", "Insert", "Ins" },
    { "KeyCode", "PageUp", "PgUp" },
    { "KeyCode", "PageDown", "PgDn" },
    { "KeyCode", "Escape", "Esc" },
    { "KeyCode", "Space", "Space" },
    { "KeyCode", "Tab", "Tab" },
    { "KeyCode", "Home", "Home" },
    { "KeyCode", "End", "End" },
    { "KeyCode", "Up", "Up" },
    { "KeyCode", "Down", "Down" },
    { "KeyCode", "Left", "Left" },
    { "KeyCode", "Right", "Right" },
    { "KeyCode", "NumLock", "NumLk" },
    { "KeyCode", "ScrollLock", "ScrLk" },
    { "KeyCode", "Print", "Print" },
    { "KeyCode", "Pause", "Pause" },
    { "KeyCode", "Backquote", "`" },
    { "KeyCode", "Tilde", "~" },
    { "KeyCode", "Minus", "-" },
    { "KeyCode", "Equals", "=" },
    { "KeyCode", "LeftBracket", "[" },
    { "KeyCode", "RightBracket", "]" },
    { "KeyCode", "BackSlash", "\\" },
    { "KeyCode", "Semicolon", ";" },
    { "KeyCode", "Quote", "'" },
    { "KeyCode", "Comma", "," },
    { "KeyCode", "Period", "." },
    { "KeyCode", "Slash", "/" },
    { "KeyCode", "Zero", "0" },
    { "KeyCode", "One", "1" },
    { "KeyCode", "Two", "2" },
    { "KeyCode", "Three", "3" },
    { "KeyCode", "Four", "4" },
    { "KeyCode", "Five", "5" },
    { "KeyCode", "Six", "6" },
    { "KeyCode", "Seven", "7" },
    { "KeyCode", "Eight", "8" },
    { "KeyCode", "Nine", "9" },
    { "KeyCode", "KeypadZero", "Num0" },
    { "KeyCode", "KeypadOne", "Num1" },
    { "KeyCode", "KeypadTwo", "Num2" },
    { "KeyCode", "KeypadThree", "Num3" },
    { "KeyCode", "KeypadFour", "Num4" },
    { "KeyCode", "KeypadFive", "Num5" },
    { "KeyCode", "KeypadSix", "Num6" },
    { "KeyCode", "KeypadSeven", "Num7" },
    { "KeyCode", "KeypadEight", "Num8" },
    { "KeyCode", "KeypadNine", "Num9" },
    { "KeyCode", "KeypadPeriod", "Num." },
    { "KeyCode", "KeypadPlus", "Num+" },
    { "KeyCode", "KeypadMinus", "Num-" },
    { "KeyCode", "KeypadMultiply", "Num*" },
    { "KeyCode", "KeypadDivide", "Num/" },
    { "KeyCode", "KeypadEquals", "Num=" },
    { "KeyCode", "KeypadEnter", "NumEnt" },
    { "KeyCode", "ButtonA", "PadA" },
    { "KeyCode", "ButtonB", "PadB" },
    { "KeyCode", "ButtonX", "PadX" },
    { "KeyCode", "ButtonY", "PadY" },
    { "KeyCode", "ButtonL1", "L1" },
    { "KeyCode", "ButtonR1", "R1" },
    { "KeyCode", "ButtonL2", "L2" },
    { "KeyCode", "ButtonR2", "R2" },
    { "KeyCode", "ButtonL3", "L3" },
    { "KeyCode", "ButtonR3", "R3" },
    { "KeyCode", "ButtonStart", "Start" },
    { "KeyCode", "ButtonSelect", "Select" },
    { "KeyCode", "DPadUp", "DUp" },
    { "KeyCode", "DPadDown", "DDown" },
    { "KeyCode", "DPadLeft", "DLeft" },
    { "KeyCode", "DPadRight", "DRight" },
    { "UserInputType", "MouseButton1", "M1" },
    { "UserInputType", "MouseButton2", "M2" },
    { "UserInputType", "MouseButton3", "M3" },
}

local WHEEL_UP = { Kind = "Wheel", Name = "WheelUp", Direction = 1 }
local WHEEL_DOWN = { Kind = "Wheel", Name = "WheelDown", Direction = -1 }

local KEY_NAMES = {
    [WHEEL_UP] = "WhUp",
    [WHEEL_DOWN] = "WhDn",
}

local KEY_LOOKUP = {
    whup = WHEEL_UP,
    wheelup = WHEEL_UP,
    whdn = WHEEL_DOWN,
    wheeldown = WHEEL_DOWN,
}

for _, alias in ipairs(KEY_ALIASES) do
    local ok, item = pcall(function()
        return Enum[alias[1]][alias[2]]
    end)

    if ok and item then
        KEY_NAMES[item] = alias[3]
        KEY_LOOKUP[alias[3]:lower()] = item
    end
end

local function isWheel(binding)
    return binding == WHEEL_UP or binding == WHEEL_DOWN
end

local function getKeyName(binding)
    if not binding then
        return "None"
    end

    local name = KEY_NAMES[binding]

    if name then
        return name
    end

    local ok, result = pcall(function()
        return binding.Name
    end)

    if ok and type(result) == "string" and result ~= "" then
        return result
    end

    return "?"
end

local function isValidBinding(binding)
    if isWheel(binding) then
        return true
    end

    if typeof(binding) ~= "EnumItem" then
        return false
    end

    return binding.EnumType == Enum.KeyCode or binding.EnumType == Enum.UserInputType
end

local function normalizeBinding(binding)
    if isWheel(binding) then
        return binding
    end

    if typeof(binding) == "EnumItem" then
        return binding
    end

    if type(binding) == "string" and binding ~= "" then
        local alias = KEY_LOOKUP[binding:lower()]

        if alias then
            return alias
        end

        local candidates = {
            binding,
            binding:upper(),
            binding:sub(1, 1):upper() .. binding:sub(2)
        }

        for _, name in ipairs(candidates) do
            local ok, res = pcall(function()
                return Enum.KeyCode[name]
            end)

            if ok and res then
                return res
            end

            ok, res = pcall(function()
                return Enum.UserInputType[name]
            end)

            if ok and res then
                return res
            end
        end
    end

    return nil
end

local function matchInput(binding, input)
    if isWheel(binding) then
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then
            return false
        end

        local z = input.Position.Z

        return z ~= 0 and (z > 0) == (binding.Direction > 0)
    end

    if typeof(binding) ~= "EnumItem" then
        return false
    end

    if binding.EnumType == Enum.KeyCode then
        return binding ~= Enum.KeyCode.Unknown and input.KeyCode == binding
    elseif binding.EnumType == Enum.UserInputType then
        return input.UserInputType == binding
    end

    return false
end

local function normalizeMode(value)
    value = tostring(value or "toggle"):lower()

    if value == "hold" then
        return "Hold"
    elseif value == "press" or value == "click" then
        return "Press"
    end

    return "Toggle"
end

-- // Dispatcher
local binds = {}
local bindCount = 0
local dispatcherConns = {}
local listener

local function dispatchPress(input, gp)
    if listener then
        listener.capture(input, gp)
        return
    end

    if env.EcoHubBinding then
        return
    end

    for bind in pairs(binds) do
        bind.press(input, gp)
    end
end

local function dispatchRelease(input)
    if listener then
        return
    end

    for bind in pairs(binds) do
        bind.release(input)
    end
end

local function releaseAll()
    for bind in pairs(binds) do
        bind.reset()
    end
end

local function acquireDispatcher()
    bindCount = bindCount + 1

    if bindCount > 1 then
        return
    end

    if type(env.EcoHubKeyBindConns) == "table" and env.EcoHubKeyBindConns ~= dispatcherConns then
        for _, conn in ipairs(env.EcoHubKeyBindConns) do
            pcall(function()
                conn:Disconnect()
            end)
        end
    end

    dispatcherConns[1] = userInputService.InputBegan:Connect(dispatchPress)

    dispatcherConns[2] = userInputService.InputChanged:Connect(function(input, gp)
        if input.UserInputType == Enum.UserInputType.MouseWheel then
            dispatchPress(input, gp)
        end
    end)

    dispatcherConns[3] = userInputService.InputEnded:Connect(dispatchRelease)
    dispatcherConns[4] = userInputService.WindowFocusReleased:Connect(releaseAll)

    env.EcoHubKeyBindConns = dispatcherConns
end

local function releaseDispatcher()
    bindCount = math.max(bindCount - 1, 0)

    if bindCount > 0 then
        return
    end

    for _, conn in ipairs(dispatcherConns) do
        conn:Disconnect()
    end

    table.clear(dispatcherConns)

    if env.EcoHubKeyBindConns == dispatcherConns then
        env.EcoHubKeyBindConns = nil
    end
end

-- // KeyBind
Elements.Register("KeyBind", function(section, options)
    options = type(options) == "table" and options or {}

    local TITLE_SIZE = 13
    local DESC_SIZE = 11
    local KEY_SIZE = 11
    local PILL_MIN_W = 44
    local PILL_MAX_W = 80
    local PILL_H = 22
    local BASE_H = 30

    local hub = getHub(section.Panel or Panel)
    local Colors = hub.colors
    local fontBold, fontRegular = getFonts()

    local connections = {}
    local destroyed = false
    local hovering = false
    local listenStartedAt = 0
    local unwatchTheme
    local entry = {}

    local function connect(signal, fn)
        local conn = signal:Connect(fn)
        connections[#connections + 1] = conn
        return conn
    end

    local title = tostring(options.title or options.Name or "KeyBind")
    local emojiIcon = tostring(options.emoji or options.Emoji or "")
    local description = tostring(options.description or "")
    local callback = options.callback or options.Callback
    local changedCb = options.onChanged or options.OnChanged or options.changedCallback
    local target = options.target or options.toggle
    local mode = normalizeMode(options.mode or options.Mode)

    local startKey = options.key

    if startKey == nil then
        startKey = options.Key
    end

    if startKey == nil then
        startKey = options.keybind
    end

    if startKey == nil then
        startKey = options.default
    end

    if startKey == nil then
        startKey = options.Default
    end

    local startBinding = normalizeBinding(startKey)

    if startBinding ~= nil and not isValidBinding(startBinding) then
        startBinding = nil
    end

    if type(callback) ~= "function" then
        callback = nil
    end

    if type(changedCb) ~= "function" then
        changedCb = nil
    end

    if type(target) ~= "table" then
        target = nil
    end

    local data = {
        state = false,
        disabled = options.disabled == true,
        key = startBinding,
        listening = false,
    }

    local function buildTitle()
        local text = Emoji.Parse(title)
        local icon = Emoji.Parse(emojiIcon)

        if icon ~= "" then
            return icon .. " " .. text
        end

        return text
    end

    local container = Instance.new("Frame")
    container.Name = title .. "_KeyBind"
    container.Size = UDim2.new(1, 0, 0, BASE_H)
    container.BackgroundTransparency = 1
    container.Visible = userInputService.KeyboardEnabled or userInputService.GamepadEnabled
    container.Parent = section.frame

    local textFrame = Instance.new("Frame")
    textFrame.Name = "TextFrame"
    textFrame.Size = UDim2.new(1, -(PILL_MAX_W + 10), 1, 0)
    textFrame.BackgroundTransparency = 1
    textFrame.ZIndex = 2
    textFrame.Parent = container

    local textLayout = Instance.new("UIListLayout")
    textLayout.SortOrder = Enum.SortOrder.LayoutOrder
    textLayout.Padding = UDim.new(0, 1)
    textLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    textLayout.Parent = textFrame

    local label = Instance.new("TextLabel")
    label.Name = "Title"
    label.Size = UDim2.new(1, 0, 0, TITLE_SIZE + 3)
    label.BackgroundTransparency = 1
    label.Text = buildTitle()
    label.TextColor3 = Colors.Active
    label.TextSize = TITLE_SIZE
    label.Font = fontBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.LayoutOrder = 0
    label.ZIndex = 2
    label.Parent = textFrame

    local descLabel

    local function createDescription(text)
        descLabel = Instance.new("TextLabel")
        descLabel.Name = "Description"
        descLabel.Size = UDim2.new(1, 0, 0, 0)
        descLabel.AutomaticSize = Enum.AutomaticSize.Y
        descLabel.BackgroundTransparency = 1
        descLabel.Text = breakLongWords(text, WORD_MAX)
        descLabel.TextColor3 = Colors.Dim
        descLabel.TextSize = DESC_SIZE
        descLabel.Font = fontRegular
        descLabel.TextXAlignment = Enum.TextXAlignment.Left
        descLabel.TextYAlignment = Enum.TextYAlignment.Top
        descLabel.TextWrapped = true
        descLabel.LineHeight = 1.1
        descLabel.LayoutOrder = 1
        descLabel.ZIndex = 2
        descLabel.Parent = textFrame
    end

    local keyBtn = Instance.new("TextButton")
    keyBtn.Name = "Key"
    keyBtn.AutomaticSize = Enum.AutomaticSize.X
    keyBtn.Size = UDim2.new(0, 0, 0, PILL_H)
    keyBtn.AnchorPoint = Vector2.new(1, 0.5)
    keyBtn.Position = UDim2.new(1, 0, 0.5, 0)
    keyBtn.BackgroundColor3 = Colors.Palette
    keyBtn.BorderSizePixel = 0
    keyBtn.Text = getKeyName(data.key)
    keyBtn.TextColor3 = Colors.Inactive
    keyBtn.TextSize = KEY_SIZE
    keyBtn.Font = fontBold
    keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
    keyBtn.AutoButtonColor = false
    keyBtn.Selectable = false
    keyBtn.ZIndex = 3
    keyBtn.Parent = container

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 5)
    keyCorner.Parent = keyBtn

    local keyStroke = Instance.new("UIStroke")
    keyStroke.Color = Colors.Border
    keyStroke.Thickness = 1
    keyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    keyStroke.Parent = keyBtn

    local keyPadding = Instance.new("UIPadding")
    keyPadding.PaddingLeft = UDim.new(0, 8)
    keyPadding.PaddingRight = UDim.new(0, 8)
    keyPadding.Parent = keyBtn

    local keySize = Instance.new("UISizeConstraint")
    keySize.MinSize = Vector2.new(PILL_MIN_W, PILL_H)
    keySize.MaxSize = Vector2.new(PILL_MAX_W, PILL_H)
    keySize.Parent = keyBtn

    local function resizeContainer()
        if destroyed then
            return
        end

        if not descLabel then
            container.Size = UDim2.new(1, 0, 0, BASE_H)
            return
        end

        container.Size = UDim2.new(1, 0, 0, math.max(textLayout.AbsoluteContentSize.Y + 10, BASE_H))
    end

    local function renderPill(animate)
        if destroyed then
            return
        end

        local background = Colors.Palette
        local stroke = Colors.Border
        local text = Colors.Inactive

        if data.listening then
            background = Colors.Accent
            stroke = Colors.Active
            text = Colors.Active
        elseif data.state and not target then
            stroke = Colors.Active
            text = Colors.Active
        elseif hovering and not data.disabled then
            stroke = Colors.BorderHover
        end

        keyBtn.Text = data.listening and "..." or getKeyName(data.key)
        keyBtn.TextTransparency = data.disabled and 0.5 or 0
        label.TextTransparency = data.disabled and 0.5 or 0

        play(keyBtn, {
            BackgroundColor3 = background,
            TextColor3 = text,
        }, animate)

        play(keyStroke, { Color = stroke }, animate)
    end

    local function fireCallback(value)
        if not callback then
            return
        end

        local ok, err = pcall(callback, value, data.key)

        if not ok then
            notify(("KeyBind '%s': %s"):format(title, tostring(err)), 5)
        end
    end

    local function fireChanged()
        if not changedCb then
            return
        end

        local ok, err = pcall(changedCb, data.key)

        if not ok then
            notify(("KeyBind '%s' (changed): %s"):format(title, tostring(err)), 5)
        end
    end

    local function callTarget(method, ...)
        local fn = target and target[method]

        if type(fn) ~= "function" then
            return nil
        end

        local ok, result = pcall(fn, target, ...)

        if ok then
            return result
        end

        return nil
    end

    local function applyState(value)
        if destroyed then
            return
        end

        value = value == true

        if target then
            if mode == "Hold" then
                callTarget("Set", value)
            else
                callTarget("Toggle")

                local current = callTarget("Get")

                if type(current) == "boolean" then
                    value = current
                end
            end
        end

        data.state = value
        renderPill(true)
        fireCallback(value)
    end

    local function pressAction()
        if target then
            callTarget("Toggle")
        end

        fireCallback(true)
    end

    local function resetHold()
        if mode == "Hold" and data.state then
            applyState(false)
        end
    end

    local function stopListening()
        if not data.listening then
            return
        end

        data.listening = false

        if listener == entry then
            listener = nil
        end

        env.EcoHubBinding = nil
        renderPill(false)
    end

    local function startListening()
        if destroyed or data.disabled or data.listening then
            return
        end

        if env.EcoHubBinding then
            return
        end

        data.listening = true
        env.EcoHubBinding = true
        listener = entry
        listenStartedAt = os.clock()

        renderPill(false)
    end

    local function setKey(newKey, silent)
        resetHold()

        data.key = newKey
        stopListening()
        renderPill(false)

        if not silent then
            fireChanged()
        end
    end

    local function accept(newKey)
        setKey(newKey, false)
        notify(("'%s' -> %s"):format(title, getKeyName(newKey)), 3)
    end

    function entry.press(input, gp)
        if destroyed or gp or data.disabled or data.listening or not data.key then
            return
        end

        if not matchInput(data.key, input) then
            return
        end

        if mode == "Hold" then
            if isWheel(data.key) then
                applyState(true)

                task.delay(WHEEL_PULSE, function()
                    if not destroyed and mode == "Hold" and data.state then
                        applyState(false)
                    end
                end)
            elseif not data.state then
                applyState(true)
            end
        elseif mode == "Toggle" then
            applyState(not data.state)
        else
            pressAction()
        end
    end

    function entry.release(input)
        if destroyed or mode ~= "Hold" or not data.state or not data.key then
            return
        end

        if isWheel(data.key) then
            return
        end

        if matchInput(data.key, input) then
            applyState(false)
        end
    end

    function entry.reset()
        if destroyed then
            return
        end

        resetHold()
    end

    function entry.capture(input, gp)
        if destroyed or not data.listening then
            return
        end

        if os.clock() - listenStartedAt < LISTEN_DELAY then
            return
        end

        local inputType = input.UserInputType

        if inputType == Enum.UserInputType.MouseButton1
        or inputType == Enum.UserInputType.MouseButton2
        or inputType == Enum.UserInputType.MouseButton3 then
            if not gp then
                accept(inputType)
            end
        elseif inputType == Enum.UserInputType.Keyboard then
            if userInputService:GetFocusedTextBox() then
                return
            end

            if input.KeyCode == Enum.KeyCode.Escape then
                setKey(nil, false)
                notify(("Keybind de '%s' removida."):format(title), 3)
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                accept(input.KeyCode)
            end
        elseif inputType == Enum.UserInputType.MouseWheel then
            local z = input.Position.Z

            if z ~= 0 then
                accept(z > 0 and WHEEL_UP or WHEEL_DOWN)
            end
        elseif inputType.Name:find("^Gamepad") and input.KeyCode ~= Enum.KeyCode.Unknown then
            accept(input.KeyCode)
        end
    end

    local function applyTheme()
        if destroyed then
            return
        end

        label.TextColor3 = Colors.Active

        if descLabel then
            descLabel.TextColor3 = Colors.Dim
        end

        renderPill(false)
    end

    connect(keyBtn.Activated, function()
        if data.listening then
            stopListening()
        else
            startListening()
        end
    end)

    connect(keyBtn.MouseEnter, function()
        hovering = true

        if not data.listening then
            renderPill(true)
        end
    end)

    connect(keyBtn.MouseLeave, function()
        hovering = false

        if not data.listening then
            renderPill(true)
        end
    end)

    connect(textLayout:GetPropertyChangedSignal("AbsoluteContentSize"), resizeContainer)

    if description ~= "" then
        createDescription(description)
    end

    resizeContainer()
    renderPill(false)

    binds[entry] = true
    acquireDispatcher()

    function data:Get()
        if target then
            local current = callTarget("Get")

            if type(current) == "boolean" then
                return current
            end
        end

        return data.state
    end

    function data:Set(value)
        if destroyed or data.disabled then
            return
        end

        value = value == true

        if target or data.state ~= value then
            applyState(value)
        end
    end

    function data:Toggle()
        if destroyed or data.disabled then
            return
        end

        if mode == "Press" then
            pressAction()
        else
            applyState(not data.state)
        end
    end

    function data:SetKey(newKey)
        if destroyed then
            return
        end

        local binding = normalizeBinding(newKey)

        if newKey ~= nil and (binding == nil or not isValidBinding(binding)) then
            notify(("KeyBind '%s': tecla inválida."):format(title), 5)
            return
        end

        setKey(binding, true)
    end

    function data:GetKey()
        return data.key
    end

    function data:GetKeyName()
        return getKeyName(data.key)
    end

    function data:ClearKey()
        if destroyed then
            return
        end

        setKey(nil, true)
    end

    function data:SetMode(newMode)
        if destroyed then
            return
        end

        resetHold()
        mode = normalizeMode(newMode)
        data.state = false
        renderPill(false)
    end

    function data:GetMode()
        return mode
    end

    function data:SetTarget(newTarget)
        if destroyed then
            return
        end

        target = type(newTarget) == "table" and newTarget or nil
        renderPill(false)
    end

    function data:SetCallback(fn)
        callback = type(fn) == "function" and fn or nil
    end

    function data:SetDisabled(value)
        if destroyed then
            return
        end

        data.disabled = value == true

        if data.disabled then
            stopListening()
            resetHold()
        end

        renderPill(true)
    end

    function data:SetTitle(newTitle)
        if destroyed then
            return
        end

        title = tostring(newTitle or "")
        label.Text = buildTitle()
    end

    function data:SetEmoji(value)
        if destroyed then
            return
        end

        emojiIcon = tostring(value or "")
        label.Text = buildTitle()
    end

    function data:GetEmoji()
        return emojiIcon
    end

    function data:SetDescription(newDesc)
        if destroyed then
            return
        end

        newDesc = tostring(newDesc or "")

        if newDesc == "" then
            if descLabel then
                descLabel:Destroy()
                descLabel = nil
            end

            resizeContainer()
            return
        end

        if not descLabel then
            createDescription(newDesc)
        else
            descLabel.Text = breakLongWords(newDesc, WORD_MAX)
        end

        resizeContainer()
    end

    function data:Destroy()
        if destroyed then
            return
        end

        stopListening()
        resetHold()

        destroyed = true
        binds[entry] = nil
        releaseDispatcher()

        if unwatchTheme then
            unwatchTheme()
            unwatchTheme = nil
        end

        for _, conn in ipairs(connections) do
            conn:Disconnect()
        end

        table.clear(connections)
        container:Destroy()
    end

    unwatchTheme = hub.watch(applyTheme)

    return data
end)