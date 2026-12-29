-- // Services
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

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

-- // Utils
-- Mostra um aviso sem quebrar se o Report falhar
local function Aviso(Texto)
    pcall(Report, Texto)
end

-- Pega o primeiro valor que existir entre varias chaves
local function Pegar(Fonte, ...)
    for Indice = 1, select("#", ...) do
        local Valor = Fonte[select(Indice, ...)]

        if Valor ~= nil then
            return Valor
        end
    end

    return nil
end

-- // Idioma
-- Todos os idiomas que o Roblox suporta (nome mostrado, codigo base)
local Idioma = {
    Lista = {
        { "Auto", "auto" },
        { "Albanian (Shqip)", "sq" },
        { "Arabic", "ar" },
        { "Bengali", "bn" },
        { "Bosnian (Bosanski)", "bs" },
        { "Bulgarian", "bg" },
        { "Burmese", "my" },
        { "Chinese", "zh" },
        { "Croatian (Hrvatski)", "hr" },
        { "Czech (Čeština)", "cs" },
        { "Danish (Dansk)", "da" },
        { "Dutch (Nederlands)", "nl" },
        { "English", "en" },
        { "Estonian (Eesti)", "et" },
        { "Filipino", "fil" },
        { "Finnish (Suomi)", "fi" },
        { "French (Français)", "fr" },
        { "Georgian", "ka" },
        { "German (Deutsch)", "de" },
        { "Greek", "el" },
        { "Hindi", "hi" },
        { "Hungarian (Magyar)", "hu" },
        { "Indonesian (Bahasa Indonesia)", "id" },
        { "Italian (Italiano)", "it" },
        { "Japanese", "ja" },
        { "Kazakh", "kk" },
        { "Khmer", "km" },
        { "Korean", "ko" },
        { "Latvian (Latviešu)", "lv" },
        { "Lithuanian (Lietuvių)", "lt" },
        { "Malay (Bahasa Melayu)", "ms" },
        { "Norwegian (Norsk)", "nb" },
        { "Polish (Polski)", "pl" },
        { "Portuguese (Português)", "pt" },
        { "Romanian (Română)", "ro" },
        { "Russian", "ru" },
        { "Serbian", "sr" },
        { "Sinhala", "si" },
        { "Slovak (Slovenčina)", "sk" },
        { "Slovenian (Slovenščina)", "sl" },
        { "Spanish (Español)", "es" },
        { "Swedish (Svenska)", "sv" },
        { "Thai", "th" },
        { "Turkish (Türkçe)", "tr" },
        { "Ukrainian", "uk" },
        { "Vietnamese (Tiếng Việt)", "vi" }
    },
    Nomes = {},
    Codigos = {},
    PorCodigo = {}
}

for _, Item in ipairs(Idioma.Lista) do
    table.insert(Idioma.Nomes, Item[1])
    Idioma.Codigos[Item[1]] = Item[2]
    Idioma.PorCodigo[Item[2]] = Item[1]
end

function Idioma.Nome(Codigo)
    return Idioma.PorCodigo[Codigo] or "Auto"
end

-- // Traducoes
local Traducoes = {
    ["interface"] = "Interface",
    ["panel"] = "Painel",
    ["theme"] = "Tema",
    ["themes"] = "Temas",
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
    ["goes back to the original settings"] = "Volta para os ajustes originais",
    ["server"] = "Servidor",
    ["rejoin"] = "Reentrar",
    ["joins this server again"] = "Entra de novo neste servidor",
    ["server hop"] = "Trocar de servidor",
    ["joins another public server"] = "Entra em outro servidor público",
    ["copy job id"] = "Copiar Job ID",
    ["copies the id of this server"] = "Copia o ID deste servidor",
    ["join job id"] = "Entrar no Job ID",
    ["joins the server typed above"] = "Entra no servidor digitado acima",
    ["job id"] = "Job ID",
    ["auto save"] = "Salvamento automático",
    ["saves every element automatically"] = "Salva todos os elementos automaticamente",
    ["config"] = "Configuração",
    ["saved settings of this game"] = "Configurações salvas deste jogo",
    ["config name"] = "Nome da configuração",
    ["my config"] = "Minha configuração",
    ["create config"] = "Criar configuração",
    ["creates a config with the current values"] = "Cria uma configuração com os valores atuais",
    ["save now"] = "Salvar agora",
    ["saves the current values right now"] = "Salva os valores atuais agora",
    ["load config"] = "Carregar configuração",
    ["applies the saved values to the panel"] = "Aplica os valores salvos no painel",
    ["delete config"] = "Apagar configuração",
    ["deletes the selected config"] = "Apaga a configuração selecionada",
    ["teleport failed"] = "Falha ao teleportar",
    ["invalid minimize key"] = "Tecla de minimizar inválida",
    ["no server found"] = "Nenhum servidor encontrado",
    ["job id copied"] = "Job ID copiado",
    ["clipboard not supported"] = "Área de transferência não suportada",
    ["type a valid job id"] = "Digite um Job ID válido",
    ["type a config name"] = "Digite o nome da configuração",
    ["files not supported"] = "Arquivos não suportados",
    ["config created"] = "Configuração criada",
    ["config saved"] = "Configuração salva",
    ["config loaded"] = "Configuração carregada",
    ["config deleted"] = "Configuração apagada",
    ["config not found"] = "Configuração não encontrada"
}

function Settings.Traduzir()
    local Fixas = Locale.Builtin and Locale.Builtin.pt

    if Fixas then
        for Chave, Valor in pairs(Traducoes) do
            Fixas[Chave] = Fixas[Chave] or Valor
        end
    end

    -- Nomes dos idiomas nunca sao traduzidos
    if Locale.Keep then
        for _, Nome in ipairs(Idioma.Nomes) do
            Locale.Keep[string.lower(Nome)] = true
        end
    end

    -- O Google usa "no" para o norueguês
    local Maquina = Locale.Machine

    if Maquina and type(Maquina.Codes) == "table" then
        Maquina.Codes.nb = Maquina.Codes.nb or "no"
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

-- Descobre qual chave do tema uma cor representa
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

-- Marca cada propriedade colorida do objeto com a chave do tema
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

-- Pinta o objeto com as cores atuais do tema
function Temas.Pintar(Objeto, Marcas)
    for Nome, Chave in pairs(Marcas) do
        if Objeto[Nome] ~= Themes[Chave] then
            Objeto[Nome] = Themes[Chave]
        end
    end
end

-- Telas que recebem o tema (painel e botao de abrir)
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

-- Troca todas as cores de uma vez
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

-- Baixa o tema do GitHub (com cache)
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

-- Aplica o tema (ignora pedidos antigos se o usuario trocar rapido)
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

-- Pinta automaticamente tudo que for criado depois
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

-- Lista todos os temas da pasta Themes do GitHub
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

-- // Tecla
local Tecla = {}

-- Nome da tecla -> KeyCode (nil se nao existir)
function Tecla.Item(Nome)
    local Sucesso, Codigo = pcall(function()
        return Enum.KeyCode[Nome]
    end)

    return Sucesso and Codigo or nil
end

-- Aplica a tecla de minimizar na janela
function Tecla.Aplicar(Nome)
    local Sucesso, Codigo = pcall(function()
        return Enum.KeyCode[Nome]
    end)

    if Sucesso and Codigo then
        Settings.Janela:Configure({ MinimizeKey = Codigo })
    end
end

-- // Servidor
local Servidor = {
    Ocupado = false
}

-- Teleporta para um servidor pelo Job ID
function Servidor.Entrar(JobId)
    local Jogador = Players.LocalPlayer

    local Sucesso = pcall(function()
        -- Sozinho no servidor: abre um novo, porque o atual fecha ao sair
        if JobId == game.JobId and #Players:GetPlayers() <= 1 then
            TeleportService:Teleport(game.PlaceId, Jogador)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, JobId, Jogador)
        end
    end)

    if not Sucesso then
        Aviso("Teleport failed")
    end
end

-- Procura outro servidor publico que nao esteja cheio
function Servidor.Trocar()
    if Servidor.Ocupado then
        return
    end

    Servidor.Ocupado = true

    task.spawn(function()
        local Url = string.format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true",
            game.PlaceId
        )

        local Escolhido = nil
        local Sucesso, Corpo = pcall(Http.Get, Url)

        if Sucesso and type(Corpo) == "string" then
            local Leu, Dados = pcall(HttpService.JSONDecode, HttpService, Corpo)

            if Leu and type(Dados) == "table" and type(Dados.data) == "table" then
                local Lista = {}

                for _, Item in ipairs(Dados.data) do
                    if type(Item) == "table"
                        and Item.id ~= game.JobId
                        and type(Item.playing) == "number"
                        and type(Item.maxPlayers) == "number"
                        and Item.playing < Item.maxPlayers then
                        table.insert(Lista, Item.id)
                    end
                end

                if #Lista > 0 then
                    Escolhido = Lista[math.random(1, #Lista)]
                end
            end
        end

        Servidor.Ocupado = false

        if not Escolhido then
            Aviso("No server found")
            return
        end

        Servidor.Entrar(Escolhido)
    end)
end

-- Copia o Job ID do servidor atual
function Servidor.Copiar()
    local Copiar = setclipboard or toclipboard

    if not Copiar then
        Aviso("Clipboard not supported")
        return
    end

    pcall(Copiar, game.JobId)
    Aviso("Job ID copied")
end

-- Entra no Job ID digitado no input
function Servidor.EntrarDigitado()
    local Controle = Settings.Controles.JobId
    local Texto = Controle and Controle:GetValue()

    Texto = type(Texto) == "string" and (Texto:gsub("%s", "")) or ""

    if #Texto < 20 then
        Aviso("Type a valid job id")
        return
    end

    Servidor.Entrar(Texto)
end

-- // Arquivos
-- Confere se o executor tem as funcoes de arquivo
local Arquivos = {
    Ok = type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
}

-- // Salvar
local Salvar = {
    Raiz = "Ecohub",
    Intervalo = 2,
    Config = "Default",
    Ativo = false,
    Pronto = false,
    Rodando = false,
    Dados = {},
    Mapa = {},
    Ultimo = nil,
    Criadores = { "CreateTab", "CreateTabGroup", "CreateGroup", "CreateCategory", "CreatePage" },
    Leitores = { "Get", "GetValue", "GetState", "GetColor", "GetSelected" },
    Escritores = { "Set", "SetValue", "SetState", "SetColor", "SetSelected" },
    Containers = { "CreateSection", "CreateToggle", "CreateButton", "CreateDropdown", "CreateSlider", "CreateInput" },
    Ignorar = {
        Button = true, Paragraph = true, Label = true, Hologram = true,
        Section = true, Tab = true, Divider = true, Separator = true
    }
}

-- Pasta do jogo atual: Ecohub/Places/<PlaceId>
function Salvar.Pasta()
    return Salvar.Raiz .. "/Places/" .. tostring(game.PlaceId)
end

function Salvar.Caminho(Nome)
    return Salvar.Pasta() .. "/" .. Nome .. ".json"
end

-- Deixa so letras, numeros, espaco, - e _
function Salvar.Limpar(Nome)
    Nome = type(Nome) == "string" and Nome or ""
    Nome = Nome:gsub("[^%w%-_ ]", "")
    Nome = Nome:gsub("^%s+", "")
    Nome = Nome:gsub("%s+$", "")

    return Nome:sub(1, 32)
end

-- Cria as pastas Ecohub, Ecohub/Places e Ecohub/Places/<PlaceId>
function Salvar.Garantir()
    for _, Caminho in ipairs({ Salvar.Raiz, Salvar.Raiz .. "/Places", Salvar.Pasta() }) do
        if not isfolder(Caminho) then
            makefolder(Caminho)
        end
    end
end

-- Lista as configs salvas deste jogo
function Salvar.Listar()
    local Nomes = { "Default" }
    local Visto = { Default = true }

    if Arquivos.Ok and type(listfiles) == "function" then
        pcall(function()
            if not isfolder(Salvar.Pasta()) then
                return
            end

            for _, Caminho in ipairs(listfiles(Salvar.Pasta())) do
                local Nome = string.match(Caminho, "([^/\\]+)%.json$")

                if Nome and not Visto[Nome] then
                    Visto[Nome] = true
                    table.insert(Nomes, Nome)
                end
            end
        end)
    end

    if not Visto[Salvar.Config] then
        table.insert(Nomes, Salvar.Config)
    end

    return Nomes
end

-- Valor -> algo que o JSON entende
function Salvar.Codificar(Valor, Fundo)
    local Tipo = typeof(Valor)
    Fundo = Fundo or 0

    if Tipo == "number" then
        if Valor ~= Valor or Valor == math.huge or Valor == -math.huge then
            return nil
        end

        return Valor
    end

    if Tipo == "string" or Tipo == "boolean" then
        return Valor
    end

    if Tipo == "Color3" then
        return {
            _t = "Color3",
            r = math.floor(Valor.R * 10000 + 0.5) / 10000,
            g = math.floor(Valor.G * 10000 + 0.5) / 10000,
            b = math.floor(Valor.B * 10000 + 0.5) / 10000
        }
    end

    if Tipo == "EnumItem" then
        return { _t = "Enum", e = tostring(Valor.EnumType), n = Valor.Name }
    end

    if Tipo == "table" and Fundo < 4 then
        local Saida = {}

        if #Valor > 0 then
            for _, Item in ipairs(Valor) do
                local Codificado = Salvar.Codificar(Item, Fundo + 1)

                if Codificado ~= nil then
                    table.insert(Saida, Codificado)
                end
            end
        else
            for Chave, Item in pairs(Valor) do
                if type(Chave) == "string" then
                    local Codificado = Salvar.Codificar(Item, Fundo + 1)

                    if Codificado ~= nil then
                        Saida[Chave] = Codificado
                    end
                end
            end
        end

        return Saida
    end

    return nil
end

-- JSON -> valor original (Color3, Enum, tabelas)
function Salvar.Decodificar(Valor)
    if type(Valor) ~= "table" then
        return Valor
    end

    if Valor._t == "Color3" then
        return Color3.new(Valor.r or 0, Valor.g or 0, Valor.b or 0)
    end

    if Valor._t == "Enum" then
        local Sucesso, Item = pcall(function()
            return Enum[Valor.e][Valor.n]
        end)

        return Sucesso and Item or nil
    end

    local Saida = {}

    for Chave, Item in pairs(Valor) do
        Saida[Chave] = Salvar.Decodificar(Item)
    end

    return Saida
end

-- Confere se o objeto tem pelo menos um dos metodos
function Salvar.Tem(Objeto, Nomes)
    for _, Nome in ipairs(Nomes) do
        if type(Objeto[Nome]) == "function" then
            return true
        end
    end

    return false
end

-- Le o valor atual de um elemento
function Salvar.Ler(Controle)
    for _, Nome in ipairs(Salvar.Leitores) do
        local Funcao = Controle[Nome]

        if type(Funcao) == "function" then
            local Sucesso, Valor = pcall(Funcao, Controle)

            if Sucesso and Valor ~= nil then
                return Valor
            end
        end
    end

    return nil
end

-- Escreve um valor num elemento
function Salvar.Escrever(Controle, Valor)
    for _, Nome in ipairs(Salvar.Escritores) do
        local Funcao = Controle[Nome]

        if type(Funcao) == "function" then
            local Sucesso = pcall(Funcao, Controle, Valor)

            if Sucesso then
                return true
            end
        end
    end

    return false
end

-- Monta o texto do arquivo: uma linha por elemento, organizado por classe
function Salvar.Texto()
    local Classes = {}

    for Classe in pairs(Salvar.Dados) do
        table.insert(Classes, Classe)
    end

    if #Classes == 0 then
        return "{}"
    end

    table.sort(Classes)

    local Blocos = {}

    for _, Classe in ipairs(Classes) do
        local Chaves = {}

        for Chave in pairs(Salvar.Dados[Classe]) do
            table.insert(Chaves, Chave)
        end

        table.sort(Chaves)

        local Linhas = {}

        for _, Chave in ipairs(Chaves) do
            table.insert(Linhas, string.format(
                "    %s: %s",
                HttpService:JSONEncode(Chave),
                HttpService:JSONEncode(Salvar.Dados[Classe][Chave])
            ))
        end

        table.insert(Blocos, string.format("  %s: {\n%s\n  }", HttpService:JSONEncode(Classe), table.concat(Linhas, ",\n")))
    end

    return "{\n" .. table.concat(Blocos, ",\n") .. "\n}"
end

-- Grava o arquivo da config atual
function Salvar.Gravar(Forcar)
    if not Arquivos.Ok then
        return false
    end

    -- Atualiza os valores guardados com o que esta na tela agora
    for _, Registro in pairs(Salvar.Mapa) do
        if Registro.Pronto then
            local Valor = Salvar.Ler(Registro.Controle)
            local Codificado = Valor ~= nil and Salvar.Codificar(Valor) or nil

            if Codificado ~= nil then
                Salvar.Dados[Registro.Classe] = Salvar.Dados[Registro.Classe] or {}
                Salvar.Dados[Registro.Classe][Registro.Rota] = Codificado
            end
        end
    end

    if not Forcar and next(Salvar.Dados) == nil then
        return true
    end

    local Texto = Salvar.Texto()

    if not Forcar and Texto == Salvar.Ultimo then
        return true
    end

    local Sucesso = pcall(function()
        Salvar.Garantir()
        writefile(Salvar.Caminho(Salvar.Config), Texto)
    end)

    if Sucesso then
        Salvar.Ultimo = Texto
    end

    return Sucesso
end

-- Le o arquivo da config atual
function Salvar.Carregar()
    Salvar.Dados = {}
    Salvar.Ultimo = nil

    if not Arquivos.Ok then
        return
    end

    local Caminho = Salvar.Caminho(Salvar.Config)
    local Existe, Achou = pcall(isfile, Caminho)

    if not Existe or not Achou then
        return
    end

    local Leu, Texto = pcall(readfile, Caminho)

    if not Leu then
        return
    end

    local Decodificou, Dados = pcall(HttpService.JSONDecode, HttpService, Texto)

    if Decodificou and type(Dados) == "table" then
        for Classe, Itens in pairs(Dados) do
            if type(Itens) == "table" then
                Salvar.Dados[Classe] = Itens
            end
        end
    end
end

-- Aplica os valores guardados em todos os elementos ja criados
function Salvar.AplicarTodos()
    for _, Registro in pairs(Salvar.Mapa) do
        local Itens = Salvar.Dados[Registro.Classe]
        local Guardado = Itens and Itens[Registro.Rota]

        if Guardado ~= nil then
            local Valor = Salvar.Decodificar(Guardado)

            if Valor ~= nil then
                Salvar.Escrever(Registro.Controle, Valor)
            end
        end
    end
end

-- Registra um elemento no auto save (tambem pode ser chamado na mao)
function Salvar.Registrar(Controle, Classe, Rota)
    local Registro = { Controle = Controle, Classe = Classe, Rota = Rota, Pronto = false }

    Salvar.Mapa[Classe .. "|" .. Rota] = Registro

    task.defer(function()
        -- Elemento novo: aplica o valor salvo antes de comecar a gravar
        if Salvar.Ativo and Salvar.Pronto then
            local Itens = Salvar.Dados[Classe]
            local Guardado = Itens and Itens[Rota]

            if Guardado ~= nil then
                local Valor = Salvar.Decodificar(Guardado)

                if Valor ~= nil then
                    Salvar.Escrever(Controle, Valor)
                end
            end
        end

        Registro.Pronto = true
    end)

    return Registro
end

-- Nome de uma tab, section ou elemento (string ou tabela de opcoes)
function Salvar.NomeDe(Argumento)
    if type(Argumento) == "string" and Argumento ~= "" then
        return Argumento
    end

    if type(Argumento) == "table" then
        local Nome = Pegar(Argumento, "title", "Title", "name", "Name", "text", "Text")

        if type(Nome) == "string" and Nome ~= "" then
            return Nome
        end
    end

    return nil
end

-- Container = tab ou section (tem metodos Create...)
function Salvar.EhContainer(Objeto)
    for _, Nome in ipairs(Salvar.Containers) do
        if type(Objeto[Nome]) == "function" then
            return true
        end
    end

    return false
end

-- Chama um Create... original e registra o que ele devolver
function Salvar.Chamar(Objeto, Funcao, Metodo, Caminho, Usados, ...)
    local Resultado = Funcao(Objeto, ...)

    if type(Resultado) ~= "table" then
        return Resultado
    end

    local Classe = (string.gsub(Metodo, "^Create", ""))
    local Base = Salvar.NomeDe((...)) or Classe
    local Nome = Base

    if Usados[Base] then
        Usados[Base] = Usados[Base] + 1
        Nome = Base .. "#" .. Usados[Base]
    else
        Usados[Base] = 1
    end

    local Rota = Caminho == "" and Nome or (Caminho .. "/" .. Nome)

    if Salvar.EhContainer(Resultado) then
        return Salvar.Embrulhar(Resultado, Rota)
    end

    if not Salvar.Ignorar[Classe] and Salvar.Tem(Resultado, Salvar.Leitores) and Salvar.Tem(Resultado, Salvar.Escritores) then
        Salvar.Registrar(Resultado, Classe, Rota)
    end

    return Resultado
end

-- Devolve um proxy do container que registra tudo que for criado nele
function Salvar.Embrulhar(Objeto, Caminho)
    local Usados = {}

    return setmetatable({}, {
        __index = function(_, Chave)
            local Valor = Objeto[Chave]

            if type(Valor) == "function" and type(Chave) == "string" and string.sub(Chave, 1, 6) == "Create" then
                return function(_, ...)
                    return Salvar.Chamar(Objeto, Valor, Chave, Caminho, Usados, ...)
                end
            end

            return Valor
        end,
        __newindex = function(_, Chave, Valor)
            Objeto[Chave] = Valor
        end
    })
end

-- Intercepta a criacao de tabs da janela
function Salvar.Interceptar(Janela)
    local Usados = {}
    local Achou = false

    for _, Metodo in ipairs(Salvar.Criadores) do
        local Leu, Original = pcall(function()
            return Janela[Metodo]
        end)

        if Leu and type(Original) == "function" then
            local Sucesso = pcall(rawset, Janela, Metodo, function(_, ...)
                return Salvar.Chamar(Janela, Original, Metodo, "", Usados, ...)
            end)

            Achou = Achou or Sucesso
        end
    end

    if not Achou then
        Aviso("Auto Save could not hook the window")
    end
end

-- Loop que grava sozinho quando algo muda
function Salvar.Loop()
    if Salvar.Rodando then
        return
    end

    Salvar.Rodando = true

    task.spawn(function()
        while Salvar.Ativo and Settings.Janela and not Settings.Janela.Destroyed do
            task.wait(Salvar.Intervalo)

            if Salvar.Ativo then
                pcall(Salvar.Gravar, false)
            end
        end

        Salvar.Rodando = false
    end)
end

-- Liga ou desliga o auto save
function Salvar.Ativar(Estado)
    Salvar.Ativo = Estado == true

    if Salvar.Pronto and Salvar.Ativo then
        Salvar.Gravar(true)
        Salvar.Loop()
    end
end

-- Troca a config atual e carrega o arquivo dela
function Salvar.DefinirConfig(Nome)
    Nome = Salvar.Limpar(Nome)

    if Nome == "" then
        Nome = "Default"
    end

    Salvar.Config = Nome
    Salvar.Carregar()

    if Salvar.Pronto then
        Salvar.AplicarTodos()
    end
end

-- Liga tudo na montagem do painel
function Salvar.Iniciar(Janela, Estado, Config)
    Salvar.Mapa = {}
    Salvar.Ativo = Estado == true
    Salvar.Config = Salvar.Limpar(Config)

    if Salvar.Config == "" then
        Salvar.Config = "Default"
    end

    Salvar.Carregar()
    Salvar.Interceptar(Janela)
    Salvar.Pronto = true

    if Salvar.Ativo then
        Salvar.Loop()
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
    },
    AutoSave = {
        Chave = "SettingsAutoSave",
        Padrao = true,
        Aplicar = Salvar.Ativar
    },
    Config = {
        Chave = "SettingsAutoSaveConfig",
        Padrao = "Default",
        Aplicar = Salvar.DefinirConfig
    }
}

-- Carrega os ajustes salvos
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

-- Muda um ajuste, salva e aplica
function Settings.Mudar(Nome, Valor)
    if Valor == nil or Settings.Atual[Nome] == Valor then
        return
    end

    Settings.Atual[Nome] = Valor
    Save.Set(Ajustes[Nome].Chave, Valor)
    Ajustes[Nome].Aplicar(Valor)
end

-- Volta tudo para o padrao
function Settings.Resetar()
    local Controles = Settings.Controles

    Controles.Tema:Set("Default")
    Controles.Idioma:Set("Auto")
    Controles.Traducao:Set(false)
    Controles.Tecla:SetKey(Tecla.Item("RightShift"))
    Settings.Mudar("Tecla", "RightShift")
end

-- Atualiza a lista do dropdown de configs
function Settings.AtualizarConfigs()
    local Controle = Settings.Controles.Config

    if not Controle then
        return
    end

    Controle:SetValues(Salvar.Listar())
    Controle:Set(Salvar.Config)
end

-- Cria uma config nova com os valores atuais
function Settings.CriarConfig()
    if not Arquivos.Ok then
        Aviso("Files not supported")
        return
    end

    local Nome = Salvar.Limpar(Settings.Controles.NomeConfig:GetValue())

    if Nome == "" then
        Aviso("Type a config name")
        return
    end

    Salvar.Config = Nome
    Salvar.Gravar(true)

    Settings.Atual.Config = Nome
    Save.Set(Ajustes.Config.Chave, Nome)

    Settings.Controles.NomeConfig:Clear()
    Settings.AtualizarConfigs()
    Aviso("Config created")
end

-- Grava agora
function Settings.SalvarAgora()
    if not Arquivos.Ok then
        Aviso("Files not supported")
        return
    end

    if Salvar.Gravar(true) then
        Settings.AtualizarConfigs()
        Aviso("Config saved")
    end
end

-- Le o arquivo e aplica no painel
function Settings.CarregarAgora()
    if not Arquivos.Ok then
        Aviso("Files not supported")
        return
    end

    local Existe, Achou = pcall(isfile, Salvar.Caminho(Salvar.Config))

    if not Existe or not Achou then
        Aviso("Config not found")
        return
    end

    Salvar.Carregar()
    Salvar.AplicarTodos()
    Aviso("Config loaded")
end

-- Apaga a config selecionada e volta para a Default
function Settings.ApagarConfig()
    if not Arquivos.Ok or type(delfile) ~= "function" then
        Aviso("Files not supported")
        return
    end

    local Caminho = Salvar.Caminho(Salvar.Config)
    local Existe, Achou = pcall(isfile, Caminho)

    if not Existe or not Achou then
        Aviso("Config not found")
        return
    end

    pcall(delfile, Caminho)

    Settings.Atual.Config = "Default"
    Save.Set(Ajustes.Config.Chave, "Default")
    Salvar.DefinirConfig("Default")
    Settings.AtualizarConfigs()
    Aviso("Config deleted")
end

-- // Interface
-- Section Server: 4 botoes + input do Job ID
function Settings.CriarServidor(Aba)
    local Secao = Aba:CreateSection("Server")

    Secao:CreateButton({
        title = "Rejoin",
        description = "Joins this server again",
        callback = function()
            Servidor.Entrar(game.JobId)
        end
    })

    Secao:CreateButton({
        title = "Server hop",
        description = "Joins another public server",
        callback = Servidor.Trocar
    })

    Secao:CreateButton({
        title = "Copy Job ID",
        description = "Copies the ID of this server",
        callback = Servidor.Copiar
    })

    Settings.Controles.JobId = Secao:CreateInput({
        title = "Job ID",
        placeholder = "Job ID",
        maxLength = 64
    })

    Secao:CreateButton({
        title = "Join Job ID",
        description = "Joins the server typed above",
        callback = Servidor.EntrarDigitado
    })
end

-- Section Themes: dropdown com todos os temas
function Settings.CriarTemas(Aba)
    local Secao = Aba:CreateSection("Themes")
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

    local Janela = Settings.Janela
    local Controle = Settings.Controles.Tema

    -- Lista completa chega depois, sem travar o painel
    task.spawn(function()
        local Nomes = Temas.Listar()

        if not Janela.Destroyed then
            Controle:SetValues(Nomes)
        end
    end)
end

-- Section Language: dropdown com todos os idiomas do Roblox
function Settings.CriarIdioma(Aba)
    local Secao = Aba:CreateSection("Language")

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
end

-- Section Auto Save: pasta Ecohub/Places/<PlaceId>
function Settings.CriarSalvar(Aba)
    local Secao = Aba:CreateSection("Auto Save")

    Settings.Controles.AutoSave = Secao:CreateToggle({
        title = "Auto Save",
        description = "Saves every element automatically",
        default = Settings.Atual.AutoSave,
        callback = function(Estado)
            Settings.Mudar("AutoSave", Estado)
        end
    })

    Settings.Controles.Config = Secao:CreateDropdown({
        title = "Config",
        description = "Saved settings of this game",
        values = Salvar.Listar(),
        default = Salvar.Config,
        callback = function(Valor)
            Settings.Mudar("Config", Valor)
        end
    })

    Settings.Controles.NomeConfig = Secao:CreateInput({
        title = "Config name",
        placeholder = "My config",
        maxLength = 32
    })

    Secao:CreateButton({
        title = "Create config",
        description = "Creates a config with the current values",
        callback = Settings.CriarConfig
    })

    Secao:CreateButton({
        title = "Save now",
        description = "Saves the current values right now",
        callback = Settings.SalvarAgora
    })

    Secao:CreateButton({
        title = "Load config",
        description = "Applies the saved values to the panel",
        callback = Settings.CarregarAgora
    })

    Secao:CreateButton({
        title = "Delete config",
        description = "Deletes the selected config",
        callback = Settings.ApagarConfig
    })
end

-- Section Panel: tecla de minimizar, descarregar e resetar
function Settings.CriarPainel(Aba)
    local Secao = Aba:CreateSection("Panel")

    -- Keybind: clica, aperta a tecla e pronto (Esc remove)
    Settings.Controles.Tecla = Secao:CreateKeyBind({
        title = "Minimize key",
        description = "Shows and hides the panel",
        mode = "Press",
        key = Tecla.Item(Settings.Atual.Tecla) or Tecla.Item("RightShift"),
        onChanged = function(Item)
            -- So aceita tecla de teclado/controle (nada de mouse ou roda)
            if typeof(Item) == "EnumItem" and Item.EnumType == Enum.KeyCode then
                Settings.Mudar("Tecla", Item.Name)
                return
            end

            Aviso("Invalid minimize key")
            Settings.Controles.Tecla:SetKey(Tecla.Item(Settings.Atual.Tecla))
        end
    })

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

-- Registra um elemento na mao no auto save
Settings.Registrar = Salvar.Registrar

-- // Montar
function Settings.Montar(Janela, Aba)
    Settings.Janela = Janela
    Settings.Atual = {}
    Settings.Controles = {}

    Settings.Traduzir()
    Temas.Observar()
    Settings.Restaurar()

    -- O auto save precisa ligar antes das outras tabs serem criadas
    Salvar.Iniciar(Janela, Settings.Atual.AutoSave, Settings.Atual.Config)

    Settings.CriarServidor(Aba)
    Settings.CriarTemas(Aba)
    Settings.CriarIdioma(Aba)
    Settings.CriarSalvar(Aba)
    Settings.CriarPainel(Aba)
end

return Settings