-- // Services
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

-- // Toggle
Elements.Register("Toggle", function(section, options)
    options = type(options) == "table" and options or {}

    local TITLE_SIZE = 13
    local DESC_SIZE = 11
    local SWITCH_W = 36
    local SWITCH_H = 20
    local KNOB = 14
    local KNOB_PAD = 3
    local BASE_H = 30

    local hub = getHub(section.Panel or Panel)
    local Colors = hub.colors
    local fontBold, fontRegular = getFonts()

    local connections = {}
    local destroyed = false
    local unwatchTheme

    local function connect(signal, fn)
        local conn = signal:Connect(fn)
        connections[#connections + 1] = conn
        return conn
    end

    local title = tostring(options.title or options.Name or "Toggle")
    local emojiIcon = tostring(options.emoji or options.Emoji or "")
    local description = tostring(options.description or "")
    local default = (options.default or options.Default) == true
    local callback = options.callback or options.Callback

    if type(callback) ~= "function" then
        callback = function() end
    end

    local data = {
        state = default,
        disabled = options.disabled == true,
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
    container.Name = title .. "_Toggle"
    container.Size = UDim2.new(1, 0, 0, BASE_H)
    container.BackgroundTransparency = 1
    container.Parent = section.frame

    local rowButton = Instance.new("TextButton")
    rowButton.Name = "RowButton"
    rowButton.Size = UDim2.new(1, 0, 1, 0)
    rowButton.BackgroundTransparency = 1
    rowButton.Text = ""
    rowButton.AutoButtonColor = false
    rowButton.Selectable = false
    rowButton.Parent = container

    local textFrame = Instance.new("Frame")
    textFrame.Name = "TextFrame"
    textFrame.Size = UDim2.new(1, -(SWITCH_W + 10), 1, 0)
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

    local function knobPosition(state)
        if state then
            return UDim2.new(1, -(KNOB + KNOB_PAD), 0.5, 0)
        end

        return UDim2.new(0, KNOB_PAD, 0.5, 0)
    end

    local track = Instance.new("Frame")
    track.Name = "Switch"
    track.Size = UDim2.new(0, SWITCH_W, 0, SWITCH_H)
    track.Position = UDim2.new(1, 0, 0.5, 0)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.BackgroundColor3 = default and Colors.Active or Colors.Border
    track.BorderSizePixel = 0
    track.ZIndex = 3
    track.Parent = container

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, KNOB, 0, KNOB)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = knobPosition(default)
    knob.BackgroundColor3 = default and Colors.Background or Colors.Active
    knob.BorderSizePixel = 0
    knob.ZIndex = 4
    knob.Parent = track

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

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

    local function updateVisuals(animate)
        if destroyed then
            return
        end

        local trackColor = data.state and Colors.Active or Colors.Border
        local knobColor = data.state and Colors.Background or Colors.Active

        if data.disabled then
            trackColor = Colors.GradientTop
            knobColor = Colors.BorderHover
        end

        play(track, { BackgroundColor3 = trackColor }, animate)
        play(knob, {
            BackgroundColor3 = knobColor,
            Position = knobPosition(data.state)
        }, animate)

        label.TextTransparency = data.disabled and 0.5 or 0
        rowButton.Active = not data.disabled
    end

    local function fireCallback(value)
        local ok, err = pcall(callback, value)

        if not ok then
            notify(("Toggle '%s': %s"):format(title, tostring(err)), 5)
        end
    end

    local function toggle()
        if destroyed or data.disabled then
            return
        end

        data.state = not data.state
        updateVisuals(true)
        fireCallback(data.state)
    end

    local function applyTheme()
        if destroyed then
            return
        end

        label.TextColor3 = Colors.Active

        if descLabel then
            descLabel.TextColor3 = Colors.Dim
        end

        updateVisuals(false)
    end

    connect(rowButton.Activated, toggle)
    connect(textLayout:GetPropertyChangedSignal("AbsoluteContentSize"), resizeContainer)

    if description ~= "" then
        createDescription(description)
    end

    resizeContainer()
    updateVisuals(false)

    if default then
        fireCallback(default)
    end

    function data:Set(value)
        if destroyed then
            return
        end

        value = value == true

        if data.state == value then
            return
        end

        data.state = value
        updateVisuals(true)
        fireCallback(value)
    end

    function data:Get()
        return data.state
    end

    function data:Toggle()
        toggle()
    end

    function data:SetDisabled(value)
        if destroyed then
            return
        end

        data.disabled = value == true
        updateVisuals(true)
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

        destroyed = true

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