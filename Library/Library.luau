-- // Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

-- // Runtime
local Runtime = {
    Env = (getgenv and getgenv()) or _G,
    Touch = UserInputService.TouchEnabled
}

-- // Github
local Github = {
    Repo = "pvpgalinhamonzonrebasexk/gazrenkinras",
    Branch = "main",
    ComponentsPath = "Library/Components",
    ElementsPath = "Library/Elements",
    FeaturesPath = "Features",
    IconsPath = "Assets/Icons.lua",
    NotificationsPath = "Templates/Notification.luau"
}

function Github.Raw(Caminho)
    return "https://raw.githubusercontent.com/" .. Github.Repo .. "/refs/heads/" .. Github.Branch .. "/" .. Caminho
end

function Github.Cdn(Caminho)
    return "https://cdn.jsdelivr.net/gh/" .. Github.Repo .. "@" .. Github.Branch .. "/" .. Caminho
end

function Github.Atualizar()
    Github.ElementsApi = "https://api.github.com/repos/" .. Github.Repo .. "/contents/" .. Github.ElementsPath .. "?ref=" .. Github.Branch
    Github.ElementsRaw = Github.Raw(Github.ElementsPath .. "/")
    Github.ElementsCdn = Github.Cdn(Github.ElementsPath .. "/")
    Github.ElementsList = "https://data.jsdelivr.com/v1/packages/gh/" .. Github.Repo .. "@" .. Github.Branch .. "?structure=flat"
    Github.NotificationsUrl = Github.Raw(Github.NotificationsPath)
end

Github.Atualizar()

-- // Themes
local Themes = {
    Active = Color3.fromRGB(240, 240, 240),
    Inactive = Color3.fromRGB(165, 165, 165),
    Dim = Color3.fromRGB(115, 115, 115),
    Accent = Color3.fromRGB(42, 42, 42),
    Field = Color3.fromRGB(34, 34, 34),
    Border = Color3.fromRGB(55, 55, 55),
    BorderHover = Color3.fromRGB(88, 88, 88),
    Palette = Color3.fromRGB(28, 28, 28),
    Background = Color3.fromRGB(24, 24, 24),
    Divider = Color3.fromRGB(50, 50, 50),
    Subtitle = Color3.fromRGB(150, 150, 150),
    Placeholder = Color3.fromRGB(110, 110, 110),
    Text = Color3.fromRGB(230, 230, 230),
    TabActive = Color3.fromRGB(255, 255, 255),
    TabInactive = Color3.fromRGB(145, 145, 145),
    TabHover = Color3.fromRGB(200, 200, 200),
    GradientTop = Color3.fromRGB(38, 38, 38),
    GradientBottom = Color3.fromRGB(25, 25, 25),
    Name = Color3.fromRGB(241, 241, 241)
}

-- // Icons
local Icons = {
    Assets = {},
    Pronto = false,
    Erro = nil
}

function Icons.Carregar()
    local Fontes = { Github.Raw(Github.IconsPath), Github.Cdn(Github.IconsPath) }

    for _, Url in ipairs(Fontes) do
        local Sucesso, Resultado = pcall(function()
            return loadstring(game:HttpGet(Url))()
        end)

        if Sucesso and type(Resultado) == "table" and type(Resultado.assets) == "table" then
            return Resultado.assets
        end

        local Motivo = Sucesso and "invalid icon file" or tostring(Resultado)
        warn("[Ecohub] Icons: failed to load " .. Url .. " (" .. Motivo .. ")")
    end

    Icons.Erro = "no icon source could be loaded"

    return {}
end

function Icons.Garantir()
    if Icons.Pronto then
        return
    end

    Icons.Pronto = true
    Icons.Assets = Icons.Carregar()
end

function Icons.Obter(Nome)
    if not Nome then
        return ""
    end

    Icons.Garantir()

    local Asset = Icons.Assets["lucide-" .. Nome] or Icons.Assets[Nome]

    if Asset then
        return Asset
    end

    if string.find(Nome, "rbxassetid://", 1, true) then
        return Nome
    end

    return ""
end

function Icons.Criar(Pai, Nome, Tamanho, Cor)
    local Imagem = Icons.Obter(Nome)

    if Imagem == "" then
        Imagem = Icons.Obter("circle")
    end

    local Icone = Instance.new("ImageLabel")
    Icone.Name = "Icon"
    Icone.Size = UDim2.fromOffset(Tamanho, Tamanho)
    Icone.BackgroundTransparency = 1
    Icone.Image = Imagem
    Icone.ImageColor3 = Cor
    Icone.Parent = Pai

    return Icone
end

-- // Util
local Util = {
    Info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Owners = setmetatable({}, { __mode = "k" }),
    Acentos = { a = "àáâãäå", c = "ç", e = "èéêë", i = "ìíîï", n = "ñ", o = "òóôõö", u = "ùúûü", y = "ý" },
    Mapa = nil
}

function Util.Create(ClassName, Props, Parent)
    local Object = Instance.new(ClassName)

    for Property, Value in pairs(Props or {}) do
        Object[Property] = Value
    end

    if Parent then
        Object.Parent = Parent
    end

    return Object
end

function Util.Corner(Parent, Radius)
    return Util.Create("UICorner", { CornerRadius = UDim.new(0, Radius) }, Parent)
end

function Util.Stroke(Parent, Color, Thickness)
    return Util.Create("UIStroke", { Color = Color, Thickness = Thickness }, Parent)
end

function Util.Padding(Parent, Top, Bottom, Left, Right)
    return Util.Create("UIPadding", {
        PaddingTop = UDim.new(0, Top or 0),
        PaddingBottom = UDim.new(0, Bottom or 0),
        PaddingLeft = UDim.new(0, Left or 0),
        PaddingRight = UDim.new(0, Right or 0)
    }, Parent)
end

function Util.List(Parent, Padding, Extra)
    local Layout = Util.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, Padding or 0)
    }, Parent)

    for Property, Value in pairs(Extra or {}) do
        Layout[Property] = Value
    end

    return Layout
end

function Util.Tween(Object, Info, Goals)
    local Tween = TweenService:Create(Object, Info, Goals)
    Tween:Play()
    return Tween
end

function Util.Icon(Parent, Name, Size, Color)
    return Icons.Criar(Parent, Name, Size, Color)
end

function Util.IsPress(Input)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

function Util.IsMove(Input)
    return Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch
end

function Util.Preparar()
    local Mapa = {}

    for Base, Letras in pairs(Util.Acentos) do
        for _, Codigo in utf8.codes(Letras) do
            Mapa[utf8.char(Codigo)] = Base
            Mapa[utf8.char(Codigo - 32)] = Base
        end
    end

    Mapa[utf8.char(255)] = "y"
    Util.Mapa = Mapa
end

function Util.Fold(Text)
    if not Util.Mapa then
        Util.Preparar()
    end

    Text = string.lower(tostring(Text))

    if string.find(Text, "\195", 1, true) then
        Text = string.gsub(Text, "\195[\128-\191]", Util.Mapa)
    end

    return Text
end

function Util.Prepare(Source, Header)
    Source = string.gsub(Source, "^\239\187\191", "")
    return Header .. Source
end

-- // Http
local Http = {}

function Http.Get(Url)
    local Failure = "request failed"
    local Success, Body = pcall(game.HttpGet, game, Url)

    if Success and type(Body) == "string" and Body ~= "" and Body ~= "404: Not Found" then
        return Body
    end

    if not Success then
        Failure = tostring(Body)
    elseif Body == "404: Not Found" then
        Failure = "HTTP 404"
    end

    local Requester = nil

    if type(request) == "function" then
        Requester = request
    elseif type(http_request) == "function" then
        Requester = http_request
    elseif type(syn) == "table" and type(syn.request) == "function" then
        Requester = syn.request
    end

    if Requester and not string.find(Failure, "404", 1, true) then
        local Sent, Response = pcall(Requester, { Url = Url, Method = "GET" })

        if Sent and type(Response) == "table" then
            local Status = Response.StatusCode or Response.Status

            if type(Response.Body) == "string" and Response.Body ~= "" and (Response.Success or Status == 200) then
                return Response.Body
            end

            Failure = "HTTP " .. tostring(Status)
        elseif not Sent then
            Failure = tostring(Response)
        end
    end

    error(Failure, 0)
end

function Http.Try(Urls, Rounds)
    Rounds = Rounds or 2

    local LastError = "not found"
    local Retry = false

    for Round = 1, Rounds do
        Retry = false

        for _, Url in ipairs(Urls) do
            local Success, Result = pcall(Http.Get, Url)

            if Success then
                return Result
            end

            LastError = tostring(Result)

            if not string.find(LastError, "404", 1, true) then
                Retry = true
            end
        end

        if not Retry or Round == Rounds then
            break
        end

        task.wait(0.4 * Round)
    end

    return nil, LastError, not Retry
end

function Http.Fetch(Urls, Rounds)
    local Body, Failure = Http.Try(Urls, Rounds)

    if Body then
        return Body
    end

    error(Failure, 0)
end

function Http.Race(urls, validate, options)
    options = options or {}
    local delay = options.Delay or 1.2
    local limit = options.Timeout or 20
    local parallel = options.Parallel or 3
    local total = #urls
    local fatalLimit = math.min(2, total)
    local state = { Done = false, Value = nil, Active = 0, Failures = 0, Missing = 0, Fatal = 0, Reason = nil }

    local function attempt(url)
        local ok, body = pcall(Http.Get, url)
        state.Active = state.Active - 1
        if state.Done then
            return
        end
        if not ok then
            state.Failures = state.Failures + 1
            state.Reason = tostring(body)
            if string.find(state.Reason, "404", 1, true) then
                state.Missing = state.Missing + 1
            end
            return
        end
        local valid, value, reason, fatal = pcall(validate, body)
        if valid and value then
            state.Value = value
            state.Done = true
            return
        end
        state.Failures = state.Failures + 1
        state.Reason = valid and tostring(reason or "invalid response") or tostring(value)
        if valid and fatal then
            state.Fatal = state.Fatal + 1
        end
    end

    local started = 0
    local lastStart = 0
    local deadline = os.clock() + limit

    while not state.Done do
        local now = os.clock()
        if now >= deadline or state.Fatal >= fatalLimit then
            break
        end
        if started < total then
            if state.Active < parallel and (state.Active == 0 or now - lastStart >= delay) then
                started = started + 1
                state.Active = state.Active + 1
                lastStart = now
                task.spawn(attempt, urls[started])
            end
        elseif state.Active == 0 then
            break
        end
        task.wait(0.03)
    end

    local value = state.Value
    state.Done = true
    if value then
        return value, nil, false
    end
    local gone = total > 0 and (state.Missing >= total or state.Fatal >= fatalLimit)
    return nil, state.Reason or "download timed out", gone
end

-- // Source
local Source = {}

function Source.Build(repo, branch, path)
    path = string.gsub(tostring(path or ""), "^/+", "")
    path = string.gsub(path, "/+$", "")
    local prefix = path ~= "" and (path .. "/") or ""
    return {
        Repo = repo,
        Branch = branch,
        Path = path,
        Prefix = prefix,
        Raw = "https://raw.githubusercontent.com/" .. repo .. "/refs/heads/" .. branch .. "/" .. prefix,
        Cdn = "https://cdn.jsdelivr.net/gh/" .. repo .. "@" .. branch .. "/" .. prefix,
        Tree = "https://api.github.com/repos/" .. repo .. "/git/trees/" .. branch .. "?recursive=1",
        List = "https://data.jsdelivr.com/v1/packages/gh/" .. repo .. "@" .. branch .. "?structure=flat",
        Flat = "https://data.jsdelivr.com/v1/package/gh/" .. repo .. "@" .. branch .. "/flat"
    }
end

function Source.Parse(url)
    url = string.match(tostring(url), "^[^%?#]+") or ""
    local owner, repo, branch, path = string.match(url, "github%.com/([^/]+)/([^/]+)/tree/([^/]+)/?(.*)$")
    if not owner then
        owner, repo, branch, path = string.match(url, "github%.com/([^/]+)/([^/]+)/blob/([^/]+)/?(.*)$")
    end
    if not owner then
        owner, repo, branch, path = string.match(url, "raw%.githubusercontent%.com/([^/]+)/([^/]+)/refs/heads/([^/]+)/?(.*)$")
    end
    if not owner then
        owner, repo, branch, path = string.match(url, "raw%.githubusercontent%.com/([^/]+)/([^/]+)/([^/]+)/?(.*)$")
    end
    if not owner then
        return nil
    end
    return Source.Build(owner .. "/" .. repo, branch, path)
end

function Source.Urls(repo, branch, file, stamp)
    stamp = stamp or ""
    return {
        "https://raw.githubusercontent.com/" .. repo .. "/refs/heads/" .. branch .. "/" .. file .. stamp,
        "https://github.com/" .. repo .. "/raw/" .. branch .. "/" .. file .. stamp,
        "https://raw.githack.com/" .. repo .. "/" .. branch .. "/" .. file,
        "https://cdn.statically.io/gh/" .. repo .. "/" .. branch .. "/" .. file,
        "https://cdn.jsdelivr.net/gh/" .. repo .. "@" .. branch .. "/" .. file,
        "https://fastly.jsdelivr.net/gh/" .. repo .. "@" .. branch .. "/" .. file,
        "https://gcore.jsdelivr.net/gh/" .. repo .. "@" .. branch .. "/" .. file,
        "https://testingcf.jsdelivr.net/gh/" .. repo .. "@" .. branch .. "/" .. file
    }
end


-- // Notifications
local Notifications = {
    Module = nil,
    Loading = false,
    Failed = false,
    Queue = {},
    Duration = 8,
    MaxText = 220,
    MaxQueue = 20
}

function Notifications.Send(Options)
    local Module = Notifications.Module

    if Module then
        pcall(Module.Notify, Options)
        return
    end

    if Notifications.Failed then
        return
    end

    if #Notifications.Queue < Notifications.MaxQueue then
        table.insert(Notifications.Queue, Options)
    end

    Notifications.Load()
end

function Notifications.Load()
    if Notifications.Module or Notifications.Loading or Notifications.Failed then
        return
    end

    Notifications.Loading = true

    task.spawn(function()
        local Source, Failure = Http.Try({ Github.NotificationsUrl .. "?t=" .. tostring(os.time()) }, 3)
        local Module = nil

        if Source then
            local Chunk, CompileError = loadstring(Source)

            if Chunk then
                local Ran, Result = pcall(Chunk)

                if Ran and type(Result) == "table" then
                    Module = Result
                else
                    Failure = tostring(Result)
                end
            else
                Failure = tostring(CompileError)
            end
        end

        Notifications.Loading = false

        if not Module then
            Notifications.Failed = true
            Notifications.Queue = {}
            warn("[Ecohub] Notifications failed: " .. tostring(Failure))
            return
        end

        pcall(Module.SetSide, "Right")
        pcall(Module.SetGroup, true)

        Notifications.Module = Module

        local Queue = Notifications.Queue
        Notifications.Queue = {}

        for _, Options in ipairs(Queue) do
            Notifications.Send(Options)
        end
    end)
end

function Notifications.Report(Title, Detail, Kind)
    local Message = tostring(Detail)
    local Short = Message

    warn("[Ecohub] " .. tostring(Title) .. ": " .. Message)

    if #Short > Notifications.MaxText then
        Short = string.sub(Short, 1, Notifications.MaxText) .. "..."
    end

    task.spawn(Notifications.Send, {
        Title = tostring(Title),
        Description = Short,
        Type = Kind == "Warning" and "Warning" or "Error",
        Duration = Notifications.Duration,
        RichText = false
    })
end

-- // Destino
local Destino = {}

function Destino.Obter()
    local Alvo = (gethui and gethui()) or CoreGui

    if not pcall(function() return Alvo.Name end) then
        Alvo = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    return Alvo
end

function Destino.PlayerGui()
    local Jogador = Players.LocalPlayer
    return Jogador and Jogador:FindFirstChildOfClass("PlayerGui")
end

-- // Components
local Components = {
    Arquivos = {
        Language = { "language", "Language", "languages", "Languages" },
        Elements = { "Elements", "elements" },
        Tabs = { "Tabs", "tabs" }
    },
    Extensoes = { ".luau", ".lua" },
    Cabecalho = "local Context = ...; ",
    Language = nil,
    Elements = nil,
    Tabs = nil,
    Contexto = nil
}

Components.Validos = {
    Language = function(Modulo) return type(Modulo.Translate) == "function" end,
    Elements = function(Modulo) return Modulo.Registry ~= nil and Modulo.Builder ~= nil end,
    Tabs = function(Modulo) return type(Modulo.Adicionar) == "function" end
}

Components.Fallback = {
    Roblox = { Load = function() end, Get = function() end },
    Translate = function(Texto) return Texto end,
    Upper = function(Texto) return string.upper(Texto) end,
    Bind = function() end,
    BindInstance = function() end,
    Attach = function() end,
    Watch = function() end,
    Refresh = function() end,
    SetLang = function() end,
    GetLang = function() return "en" end,
    Is = function(Lang) return Lang == "en" end,
    IsActive = function() return false end,
    Add = function() return false end,
    AddMany = function() return false end,
    OnChange = function() return function() end end
}

Components.Locale = setmetatable({}, {
    __index = function(_, Chave)
        local Atual = Components.Language or Components.Fallback
        return Atual[Chave] or Components.Fallback[Chave]
    end
})

function Components.Montar()
    Components.Contexto = {
        Util = Util,
        Http = Http,
        Github = Github,
        Themes = Themes,
        Report = Notifications.Report,
        Env = Runtime.Env,
        IsTouch = Runtime.Touch,
        GetPlayerGui = Destino.PlayerGui,
        Locale = Components.Locale
    }

    return Components.Contexto
end

function Components.Urls(Nomes)
    local Carimbo = "?t=" .. tostring(os.time())
    local Urls = {}
    local Reservas = {}

    for _, Nome in ipairs(Nomes) do
        for _, Extensao in ipairs(Components.Extensoes) do
            local Caminho = Github.ComponentsPath .. "/" .. Nome .. Extensao
            table.insert(Urls, Github.Raw(Caminho) .. Carimbo)
            table.insert(Reservas, Github.Cdn(Caminho))
        end
    end

    for _, Url in ipairs(Reservas) do
        table.insert(Urls, Url)
    end

    return Urls
end

function Components.Ler(Nomes)
    local Codigo, Falha = Http.Try(Components.Urls(Nomes), 2)

    if not Codigo then
        return nil, tostring(Falha)
    end

    local Funcao, Erro = loadstring(Util.Prepare(Codigo, Components.Cabecalho))

    if not Funcao then
        return nil, tostring(Erro)
    end

    local Rodou, Resultado = pcall(Funcao, Components.Contexto)

    if not Rodou then
        return nil, tostring(Resultado)
    end

    return Resultado
end

function Components.Carregar(Extras)
    local Contexto = Components.Montar()

    for Chave, Valor in pairs(Extras or {}) do
        Contexto[Chave] = Valor
    end

    local Pendentes = 0

    for Campo, Nomes in pairs(Components.Arquivos) do
        if not Components[Campo] then
            Pendentes = Pendentes + 1

            task.spawn(function()
                local Resultado, Erro = Components.Ler(Nomes)

                if type(Resultado) == "table" and Components.Validos[Campo](Resultado) then
                    Components[Campo] = Resultado
                else
                    Notifications.Report(Campo .. " failed", Erro or "invalid component", Campo == "Language" and "Warning" or nil)
                end

                Pendentes = Pendentes - 1
            end)
        end
    end

    while Pendentes > 0 do
        task.wait(0.05)
    end
end

-- // Antigo
local Antigo = { Nomes = { "Ecohub", "EcohubToggle" } }

function Antigo.Remover(Alvo)
    local Destruir = Runtime.Env.EcoHubDestroy

    if type(Destruir) == "function" then
        pcall(Destruir)
    end

    for _, Nome in ipairs(Antigo.Nomes) do
        local Existente = Alvo:FindFirstChild(Nome)

        while Existente do
            Existente:Destroy()
            Existente = Alvo:FindFirstChild(Nome)
        end
    end
end

-- // Arrastar
local Arrastar = { Limite = 6 }

function Arrastar.Aplicar(Alvo, Alcas)
    local Estado = { Moveu = false, Bloqueado = false }
    local Arrastando = false
    local Inicio
    local PosicaoInicial

    for _, Alca in ipairs(Alcas or { Alvo }) do
        Alca.InputBegan:Connect(function(Input)
            if Estado.Bloqueado then
                return
            end

            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Arrastando = true
                Estado.Moveu = false
                Inicio = Input.Position
                PosicaoInicial = Alvo.Position
                Input.Changed:Connect(function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Arrastando = false
                    end
                end)
            end
        end)
    end

    local Conexao = UserInputService.InputChanged:Connect(function(Input)
        if Arrastando and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
            local Delta = Input.Position - Inicio

            if Delta.Magnitude > Arrastar.Limite then
                Estado.Moveu = true
            end

            Alvo.Position = UDim2.new(
                PosicaoInicial.X.Scale,
                PosicaoInicial.X.Offset + Delta.X,
                PosicaoInicial.Y.Scale,
                PosicaoInicial.Y.Offset + Delta.Y
            )
        end
    end)

    Alvo.Destroying:Connect(function()
        Conexao:Disconnect()
    end)

    return Estado
end

-- // Toggle
local Toggle = {
    Tamanho = 48,
    Raio = 10,
    Margem = 20,
    Textura = "rbxassetid://77526194033506",
    Transparencia = 0.3,
    Tecla = Enum.KeyCode.RightShift,
    Tela = nil,
    Botao = nil,
    Janela = nil,
    Conexao = nil
}

function Toggle.Esconder()
    Toggle.Janela.Visible = false
end

function Toggle.Alternar()
    Toggle.Janela.Visible = not Toggle.Janela.Visible
end

function Toggle.Destruir()
    if Toggle.Conexao then
        Toggle.Conexao:Disconnect()
        Toggle.Conexao = nil
    end

    if Toggle.Tela then
        Toggle.Tela:Destroy()
        Toggle.Tela = nil
    end
end

function Toggle.Criar(Alvo, Janela)
    Toggle.Destruir()

    local Tela = Instance.new("ScreenGui")
    Tela.Name = "EcohubToggle"
    Tela.ResetOnSpawn = false
    Tela.IgnoreGuiInset = true
    Tela.DisplayOrder = 99
    Tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Tela.Parent = Alvo

    local Botao = Instance.new("TextButton")
    Botao.Name = "ToggleButton"
    Botao.Size = UDim2.fromOffset(Toggle.Tamanho, Toggle.Tamanho)
    Botao.Position = UDim2.new(0, Toggle.Margem, 0.5, -Toggle.Tamanho / 2)
    Botao.BackgroundColor3 = Themes.Background
    Botao.BorderSizePixel = 0
    Botao.Text = ""
    Botao.AutoButtonColor = false
    Botao.ClipsDescendants = true
    Botao.Parent = Tela

    local Canto = Instance.new("UICorner")
    Canto.CornerRadius = UDim.new(0, Toggle.Raio)
    Canto.Parent = Botao

    local Borda = Instance.new("UIStroke")
    Borda.Thickness = 1.5
    Borda.Color = Themes.Border
    Borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Borda.Parent = Botao

    local Textura = Instance.new("ImageLabel")
    Textura.Name = "Texture"
    Textura.Size = UDim2.fromScale(1, 1)
    Textura.Position = UDim2.fromScale(0.5, 0.5)
    Textura.AnchorPoint = Vector2.new(0.5, 0.5)
    Textura.BackgroundTransparency = 1
    Textura.Image = Toggle.Textura
    Textura.ImageTransparency = Toggle.Transparencia
    Textura.ScaleType = Enum.ScaleType.Crop
    Textura.ZIndex = 1
    Textura.Parent = Botao

    local CantoTextura = Instance.new("UICorner")
    CantoTextura.CornerRadius = UDim.new(0, Toggle.Raio)
    CantoTextura.Parent = Textura

    local Estado = Arrastar.Aplicar(Botao)

    Botao.Activated:Connect(function()
        if not Estado.Moveu then
            Toggle.Alternar()
        end
    end)

    Toggle.Conexao = UserInputService.InputBegan:Connect(function(Input, Processado)
        if not Processado and Input.KeyCode == Toggle.Tecla then
            Toggle.Alternar()
        end
    end)

    Toggle.Tela = Tela
    Toggle.Botao = Botao
    Toggle.Janela = Janela

    return Botao
end

-- // Fechar
local Fechar = {
    Largura = 320,
    Altura = 164,
    Raio = 14,
    Titulo = "Close Ecohub?",
    Descricao = "The panel will be removed from the screen. To open it again, run the script again.",
    Fundo = nil
}

function Fechar.Mostrar()
    Fechar.Fundo.Visible = true
end

function Fechar.Ocultar()
    Fechar.Fundo.Visible = false
end

function Fechar.Botao(Pai, Texto, CorFundo, CorTexto, Ordem)
    local Botao = Instance.new("TextButton")
    Botao.Name = Texto
    Botao.Size = UDim2.new(0.5, -5, 1, 0)
    Botao.BackgroundColor3 = CorFundo
    Botao.BorderSizePixel = 0
    Botao.AutoButtonColor = false
    Botao.Text = Texto
    Botao.TextColor3 = CorTexto
    Botao.TextSize = 13
    Botao.Font = Enum.Font.GothamMedium
    Botao.LayoutOrder = Ordem
    Botao.Parent = Pai

    local Canto = Instance.new("UICorner")
    Canto.CornerRadius = UDim.new(0, 8)
    Canto.Parent = Botao

    return Botao
end

function Fechar.Criar(Janela, Raio, AoConfirmar)
    local Fundo = Instance.new("TextButton")
    Fundo.Name = "Confirmacao"
    Fundo.Size = UDim2.fromScale(1, 1)
    Fundo.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Fundo.BackgroundTransparency = 0.45
    Fundo.BorderSizePixel = 0
    Fundo.AutoButtonColor = false
    Fundo.Text = ""
    Fundo.Visible = false
    Fundo.ZIndex = 10
    Fundo.Parent = Janela

    local CantoFundo = Instance.new("UICorner")
    CantoFundo.CornerRadius = UDim.new(0, Raio)
    CantoFundo.Parent = Fundo

    local Caixa = Instance.new("Frame")
    Caixa.Name = "Caixa"
    Caixa.AnchorPoint = Vector2.new(0.5, 0.5)
    Caixa.Position = UDim2.fromScale(0.5, 0.5)
    Caixa.Size = UDim2.fromOffset(Fechar.Largura, Fechar.Altura)
    Caixa.BackgroundColor3 = Themes.Palette
    Caixa.BorderSizePixel = 0
    Caixa.Active = true
    Caixa.Parent = Fundo

    local Canto = Instance.new("UICorner")
    Canto.CornerRadius = UDim.new(0, Fechar.Raio)
    Canto.Parent = Caixa

    local Borda = Instance.new("UIStroke")
    Borda.Thickness = 1.5
    Borda.Color = Themes.Border
    Borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Borda.Parent = Caixa

    local Titulo = Instance.new("TextLabel")
    Titulo.Name = "Titulo"
    Titulo.Position = UDim2.fromOffset(16, 18)
    Titulo.Size = UDim2.new(1, -32, 0, 22)
    Titulo.BackgroundTransparency = 1
    Titulo.Text = Fechar.Titulo
    Titulo.TextColor3 = Themes.Name
    Titulo.TextSize = 16
    Titulo.Font = Enum.Font.GothamMedium
    Titulo.TextXAlignment = Enum.TextXAlignment.Left
    Titulo.Parent = Caixa

    local Descricao = Instance.new("TextLabel")
    Descricao.Name = "Descricao"
    Descricao.Position = UDim2.fromOffset(16, 46)
    Descricao.Size = UDim2.new(1, -32, 0, 54)
    Descricao.BackgroundTransparency = 1
    Descricao.Text = Fechar.Descricao
    Descricao.TextColor3 = Themes.Inactive
    Descricao.TextSize = 13
    Descricao.Font = Enum.Font.Gotham
    Descricao.TextWrapped = true
    Descricao.TextXAlignment = Enum.TextXAlignment.Left
    Descricao.TextYAlignment = Enum.TextYAlignment.Top
    Descricao.Parent = Caixa

    local Botoes = Instance.new("Frame")
    Botoes.Name = "Botoes"
    Botoes.Position = UDim2.new(0, 16, 1, -52)
    Botoes.Size = UDim2.new(1, -32, 0, 36)
    Botoes.BackgroundTransparency = 1
    Botoes.BorderSizePixel = 0
    Botoes.Parent = Caixa

    local Layout = Instance.new("UIListLayout")
    Layout.FillDirection = Enum.FillDirection.Horizontal
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 10)
    Layout.Parent = Botoes

    local Cancelar = Fechar.Botao(Botoes, "Cancel", Themes.Field, Themes.Name, 1)
    local Confirmar = Fechar.Botao(Botoes, "Confirm", Themes.Active, Themes.Background, 2)

    Cancelar.Activated:Connect(function()
        Fechar.Ocultar()
    end)

    Confirmar.Activated:Connect(function()
        if AoConfirmar then
            AoConfirmar()
        else
            Janela.Parent:Destroy()
        end
    end)

    Fechar.Fundo = Fundo

    return Fundo
end

-- // Maximizar
local Maximizar = {
    Icones = {
        Max = "rbxassetid://9886659406",
        Restore = "rbxassetid://9886659001"
    },
    Margem = 24,
    Duracao = 0.25,
    Ativo = false,
    TamanhoOriginal = nil,
    PosicaoOriginal = nil,
    Janela = nil,
    Arraste = nil,
    Icone = nil
}

function Maximizar.Preparar(Janela, Arraste)
    Maximizar.Janela = Janela
    Maximizar.Arraste = Arraste
    Maximizar.Ativo = false
end

function Maximizar.Mover(Tamanho, Posicao)
    local Info = TweenInfo.new(Maximizar.Duracao, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(Maximizar.Janela, Info, { Size = Tamanho, Position = Posicao }):Play()
end

function Maximizar.Alternar()
    if Maximizar.Ativo then
        Maximizar.Ativo = false
        Maximizar.Arraste.Bloqueado = false
        Maximizar.Icone.Image = Maximizar.Icones.Max
        Maximizar.Mover(Maximizar.TamanhoOriginal, Maximizar.PosicaoOriginal)
    else
        Maximizar.Ativo = true
        Maximizar.TamanhoOriginal = Maximizar.Janela.Size
        Maximizar.PosicaoOriginal = Maximizar.Janela.Position
        Maximizar.Arraste.Bloqueado = true
        Maximizar.Icone.Image = Maximizar.Icones.Restore
        Maximizar.Mover(
            UDim2.new(1, -Maximizar.Margem * 2, 1, -Maximizar.Margem * 2),
            UDim2.fromScale(0.5, 0.5)
        )
    end
end

-- // Controles
local Controles = {
    Icones = {
        Min = "rbxassetid://9886659276",
        Close = "rbxassetid://9886659671"
    },
    Tamanho = 28,
    Icone = 14,
    Espaco = 2,
    Margem = 10,
    Topo = 8,
    Quantidade = 3
}

function Controles.Botao(Pai, Nome, Imagem, Ordem, Acao)
    local Botao = Instance.new("TextButton")
    Botao.Name = Nome
    Botao.Size = UDim2.fromOffset(Controles.Tamanho, Controles.Tamanho)
    Botao.BackgroundTransparency = 1
    Botao.BorderSizePixel = 0
    Botao.AutoButtonColor = false
    Botao.Text = ""
    Botao.LayoutOrder = Ordem
    Botao.Parent = Pai

    local Icone = Instance.new("ImageLabel")
    Icone.Name = "Icone"
    Icone.AnchorPoint = Vector2.new(0.5, 0.5)
    Icone.Position = UDim2.fromScale(0.5, 0.5)
    Icone.Size = UDim2.fromOffset(Controles.Icone, Controles.Icone)
    Icone.BackgroundTransparency = 1
    Icone.Image = Imagem
    Icone.ImageColor3 = Themes.Inactive
    Icone.Parent = Botao

    Botao.MouseEnter:Connect(function()
        Icone.ImageColor3 = Themes.Name
    end)

    Botao.MouseLeave:Connect(function()
        Icone.ImageColor3 = Themes.Inactive
    end)

    Botao.Activated:Connect(function()
        Acao()
    end)

    return Botao, Icone
end

function Controles.Criar(Janela)
    local Largura = Controles.Tamanho * Controles.Quantidade + Controles.Espaco * (Controles.Quantidade - 1)

    local Barra = Instance.new("Frame")
    Barra.Name = "Controles"
    Barra.AnchorPoint = Vector2.new(1, 0)
    Barra.Position = UDim2.new(1, -Controles.Margem, 0, Controles.Topo)
    Barra.Size = UDim2.fromOffset(Largura, Controles.Tamanho)
    Barra.BackgroundTransparency = 1
    Barra.BorderSizePixel = 0
    Barra.Parent = Janela

    local Layout = Instance.new("UIListLayout")
    Layout.FillDirection = Enum.FillDirection.Horizontal
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, Controles.Espaco)
    Layout.Parent = Barra

    Controles.Botao(Barra, "Minimizar", Controles.Icones.Min, 1, Toggle.Esconder)

    local _, IconeMaximizar = Controles.Botao(Barra, "Maximizar", Maximizar.Icones.Max, 2, Maximizar.Alternar)
    Maximizar.Icone = IconeMaximizar

    Controles.Botao(Barra, "Fechar", Controles.Icones.Close, 3, Fechar.Mostrar)

    return Barra
end

-- // Scroll
local Scroll = {
    Largura = 6,
    Espera = 0.9,
    Tween = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
}

function Scroll.Aplicar(scroll)
    scroll.ScrollBarThickness = 0
    scroll.ScrollBarImageTransparency = 1

    local parent = scroll.Parent
    local width = Scroll.Largura

    local bar = Util.Create("Frame", {
        Name = "ScrollArea",
        AnchorPoint = scroll.AnchorPoint,
        Position = scroll.Position,
        Size = scroll.Size,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = scroll.ZIndex + 5
    }, parent)

    local track = Util.Create("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -2, 0, 2),
        Size = UDim2.new(0, width + 2, 1, -4),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, bar)

    local thumb = Util.Create("Frame", {
        Name = "Thumb",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.fromOffset(width, 24),
        BackgroundColor3 = Themes.Inactive,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = false,
        Visible = false
    }, track)
    Util.Corner(thumb, width / 2)

    local shown = false
    local overScroll = false
    local overThumb = false
    local dragging = false
    local last = 0

    local function paint()
        local target = 1

        if shown then
            target = (overThumb or dragging) and 0.2 or 0.55
        end

        Util.Tween(thumb, Scroll.Tween, { BackgroundTransparency = target })
    end

    local function reveal()
        last = os.clock()

        if shown then
            return
        end

        shown = true
        thumb.Active = true
        paint()

        task.spawn(function()
            while shown and thumb.Parent do
                task.wait(0.15)

                if not (overScroll or overThumb or dragging) and os.clock() - last > Scroll.Espera then
                    shown = false
                    thumb.Active = false
                    paint()
                end
            end
        end)
    end

    local function update()
        local view = scroll.AbsoluteSize.Y
        local canvas = scroll.AbsoluteCanvasSize.Y
        local room = track.AbsoluteSize.Y
        local range = canvas - view

        if range <= 1 or view <= 0 or room <= 0 then
            thumb.Visible = false
            return
        end

        local height = math.clamp(room * view / canvas, 24, room)
        local alpha = math.clamp(scroll.CanvasPosition.Y / range, 0, 1)

        thumb.Size = UDim2.fromOffset(width, height)
        thumb.Position = UDim2.new(1, -1, 0, alpha * (room - height))
        thumb.Visible = true
    end

    local function mirror()
        bar.AnchorPoint = scroll.AnchorPoint
        bar.Position = scroll.Position
        bar.Size = scroll.Size
        update()
    end

    for _, property in ipairs({ "AnchorPoint", "Position", "Size" }) do
        scroll:GetPropertyChangedSignal(property):Connect(mirror)
    end

    scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(update)
    track:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        update()
        reveal()
    end)

    if parent:IsA("GuiObject") then
        parent:GetPropertyChangedSignal("Visible"):Connect(update)
    end

    scroll.MouseEnter:Connect(function()
        overScroll = true
        reveal()
    end)

    scroll.MouseLeave:Connect(function()
        overScroll = false
        last = os.clock()
    end)

    scroll.MouseMoved:Connect(function()
        if shown then
            last = os.clock()
        else
            reveal()
        end
    end)

    thumb.MouseEnter:Connect(function()
        overThumb = true
        paint()
    end)

    thumb.MouseLeave:Connect(function()
        overThumb = false
        last = os.clock()
        paint()
    end)

    thumb.InputBegan:Connect(function(input)
        if not shown or not Util.IsPress(input) then
            return
        end

        dragging = true
        paint()

        local startY = input.Position.Y
        local startCanvas = scroll.CanvasPosition.Y
        local moveConnection
        local endConnection

        local function finish()
            dragging = false
            last = os.clock()

            if moveConnection then
                moveConnection:Disconnect()
            end

            if endConnection then
                endConnection:Disconnect()
            end

            paint()
        end

        moveConnection = UserInputService.InputChanged:Connect(function(move)
            if not Util.IsMove(move) then
                return
            end

            local room = track.AbsoluteSize.Y
            local travel = room - thumb.AbsoluteSize.Y
            local range = scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteSize.Y

            if travel <= 0 or range <= 0 then
                return
            end

            local delta = move.Position.Y - startY
            scroll.CanvasPosition = Vector2.new(scroll.CanvasPosition.X, math.clamp(startCanvas + delta * range / travel, 0, range))
        end)

        endConnection = UserInputService.InputEnded:Connect(function(ended)
            if Util.IsPress(ended) then
                finish()
            end
        end)
    end)

    task.defer(update)
    return bar
end

-- // Sidebar
local Sidebar = {
    LarguraAberta = 170,
    LarguraFechada = 56,
    AlturaTopo = 60,
    Duracao = 0.25,
    Titulo = "Ecohub",
    Subtitulo = "Panel",
    IconeFechar = "sidebar-close",
    IconeAbrir = "sidebar-open",
    TamanhoRecolher = 28,
    IconeTamanhoRecolher = 14,
    Aberta = true,
    BotaoRecolher = nil,
    IconeBotao = nil,
    Barra = nil,
    Divisor = nil,
    Conteudo = nil,
    Lista = nil,
    RotuloTitulo = nil,
    RotuloSubtitulo = nil,
    Cabecalho = nil,
    Textos = {},
    Ouvintes = {}
}

function Sidebar.Animar(Objeto, Propriedades)
    local Info = TweenInfo.new(Sidebar.Duracao, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(Objeto, Info, Propriedades):Play()
end

function Sidebar.Ouvir(Funcao)
    table.insert(Sidebar.Ouvintes, Funcao)
end

function Sidebar.Avisar()
    for _, Funcao in ipairs(Sidebar.Ouvintes) do
        task.spawn(pcall, Funcao, Sidebar.Aberta)
    end
end

function Sidebar.AtualizarRecolher()
    local Posicao = Sidebar.Aberta and UDim2.new(1, -28, 0.5, 0) or UDim2.new(0.5, 0, 0.5, 0)
    local Nome = Sidebar.Aberta and Sidebar.IconeFechar or Sidebar.IconeAbrir

    Sidebar.IconeBotao.Image = Icons.Obter(Nome)
    Sidebar.Animar(Sidebar.BotaoRecolher, { Position = Posicao })
end

function Sidebar.Alternar()
    Sidebar.Aberta = not Sidebar.Aberta

    local Largura = Sidebar.Aberta and Sidebar.LarguraAberta or Sidebar.LarguraFechada
    local Transparencia = Sidebar.Aberta and 0 or 1

    Sidebar.Animar(Sidebar.Barra, { Size = UDim2.new(0, Largura, 1, 0) })
    Sidebar.Animar(Sidebar.Divisor, { Position = UDim2.fromOffset(Largura, 0) })
    Sidebar.Animar(Sidebar.Conteudo, {
        Position = UDim2.fromOffset(Largura + 1, 0),
        Size = UDim2.new(1, -(Largura + 1), 1, 0)
    })

    for _, Texto in ipairs(Sidebar.Textos) do
        Sidebar.Animar(Texto, { TextTransparency = Transparencia })
    end

    Sidebar.AtualizarRecolher()
    Sidebar.Avisar()
end

function Sidebar.CriarRecolher(Pai)
    local Botao = Instance.new("TextButton")
    Botao.Name = "Recolher"
    Botao.AnchorPoint = Vector2.new(0.5, 0.5)
    Botao.Position = UDim2.new(1, -28, 0.5, 0)
    Botao.Size = UDim2.fromOffset(Sidebar.TamanhoRecolher, Sidebar.TamanhoRecolher)
    Botao.BackgroundTransparency = 1
    Botao.BorderSizePixel = 0
    Botao.AutoButtonColor = false
    Botao.Text = ""
    Botao.Parent = Pai

    local Icone = Icons.Criar(Botao, Sidebar.IconeFechar, Sidebar.IconeTamanhoRecolher, Themes.Inactive)
    Icone.AnchorPoint = Vector2.new(0.5, 0.5)
    Icone.Position = UDim2.fromScale(0.5, 0.5)

    Botao.MouseEnter:Connect(function()
        Icone.ImageColor3 = Themes.Name
    end)

    Botao.MouseLeave:Connect(function()
        Icone.ImageColor3 = Themes.Inactive
    end)

    Botao.Activated:Connect(function()
        Sidebar.Alternar()
    end)

    Sidebar.BotaoRecolher = Botao
    Sidebar.IconeBotao = Icone

    return Botao
end

function Sidebar.Criar(Janela, Conteudo, Raio)
    Sidebar.Aberta = true
    Sidebar.Textos = {}
    Sidebar.Ouvintes = {}
    Sidebar.Conteudo = Conteudo

    local Barra = Instance.new("Frame")
    Barra.Name = "Sidebar"
    Barra.Size = UDim2.new(0, Sidebar.LarguraAberta, 1, 0)
    Barra.BackgroundColor3 = Themes.Palette
    Barra.BorderSizePixel = 0
    Barra.Parent = Janela

    local CantoBarra = Instance.new("UICorner")
    CantoBarra.CornerRadius = UDim.new(0, Raio)
    CantoBarra.Parent = Barra

    local Preenchimento = Instance.new("Frame")
    Preenchimento.Name = "Preenchimento"
    Preenchimento.AnchorPoint = Vector2.new(1, 0)
    Preenchimento.Position = UDim2.fromScale(1, 0)
    Preenchimento.Size = UDim2.new(0, Raio, 1, 0)
    Preenchimento.BackgroundColor3 = Themes.Palette
    Preenchimento.BorderSizePixel = 0
    Preenchimento.Parent = Barra

    local Cabecalho = Instance.new("Frame")
    Cabecalho.Name = "Cabecalho"
    Cabecalho.Size = UDim2.new(1, 0, 0, Sidebar.AlturaTopo)
    Cabecalho.BackgroundTransparency = 1
    Cabecalho.BorderSizePixel = 0
    Cabecalho.ClipsDescendants = true
    Cabecalho.Parent = Barra

    local Titulo = Instance.new("TextLabel")
    Titulo.Name = "Titulo"
    Titulo.Position = UDim2.fromOffset(16, 12)
    Titulo.Size = UDim2.new(1, -64, 0, 20)
    Titulo.BackgroundTransparency = 1
    Titulo.Text = Sidebar.Titulo
    Titulo.TextColor3 = Themes.Name
    Titulo.TextSize = 15
    Titulo.Font = Enum.Font.GothamMedium
    Titulo.TextXAlignment = Enum.TextXAlignment.Left
    Titulo.TextTruncate = Enum.TextTruncate.AtEnd
    Titulo.Parent = Cabecalho

    local Subtitulo = Instance.new("TextLabel")
    Subtitulo.Name = "Subtitulo"
    Subtitulo.Position = UDim2.fromOffset(16, 32)
    Subtitulo.Size = UDim2.new(1, -64, 0, 16)
    Subtitulo.BackgroundTransparency = 1
    Subtitulo.Text = Sidebar.Subtitulo
    Subtitulo.TextColor3 = Themes.Inactive
    Subtitulo.TextSize = 12
    Subtitulo.Font = Enum.Font.Gotham
    Subtitulo.TextXAlignment = Enum.TextXAlignment.Left
    Subtitulo.TextTruncate = Enum.TextTruncate.AtEnd
    Subtitulo.Parent = Cabecalho

    table.insert(Sidebar.Textos, Titulo)
    table.insert(Sidebar.Textos, Subtitulo)

    Sidebar.RotuloTitulo = Titulo
    Sidebar.RotuloSubtitulo = Subtitulo
    Sidebar.Cabecalho = Cabecalho

    Sidebar.CriarRecolher(Cabecalho)

    local Lista = Instance.new("ScrollingFrame")
    Lista.Name = "Lista"
    Lista.Position = UDim2.fromOffset(0, Sidebar.AlturaTopo)
    Lista.Size = UDim2.new(1, 0, 1, -Sidebar.AlturaTopo)
    Lista.BackgroundTransparency = 1
    Lista.BorderSizePixel = 0
    Lista.ScrollBarThickness = 0
    Lista.CanvasSize = UDim2.new(0, 0, 0, 0)
    Lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Lista.ScrollingDirection = Enum.ScrollingDirection.Y
    Lista.Parent = Barra

    local Espaco = Instance.new("UIPadding")
    Espaco.PaddingLeft = UDim.new(0, 10)
    Espaco.PaddingRight = UDim.new(0, 10)
    Espaco.PaddingBottom = UDim.new(0, 10)
    Espaco.Parent = Lista

    local Layout = Instance.new("UIListLayout")
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 4)
    Layout.Parent = Lista

    local Divisor = Instance.new("Frame")
    Divisor.Name = "Divisor"
    Divisor.Position = UDim2.fromOffset(Sidebar.LarguraAberta, 0)
    Divisor.Size = UDim2.new(0, 1, 1, 0)
    Divisor.BackgroundColor3 = Themes.Border
    Divisor.BorderSizePixel = 0
    Divisor.Parent = Janela

    Scroll.Aplicar(Lista)

    Sidebar.Barra = Barra
    Sidebar.Divisor = Divisor
    Sidebar.Lista = Lista

    return Barra
end


-- // Librarys
local Librarys = {
    Window = nil,
    Locale = Components.Locale,
    Forward = {
        "LoadFeature",
        "LoadFeatures",
        "LoadAllFeatures",
        "PreloadFeatures",
        "UnloadFeature",
        "UnloadAllFeatures",
        "GetLoadedFeatures",
        "IsFeatureLoaded",
        "ListFeatures",
        "RefreshFeatures",
        "SetFeaturesSource",
        "SetElementsSource",
        "ListElements",
        "LoadElements",
        "CreateTab",
        "GetTab",
        "SelectTab",
        "TranslateGame"
    }
}

function Librarys.Existe()
    local Janela = Librarys.Window

    if not Janela or Janela.Destroyed then
        Notifications.Report("Window missing", "call CreateWindow first")
        return nil
    end

    return Janela
end

for _, Metodo in ipairs(Librarys.Forward) do
    Librarys[Metodo] = function(_, ...)
        local Janela = Librarys.Existe()

        if not Janela then
            return nil
        end

        return Janela[Metodo](Janela, ...)
    end
end

function Librarys.SetLanguage(Primeiro, Segundo)
    Components.Locale.SetLang(rawequal(Primeiro, Librarys) and Segundo or Primeiro)
end

function Librarys.GetLanguage()
    return Components.Locale.GetLang()
end

function Librarys.AddTranslations(Primeiro, Segundo)
    return Components.Locale.AddMany(rawequal(Primeiro, Librarys) and Segundo or Primeiro)
end

function Librarys.Translate(Primeiro, Segundo)
    return Components.Locale.Translate(tostring(rawequal(Primeiro, Librarys) and Segundo or Primeiro))
end

-- // Tabs
local Vazio = {}

setmetatable(Vazio, {
    __index = function()
        return function()
            return Vazio
        end
    end
})

local TabsAusente = {
    Lista = {},
    AlturaCabecalho = 40,
    Criar = function() end,
    Destruir = function() end,
    Selecionar = function() end,
    Obter = function() return nil end,
    Adicionar = function() return Vazio end
}

local Tabs = TabsAusente

-- // Save
local Save = {
    Arquivo = "Ecohub.json",
    Atraso = 1,
    Raiz = nil,
    Agendado = false,
    Chave = tostring(game.PlaceId)
}

function Save.Suporta()
    return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

function Save.Codificar(Valor)
    local Tipo = typeof(Valor)

    if Tipo == "Color3" then
        return { __t = "C", r = Valor.R, g = Valor.G, b = Valor.B }
    end

    if Tipo == "EnumItem" then
        return { __t = "E", v = tostring(Valor) }
    end

    if Tipo == "table" then
        local Copia = {}

        if #Valor > 0 then
            for Indice, Item in ipairs(Valor) do
                Copia[Indice] = Save.Codificar(Item)
            end
        else
            for Chave, Item in pairs(Valor) do
                Copia[tostring(Chave)] = Save.Codificar(Item)
            end
        end

        return Copia
    end

    if Tipo == "number" or Tipo == "string" or Tipo == "boolean" then
        return Valor
    end

    return nil
end

function Save.Decodificar(Valor)
    if type(Valor) ~= "table" then
        return Valor
    end

    if Valor.__t == "C" then
        return Color3.new(Valor.r, Valor.g, Valor.b)
    end

    if Valor.__t == "E" then
        local Familia, Nome = string.match(tostring(Valor.v), "^Enum%.([^%.]+)%.([^%.]+)$")
        local Sucesso, Item = pcall(function()
            return Enum[Familia][Nome]
        end)

        return Sucesso and Item or nil
    end

    local Copia = {}

    for Chave, Item in pairs(Valor) do
        Copia[Chave] = Save.Decodificar(Item)
    end

    return Copia
end

function Save.Carregar()
    if Save.Raiz then
        return Save.Raiz
    end

    Save.Raiz = {}

    if Save.Suporta() and isfile(Save.Arquivo) then
        local Sucesso, Dados = pcall(function()
            return HttpService:JSONDecode(readfile(Save.Arquivo))
        end)

        if Sucesso and type(Dados) == "table" then
            Save.Raiz = Dados
        end
    end

    if type(Save.Raiz[Save.Chave]) ~= "table" then
        Save.Raiz[Save.Chave] = {}
    end

    return Save.Raiz
end

function Save.Escrever()
    Save.Agendado = false

    if not Save.Suporta() or not Save.Raiz then
        return
    end

    local Sucesso, Texto = pcall(HttpService.JSONEncode, HttpService, Save.Raiz)

    if Sucesso then
        pcall(writefile, Save.Arquivo, Texto)
    end
end

function Save.Agendar()
    if Save.Agendado then
        return
    end

    Save.Agendado = true
    task.delay(Save.Atraso, Save.Escrever)
end

function Save.Alinhar(...)
    local Argumentos = { ... }

    if rawequal(Argumentos[1], Save) then
        return Argumentos[2], Argumentos[3]
    end

    return Argumentos[1], Argumentos[2]
end

function Save.Get(...)
    local Chave, Padrao = Save.Alinhar(...)
    local Valor = Save.Carregar()[Save.Chave][tostring(Chave)]

    if Valor == nil then
        return Padrao
    end

    return Save.Decodificar(Valor)
end

function Save.Set(...)
    local Chave, Valor = Save.Alinhar(...)

    Save.Carregar()[Save.Chave][tostring(Chave)] = Save.Codificar(Valor)
    Save.Agendar()
end

function Save.Delete(...)
    local Chave = Save.Alinhar(...)

    Save.Carregar()[Save.Chave][tostring(Chave)] = nil
    Save.Agendar()
end

function Save.Flush()
    if Save.Agendado then
        Save.Escrever()
    end
end

-- // Features
local Report = Notifications.Report
local env = Runtime.Env

local Features = {
    Header = "local Window, Library = ...; local Windows, Librarys = Window, Library; ",
    Defaults = {
        Retries = 3,
        MaxParallel = 6,
        Parallel = 3,
        MaxSize = 8388608,
        Timeout = 45,
        AttemptTimeout = 20,
        HedgeDelay = 1.2,
        RunTimeout = 8,
        IndexRefresh = 5,
        IndexCooldown = 15,
        IndexWait = 8,
        FolderFresh = 10,
        ElementsWait = 12,
        PreloadTtl = 90,
        AutoWatch = true,
        WatchInterval = 20,
        WatchBlind = 120,
        ReloadGuard = 60
    }
}

function Features.Init(Window)
    Features.Window = Window
    Features.Loaded = {}
    Features.Order = {}
    Features.Loading = {}
    Features.Downloads = {}
    Features.Queue = {}
    Features.Running = 0
    Features.ElementsReady = false
    Features.Index = nil
    Features.IndexLoading = false
    Features.IndexToken = 0
    Features.IndexFailed = 0
    Features.IndexStamp = 0
    Features.Known = nil
    Features.Head = nil
    Features.Watched = {}
    Features.WatchAll = false
    Features.Watching = false
    Features.Active = {}
    Features.Source = Source.Build(Github.Repo, Github.Branch, Github.FeaturesPath)
    Features.Config = {}

    for Chave, Valor in pairs(Features.Defaults) do
        Features.Config[Chave] = Valor
    end
end

function Features._ToRaw(url)
    local owner, repo, rest = string.match(url, "^https?://github%.com/([^/]+)/([^/]+)/blob/(.+)$")
    if owner then
        return "https://raw.githubusercontent.com/" .. owner .. "/" .. repo .. "/" .. rest
    end
    return url
end

function Features._IsScript(path)
    return string.match(string.lower(tostring(path)), "%.luau?$") ~= nil
end

function Features._Strip(path)
    local stripped = string.gsub(tostring(path), "%.[Ll][Uu][Aa][Uu]?$", "")
    return stripped
end

function Features._Encode(path)
    local encoded = string.gsub(path, "[^/]+", function(segment)
        local safe = string.gsub(segment, "[^%w%-%._~]", function(char)
            return string.format("%%%02X", string.byte(char))
        end)
        return safe
    end)
    return encoded
end

function Features._ParseTree(body, prefix)
    local files = {}
    local ok, data = pcall(HttpService.JSONDecode, HttpService, body)
    if not ok or type(data) ~= "table" or type(data.tree) ~= "table" then
        return files, false, false
    end
    for _, item in ipairs(data.tree) do
        if type(item) == "table" and item.type == "blob" and type(item.path) == "string" then
            if string.sub(item.path, 1, #prefix) == prefix then
                local rel = string.sub(item.path, #prefix + 1)
                if rel ~= "" and Features._IsScript(rel) then
                    files[#files + 1] = rel
                end
            end
        end
    end
    return files, data.truncated == true, true
end

function Features._ParseFlat(body, prefix)
    local files = {}
    local ok, data = pcall(HttpService.JSONDecode, HttpService, body)
    if not ok or type(data) ~= "table" or type(data.files) ~= "table" then
        return files, false, false
    end
    local full = "/" .. prefix
    for _, item in ipairs(data.files) do
        local path = type(item) == "table" and item.name
        if type(path) == "string" and string.sub(path, 1, #full) == full then
            local rel = string.sub(path, #full + 1)
            if rel ~= "" and Features._IsScript(rel) then
                files[#files + 1] = rel
            end
        end
    end
    return files, false, true
end

function Features._ParseAny(body, prefix)
    local files, truncated, valid = Features._ParseTree(body, prefix)
    if valid then
        return files, truncated, true
    end
    return Features._ParseFlat(body, prefix)
end

function Features._Atom(source)
    return "https://github.com/" .. source.Repo .. "/commits/" .. source.Branch .. ".atom"
end

function Features._Pinned(source, head)
    return {
        "https://data.jsdelivr.com/v1/packages/gh/" .. source.Repo .. "@" .. head .. "?structure=flat",
        "https://data.jsdelivr.com/v1/package/gh/" .. source.Repo .. "@" .. head .. "/flat"
    }
end

function Features:_Head(source)
    local ok, body = pcall(Http.Fetch, { Features._Atom(source) }, 1)
    if not ok or type(body) ~= "string" then
        return nil
    end
    local sha = string.match(body, "Grit::Commit/(%x+)") or string.match(body, "/commit/(%x+)")
    if sha and #sha >= 7 then
        return sha
    end
    return nil
end

function Features:_Gather(urls, prefix)
    local found = {}
    local pending = #urls
    local deadline = os.clock() + self.Config.AttemptTimeout

    for _, url in ipairs(urls) do
        task.spawn(function()
            local ok, body = pcall(Http.Get, url)
            if ok then
                local parsed, files = pcall(Features._ParseAny, body, prefix)
                if parsed and type(files) == "table" then
                    for _, rel in ipairs(files) do
                        found[#found + 1] = rel
                    end
                end
            end
            pending = pending - 1
        end)
    end

    while pending > 0 and os.clock() < deadline and not self.Window.Destroyed do
        task.wait(0.03)
    end
    return found
end

function Features:_Collect(source)
    local prefix = source.Prefix
    local seed = {}

    local ok, body = pcall(Http.Fetch, { source.Tree }, 2)
    if ok then
        local files, truncated, valid = Features._ParseAny(body, prefix)
        if valid and not truncated then
            return files, true
        end
        for _, rel in ipairs(files) do
            seed[#seed + 1] = rel
        end
    end

    local head = self:_Head(source)
    if head then
        local found = self:_Gather(Features._Pinned(source, head), prefix)
        for _, rel in ipairs(seed) do
            found[#found + 1] = rel
        end
        if #found > 0 then
            return found, true
        end
    end

    local found = self:_Gather({ source.List, source.Flat }, prefix)
    for _, rel in ipairs(seed) do
        found[#found + 1] = rel
    end
    if #found > 0 then
        return found, false
    end
    return nil, false
end

function Features:_BuildIndex(source)
    local files, exact = self:_Collect(source)
    if not files then
        return nil
    end

    table.sort(files, function(a, b)
        return string.lower(a) < string.lower(b)
    end)

    local index = { Files = {}, ByPath = {}, ByStem = {}, Folders = {}, Exact = exact }
    for _, rel in ipairs(files) do
        local key = string.lower(Features._Strip(rel))
        if not index.ByPath[key] then
            index.ByPath[key] = rel
            index.Files[#index.Files + 1] = rel
            local stem = string.match(key, "([^/]+)$")
            if not index.ByStem[stem] then
                index.ByStem[stem] = rel
            end
            local folder = key
            while true do
                folder = string.match(folder, "^(.+)/[^/]+$")
                if not folder then
                    break
                end
                index.Folders[folder] = true
            end
        end
    end
    return index
end

function Features:_Diff(index)
    local added = {}
    local first = self.Known == nil
    local known = self.Known or {}
    for _, rel in ipairs(index.Files) do
        local key = string.lower(Features._Strip(rel))
        if not known[key] then
            known[key] = true
            if not first then
                added[#added + 1] = rel
            end
        end
    end
    self.Known = known
    return added
end

function Features:_LoadIndex(force, maxWait)
    if self.Index and not force then
        return self.Index
    end

    if not self.IndexLoading then
        local cooling = self.IndexFailed > 0 and os.clock() - self.IndexFailed < self.Config.IndexCooldown
        if cooling and not force then
            return self.Index
        end

        self.IndexToken = self.IndexToken + 1
        local token = self.IndexToken
        local source = self.Source
        self.IndexLoading = true

        task.spawn(function()
            local ok, index = pcall(self._BuildIndex, self, source)
            if self.IndexToken ~= token then
                return
            end
            self.IndexLoading = false
            if ok and index then
                local added = self:_Diff(index)
                self.Index = index
                self.IndexFailed = 0
                self.IndexStamp = os.clock()
                self:_AutoLoad(added)
            else
                if not ok then
                    Report("Feature index failed", index)
                end
                self.IndexFailed = os.clock()
            end
        end)
    end

    local started = os.clock()
    local limit = maxWait or self.Config.Timeout
    while self.IndexLoading and os.clock() - started < limit and not self.Window.Destroyed do
        task.wait(0.05)
    end
    return self.Index
end

function Features:_Fresh(maxAge)
    local now = os.clock()
    if self.Index and now - self.IndexStamp <= maxAge then
        return self.Index
    end
    local cooled = self.IndexFailed == 0 or now - self.IndexFailed > self.Config.IndexCooldown
    if self.Index and not cooled then
        return self.Index
    end
    return self:_LoadIndex(true, self.Config.IndexWait) or self.Index
end

function Features:Warm()
    if self.Index or self.IndexLoading or self.Window.Destroyed then
        return
    end
    task.spawn(function()
        self:_LoadIndex()
    end)
end

function Features:_Watches(key)
    if self.WatchAll then
        return true
    end
    for folder in pairs(self.Watched) do
        if string.sub(key, 1, #folder + 1) == folder .. "/" then
            return true
        end
    end
    return false
end

function Features:_AutoLoad(added)
    if not added or #added == 0 or self.Window.Destroyed then
        return
    end
    local jobs = {}
    for _, rel in ipairs(added) do
        local job = self:_Job(rel)
        if not self.Loaded[job.Key] and not self.Loading[job.Key] and self:_Watches(job.Key) then
            jobs[#jobs + 1] = job
        end
    end
    if #jobs == 0 then
        return
    end
    task.spawn(function()
        local outcomes = self:_LoadJobs(jobs, nil, true)
        for _, outcome in ipairs(outcomes) do
            if not outcome.Success then
                warn("[Ecohub] Feature failed: " .. tostring(outcome.Name) .. ": " .. tostring(outcome.Error))
            end
        end
    end)
end

function Features:_Poll()
    if self.IndexLoading or self.Window.Destroyed then
        return
    end
    local index = self.Index
    local stale = not index or not index.Exact
    local head = self:_Head(self.Source)

    if head then
        if head ~= self.Head or stale then
            local before = self.IndexStamp
            self:_LoadIndex(true, self.Config.IndexWait)
            if self.IndexStamp ~= before then
                self.Head = head
            end
        end
    elseif stale or os.clock() - self.IndexStamp >= self.Config.WatchBlind then
        self:_LoadIndex(true, self.Config.IndexWait)
    end
end

function Features:_StartWatch()
    if self.Watching or self.Window.Destroyed or not self.Config.AutoWatch then
        return
    end
    if not self.WatchAll and next(self.Watched) == nil then
        return
    end
    self.Watching = true
    task.spawn(function()
        while not self.Window.Destroyed and self.Config.AutoWatch do
            task.wait(self.Config.WatchInterval)
            if self.Window.Destroyed then
                break
            end
            pcall(self._Poll, self)
        end
        self.Watching = false
    end)
end

function Features:_Normalize(name)
    local text = string.gsub(tostring(name), "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "\\", "/")
    text = string.gsub(text, "^/+", "")
    text = string.gsub(text, "/+$", "")
    local prefix = string.lower(self.Source.Prefix)
    if prefix ~= "" and string.lower(string.sub(text, 1, #prefix)) == prefix then
        text = string.sub(text, #prefix + 1)
    end
    text = Features._Strip(text)
    return text
end

function Features:_Job(rel)
    local source = self.Source
    local stripped = Features._Strip(rel)
    local stamp = "?t=" .. tostring(os.time())
    return {
        Key = string.lower(stripped),
        Path = stripped,
        Name = string.match(stripped, "([^/]+)$") or stripped,
        Urls = Source.Urls(source.Repo, source.Branch, Features._Encode(source.Prefix .. rel), stamp)
    }
end

function Features:_Lookup(index, lowered, folderOnly)
    if not folderOnly then
        local rel = index.ByPath[lowered]
        if rel then
            return { self:_Job(rel) }
        end
    end
    if index.Folders[lowered] then
        local jobs = {}
        local folder = lowered .. "/"
        for _, file in ipairs(index.Files) do
            if string.sub(string.lower(file), 1, #folder) == folder then
                local job = self:_Job(file)
                job.Folder = lowered
                jobs[#jobs + 1] = job
            end
        end
        return jobs
    end
    if not folderOnly then
        local rel = index.ByStem[lowered]
        if rel then
            return { self:_Job(rel) }
        end
    end
    return nil
end

function Features:_UrlKey(clean)
    local source = self.Source
    local parsed = Source.Parse(clean)

    if parsed and source.Prefix ~= "" and Features._IsScript(parsed.Path)
        and string.lower(parsed.Repo) == string.lower(source.Repo)
        and string.lower(parsed.Branch) == string.lower(source.Branch)
        and string.lower(string.sub(parsed.Path, 1, #source.Prefix)) == string.lower(source.Prefix) then
        return string.lower(Features._Strip(string.sub(parsed.Path, #source.Prefix + 1)))
    end

    return string.lower(clean)
end

function Features:_Resolve(name, final)
    local original = string.gsub(tostring(name), "^%s+", "")
    original = string.gsub(original, "%s+$", "")

    if string.match(original, "^https?://") then
        local raw = Features._ToRaw(original)
        local clean = string.match(raw, "^[^%?#]+") or raw
        local display = string.match(Features._Strip(clean), "([^/]+)$") or clean
        local urls = { raw }
        local parsed = Source.Parse(clean)
        if parsed and Features._IsScript(parsed.Path) then
            local mirrors = Source.Urls(parsed.Repo, parsed.Branch, Features._Encode(parsed.Path), "?t=" .. tostring(os.time()))
            for i = 2, #mirrors do
                urls[#urls + 1] = mirrors[i]
            end
        end
        return { { Key = self:_UrlKey(clean), Path = clean, Name = display, Urls = urls } }
    end

    local clean = self:_Normalize(original)
    if clean == "" then
        return nil, "empty feature name"
    end
    local lowered = string.lower(clean)
    local trailing = string.sub(original, -1) == "/"

    local index = self:_LoadIndex(false, final and self.Config.Timeout or self.Config.IndexWait)
    if index then
        local jobs = self:_Lookup(index, lowered, trailing)
        if jobs and jobs[1] and jobs[1].Folder then
            local fresh = self:_Fresh(self.Config.FolderFresh)
            if fresh and fresh ~= index then
                index = fresh
                jobs = self:_Lookup(index, lowered, trailing) or jobs
            end
        end
        if jobs then
            return jobs
        end
        local now = os.clock()
        local cooled = self.IndexFailed == 0 or now - self.IndexFailed > self.Config.IndexCooldown
        if now - self.IndexStamp > self.Config.IndexRefresh and cooled then
            local fresh = self:_LoadIndex(true, self.Config.IndexWait)
            if fresh and fresh ~= index then
                jobs = self:_Lookup(fresh, lowered, trailing)
                if jobs then
                    return jobs
                end
            end
        end
        if trailing then
            return nil, "not found in " .. self.Source.Path
        end
    elseif trailing then
        return nil, "loading a folder needs the GitHub index"
    end

    local source = self.Source
    local stamp = "?t=" .. tostring(os.time())
    local lua = Source.Urls(source.Repo, source.Branch, Features._Encode(source.Prefix .. clean .. ".lua"), stamp)
    local luau = Source.Urls(source.Repo, source.Branch, Features._Encode(source.Prefix .. clean .. ".luau"), stamp)
    local urls = {}
    for i = 1, #lua do
        urls[#urls + 1] = lua[i]
        urls[#urls + 1] = luau[i]
    end
    return { {
        Key = lowered,
        Path = clean,
        Name = string.match(clean, "([^/]+)$") or clean,
        Urls = urls,
        Guess = index == nil,
        Origin = original
    } }
end

function Features:_Validate(body)
    if type(body) ~= "string" then
        return nil, "invalid response"
    end
    if #body > self.Config.MaxSize then
        return nil, "file is too large"
    end
    if string.match(body, "^%s*$") then
        return nil, "file is empty"
    end
    local head = string.lower(string.sub(body, 1, 200))
    if string.find(head, "^%s*<!doctype html") or string.find(head, "^%s*<html") then
        return nil, "response is a web page, not a script"
    end
    local chunk, failure = loadstring(Util.Prepare(body, Features.Header))
    if not chunk then
        return nil, "compile: " .. tostring(failure), true
    end
    return { Body = body, Chunk = chunk }
end

function Features:_Download(future)
    local job = future.Job
    local config = self.Config
    local failure = "download timed out"
    local missing = false

    local ok, err = pcall(function()
        for round = 1, config.Retries do
            if self.Window.Destroyed then
                failure = "window was destroyed"
                return
            end
            local value, reason, gone = Http.Race(job.Urls, function(body)
                return self:_Validate(body)
            end, { Delay = config.HedgeDelay, Timeout = config.AttemptTimeout, Parallel = config.Parallel })
            if value then
                future.Body = value.Body
                future.Chunk = value.Chunk
                return
            end
            failure = reason or failure
            missing = gone
            if gone then
                return
            end
            if round < config.Retries then
                task.wait(round * 0.5)
            end
        end
    end)

    if not ok then
        failure = tostring(err)
    end
    if not future.Chunk then
        future.Error = tostring(failure)
        future.Missing = missing
    end
    future.Done = true
    self.Running = self.Running - 1
    self:_Pump()
end

function Features:_Pump()
    while self.Running < self.Config.MaxParallel and #self.Queue > 0 do
        local future = table.remove(self.Queue, 1)
        self.Running = self.Running + 1
        future.Started = os.clock()
        task.spawn(self._Download, self, future)
    end
end

function Features:_Start(job, fresh)
    local current = self.Downloads[job.Key]
    if current and not fresh then
        local age = os.clock() - current.Created
        local failed = current.Done and not current.Chunk
        if age < self.Config.PreloadTtl and not failed then
            return current
        end
    end
    local future = {
        Job = job,
        Created = os.clock(),
        Started = nil,
        Done = false,
        Body = nil,
        Chunk = nil,
        Error = nil,
        Missing = false
    }
    self.Downloads[job.Key] = future
    self.Queue[#self.Queue + 1] = future
    self:_Pump()
    return future
end

function Features:_Await(future)
    local limit = self.Config.Timeout * 3
    while not future.Done and not self.Window.Destroyed do
        if future.Started and os.clock() - future.Started > limit then
            break
        end
        task.wait(0.03)
    end
    if not future.Done and not future.Error then
        future.Error = self.Window.Destroyed and "window was destroyed" or "download timed out"
    end
    return future
end

function Features:_WaitElements()
    if self.ElementsReady then
        return
    end
    local registry = self.Window.Elements
    local started = os.clock()
    while registry and registry.Active > 0 and os.clock() - started < self.Config.ElementsWait and not self.Window.Destroyed do
        task.wait(0.05)
    end
    self.ElementsReady = true
end

function Features:_Purge(key)
    for _, tab in ipairs(self.Window.Tabs) do
        for index = #tab.Elements, 1, -1 do
            local element = tab.Elements[index]
            if element and element.Owner == key then
                element:Destroy()
            end
        end
    end
end

function Features:_Count()
    local counts = {}
    for _, tab in ipairs(self.Window.Tabs) do
        for _, element in ipairs(tab.Elements) do
            if not element.Destroyed then
                local owner = element.Owner or "?"
                counts[owner] = (counts[owner] or 0) + 1
            end
        end
    end
    return counts
end

function Features:_Audit(job, before)
    local window = self.Window
    if window.Destroyed or Librarys.Window ~= window then
        warn("[Ecohub] " .. tostring(job.Name) .. " replaced or destroyed the window while loading")
        return
    end
    local after = self:_Count()
    for owner, count in pairs(before) do
        local left = after[owner] or 0
        if owner ~= job.Key and left < count then
            warn("[Ecohub] " .. tostring(job.Name) .. " removed " .. tostring(count - left) .. " element(s) of " .. tostring(owner))
        end
    end
end

function Features:Busy(limit)
    local now = os.clock()
    for key, started in pairs(self.Active) do
        if now - started <= limit then
            return key
        end
    end
    return nil
end

function Features:_Run(job, chunk)
    if self.Window.Destroyed then
        return false, "window was destroyed", "run"
    end
    local window = self.Window
    local finished = false
    local late = false
    local ok = false
    local result = nil

    self:_Purge(job.Key)

    local before = self:_Count()

    self.Active[job.Key] = os.clock()

    task.spawn(function()
        Util.Owners[coroutine.running()] = job.Key
        local success, value = pcall(function()
            env.Window = window
            env.Windows = window
            env.Library = Librarys
            env.Librarys = Librarys
            return chunk(window, Librarys)
        end)
        ok = success
        result = value
        finished = true
        self.Active[job.Key] = nil
        if late and not success then
            Report("Feature failed", job.Name .. ": " .. tostring(value))
        end
    end)

    local started = os.clock()
    while not finished and not window.Destroyed and os.clock() - started < self.Config.RunTimeout do
        task.wait(0.05)
    end

    if not finished then
        if window.Destroyed then
            return false, "window was destroyed", "run"
        end
        late = true
        ok = true
        result = nil
    end

    self:_Audit(job, before)

    if ok then
        self.Loaded[job.Key] = { Name = job.Name, Path = job.Path, Key = job.Key }
        if not table.find(self.Order, job.Key) then
            self.Order[#self.Order + 1] = job.Key
        end
    else
        self:_Purge(job.Key)
    end
    return ok, result, "run"
end

function Features:_FindLoaded(name)
    local text = string.gsub(tostring(name), "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    local key
    if string.match(text, "^https?://") then
        local raw = Features._ToRaw(text)
        key = self:_UrlKey(string.match(raw, "^[^%?#]+") or raw)
    else
        key = string.lower(self:_Normalize(text))
    end
    if self.Loaded[key] then
        return key
    end
    for loadedKey, entry in pairs(self.Loaded) do
        if string.lower(entry.Name) == key then
            return loadedKey
        end
    end
    return nil
end

function Features:_Finish(job, future, options)
    self:_Await(future)
    if self.Downloads[job.Key] == future then
        self.Downloads[job.Key] = nil
    end

    if not future.Chunk then
        if job.Guess and job.Origin and not self.Window.Destroyed then
            local again = self:_Resolve(job.Origin, true)
            if again and #again > 0 and not again[1].Guess and again[1].Key ~= job.Key then
                local outcomes = self:_LoadJobs(again, options, true)
                for _, outcome in ipairs(outcomes) do
                    if not outcome.Success then
                        return false, outcome.Error
                    end
                end
                return true
            end
        end
        return false, future.Error
    end

    local ok, result = self:_Run(job, future.Chunk)
    if ok then
        return true
    end
    return false, tostring(result)
end

function Features:_LoadJobs(jobs, options, quiet)
    local reload = type(options) == "table" and options.Reload == true
    local outcomes = {}
    local pending = {}
    local first = {}
    local duplicate = {}

    for i, job in ipairs(jobs) do
        if job.Folder then
            self.Watched[job.Folder] = true
        end
        outcomes[i] = { Name = job.Name, Success = false }
        if first[job.Key] then
            duplicate[i] = first[job.Key]
        else
            first[job.Key] = i
            local waited = os.clock()
            while self.Loading[job.Key] and os.clock() - waited < self.Config.Timeout do
                task.wait(0.05)
            end
            if self.Loading[job.Key] then
                outcomes[i].Error = "still loading"
            elseif self.Loaded[job.Key] and not reload then
                outcomes[i].Success = true
            else
                if self.Loaded[job.Key] then
                    self:Unload(job.Key)
                end
                self.Loading[job.Key] = true
                pending[#pending + 1] = i
            end
        end
    end

    self:_StartWatch()

    local futures = {}
    for position, i in ipairs(pending) do
        futures[position] = self:_Start(jobs[i], reload)
    end

    if #pending > 0 then
        self:_WaitElements()
    end

    for position, i in ipairs(pending) do
        local job = jobs[i]
        local handled, success, failure = pcall(self._Finish, self, job, futures[position], options)
        self.Loading[job.Key] = nil
        if handled and success then
            outcomes[i].Success = true
        else
            local message = handled and failure or success
            outcomes[i].Error = tostring(message or "unknown error")
            if not quiet then
                Report("Feature failed", job.Name .. ": " .. outcomes[i].Error)
            end
        end
    end

    for i, target in pairs(duplicate) do
        outcomes[i].Success = outcomes[target].Success
        outcomes[i].Error = outcomes[target].Error
    end
    return outcomes
end

function Features:Load(name, options)
    if self.Window.Destroyed then
        return false
    end
    local jobs, reason = self:_Resolve(name)
    if not jobs or #jobs == 0 then
        Report("Feature failed", tostring(name) .. ": " .. tostring(reason or "no files found"))
        return false
    end
    local outcomes = self:_LoadJobs(jobs, options)
    for _, outcome in ipairs(outcomes) do
        if not outcome.Success then
            return false
        end
    end
    return true
end

function Features:LoadMany(list, options)
    local results = {}
    if self.Window.Destroyed or type(list) ~= "table" then
        return results
    end

    local jobs = {}
    local owners = {}
    for _, name in ipairs(list) do
        local label = tostring(name)
        local resolved, reason = self:_Resolve(name)
        if not resolved or #resolved == 0 then
            Report("Feature failed", label .. ": " .. tostring(reason or "no files found"))
            results[label] = false
        else
            if results[label] == nil then
                results[label] = true
            end
            for _, job in ipairs(resolved) do
                jobs[#jobs + 1] = job
                owners[#jobs] = label
            end
        end
    end

    local outcomes = self:_LoadJobs(jobs, options)
    for i, outcome in ipairs(outcomes) do
        if not outcome.Success then
            results[owners[i]] = false
        end
    end
    return results
end

function Features:LoadAll(options)
    local results = {}
    if self.Window.Destroyed then
        return results
    end
    local index = self:_Fresh(self.Config.FolderFresh) or self:_LoadIndex(false, self.Config.Timeout)
    if not index then
        Report("Feature index failed", "LoadAllFeatures needs the GitHub index, which could not be loaded")
        return results
    end

    local jobs = {}
    for _, rel in ipairs(index.Files) do
        jobs[#jobs + 1] = self:_Job(rel)
    end
    self.WatchAll = true
    local outcomes = self:_LoadJobs(jobs, options)
    for i, outcome in ipairs(outcomes) do
        results[jobs[i].Path] = outcome.Success
    end
    return results
end

function Features:Preload(list)
    if self.Window.Destroyed or type(list) ~= "table" then
        return false
    end
    task.spawn(function()
        for _, name in ipairs(list) do
            local jobs = self:_Resolve(name)
            if jobs then
                for _, job in ipairs(jobs) do
                    if not self.Loaded[job.Key] then
                        self:_Start(job, false)
                    end
                end
            end
        end
    end)
    return true
end

function Features:Unload(name)
    local key = self:_FindLoaded(name)
    if not key then
        return false
    end
    local entry = self.Loaded[key]
    self.Loaded[key] = nil
    local position = table.find(self.Order, key)
    if position then
        table.remove(self.Order, position)
    end

    local callback = env[entry.Name .. "Unload"]
    if type(callback) == "function" then
        local ok, failure = pcall(callback)
        if not ok then
            Report("Feature failed", "unload of " .. entry.Name .. ": " .. tostring(failure))
        end
        env[entry.Name .. "Unload"] = nil
    end

    self:_Purge(key)
    return true
end

function Features:UnloadAll()
    for i = #self.Order, 1, -1 do
        local key = self.Order[i]
        if key then
            self:Unload(key)
        end
    end
    return true
end

function Features:GetLoaded()
    local names = {}
    for _, key in ipairs(self.Order) do
        local entry = self.Loaded[key]
        if entry then
            names[#names + 1] = entry.Path
        end
    end
    return names
end

function Features:IsLoaded(name)
    return self:_FindLoaded(name) ~= nil
end

function Features:List()
    local names = {}
    local index = self:_LoadIndex()
    if not index then
        Report("Feature index failed", "the feature index could not be loaded")
        return names
    end
    for _, rel in ipairs(index.Files) do
        names[#names + 1] = Features._Strip(rel)
    end
    return names
end

function Features:Refresh()
    local before = self.IndexStamp
    self:_LoadIndex(true)
    return self.IndexStamp ~= before
end

function Features:SetSource(url)
    local source = Source.Parse(url)
    if not source then
        Report("Invalid source", "features source: " .. tostring(url))
        return false
    end
    self.Source = source
    self.Index = nil
    self.IndexToken = self.IndexToken + 1
    self.IndexLoading = false
    self.IndexFailed = 0
    self.IndexStamp = 0
    self.Known = nil
    self.Head = nil
    self.Watched = {}
    self.WatchAll = false
    self.Downloads = {}
    return true
end

-- // Ecohub
local Ecohub = {
    Largura = 653,
    Altura = 402,
    Raio = 16,
    Destroyed = false,
    Title = "Ecohub",
    Subtitle = "Panel",
    Gui = nil,
    Window = nil,
    Content = nil,
    Elements = nil,
    Conexoes = {},
    Tabs = TabsAusente.Lista,
    Theme = Themes,
    Features = Features,
    Save = Save,
    Util = Util,
    IsTouch = Runtime.Touch,
    Locale = Components.Locale,
    GetIcon = Icons.Obter,
    CreateIcon = Util.Icon,
    Report = Notifications.Report,
    GameConexao = nil
}

function Ecohub.Reiniciar()
    Ecohub.Destroyed = false
    Ecohub.Conexoes = {}
    Ecohub.GameConexao = nil
    Ecohub.Elements = nil
end

function Ecohub:CreateTab(Options)
    Options = type(Options) == "table" and Options or { tab = Options }

    local TabName = tostring(Options.tab or Options.Tab or Options.Name or Options.Title or "Tab")
    local SectionName = tostring(Options.section or Options.Section or "Main")

    return Tabs.Adicionar(SectionName, TabName, Options.icon or Options.Icon, Options.OnSelect, Options.layout or Options.Layout)
end

function Ecohub:AddTab(SectionName, TabName, IconName, OnSelect, Layout)
    return Tabs.Adicionar(SectionName, TabName, IconName, OnSelect, Layout)
end

function Ecohub:GetTab(Key)
    return Tabs.Obter(Key)
end

function Ecohub:SelectTab(Tab)
    Tabs.Selecionar(Tab)
end

function Ecohub:LoadElements(Force)
    if self.Elements then
        self.Elements:_Load(nil, Force)
    end
end

function Ecohub:ListElements()
    if self.Elements then
        return self.Elements:_List()
    end

    return {}
end

function Ecohub:SetElementsSource(Url)
    local Parsed = Source.Parse(Url)

    if not Parsed then
        Notifications.Report("Invalid source", "elements source: " .. tostring(Url))
        return false
    end

    Github.ElementsPath = Parsed.Path
    Github.ElementsApi = "https://api.github.com/repos/" .. Parsed.Repo .. "/contents/" .. Parsed.Path .. "?ref=" .. Parsed.Branch
    Github.ElementsRaw = Parsed.Raw
    Github.ElementsCdn = Parsed.Cdn
    Github.ElementsList = Parsed.List

    return true
end

function Ecohub:LoadFeature(Name, Options)
    return Features:Load(Name, Options)
end

function Ecohub:LoadFeatures(List, Options)
    return Features:LoadMany(List, Options)
end

function Ecohub:LoadAllFeatures(Options)
    return Features:LoadAll(Options)
end

function Ecohub:PreloadFeatures(List)
    return Features:Preload(List)
end

function Ecohub:UnloadFeature(Name)
    return Features:Unload(Name)
end

function Ecohub:UnloadAllFeatures()
    return Features:UnloadAll()
end

function Ecohub:GetLoadedFeatures()
    return Features:GetLoaded()
end

function Ecohub:IsFeatureLoaded(Name)
    return Features:IsLoaded(Name)
end

function Ecohub:ListFeatures()
    return Features:List()
end

function Ecohub:RefreshFeatures()
    return Features:Refresh()
end

function Ecohub:SetFeaturesSource(Url)
    return Features:SetSource(Url)
end

function Ecohub:SetTitle(Text)
    self.Title = Text
    Sidebar.RotuloTitulo.Text = Text
end

function Ecohub:SetSubtitle(Text)
    self.Subtitle = Text
    Sidebar.RotuloSubtitulo.Text = Text
end

Ecohub.SetSubTitle = Ecohub.SetSubtitle

function Ecohub:Configure(Options)
    Options = type(Options) == "table" and Options or {}

    if Options.Title ~= nil then
        self:SetTitle(tostring(Options.Title))
    end

    local SubTitle = Options.SubTitle

    if SubTitle == nil then
        SubTitle = Options.Subtitle
    end

    if SubTitle ~= nil then
        self:SetSubtitle(tostring(SubTitle))
    end

    if typeof(Options.Size) == "UDim2" and self.Window then
        self.Window.Size = Options.Size
    end

    if typeof(Options.MinimizeKey) == "EnumItem" then
        Toggle.Tecla = Options.MinimizeKey
    end
end

function Ecohub:Notify(Options)
    if type(Options) ~= "table" then
        Options = { Description = tostring(Options) }
    end

    Notifications.Send(Options)
end

function Ecohub:Toggle()
    Toggle.Alternar()
end

function Ecohub:SetVisible(Estado)
    self.Window.Visible = Estado and true or false
end

function Ecohub:SetLanguage(Lang)
    Components.Locale.SetLang(Lang)
end

function Ecohub:GetLanguage()
    return Components.Locale.GetLang()
end

function Ecohub:AddTranslations(Languages)
    return Components.Locale.AddMany(Languages)
end

function Ecohub:Translate(Text)
    return Components.Locale.Translate(tostring(Text))
end

function Ecohub:TranslateGame(Estado)
    if self.GameConexao then
        self.GameConexao:Disconnect()
        self.GameConexao = nil
    end

    if not Estado then
        return
    end

    local PlayerGui = Destino.PlayerGui()

    if not PlayerGui then
        return
    end

    local function Anexar(Gui)
        if Gui:IsA("ScreenGui") and not string.find(string.lower(Gui.Name), "^ecohub") then
            Components.Locale.Attach(Gui)
        end
    end

    for _, Gui in ipairs(PlayerGui:GetChildren()) do
        Anexar(Gui)
    end

    self.GameConexao = PlayerGui.ChildAdded:Connect(Anexar)
    table.insert(self.Conexoes, self.GameConexao)
end

function Ecohub.Idioma()
    local Locale = Components.Locale

    local Ligacao = {
        Connect = function(_, Sinal, Funcao)
            local Conexao = Sinal:Connect(Funcao)
            table.insert(Ecohub.Conexoes, Conexao)
            return Conexao
        end
    }

    Locale.Watch(Ligacao)
    Locale.Roblox.Load()
    Locale.Attach(Ecohub.Gui)
end

function Ecohub.Registrar()
    local Elementos = Components.Elements

    if Elementos then
        Ecohub.Elements = Elementos.Registry.new()
        Ecohub.Elements.Panel = Ecohub
    end

    local Env = Runtime.Env

    Env.Notify = Notifications.Send
    Env.EcoHubPanel = Ecohub
    Env.EcoHubElements = Ecohub.Elements
    Env.EcoHubLibrary = Librarys
    Env.Librarys = Librarys
    Env.Library = Librarys
    Env.Window = Ecohub
    Env.Windows = Ecohub

    Env.EcoHubDestroy = function()
        Ecohub:Destroy()
    end
end

function Ecohub:Destroy()
    if self.Destroyed then
        return
    end

    pcall(Features.UnloadAll, Features)

    self.Destroyed = true

    for _, Conexao in ipairs(self.Conexoes) do
        pcall(function()
            Conexao:Disconnect()
        end)
    end

    self.Conexoes = {}

    Tabs.Destruir()

    if self.Elements then
        self.Elements.Destroyed = true
    end

    local Env = Runtime.Env

    if rawequal(Env.EcoHubPanel, self) then
        Env.EcoHubPanel = nil
        Env.EcoHubElements = nil
        Env.EcoHubLibrary = nil
        Env.EcoHubDestroy = nil
    end

    if rawequal(Env.Window, self) then
        Env.Window = nil
        Env.Windows = nil
    end

    if rawequal(Env.Notify, Notifications.Send) then
        Env.Notify = nil
    end

    Save.Flush()
    Toggle.Destruir()

    if self.Gui then
        local Tela = self.Gui
        self.Gui = nil
        Tela:Destroy()
    end

    if Librarys.Window == self then
        Librarys.Window = nil
    end
end

function Ecohub.Criar(Options)
    Ecohub.Reiniciar()

    local Alvo = Destino.Obter()
    Antigo.Remover(Alvo)
    Components.Carregar({
        Sidebar = Sidebar,
        Scroll = Scroll,
        Icons = Icons,
        GetWindow = function() return Librarys.Window end,
        GetElements = function() return Components.Elements end
    })

    Tabs = Components.Tabs or TabsAusente
    Ecohub.Tabs = Tabs.Lista

    local Tela = Instance.new("ScreenGui")
    Tela.Name = "Ecohub"
    Tela.ResetOnSpawn = false
    Tela.IgnoreGuiInset = true
    Tela.DisplayOrder = 100
    Tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Tela.Parent = Alvo

    local Janela = Instance.new("Frame")
    Janela.Name = "Janela"
    Janela.AnchorPoint = Vector2.new(0.5, 0.5)
    Janela.Position = UDim2.fromScale(0.5, 0.5)
    Janela.Size = UDim2.fromOffset(Ecohub.Largura, Ecohub.Altura)
    Janela.BackgroundColor3 = Themes.Background
    Janela.BorderSizePixel = 0
    Janela.Active = true
    Janela.Parent = Tela

    local CantoJanela = Instance.new("UICorner")
    CantoJanela.CornerRadius = UDim.new(0, Ecohub.Raio)
    CantoJanela.Parent = Janela

    local Borda = Instance.new("UIStroke")
    Borda.Thickness = 1.5
    Borda.Color = Themes.Border
    Borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Borda.Parent = Janela

    local Alca = Instance.new("Frame")
    Alca.Name = "Alca"
    Alca.Size = UDim2.new(1, 0, 0, Tabs.AlturaCabecalho)
    Alca.BackgroundTransparency = 1
    Alca.BorderSizePixel = 0
    Alca.Parent = Janela

    local Conteudo = Instance.new("Frame")
    Conteudo.Name = "Conteudo"
    Conteudo.Position = UDim2.fromOffset(Sidebar.LarguraAberta + 1, 0)
    Conteudo.Size = UDim2.new(1, -(Sidebar.LarguraAberta + 1), 1, 0)
    Conteudo.BackgroundTransparency = 1
    Conteudo.BorderSizePixel = 0
    Conteudo.Parent = Janela

    Ecohub.Gui = Tela
    Ecohub.Window = Janela
    Ecohub.Content = Conteudo
    Librarys.Window = Ecohub

    Sidebar.Criar(Janela, Conteudo, Ecohub.Raio)
    Tabs.Criar(Conteudo)
    Features.Init(Ecohub)

    local Arraste = Arrastar.Aplicar(Janela, { Alca, Sidebar.Cabecalho })
    Maximizar.Preparar(Janela, Arraste)
    Toggle.Criar(Alvo, Janela)
    Fechar.Criar(Janela, Ecohub.Raio, function()
        Ecohub:Destroy()
    end)
    Controles.Criar(Janela)

    Tela.Destroying:Connect(function()
        Ecohub:Destroy()
    end)

    Ecohub.Idioma()
    Ecohub.Registrar()
    Ecohub:Configure(Options)
    Ecohub:LoadElements()
    Features:Warm()

    if Icons.Erro then
        Notifications.Report("Icons failed", Icons.Erro)
    end

    return Ecohub
end

-- // Iniciar
function Librarys:CreateWindow(Options)
    if Options == nil and type(self) == "table" and not rawequal(self, Librarys) then
        Options = self
    end

    local Janela = Librarys.Window

    if Janela and not Janela.Destroyed then
        Janela:Configure(Options)
        return Janela
    end

    return Ecohub.Criar(Options)
end

-- // Env
Runtime.Env.Librarys = Librarys
Runtime.Env.Library = Librarys

return Librarys