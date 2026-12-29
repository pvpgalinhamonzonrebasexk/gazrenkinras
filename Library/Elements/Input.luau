-- // Services
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")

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
local TWEEN_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- // ThemeHub
local hubs = {}
local activeHubs = {}
local noPanel = {}
local themeConnection

-- Inicia o loop que confere se o tema mudou (só quando o painel não tem signal)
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

-- Para o loop quando não sobrar nenhum hub ativo
local function stopThemeWatcher()
    if themeConnection and next(activeHubs) == nil then
        themeConnection:Disconnect()
        themeConnection = nil
    end
end

-- Pega (ou cria) o hub de tema do painel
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

    -- Cores sempre atualizadas: tema do painel ou o Default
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

    -- Assinatura das cores, usada pra detectar mudança de tema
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

    -- Se o painel tiver ThemeChanged, usa o signal em vez do loop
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

        -- Retorna a função que remove o listener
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

-- // Utils
-- Pega o primeiro valor que existir entre várias chaves
local function pick(source, ...)
    for index = 1, select("#", ...) do
        local value = source[select(index, ...)]

        if value ~= nil then
            return value
        end
    end

    return nil
end

-- // Input
Elements.Register("Input", function(section, options)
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

    -- Tamanhos (um pouco maiores no celular)
    local K = {
        TITLE = MOBILE and 15 or 14,
        DESC = MOBILE and 13 or 12,
        TEXT = MOBILE and 14 or 13,
        BOX_H = MOBILE and 34 or 30,
        GAP = 4,
        PAD = 2,
        MIN_H = 4,
    }

    -- Estado do elemento
    local S = {
        destroyed = false,
        focused = false,
        hovered = false,
        disabled = opt("disabled", "Disabled") == true,
        numeric = opt("numeric", "Numeric") == true,
        min = tonumber(opt("min", "Min")),
        max = tonumber(opt("max", "Max")),
        maxLength = tonumber(opt("maxLength", "MaxLength")),
        clearOnFocus = opt("clearOnFocus", "ClearOnFocus") == true,
        live = opt("live", "Live", "liveUpdate", "LiveUpdate") == true,
        callback = opt("callback", "Callback", "onChange", "OnChange"),
        value = nil,
        lastFired = nil,
    }

    local connections = {}
    local unwatchTheme
    local U = {}
    local data = {}

    -- // Helpers
    -- Cria uma instância com as props já aplicadas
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

    -- Limpa o texto: só números (se numeric) e limite de caracteres
    local function sanitize(text)
        text = tostring(text or "")

        if S.numeric then
            text = text:gsub("[^%d%.%-]", "")

            -- "-" só é aceito no começo
            local negative = text:sub(1, 1) == "-"
            text = text:gsub("%-", "")

            if negative then
                text = "-" .. text
            end

            -- só um ponto decimal
            local dot = text:find(".", 1, true)

            if dot then
                local after = text:sub(dot + 1):gsub("%.", "")
                text = text:sub(1, dot) .. after
            end
        end

        if S.maxLength and S.maxLength > 0 then
            text = text:sub(1, S.maxLength)
        end

        return text
    end

    -- Converte o texto no valor final (número ou string)
    local function parse(text)
        if S.numeric then
            local number = tonumber(text)

            if number == nil then
                return nil
            end

            if S.min then
                number = math.max(number, S.min)
            end

            if S.max then
                number = math.min(number, S.max)
            end

            return number
        end

        return text
    end

    -- Dispara o callback sem quebrar a lib se der erro nele
    local function fire(force)
        if S.destroyed or type(S.callback) ~= "function" then
            return
        end

        if not force and S.value == S.lastFired then
            return
        end

        S.lastFired = S.value

        task.spawn(function()
            local ok, err = pcall(S.callback, S.value)

            if not ok then
                warn("[Input] callback error: " .. tostring(err))
            end
        end)
    end

    -- // UI
    data.title = tostring(opt("title", "Title", "Name") or "")
    data.description = tostring(opt("description", "Description", "content", "Content") or "")

    U.container = new("Frame", {
        Name = (data.title ~= "" and data.title or "Input") .. "_Input",
        Size = UDim2.new(1, 0, 0, K.MIN_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, section.frame)

    U.containerLayout = new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 0),
    }, U.container)

    U.body = new("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, U.container)

    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, K.GAP),
    }, U.body)

    new("UIPadding", {
        PaddingTop = UDim.new(0, K.PAD),
        PaddingBottom = UDim.new(0, K.PAD),
        PaddingLeft = UDim.new(0, K.PAD),
        PaddingRight = UDim.new(0, K.PAD),
    }, U.body)

    -- Cabeçalho (título + descrição)
    U.header = new("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, U.body)

    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
    }, U.header)

    -- Cria um label de texto com quebra automática
    local function makeLabel(props)
        local base = {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            Font = fontMedium,
            TextSize = K.TEXT,
            TextColor3 = Colors.Active,
        }

        for key, value in pairs(props) do
            base[key] = value
        end

        return new("TextLabel", base, U.header)
    end

    U.title = makeLabel({
        Name = "Title",
        Text = data.title,
        TextSize = K.TITLE,
        Font = fontBold,
        LayoutOrder = 1,
    })

    U.desc = makeLabel({
        Name = "Description",
        Text = data.description,
        TextSize = K.DESC,
        Font = fontRegular,
        LayoutOrder = 2,
    })

    -- Caixa do input
    U.box = new("Frame", {
        Name = "Box",
        Size = UDim2.new(1, 0, 0, K.BOX_H),
        BackgroundColor3 = Colors.Palette,
        BorderSizePixel = 0,
        LayoutOrder = 2,
    }, U.body)

    new("UICorner", { CornerRadius = UDim.new(0, 6) }, U.box)

    U.stroke = new("UIStroke", {
        Color = Colors.Border,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, U.box)

    U.input = new("TextBox", {
        Name = "TextBox",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = S.clearOnFocus,
        ClipsDescendants = true,
        Font = fontMedium,
        TextSize = K.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Colors.Active,
        PlaceholderColor3 = Colors.Dim,
        PlaceholderText = tostring(opt("placeholder", "Placeholder") or ""),
        Text = "",
        TextEditable = not S.disabled,
    }, U.box)

    new("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, U.input)

    -- Atualiza o tamanho do container conforme o conteúdo
    local function resize()
        if S.destroyed then
            return
        end

        local height = math.max(U.containerLayout.AbsoluteContentSize.Y, K.MIN_H)

        if U.container.Size.Y.Offset ~= height then
            U.container.Size = UDim2.new(1, 0, 0, height)
        end
    end

    -- Mostra/esconde título e descrição conforme tiver texto
    local function layout()
        if S.destroyed then
            return
        end

        U.title.Visible = data.title ~= ""
        U.desc.Visible = data.description ~= ""
        U.header.Visible = data.title ~= "" or data.description ~= ""

        resize()
    end

    -- Cor da borda de acordo com o estado (foco/hover/normal)
    local function strokeColor()
        if S.focused then
            return Colors.Inactive
        end

        if S.hovered and not S.disabled then
            return Colors.BorderHover
        end

        return Colors.Border
    end

    local function applyStroke(animate)
        if S.destroyed then
            return
        end

        if animate then
            tweenService:Create(U.stroke, TWEEN_INFO, { Color = strokeColor() }):Play()
        else
            U.stroke.Color = strokeColor()
        end
    end

    -- Aplica as cores do tema
    local function applyTheme()
        U.title.TextColor3 = Colors.Active
        U.desc.TextColor3 = Colors.Inactive
        U.box.BackgroundColor3 = Colors.Palette
        U.input.TextColor3 = Colors.Active
        U.input.PlaceholderColor3 = Colors.Dim
        applyStroke(false)
    end

    -- Deixa tudo meio transparente quando desativado
    local function applyDisabled()
        local transparency = S.disabled and 0.5 or 0

        U.title.TextTransparency = transparency
        U.desc.TextTransparency = transparency
        U.input.TextTransparency = transparency
        U.input.TextEditable = not S.disabled

        if S.disabled and U.input:IsFocused() then
            U.input:ReleaseFocus()
        end
    end

    -- Escreve o valor na caixa de texto
    local function setText(text)
        U.input.Text = text
    end

    -- // Eventos
    -- Filtra o texto enquanto digita
    connections[#connections + 1] = U.input:GetPropertyChangedSignal("Text"):Connect(function()
        if S.destroyed then
            return
        end

        local clean = sanitize(U.input.Text)

        if clean ~= U.input.Text then
            U.input.Text = clean
            return
        end

        -- Modo live: dispara o callback a cada letra
        if S.live then
            local value = parse(clean)

            if value ~= nil then
                S.value = value
                fire(false)
            end
        end
    end)

    connections[#connections + 1] = U.input.Focused:Connect(function()
        S.focused = true
        applyStroke(true)
    end)

    -- Ao sair do campo: confirma o valor e dispara o callback
    connections[#connections + 1] = U.input.FocusLost:Connect(function()
        S.focused = false
        applyStroke(true)

        if S.destroyed then
            return
        end

        local value = parse(U.input.Text)

        if value == nil then
            -- número inválido: volta pro último valor válido
            setText(S.value ~= nil and tostring(S.value) or "")
            return
        end

        S.value = value
        setText(tostring(value))
        fire(false)
    end)

    -- Hover só no PC
    connections[#connections + 1] = U.box.MouseEnter:Connect(function()
        S.hovered = true
        applyStroke(true)
    end)

    connections[#connections + 1] = U.box.MouseLeave:Connect(function()
        S.hovered = false
        applyStroke(true)
    end)

    connections[#connections + 1] = U.containerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)

    -- // Init
    do
        local default = opt("default", "Default", "value", "Value", "text", "Text")

        if default ~= nil then
            local clean = sanitize(default)
            local value = parse(clean)

            if value ~= nil then
                S.value = value
                S.lastFired = value
                setText(tostring(value))
            end
        end
    end

    applyTheme()
    applyDisabled()
    layout()

    unwatchTheme = hub.watch(function()
        if not S.destroyed then
            applyTheme()
        end
    end)

    -- // API
    function data:SetValue(value, silent)
        if S.destroyed then
            return
        end

        local parsed = parse(sanitize(value))

        if parsed == nil then
            return
        end

        S.value = parsed
        setText(tostring(parsed))

        if silent then
            S.lastFired = parsed
        else
            fire(false)
        end
    end

    function data:GetValue()
        return S.value
    end

    function data:Clear()
        if S.destroyed then
            return
        end

        S.value = nil
        S.lastFired = nil
        setText("")
    end

    function data:Focus()
        if not S.destroyed and not S.disabled then
            U.input:CaptureFocus()
        end
    end

    function data:SetTitle(value)
        if S.destroyed then
            return
        end

        data.title = tostring(value or "")
        U.title.Text = data.title
        U.container.Name = (data.title ~= "" and data.title or "Input") .. "_Input"
        layout()
    end

    function data:SetDescription(value)
        if S.destroyed then
            return
        end

        data.description = tostring(value or "")
        U.desc.Text = data.description
        layout()
    end

    function data:GetTitle()
        return data.title
    end

    function data:GetDescription()
        return data.description
    end

    function data:SetPlaceholder(value)
        if not S.destroyed then
            U.input.PlaceholderText = tostring(value or "")
        end
    end

    function data:SetCallback(callback)
        if not S.destroyed then
            S.callback = callback
        end
    end

    function data:SetLimits(min, max)
        if S.destroyed then
            return
        end

        S.min = tonumber(min)
        S.max = tonumber(max)

        -- Reaplica o valor atual dentro do novo limite
        if S.numeric and S.value ~= nil then
            data:SetValue(S.value, true)
        end
    end

    function data:SetMaxLength(value)
        if S.destroyed then
            return
        end

        S.maxLength = tonumber(value)
        setText(sanitize(U.input.Text))
    end

    function data:SetNumeric(value)
        if S.destroyed then
            return
        end

        S.numeric = value == true
        setText(sanitize(U.input.Text))
    end

    function data:SetDisabled(value)
        if S.destroyed then
            return
        end

        S.disabled = value == true
        applyDisabled()
        applyStroke(true)
    end

    function data:SetVisible(value)
        if not S.destroyed then
            U.container.Visible = value ~= false
        end
    end

    function data:RefreshTheme()
        if not S.destroyed then
            applyTheme()
        end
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

        if fields.placeholder ~= nil then
            data:SetPlaceholder(fields.placeholder)
        end

        if fields.disabled ~= nil then
            data:SetDisabled(fields.disabled)
        end

        if fields.visible ~= nil then
            data:SetVisible(fields.visible)
        end

        if fields.value ~= nil then
            data:SetValue(fields.value, fields.silent)
        end

        if fields.callback ~= nil then
            data:SetCallback(fields.callback)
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