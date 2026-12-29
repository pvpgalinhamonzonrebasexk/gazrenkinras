-- // Services
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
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
local THEME_INTERVAL = 0.25
local LOAD_WAIT = 4
local FADE_INFO = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local WHITE = Color3.fromRGB(255, 255, 255)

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
            local theme = type(panel) == "table" and panel.Theme or nil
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

    if type(panel) == "table" then
        pcall(function()
            local signal = panel.ThemeChanged

            if typeof(signal) == "RBXScriptSignal" then
                hub.signal = signal:Connect(hub.check)
            end
        end)
    end

    function hub.watch(apply)
        if not hub.listeners[apply] then
            hub.listeners[apply] = true
            hub.count = hub.count + 1
        end

        if not hub.signal then
            activeHubs[hub] = true
            startThemeWatcher()
        end

        return function()
            if hub.listeners[apply] then
                hub.listeners[apply] = nil
                hub.count = hub.count - 1
            end

            if hub.count > 0 then
                return
            end

            activeHubs[hub] = nil
            hubs[id] = nil

            if hub.signal then
                hub.signal:Disconnect()
                hub.signal = nil
            end

            stopThemeWatcher()
        end
    end

    hubs[id] = hub

    return hub
end

-- // Palette
local PALETTE_DARK = {
    red = Color3.fromRGB(255, 82, 82),
    yellow = Color3.fromRGB(255, 210, 64),
    green = Color3.fromRGB(88, 222, 130),
    blue = Color3.fromRGB(96, 165, 255),
    orange = Color3.fromRGB(255, 152, 60),
    purple = Color3.fromRGB(186, 130, 255),
    pink = Color3.fromRGB(255, 122, 190),
    cyan = Color3.fromRGB(64, 220, 235),
    white = Color3.fromRGB(247, 247, 250),
    gray = Color3.fromRGB(156, 156, 170),
}

local PALETTE_LIGHT = {
    red = Color3.fromRGB(214, 40, 40),
    yellow = Color3.fromRGB(184, 134, 0),
    green = Color3.fromRGB(22, 140, 70),
    blue = Color3.fromRGB(30, 100, 220),
    orange = Color3.fromRGB(214, 100, 10),
    purple = Color3.fromRGB(130, 60, 210),
    pink = Color3.fromRGB(200, 50, 130),
    cyan = Color3.fromRGB(0, 140, 160),
    white = Color3.fromRGB(60, 60, 70),
    gray = Color3.fromRGB(110, 110, 125),
}

local COLOR_ALIAS = {
    vermelho = "red", amarelo = "yellow", verde = "green", azul = "blue",
    laranja = "orange", roxo = "purple", rosa = "pink", ciano = "cyan",
    branco = "white", cinza = "gray", grey = "gray", magenta = "pink",
    gold = "yellow", dourado = "yellow",
}

local THEME_ROLE = {
    accent = "Accent", text = "Text", muted = "Muted",
    desc = "Desc", title = "Title", line = "Line",
}

-- // Utils
local function pick(source, ...)
    for index = 1, select("#", ...) do
        local value = source[select(index, ...)]

        if value ~= nil then
            return value
        end
    end

    return nil
end

local function copyTable(source)
    local result = {}

    if type(source) == "table" then
        for key, value in pairs(source) do
            result[key] = value
        end
    end

    return result
end

local function groupDigits(text)
    local sign, int, rest = text:match("^(-?)(%d+)(.*)$")

    if not int then
        return text
    end

    int = int:reverse():gsub("(%d%d%d)", "%1,")
    int = int:reverse()

    if int:sub(1, 1) == "," then
        int = int:sub(2)
    end

    return sign .. int .. rest
end

local function formatNumber(number)
    if number ~= number or math.abs(number) >= 1e15 then
        return tostring(number)
    end

    local text

    if number % 1 == 0 then
        text = string.format("%d", number)
    else
        text = string.format("%.2f", number)
        text = text:gsub("0+$", "")
        text = text:gsub("%.$", "")
    end

    return groupDigits(text)
end

local function display(value, grouped)
    if type(value) == "number" then
        if grouped then
            return formatNumber(value)
        end

        return tostring(value)
    end

    return tostring(value)
end

-- // Texture
local textureCache = env.EcoHubTextureCache

if type(textureCache) ~= "table" then
    textureCache = {}
    env.EcoHubTextureCache = textureCache
end

local function thumbUrl(id)
    return string.format("rbxthumb://type=Asset&id=%s&w=150&h=150", tostring(id))
end

local function textureSource(value)
    if typeof(value) == "Instance" then
        if value:IsA("Decal") or value:IsA("Texture") then
            return textureSource(value.Texture)
        end

        if value:IsA("ImageLabel") or value:IsA("ImageButton") then
            return textureSource(value.Image)
        end

        return nil, nil
    end

    if value == nil or value == "" then
        return nil, nil
    end

    local text = type(value) == "number" and string.format("%.0f", value) or tostring(value)

    if text:match("^%d+$") then
        return "rbxassetid://" .. text, text
    end

    local id = text:match("^rbxassetid://(%d+)")
        or text:match("[?&]id=(%d+)")
        or text:match("/library/(%d+)")
        or text:match("/catalog/(%d+)")

    if text:match("^https?://") and id then
        return "rbxassetid://" .. id, id
    end

    return text, id
end

local function extractTexture(id)
    local ok, objects = pcall(function()
        return game:GetObjects("rbxassetid://" .. id)
    end)

    if not ok or type(objects) ~= "table" then
        return nil
    end

    local found

    for _, object in ipairs(objects) do
        if object:IsA("Decal") or object:IsA("Texture") then
            found = object.Texture
        elseif object:IsA("Shirt") then
            found = object.ShirtTemplate
        elseif object:IsA("Pants") then
            found = object.PantsTemplate
        elseif object:IsA("ShirtGraphic") then
            found = object.Graphic
        else
            local nested = object:FindFirstChildWhichIsA("Decal", true)
                or object:FindFirstChildWhichIsA("Texture", true)

            if nested then
                found = nested.Texture
            end
        end

        if found and found ~= "" then
            break
        end
    end

    for _, object in ipairs(objects) do
        pcall(object.Destroy, object)
    end

    return found
end

local function loadTexture(image, value, isAlive, onShown)
    local source, id = textureSource(value)

    if not source then
        return
    end

    local cached = id and textureCache[id] or nil
    image.Image = cached or source

    task.spawn(function()
        local function waitLoaded(seconds)
            local started = os.clock()

            while isAlive() and not image.IsLoaded and os.clock() - started < seconds do
                task.wait(0.1)
            end

            return isAlive() and image.IsLoaded
        end

        local loaded = waitLoaded(LOAD_WAIT)

        if not loaded and isAlive() and id and not cached then
            local extracted = extractTexture(id)

            if extracted and extracted ~= "" and isAlive() then
                image.Image = extracted
                loaded = waitLoaded(LOAD_WAIT)

                if loaded then
                    textureCache[id] = extracted
                end
            end
        end

        if not loaded and isAlive() and id then
            image.Image = thumbUrl(id)
            waitLoaded(LOAD_WAIT)
        end

        if isAlive() then
            onShown()
        end
    end)
end

-- // Paragraph
Elements.Register("Paragraph", function(section, options)
    options = type(options) == "table" and options or {}

    local function opt(...)
        return pick(options, ...)
    end

    local hub = getHub(section.Panel or Panel)
    local Colors = hub.colors
    local MOBILE = userInputService.TouchEnabled and not userInputService.KeyboardEnabled

    local fontBold = FONT_BOLD or Enum.Font.GothamBold
    local fontRegular = FONT or Enum.Font.Gotham
    local fontMedium = Enum.Font.GothamMedium

    local K = {
        TITLE = MOBILE and 15 or 14,
        DESC = MOBILE and 13 or 12,
        TEXT = MOBILE and 14 or 13,
        HEAD = MOBILE and 12 or 11,
        ICON = MOBILE and 18 or 16,
        GAP = 3,
        ROW_GAP = 4,
        PAD = 2,
        MIN_H = 4,
        DIVIDER_H = 9,
    }

    local S = {
        destroyed = false,
        theme = nil,
        accent = opt("accent", "Accent"),
        titleColor = opt("titleColor", "TitleColor"),
        descColor = opt("descriptionColor", "DescriptionColor", "descColor"),
        defaultColor = opt("defaultColor", "DefaultColor", "color", "Color"),
        colors = {},
        items = {},
        rows = {},
        rich = options.richText ~= false,
        grouped = options.format ~= false,
        disabled = opt("disabled", "Disabled") == true,
    }

    local colorsOption = opt("colors", "Colors")

    if type(colorsOption) == "table" then
        for key, value in pairs(colorsOption) do
            if type(key) == "number" then
                S.colors[key] = value
            end
        end
    end

    local unwatchTheme
    local connections = {}
    local U = {}
    local data = {}

    -- // Helpers
    local function new(class, props, parent)
        local instance = Instance.new(class)

        for key, value in pairs(props) do
            instance[key] = value
        end

        if parent then
            instance.Parent = parent
        end

        return instance
    end

    local function vlist(parent, padding)
        return new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, padding),
        }, parent)
    end

    local function toColor(value)
        local kind = typeof(value)

        if kind == "Color3" then
            return value
        end

        if kind == "BrickColor" then
            return value.Color
        end

        if kind == "string" then
            local key = (value:lower():gsub("[%s_%-]", ""))
            key = COLOR_ALIAS[key] or key

            local theme = S.theme
            local palette = (theme and theme.Light) and PALETTE_LIGHT or PALETTE_DARK

            if palette[key] then
                return palette[key]
            end

            if theme and THEME_ROLE[key] then
                return theme[THEME_ROLE[key]]
            end

            local hex = key:match("^#?(%x%x%x%x%x%x)$")
            local short = key:match("^#(%x%x%x)$")

            if short then
                hex = short:gsub("%x", "%0%0")
            end

            if hex then
                return Color3.fromRGB(
                    tonumber(hex:sub(1, 2), 16),
                    tonumber(hex:sub(3, 4), 16),
                    tonumber(hex:sub(5, 6), 16)
                )
            end
        elseif kind == "table" then
            local r = value.r or value.R or value[1]
            local g = value.g or value.G or value[2]
            local b = value.b or value.B or value[3]

            if type(r) == "number" and type(g) == "number" and type(b) == "number" then
                if r <= 1 and g <= 1 and b <= 1 then
                    return Color3.new(r, g, b)
                end

                return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
            end
        end

        return nil
    end

    local function buildTheme()
        local background = Colors.Background
        local luminance = (0.299 * background.R) + (0.587 * background.G) + (0.114 * background.B)

        local theme = {
            Title = Colors.Active,
            Text = Colors.Active,
            Desc = Colors.Inactive,
            Muted = Colors.Dim,
            Line = Colors.Border,
            Accent = Colors.Active,
            Light = luminance > 0.6,
        }

        S.theme = theme

        local accent = toColor(S.accent)

        if accent then
            theme.Accent = accent
        end
    end

    buildTheme()

    local function dim()
        return S.disabled and 0.5 or 0
    end

    -- // Entries
    local function newEntry(raw)
        if raw == nil then
            return nil
        end

        if type(raw) ~= "table" then
            raw = { text = tostring(raw) }
        else
            raw = copyTable(raw)
        end

        local entry = { raw = raw }

        local kindText = pick(raw, "type", "Type", "kind", "Kind")
        kindText = type(kindText) == "string" and kindText:lower() or nil

        local tex = pick(raw, "texture", "Texture", "textureId", "TextureId", "textureID", "tex", "image", "Image", "icon", "Icon", "id", "Id")
        local label = pick(raw, "label", "Label", "name", "Name")
        local main = pick(raw, "value", "Value", "text", "Text", "info", "Info", "amount", "Amount", "quantity", "Quantity")

        if label == nil and main == nil and tex == nil and raw[1] ~= nil then
            local count = #raw

            if count >= 3 then
                tex, label, main = raw[1], raw[2], raw[3]
            elseif count == 2 then
                label, main = raw[1], raw[2]
            else
                main = raw[1]
            end
        end

        if main == nil and label ~= nil then
            main, label = label, nil
        end

        entry.tex = tex
        entry.label = label ~= nil and tostring(label) or nil
        entry.text = main ~= nil and display(main, S.grouped) or nil
        entry.color = pick(raw, "color", "Color")
        entry.labelColor = pick(raw, "labelColor", "LabelColor")
        entry.tint = pick(raw, "tint", "Tint")
        entry.size = tonumber(pick(raw, "size", "Size"))
        entry.visible = pick(raw, "visible", "Visible") ~= false

        if kindText == "divider" or kindText == "line" or kindText == "separator" then
            entry.kind = "divider"
        elseif kindText == "header" or kindText == "section" or kindText == "heading" then
            entry.kind = "header"
        else
            entry.kind = "text"
        end

        return entry
    end

    local function newEntries(list)
        local result = {}

        if type(list) ~= "table" then
            return result
        end

        if list[1] == nil and next(list) ~= nil then
            list = { list }
        end

        for _, raw in ipairs(list) do
            local entry = newEntry(raw)

            if entry then
                result[#result + 1] = entry
            end
        end

        return result
    end

    local function entryColor(entry, index)
        local own = toColor(entry.color)

        if own then
            return own
        end

        if entry.kind == "divider" then
            return S.theme.Line
        end

        if entry.kind == "header" then
            return S.theme.Muted
        end

        local byIndex = S.colors[index]

        if byIndex ~= nil then
            local color = toColor(byIndex)

            if color then
                return color
            end
        end

        if S.defaultColor ~= nil then
            local color = toColor(S.defaultColor)

            if color then
                return color
            end
        end

        return S.theme.Text
    end

    -- // UI
    local descOption = opt("description", "Description", "content", "Content")

    data.title = tostring(opt("title", "Title", "Name") or "")
    data.description = type(descOption) == "table" and "" or tostring(descOption or "")

    U.container = new("Frame", {
        Name = (data.title ~= "" and data.title or "Paragraph") .. "_Paragraph",
        Size = UDim2.new(1, 0, 0, K.MIN_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, section.frame)

    U.containerLayout = vlist(U.container, 0)

    U.body = new("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, U.container)

    vlist(U.body, K.GAP)

    new("UIPadding", {
        PaddingTop = UDim.new(0, K.PAD),
        PaddingBottom = UDim.new(0, K.PAD),
        PaddingLeft = UDim.new(0, K.PAD),
        PaddingRight = UDim.new(0, K.PAD),
    }, U.body)

    U.header = new("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, U.body)

    vlist(U.header, 2)

    local function makeLabel(parent, props)
        local base = {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            RichText = S.rich,
            Font = fontMedium,
            TextSize = K.TEXT,
            TextColor3 = S.theme.Text,
            LineHeight = 1.1,
        }

        for key, value in pairs(props) do
            base[key] = value
        end

        return new("TextLabel", base, parent)
    end

    U.title = makeLabel(U.header, {
        Name = "Title",
        Text = data.title,
        TextSize = K.TITLE,
        Font = fontBold,
        LineHeight = 1.05,
        LayoutOrder = 1,
    })

    U.desc = makeLabel(U.header, {
        Name = "Description",
        Text = data.description,
        TextSize = K.DESC,
        Font = fontRegular,
        LineHeight = 1.15,
        LayoutOrder = 2,
    })

    U.list = new("Frame", {
        Name = "Info",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 2,
    }, U.body)

    vlist(U.list, K.ROW_GAP)

    local function resize()
        if S.destroyed then
            return
        end

        local height = math.max(U.containerLayout.AbsoluteContentSize.Y, K.MIN_H)

        if U.container.Size.Y.Offset ~= height then
            U.container.Size = UDim2.new(1, 0, 0, height)
        end
    end

    local function layout()
        if S.destroyed then
            return
        end

        U.title.Visible = data.title ~= ""
        U.desc.Visible = data.description ~= ""
        U.header.Visible = data.title ~= "" or data.description ~= ""
        U.list.Visible = #S.items > 0

        resize()
    end

    local function applyTheme()
        local theme = S.theme

        U.title.TextColor3 = toColor(S.titleColor) or theme.Title
        U.desc.TextColor3 = toColor(S.descColor) or theme.Desc
    end

    local function applyDisabled()
        U.title.TextTransparency = dim()
        U.desc.TextTransparency = dim()

        for _, row in ipairs(S.rows) do
            if row.label then
                row.label.TextTransparency = dim()
            end

            if row.icon and row.shown then
                row.icon.ImageTransparency = dim()
            end
        end
    end

    -- // Rows
    local function createRow(entry, index)
        local row = { entry = entry }

        local frame = new("Frame", {
            Name = "Info_" .. index,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = index,
            Visible = entry.visible,
        }, U.list)

        row.frame = frame

        if entry.kind == "divider" then
            frame.AutomaticSize = Enum.AutomaticSize.None
            frame.Size = UDim2.new(1, 0, 0, K.DIVIDER_H)

            local line = new("Frame", {
                Name = "Line",
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 1),
                BorderSizePixel = 0,
            }, frame)

            function row.render()
                line.BackgroundColor3 = entryColor(entry, index)
            end

            row.render()

            return row
        end

        if entry.text == nil and entry.label == nil and entry.tex == nil then
            frame.Visible = false
            return row
        end

        local indent = 0
        local icon

        if entry.tex ~= nil then
            local size = entry.size or K.ICON

            icon = new("ImageLabel", {
                Name = "Icon",
                Size = UDim2.fromOffset(size, size),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScaleType = Enum.ScaleType.Fit,
                ImageTransparency = 1,
            }, frame)

            row.icon = icon
            indent = size + 6

            loadTexture(icon, entry.tex, function()
                return not S.destroyed and icon.Parent ~= nil
            end, function()
                row.shown = true
                tweenService:Create(icon, FADE_INFO, { ImageTransparency = dim() }):Play()
            end)
        end

        local isHeader = entry.kind == "header"

        local label = makeLabel(frame, {
            Name = "Text",
            Position = UDim2.new(0, indent, 0, 0),
            Size = UDim2.new(1, -indent, 0, 0),
            Font = isHeader and fontBold or fontMedium,
            TextSize = isHeader and K.HEAD or K.TEXT,
            TextTransparency = dim(),
        })

        if icon then
            new("UIPadding", { PaddingTop = UDim.new(0, 1) }, label)
        end

        row.label = label

        function row.render()
            local theme = S.theme
            local color = entryColor(entry, index)

            if not isHeader and entry.label and entry.text then
                local name = (entry.label:gsub(":%s*$", ""))

                if S.rich then
                    local labelColor = toColor(entry.labelColor) or theme.Desc

                    label.Text = string.format(
                        '<font color="#%s">%s:</font> <font color="#%s"><b>%s</b></font>',
                        labelColor:ToHex(),
                        name,
                        color:ToHex(),
                        entry.text
                    )
                else
                    label.Text = name .. ": " .. entry.text
                end
            else
                label.Text = entry.text or entry.label or ""
            end

            label.TextColor3 = color

            if icon then
                if entry.tint == true then
                    icon.ImageColor3 = color
                else
                    icon.ImageColor3 = toColor(entry.tint) or WHITE
                end
            end
        end

        row.render()

        return row
    end

    local function renderAll()
        for _, row in ipairs(S.rows) do
            if row.render then
                row.render()
            end
        end
    end

    local function clearRows()
        for _, row in ipairs(S.rows) do
            if row.frame then
                row.frame:Destroy()
            end
        end

        S.rows = {}
    end

    local function rebuildRows()
        clearRows()

        for index, entry in ipairs(S.items) do
            S.rows[index] = createRow(entry, index)
        end

        layout()
    end

    local function rebuildRow(index)
        local old = S.rows[index]

        if old and old.frame then
            old.frame:Destroy()
        end

        S.rows[index] = createRow(S.items[index], index)
        layout()
    end

    local function refreshTheme()
        if S.destroyed then
            return
        end

        buildTheme()
        applyTheme()
        renderAll()
    end

    local function findIndex(key)
        if type(key) == "number" then
            return S.items[key] and key or nil
        end

        if type(key) ~= "string" then
            return nil
        end

        local wanted = key:lower():gsub(":%s*$", "")

        for index, entry in ipairs(S.items) do
            if entry.label and (entry.label:lower():gsub(":%s*$", "")) == wanted then
                return index
            end
        end

        return nil
    end

    -- // Init
    do
        local items = {}

        if type(descOption) == "table" then
            for _, entry in ipairs(newEntries(descOption)) do
                items[#items + 1] = entry
            end
        end

        local infoOption = opt("info", "Info", "lines", "Lines", "items", "Items", "status", "Status")

        for _, entry in ipairs(newEntries(infoOption)) do
            items[#items + 1] = entry
        end

        S.items = items
    end

    applyTheme()
    applyDisabled()
    rebuildRows()

    connections[#connections + 1] = U.containerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)

    unwatchTheme = hub.watch(refreshTheme)

    -- // API
    function data:SetTitle(value)
        if S.destroyed then
            return
        end

        value = tostring(value or "")

        if value == data.title then
            return
        end

        data.title = value
        U.title.Text = value
        U.container.Name = (value ~= "" and value or "Paragraph") .. "_Paragraph"
        layout()
    end

    function data:SetDescription(value)
        if S.destroyed then
            return
        end

        if type(value) == "table" then
            data.description = ""
            U.desc.Text = ""
            S.items = newEntries(value)
            rebuildRows()
            return
        end

        value = tostring(value or "")

        if value == data.description then
            return
        end

        data.description = value
        U.desc.Text = value
        layout()
    end

    function data:GetTitle()
        return data.title
    end

    function data:GetDescription()
        return data.description
    end

    function data:SetTitleColor(color)
        if S.destroyed then
            return
        end

        S.titleColor = color
        applyTheme()
    end

    function data:SetDescriptionColor(color)
        if S.destroyed then
            return
        end

        S.descColor = color
        applyTheme()
    end

    function data:SetAccent(color)
        if S.destroyed then
            return
        end

        S.accent = color
        refreshTheme()
    end

    function data:RefreshTheme()
        refreshTheme()
    end

    function data:SetInfo(list)
        if S.destroyed then
            return
        end

        S.items = newEntries(list)
        rebuildRows()
    end

    function data:AddInfo(raw, position)
        if S.destroyed then
            return nil
        end

        local entry = newEntry(raw)

        if not entry then
            return nil
        end

        if type(position) == "number" and position >= 1 and position <= #S.items then
            table.insert(S.items, position, entry)
            rebuildRows()
            return position
        end

        S.items[#S.items + 1] = entry

        local index = #S.items

        S.rows[index] = createRow(entry, index)
        layout()

        return index
    end

    function data:UpdateInfo(key, fields)
        if S.destroyed then
            return
        end

        local index = findIndex(key)

        if not index then
            return
        end

        local entry = S.items[index]
        local mainKeys = { "value", "Value", "text", "Text", "info", "Info", "amount", "Amount", "quantity", "Quantity" }
        local merged = copyTable(entry.raw)

        local update = fields

        if type(update) ~= "table" then
            update = { value = fields }
        end

        for _, name in ipairs(mainKeys) do
            if update[name] ~= nil then
                for _, other in ipairs(mainKeys) do
                    merged[other] = nil
                end

                break
            end
        end

        for name, value in pairs(update) do
            merged[name] = value
        end

        local newOne = newEntry(merged)

        if not newOne then
            return
        end

        S.items[index] = newOne
        rebuildRow(index)
    end

    function data:SetValue(key, value)
        if S.destroyed then
            return false
        end

        local index = findIndex(key)

        if not index then
            return false
        end

        local entry = S.items[index]
        local row = S.rows[index]
        local hadText = entry.text ~= nil

        for _, name in ipairs({ "text", "Text", "info", "Info", "amount", "Amount", "quantity", "Quantity", "Value" }) do
            entry.raw[name] = nil
        end

        entry.raw.value = value
        entry.text = display(value, S.grouped)

        if hadText and row and row.render then
            row.render()
        else
            rebuildRow(index)
        end

        return true
    end

    function data:GetValue(key)
        local index = findIndex(key)

        if not index then
            return nil
        end

        return S.items[index].raw.value or S.items[index].text
    end

    function data:SetInfoColor(key, color)
        if S.destroyed then
            return
        end

        local index = findIndex(key)

        if not index then
            return
        end

        local entry = S.items[index]

        entry.color = color
        entry.raw.color = color
        entry.raw.Color = nil

        local row = S.rows[index]

        if row and row.render then
            row.render()
        end
    end

    function data:SetColors(colors, default)
        if S.destroyed then
            return
        end

        S.colors = {}

        if type(colors) == "table" then
            for key, value in pairs(colors) do
                if type(key) == "number" then
                    S.colors[key] = value
                end
            end
        end

        if default ~= nil then
            S.defaultColor = default
        end

        renderAll()
    end

    function data:SetDefaultColor(color)
        if S.destroyed then
            return
        end

        S.defaultColor = color
        renderAll()
    end

    function data:RemoveInfo(key)
        if S.destroyed then
            return
        end

        local index = findIndex(key)

        if not index then
            return
        end

        table.remove(S.items, index)
        rebuildRows()
    end

    function data:ClearInfo()
        if S.destroyed then
            return
        end

        S.items = {}
        rebuildRows()
    end

    function data:GetInfo()
        local result = {}

        for index, entry in ipairs(S.items) do
            result[index] = copyTable(entry.raw)
        end

        return result
    end

    function data:SetDisabled(value)
        if S.destroyed then
            return
        end

        S.disabled = value == true
        applyDisabled()
    end

    function data:SetVisible(value)
        if S.destroyed then
            return
        end

        U.container.Visible = value ~= false
    end

    function data:Refresh()
        if S.destroyed then
            return
        end

        rebuildRows()
    end

    function data:Update(fields)
        if S.destroyed or type(fields) ~= "table" then
            return
        end

        if fields.title ~= nil then
            data:SetTitle(fields.title)
        end

        if fields.description ~= nil then
            data:SetDescription(fields.description)
        end

        if fields.disabled ~= nil then
            data:SetDisabled(fields.disabled)
        end

        if fields.visible ~= nil then
            data:SetVisible(fields.visible)
        end

        if fields.accent ~= nil then
            data:SetAccent(fields.accent)
        end

        if fields.colors ~= nil or fields.defaultColor ~= nil then
            data:SetColors(fields.colors or S.colors, fields.defaultColor)
        end

        if fields.info ~= nil then
            data:SetInfo(fields.info)
        end
    end

    function data:Destroy()
        if S.destroyed then
            return
        end

        S.destroyed = true

        if unwatchTheme then
            unwatchTheme()
            unwatchTheme = nil
        end

        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end

        table.clear(connections)
        U.container:Destroy()
    end

    connections[#connections + 1] = U.container.Destroying:Connect(function()
        if not S.destroyed then
            data:Destroy()
        end
    end)

    return data
end)