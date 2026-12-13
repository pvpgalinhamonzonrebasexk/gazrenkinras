-- // Services
local UserInputService = game:GetService("UserInputService")

-- // Context
local Context = ...

local Util = Context.Util
local Themes = Context.Themes
local Locale = Context.Locale
local Sidebar = Context.Sidebar
local Scroll = Context.Scroll
local Icons = Context.Icons
local Report = Context.Report
local IsTouch = Context.IsTouch

-- // Tabs
local Tabs = {
    Lista = {},
    Laterais = {},
    LateraisPorNome = {},
    OrdemLateral = 0,
    Ativa = nil,
    Conexoes = {},
    Migas = nil,
    Itens = nil,
    Paginas = nil,
    Cabecalho = nil,
    AlturaCabecalho = 40,
    Altura = 34,
    Preenchimento = 0.3,
    Hover = 0.85,
    Lacuna = 8,
    LarguraMinima = 170,
    EspacoElementos = 2,
    Animacao = Util.Info,
    Transicao = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Aperto = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Soltar = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    Pulo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
}

function Tabs.Layout(Valor)
    if string.lower(tostring(Valor or "Default")) == "compact" then
        return "Compact"
    end

    return "Default"
end

function Tabs.Cartao(Pai, Ordem)
    local Cartao = Util.Create("Frame", {
        Name = "Holder",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        LayoutOrder = Ordem or 1
    }, Pai)
    Cartao:SetAttribute("NoTheme", true)
    Util.Corner(Cartao, 8)
    Util.Create("UIGradient", {
        Color = ColorSequence.new(Themes.GradientTop, Themes.GradientBottom),
        Rotation = 90
    }, Cartao)
    Util.Create("UIStroke", { Name = "Border", Color = Themes.Border, Thickness = 1 }, Cartao)
    Util.Padding(Cartao, 4, 4, 0, 0)
    Util.List(Cartao, Tabs.EspacoElementos)

    return Cartao
end

function Tabs.Criar(Conteudo)
    Tabs.Ativa = nil
    Tabs.Laterais = {}
    Tabs.LateraisPorNome = {}
    Tabs.OrdemLateral = 0
    Tabs.Conexoes = {}
    Tabs.Migas = nil

    for Indice = #Tabs.Lista, 1, -1 do
        Tabs.Lista[Indice] = nil
    end

    Tabs.Cabecalho = Util.Create("Frame", {
        Name = "Cabecalho",
        Size = UDim2.new(1, 0, 0, Tabs.AlturaCabecalho),
        BackgroundTransparency = 1
    }, Conteudo)

    Tabs.Paginas = Util.Create("Frame", {
        Name = "Paginas",
        Position = UDim2.fromOffset(0, Tabs.AlturaCabecalho),
        Size = UDim2.new(1, 0, 1, -Tabs.AlturaCabecalho),
        BackgroundTransparency = 1
    }, Conteudo)

    Tabs.Itens = Util.Create("Frame", {
        Name = "Breadcrumb",
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -118, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true
    }, Tabs.Cabecalho)
    Util.List(Tabs.Itens, 4, {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center
    })

    Sidebar.Ouvir(Tabs.Recolher)
end

function Tabs.Migalhas(Itens)
    if type(Itens) ~= "table" then
        return
    end

    Tabs.Migas = Itens

    for _, Filho in ipairs(Tabs.Itens:GetChildren()) do
        if Filho:IsA("GuiObject") then
            Filho:Destroy()
        end
    end

    local Total = #Itens

    for Indice, Texto in ipairs(Itens) do
        local Ultimo = Indice == Total

        local Item = Util.Create("TextLabel", {
            Name = "Item" .. Indice,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(Texto),
            TextSize = 14,
            Font = Ultimo and Enum.Font.SourceSansBold or Enum.Font.SourceSans,
            TextColor3 = Ultimo and Themes.Name or Themes.Inactive,
            LayoutOrder = Indice * 2 - 1
        }, Tabs.Itens)
        Locale.Bind(Item, "Text")

        if not Ultimo then
            local Separador = Util.Icon(Tabs.Itens, "chevron-right", 14, Themes.Dim)
            Separador.Name = "Sep" .. Indice
            Separador.LayoutOrder = Indice * 2
        end
    end
end

function Tabs.AlturaLateral(Lateral)
    local Total = #Lateral.Tabs

    if Total == 0 then
        return 0
    end

    return Total * (Tabs.Altura + 2) - 2 + 4
end

function Tabs.AplicarLateral(Lateral)
    local Menu = Lateral.Menu

    Lateral.Token = Lateral.Token + 1

    if Lateral.Open or not Sidebar.Aberta then
        Menu.AutomaticSize = Enum.AutomaticSize.Y
        Menu.Size = UDim2.new(1, 0, 0, 0)
        Menu.Visible = #Lateral.Tabs > 0
    else
        Menu.AutomaticSize = Enum.AutomaticSize.None
        Menu.Size = UDim2.new(1, 0, 0, 0)
        Menu.Visible = false
    end
end

function Tabs.AnimarLateral(Lateral)
    if not Sidebar.Aberta then
        Tabs.AplicarLateral(Lateral)
        return
    end

    local Menu = Lateral.Menu
    local Cheio = math.max(Menu.AbsoluteSize.Y, Tabs.AlturaLateral(Lateral))

    Lateral.Token = Lateral.Token + 1

    local Token = Lateral.Token

    Menu.AutomaticSize = Enum.AutomaticSize.None

    if Lateral.Open then
        Menu.Visible = true

        local Animacao = Util.Tween(Menu, Tabs.Animacao, { Size = UDim2.new(1, 0, 0, Tabs.AlturaLateral(Lateral)) })

        Animacao.Completed:Connect(function()
            if Lateral.Token == Token and Lateral.Open then
                Menu.AutomaticSize = Enum.AutomaticSize.Y
                Menu.Size = UDim2.new(1, 0, 0, 0)
            end
        end)
    else
        Menu.Size = UDim2.new(1, 0, 0, Cheio)

        local Animacao = Util.Tween(Menu, Tabs.Animacao, { Size = UDim2.new(1, 0, 0, 0) })

        Animacao.Completed:Connect(function()
            if Lateral.Token == Token and not Lateral.Open then
                Menu.Visible = false
            end
        end)
    end
end

function Tabs.AbrirLateral(Lateral, Estado)
    Lateral.Open = Estado and true or false
    Util.Tween(Lateral.Chevron, Tabs.Animacao, { Rotation = Lateral.Open and 0 or -90 })
    Tabs.AnimarLateral(Lateral)
end

function Tabs.Recolher(Aberta)
    local Transparencia = Aberta and 0 or 1

    for _, Lateral in ipairs(Tabs.Laterais) do
        Lateral.Label.Visible = Aberta
        Lateral.Label.TextTransparency = Transparencia
        Lateral.Chevron.ImageTransparency = Transparencia
        Tabs.AplicarLateral(Lateral)
    end

    for _, Tab in ipairs(Tabs.Lista) do
        Util.Tween(Tab.Label, Tabs.Animacao, { TextTransparency = Transparencia })
    end
end

function Tabs.CriarLateral(Nome)
    Tabs.OrdemLateral = Tabs.OrdemLateral + 1

    local Lateral = { Name = Nome, Tabs = {}, Open = true, Token = 0 }

    Lateral.Frame = Util.Create("Frame", {
        Name = Nome,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = Tabs.OrdemLateral
    }, Sidebar.Lista)
    Util.List(Lateral.Frame, 2)

    local Rotulo = Util.Create("TextButton", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = Nome,
        TextColor3 = Themes.TabInactive,
        TextSize = 12,
        Font = Enum.Font.SourceSansBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextTransparency = Sidebar.Aberta and 0 or 1,
        Visible = Sidebar.Aberta,
        LayoutOrder = 0
    }, Lateral.Frame)
    Util.Padding(Rotulo, 0, 0, 10, 26)
    Locale.Bind(Rotulo, "Text", Locale.Upper)

    Lateral.Label = Rotulo

    Lateral.Chevron = Util.Icon(Rotulo, "chevron-down", 14, Themes.TabInactive)
    Lateral.Chevron.AnchorPoint = Vector2.new(1, 0.5)
    Lateral.Chevron.Position = UDim2.new(1, 18, 0.5, 0)

    Lateral.Menu = Util.Create("Frame", {
        Name = "Menu",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        ClipsDescendants = true
    }, Lateral.Frame)
    Util.Padding(Lateral.Menu, 2, 2, 2, 2)
    Util.List(Lateral.Menu, 2)

    Rotulo.Activated:Connect(function()
        Tabs.AbrirLateral(Lateral, not Lateral.Open)
    end)

    Rotulo.MouseEnter:Connect(function()
        if not IsTouch then
            Util.Tween(Rotulo, Tabs.Transicao, { TextColor3 = Themes.TabHover })
            Util.Tween(Lateral.Chevron, Tabs.Transicao, { ImageColor3 = Themes.TabHover })
        end
    end)

    Rotulo.MouseLeave:Connect(function()
        Util.Tween(Rotulo, Tabs.Transicao, { TextColor3 = Themes.TabInactive })
        Util.Tween(Lateral.Chevron, Tabs.Transicao, { ImageColor3 = Themes.TabInactive })
    end)

    return Lateral
end

function Tabs.AnexarApi(Section)
    function Section:CreateElement(ElementName, Options)
        local Janela = Context.GetWindow()
        local Elementos = Context.GetElements()

        if not Elementos then
            Report("Element failed", tostring(ElementName) .. ": elements component is not loaded")
            return setmetatable({}, { __index = function() return function() end end })
        end

        return Elementos.Builder.Create(Janela, Section, ElementName, Options)
    end

    Section.AddElement = Section.CreateElement

    function Section:SetTitle(Text)
        if Section.TitleLabel then
            Section.TitleLabel.Text = tostring(Text)
        end
    end

    setmetatable(Section, {
        __index = function(_, Key)
            if type(Key) ~= "string" then
                return nil
            end

            local ElementName = string.match(Key, "^Create(%u%w*)$") or string.match(Key, "^Add(%u%w*)$")

            if not ElementName then
                return nil
            end

            return function(First, Options)
                if rawequal(First, Section) then
                    return Section:CreateElement(ElementName, Options)
                end

                return Section:CreateElement(ElementName, First)
            end
        end
    })
end

function Tabs.CriarSecao(Tab, Nome)
    local Section = {
        Name = Nome,
        Panel = Context.GetWindow(),
        Tab = Tab,
        Elements = {},
        Used = {},
        Count = 0
    }

    Section.Frame = Util.Create("Frame", {
        Name = Nome,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = #Tab.Sections + 1
    }, Tab.Left)
    Util.List(Section.Frame, 6)

    local Cabecalho = Util.Create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        LayoutOrder = 0
    }, Section.Frame)
    Util.Padding(Cabecalho, 0, 0, 2, 0)
    Util.List(Cabecalho, 6, {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center
    })

    Section.TitleLabel = Util.Create("TextLabel", {
        Name = "Title",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = Nome,
        TextColor3 = Themes.Name,
        TextSize = 12,
        Font = Enum.Font.SourceSansBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = 1
    }, Cabecalho)
    Locale.Bind(Section.TitleLabel, "Text", Locale.Upper)

    Section.Holder = Tabs.Cartao(Section.Frame, 1)

    Tabs.AnexarApi(Section)

    return Section
end

function Tabs.CriarAba(Lateral, Tab)
    local Botao = Util.Create("TextButton", {
        Name = Tab.Name,
        Size = UDim2.new(1, 0, 0, Tabs.Altura),
        BackgroundColor3 = Themes.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ClipsDescendants = true,
        LayoutOrder = #Lateral.Tabs + 1
    }, Lateral.Menu)
    Util.Corner(Botao, 6)

    local Escala = Util.Create("UIScale", { Scale = 1 }, Botao)

    local Borda = Util.Create("UIStroke", {
        Color = Themes.BorderHover,
        Thickness = 1,
        Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, Botao)

    local Icone = Util.Icon(Botao, Tab.IconName, 16, Themes.TabInactive)
    Icone.AnchorPoint = Vector2.new(0.5, 0.5)
    Icone.Position = UDim2.new(0, 18, 0.5, 0)

    local EscalaIcone = Util.Create("UIScale", { Scale = 1 }, Icone)

    local Rotulo = Util.Create("TextLabel", {
        Name = "Text",
        Position = UDim2.new(0, 36, 0, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Text = Tab.Name,
        TextColor3 = Themes.TabInactive,
        TextSize = 14,
        Font = Enum.Font.SourceSans,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextTransparency = Sidebar.Aberta and 0 or 1
    }, Botao)
    Locale.Bind(Rotulo, "Text")

    local Pagina = Util.Create("Frame", {
        Name = Tab.Name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false
    }, Tabs.Paginas)

    local Rolagem = Util.Create("ScrollingFrame", {
        Name = "Scroll",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y
    }, Pagina)
    Util.Padding(Rolagem, 4, 12, 12, 12)
    Util.List(Rolagem, 14)

    local Colunas = Util.Create("Frame", {
        Name = "Columns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1
    }, Rolagem)
    Util.List(Colunas, Tabs.Lacuna, {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Top
    })

    local function CriarColuna(Nome, Ordem)
        local Coluna = Util.Create("Frame", {
            Name = Nome,
            Size = UDim2.new(0.5, -Tabs.Lacuna / 2, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = Ordem
        }, Colunas)
        Util.List(Coluna, 14)
        return Coluna
    end

    local Esquerda = CriarColuna("Left", 1)
    local Direita = CriarColuna("Right", 2)

    Scroll.Aplicar(Rolagem)

    Tab.Button = Botao
    Tab.Stroke = Borda
    Tab.Icon = Icone
    Tab.Label = Rotulo
    Tab.Scale = Escala
    Tab.IconScale = EscalaIcone
    Tab.Page = Pagina
    Tab.Scroll = Rolagem
    Tab.Columns = Colunas
    Tab.Left = Esquerda
    Tab.Right = Direita

    function Tab:Style()
        local Ativa = Tabs.Ativa == self
        local Cor = Ativa and Themes.TabActive or Themes.TabInactive

        self.Label.Font = Ativa and Enum.Font.SourceSansSemibold or Enum.Font.SourceSans

        Util.Tween(self.Button, Tabs.Transicao, { BackgroundTransparency = Ativa and Tabs.Preenchimento or 1 })
        Util.Tween(self.Label, Tabs.Transicao, { TextColor3 = Cor })
        Util.Tween(self.Icon, Tabs.Transicao, { ImageColor3 = Cor })
        Util.Tween(self.Stroke, Tabs.Transicao, { Transparency = Ativa and 0.55 or 1 })
    end

    function Tab:SetIcon(Name)
        self.IconName = Name or self.IconName

        local Imagem = Icons.Obter(self.IconName)

        if Imagem ~= "" then
            self.Icon.Image = Imagem
        end
    end

    function Tab:Pop()
        self.IconScale.Scale = 0.65
        Util.Tween(self.IconScale, Tabs.Pulo, { Scale = 1 })
        self.Button.BackgroundTransparency = 0.05
    end

    function Tab:Select()
        self:Pop()
        Tabs.Selecionar(self)
        self:Style()
    end

    function Tab:Arrange()
        local Compacto = self.Layout == "Compact" or #self.Sections <= 1

        if not Compacto then
            local Largura = self.Scroll.AbsoluteSize.X

            if Largura > 0 and (Largura - 24 - Tabs.Lacuna) / 2 < Tabs.LarguraMinima then
                Compacto = true
            end
        end

        self.Right.Visible = not Compacto
        self.Left.Size = Compacto and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -Tabs.Lacuna / 2, 0, 0)

        for Indice, Item in ipairs(self.Sections) do
            local Alvo = (Compacto or Indice % 2 == 1) and self.Left or self.Right

            Item.Frame.LayoutOrder = Indice

            if Item.Frame.Parent ~= Alvo then
                Item.Frame.Parent = Alvo
            end
        end
    end

    function Tab:SetLayout(Value)
        self.Layout = Tabs.Layout(Value)
        self:Arrange()
    end

    function Tab:CreateSection(SectionName)
        SectionName = tostring(SectionName or "Section")

        for _, Existente in ipairs(self.Sections) do
            if Existente.Name == SectionName then
                return Existente
            end
        end

        local Nova = Tabs.CriarSecao(self, SectionName)
        table.insert(self.Sections, Nova)
        self:Arrange()

        return Nova
    end

    Tab.AddSection = Tab.CreateSection

    Rolagem:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        Tab:Arrange()
    end)

    local Pressionado = false

    local function Soltar()
        if not Pressionado then
            return
        end

        Pressionado = false
        Util.Tween(Escala, Tabs.Soltar, { Scale = 1 })
    end

    Botao.InputBegan:Connect(function(Input)
        if Util.IsPress(Input) then
            Pressionado = true
            Util.Tween(Escala, Tabs.Aperto, { Scale = 0.94 })
        end
    end)

    Botao.InputEnded:Connect(function(Input)
        if Util.IsPress(Input) then
            Soltar()
        end
    end)

    table.insert(Tabs.Conexoes, UserInputService.InputEnded:Connect(function(Input)
        if Util.IsPress(Input) then
            Soltar()
        end
    end))

    Botao.Activated:Connect(function()
        Tab:Select()
    end)

    Botao.MouseEnter:Connect(function()
        if IsTouch or Tabs.Ativa == Tab then
            return
        end

        Util.Tween(Botao, Tabs.Transicao, { BackgroundTransparency = Tabs.Hover })
        Util.Tween(Rotulo, Tabs.Transicao, { TextColor3 = Themes.TabHover })
        Util.Tween(Icone, Tabs.Transicao, { ImageColor3 = Themes.TabHover })
    end)

    Botao.MouseLeave:Connect(function()
        Soltar()
        Tab:Style()
    end)
end

function Tabs.Adicionar(SectionName, TabName, IconName, OnSelect, Layout)
    SectionName = tostring(SectionName or "Main")
    TabName = tostring(TabName)

    local Lateral = Tabs.LateraisPorNome[SectionName]

    if not Lateral then
        Lateral = Tabs.CriarLateral(SectionName)
        table.insert(Tabs.Laterais, Lateral)
        Tabs.LateraisPorNome[SectionName] = Lateral
    end

    for _, Existente in ipairs(Lateral.Tabs) do
        if Existente.Name == TabName then
            return Existente
        end
    end

    local Tab = {
        Name = TabName,
        IconName = IconName or "circle",
        Section = Lateral,
        Window = Context.GetWindow(),
        Sections = {},
        Elements = {},
        OnSelect = OnSelect,
        Layout = Tabs.Layout(Layout)
    }

    Tabs.CriarAba(Lateral, Tab)

    table.insert(Lateral.Tabs, Tab)
    table.insert(Tabs.Lista, Tab)

    Tabs.AplicarLateral(Lateral)

    if not Tabs.Ativa then
        Tabs.Selecionar(Tab)
    end

    return Tab
end

function Tabs.Obter(Chave)
    if type(Chave) == "number" then
        return Tabs.Lista[Chave]
    end

    for _, Tab in ipairs(Tabs.Lista) do
        if Tab.Name == Chave then
            return Tab
        end
    end

    return nil
end

function Tabs.Selecionar(Tab)
    if type(Tab) ~= "table" then
        Tab = Tabs.Obter(Tab)
    end

    if type(Tab) ~= "table" or Tabs.Ativa == Tab then
        return
    end

    local Anterior = Tabs.Ativa

    if Anterior and Anterior.Page then
        Anterior.Page.Visible = false
    end

    Tabs.Ativa = Tab

    if Tab.Page then
        Tab.Page.Visible = true
    end

    if Anterior and Anterior.Style then
        Anterior:Style()
    end

    if Tab.Style then
        Tab:Style()
    end

    Tabs.Migalhas({ Tab.Section.Name, Tab.Name })

    if type(Tab.OnSelect) == "function" then
        pcall(Tab.OnSelect, Tab)
    end
end

function Tabs.Destruir()
    for _, Conexao in ipairs(Tabs.Conexoes) do
        Conexao:Disconnect()
    end

    Tabs.Conexoes = {}
    Tabs.Ativa = nil
end

return Tabs