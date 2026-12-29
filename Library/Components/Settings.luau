-- // Services
local HttpService = game:GetService("HttpService")

-- // Context
local Context = ...

local Util = Context.Util
local Http = Context.Http
local Github = Context.Github
local Themes = Context.Themes
local Locale = Context.Locale
local Save = Context.Save
local Report = Context.Report

-- // Settings
local Settings = {
    Janela = nil,
    Atual = {},
    Controles = {}
}

-- // Traducoes
local Traducoes = {
    ["interface"] = "Interface",
    ["panel"] = "Painel",
    ["theme"] = "Tema",
    ["colors of the panel"] = "Cores do painel",
    ["default"] = "Padrão",
    ["language"] = "Idioma",
    ["language of the panel"] = "Idioma do painel",
    ["translate game"] = "Traduzir o jogo",
    ["also translates the game screens"] = "Traduz também as telas do jogo",
    ["minimize key"] = "Tecla de minimizar",
    ["shows and hides the panel"] = "Mostra e esconde o painel",
    ["unload features"] = "Descarregar funções",
    ["turns off everything that was loaded"] = "Desliga tudo que foi carregado",
    ["reset settings"] = "Restaurar padrão",
    ["goes back to the original settings"] = "Volta para os ajustes originais"
}

function Settings.Traduzir()
    local Fixas = Locale.Builtin and Locale.Builtin.pt

    if not Fixas then
        return
    end

    for Chave, Valor in pairs(Traducoes) do
        Fixas[Chave] = Fixas[Chave] or Valor
    end
end

-- // Temas
local Temas = {
    Pasta = "Themes",
    Reserva = { "Blue", "Orange", "Pink", "Purple" },
    Chaves = { "Background", "Divider", "GradientTop", "GradientBottom", "Palette", "Field", "Accent", "Border", "BorderHover", "Active" },
    Propriedades = {
        { Classe = "GuiObject", Nome = "BackgroundColor3" },
        { Classe = "TextLabel", Nome = "TextColor3" },
        { Classe = "TextButton", Nome = "TextColor3" },
        { Classe = "TextBox", Nome = "TextColor3" },
        { Classe = "ImageLabel", Nome = "ImageColor3" },
        { Classe = "ImageButton", Nome = "ImageColor3" },
        { Classe = "ScrollingFrame", Nome = "ScrollBarImageColor3" },
        { Classe = "UIStroke", Nome = "Color" }
    },
    Padrao = {},
    Cache = {},
    Marcas = setmetatable({}, { __mode = "k" }),
    Pedido = 0
}

for _, Chave in ipairs(Temas.Chaves) do
    Temas.Padrao[Chave] = Themes[Chave]
end

function Temas.Achar(Cor)
    for _, Chave in ipairs(Temas.Chaves) do
        if Themes[Chave] == Cor then
            return Chave
        end
    end

    for _, Chave in ipairs(Temas.Chaves) do
        if Temas.Padrao[Chave] == Cor then
            return Chave
        end
    end

    return nil
end

function Temas.Marcar(Objeto)
    local Marcas = {}

    for _, Propriedade in ipairs(Temas.Propriedades) do
        if Objeto:IsA(Propriedade.Classe) then
            local Cor = Objeto[Propriedade.Nome]
            local Anterior = Temas.Marcas[Objeto] and Temas.Marcas[Objeto][Propriedade.Nome]
            local Chave = Anterior

            if not Chave or Themes[Chave] ~= Cor then
                Chave = Temas.Achar(Cor)
            end

            Marcas[Propriedade.Nome] = Chave
        end
    end

    Temas.Marcas[Objeto] = Marcas

    return Marcas
end

function Temas.Pintar(Objeto, Marcas)
    for Nome, Chave in pairs(Marcas) do
        if Objeto[Nome] ~= Themes[Chave] then
            Objeto[Nome] = Themes[Chave]
        end
    end
end

function Temas.Telas()
    local Tela = Settings.Janela and Settings.Janela.Gui

    if not Tela then
        return {}
    end

    local Telas = { Tela }
    local Botao = Tela.Parent and Tela.Parent:FindFirstChild("EcohubToggle")

    if Botao then
        table.insert(Telas, Botao)
    end

    return Telas
end

function Temas.Trocar(Cores)
    local Lista = {}

    for _, Tela in ipairs(Temas.Telas()) do
        for _, Objeto in ipairs(Tela:GetDescendants()) do
            Lista[Objeto] = Temas.Marcar(Objeto)
        end
    end

    for _, Chave in ipairs(Temas.Chaves) do
        local Cor = Cores[Chave]
        Themes[Chave] = typeof(Cor) == "Color3" and Cor or Temas.Padrao[Chave]
    end

    for Objeto, Marcas in pairs(Lista) do
        Temas.Pintar(Objeto, Marcas)
    end
end

function Temas.Baixar(Nome)
    if Nome == "Default" then
        return Temas.Padrao
    end

    if Temas.Cache[Nome] then
        return Temas.Cache[Nome]
    end

    local Caminho = Temas.Pasta .. "/" .. Nome .. ".luau"
    local Codigo = Http.Try({ Github.Raw(Caminho), Github.Cdn(Caminho) }, 2)

    if not Codigo then
        return nil
    end

    local Sucesso, Cores = pcall(function()
        return loadstring(Util.Prepare(Codigo, ""))()
    end)

    if not Sucesso or type(Cores) ~= "table" then
        return nil
    end

    Temas.Cache[Nome] = Cores

    return Cores
end

function Temas.Aplicar(Nome)
    Temas.Pedido = Temas.Pedido + 1

    local Pedido = Temas.Pedido
    local Janela = Settings.Janela

    task.spawn(function()
        local Cores = Temas.Baixar(Nome)

        if Pedido ~= Temas.Pedido or Janela.Destroyed then
            return
        end

        if not Cores then
            Report("Theme failed")
            return
        end

        Temas.Trocar(Cores)
    end)
end

function Temas.Observar()
    local Janela = Settings.Janela

    for _, Tela in ipairs(Temas.Telas()) do
        local Conexao = Tela.DescendantAdded:Connect(function(Objeto)
            task.defer(function()
                if not Janela.Destroyed then
                    Temas.Pintar(Objeto, Temas.Marcar(Objeto))
                end
            end)
        end)

        table.insert(Janela.Conexoes, Conexao)
    end
end

function Temas.Listar()
    local Url = "https://api.github.com/repos/" .. Github.Repo .. "/contents/" .. Temas.Pasta .. "?ref=" .. Github.Branch
    local Nomes = { "Default" }
    local Corpo = Http.Try({ Url }, 1)

    if Corpo then
        local Sucesso, Dados = pcall(HttpService.JSONDecode, HttpService, Corpo)

        if Sucesso and type(Dados) == "table" then
            for _, Item in ipairs(Dados) do
                local Nome = type(Item) == "table" and type(Item.name) == "string" and string.match(Item.name, "^(.+)%.luau?$")

                if Nome then
                    table.insert(Nomes, Nome)
                end
            end
        end
    end

    if #Nomes == 1 then
        for _, Nome in ipairs(Temas.Reserva) do
            table.insert(Nomes, Nome)
        end
    end

    return Nomes
end

-- // Idioma
local Idioma = {
    Nomes = { "Auto", "Português", "English", "Español" },
    Codigos = { ["Auto"] = "auto", ["Português"] = "pt", ["English"] = "en", ["Español"] = "es" }
}

function Idioma.Nome(Codigo)
    for Nome, Valor in pairs(Idioma.Codigos) do
        if Valor == Codigo then
            return Nome
        end
    end

    return "Auto"
end

-- // Tecla
local Tecla = {
    Nomes = { "RightShift", "RightControl", "LeftControl", "LeftAlt", "Insert", "Home", "End" }
}

function Tecla.Aplicar(Nome)
    local Sucesso, Codigo = pcall(function()
        return Enum.KeyCode[Nome]
    end)

    if Sucesso and Codigo then
        Settings.Janela:Configure({ MinimizeKey = Codigo })
    end
end

-- // Ajustes
local Ajustes = {
    Tema = {
        Chave = "SettingsTheme",
        Padrao = "Default",
        Aplicar = Temas.Aplicar
    },
    Idioma = {
        Chave = "SettingsLanguage",
        Padrao = "auto",
        Aplicar = function(Codigo)
            Settings.Janela:SetLanguage(Codigo)
        end
    },
    Traducao = {
        Chave = "SettingsTranslateGame",
        Padrao = false,
        Aplicar = function(Estado)
            Settings.Janela:TranslateGame(Estado)
        end
    },
    Tecla = {
        Chave = "SettingsMinimizeKey",
        Padrao = "RightShift",
        Aplicar = Tecla.Aplicar
    }
}

function Settings.Restaurar()
    for Nome, Ajuste in pairs(Ajustes) do
        local Salvo = Save.Get(Ajuste.Chave)

        if Salvo ~= nil then
            Settings.Atual[Nome] = Salvo
            Ajuste.Aplicar(Salvo)
        else
            Settings.Atual[Nome] = Ajuste.Padrao
        end
    end

    if Save.Get(Ajustes.Tecla.Chave) == nil then
        Settings.Atual.Tecla = Settings.Janela:GetMinimizeKey().Name
    end
end

function Settings.Mudar(Nome, Valor)
    if Valor == nil or Settings.Atual[Nome] == Valor then
        return
    end

    Settings.Atual[Nome] = Valor
    Save.Set(Ajustes[Nome].Chave, Valor)
    Ajustes[Nome].Aplicar(Valor)
end

function Settings.Resetar()
    local Controles = Settings.Controles

    Controles.Tema:Set("Default")
    Controles.Idioma:Set("Auto")
    Controles.Traducao:Set(false)
    Controles.Tecla:Set("RightShift")
end

-- // Interface
function Settings.Interface(Aba)
    local Secao = Aba:CreateSection("Interface")
    local Teclas = { table.unpack(Tecla.Nomes) }

    if not table.find(Teclas, Settings.Atual.Tecla) then
        table.insert(Teclas, Settings.Atual.Tecla)
    end

    local Valores = { "Default" }

    if Settings.Atual.Tema ~= "Default" then
        table.insert(Valores, Settings.Atual.Tema)
    end

    Settings.Controles.Tema = Secao:CreateDropdown({
        title = "Theme",
        description = "Colors of the panel",
        values = Valores,
        default = Settings.Atual.Tema,
        callback = function(Valor)
            Settings.Mudar("Tema", Valor)
        end
    })

    Settings.Controles.Idioma = Secao:CreateDropdown({
        title = "Language",
        description = "Language of the panel",
        values = Idioma.Nomes,
        default = Idioma.Nome(Settings.Atual.Idioma),
        callback = function(Valor)
            Settings.Mudar("Idioma", Idioma.Codigos[Valor])
        end
    })

    Settings.Controles.Traducao = Secao:CreateToggle({
        title = "Translate game",
        description = "Also translates the game screens",
        default = Settings.Atual.Traducao,
        callback = function(Estado)
            Settings.Mudar("Traducao", Estado)
        end
    })

    Settings.Controles.Tecla = Secao:CreateDropdown({
        title = "Minimize key",
        description = "Shows and hides the panel",
        values = Teclas,
        default = Settings.Atual.Tecla,
        callback = function(Valor)
            Settings.Mudar("Tecla", Valor)
        end
    })

    local Janela = Settings.Janela
    local Controle = Settings.Controles.Tema

    task.spawn(function()
        local Nomes = Temas.Listar()

        if not Janela.Destroyed then
            Controle:SetValues(Nomes)
        end
    end)
end

-- // Painel
function Settings.Painel(Aba)
    local Secao = Aba:CreateSection("Panel")

    Secao:CreateButton({
        title = "Unload features",
        description = "Turns off everything that was loaded",
        callback = function()
            Settings.Janela:UnloadAllFeatures()
        end
    })

    Secao:CreateButton({
        title = "Reset settings",
        description = "Goes back to the original settings",
        callback = Settings.Resetar
    })
end

-- // Montar
function Settings.Montar(Janela, Aba)
    Settings.Janela = Janela
    Settings.Atual = {}
    Settings.Controles = {}

    Settings.Traduzir()
    Temas.Observar()
    Settings.Restaurar()
    Settings.Interface(Aba)
    Settings.Painel(Aba)
end

return Settings