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
    Aba = nil,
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
        { "Albanian", "sq" },
        { "Arabic", "ar" },
        { "Bengali", "bn" },
        { "Bosnian", "bs" },
        { "Bulgarian", "bg" },
        { "Burmese", "my" },
        { "Chinese", "zh" },
        { "Croatian", "hr" },
        { "Czech", "cs" },
        { "Danish", "da" },
        { "Dutch", "nl" },
        { "English", "en" },
        { "Estonian", "et" },
        { "Filipino", "fil" },
        { "Finnish", "fi" },
        { "French", "fr" },
        { "Georgian", "ka" },
        { "German", "de" },
        { "Greek", "el" },
        { "Hindi", "hi" },
        { "Hungarian", "hu" },
        { "Indonesian", "id" },
        { "Italian", "it" },
        { "Japanese", "ja" },
        { "Kazakh", "kk" },
        { "Khmer", "km" },
        { "Korean", "ko" },
        { "Latvian", "lv" },
        { "Lithuanian", "lt" },
        { "Malay", "ms" },
        { "Norwegian", "nb" },
        { "Polish", "pl" },
        { "Portuguese", "pt" },
        { "Romanian", "ro" },
        { "Russian", "ru" },
        { "Serbian", "sr" },
        { "Sinhala", "si" },
        { "Slovak", "sk" },
        { "Slovenian", "sl" },
        { "Spanish", "es" },
        { "Swedish", "sv" },
        { "Thai", "th" },
        { "Turkish", "tr" },
        { "Ukrainian", "uk" },
        { "Vietnamese", "vi" }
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
    ["saves every element of this game"] = "Salva todos os elementos deste jogo",
    ["save now"] = "Salvar agora",
    ["saves this game right now"] = "Salva este jogo agora",
    ["load saved"] = "Carregar salvo",
    ["applies the saved values to the panel"] = "Aplica os valores salvos no painel",
    ["delete saved"] = "Apagar salvo",
    ["deletes the saved file of this game"] = "Apaga o arquivo salvo deste jogo",
    ["teleport failed"] = "Falha ao teleportar",
    ["invalid minimize key"] = "Tecla de minimizar inválida",
    ["no server found"] = "Nenhum servidor encontrado",
    ["job id copied"] = "Job ID copiado",
    ["clipboard not supported"] = "Área de transferência não suportada",
    ["type a valid job id"] = "Digite um Job ID válido",
    ["files not supported"] = "Arquivos não suportados",
    ["saved"] = "Salvo",
    ["loaded"] = "Carregado",
    ["deleted"] = "Apagado",
    ["nothing saved yet"] = "Nada salvo ainda"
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
    -- Cores principais: o tema traz, senao usa a do padrao
    Base = { "Background", "Palette", "Field", "Accent", "Border", "BorderHover", "Divider", "Active", "GradientTop", "GradientBottom" },
    -- Cores de texto: SEMPRE neutras (nunca colorem com o tema), de claro (0) ate o tom do fundo (1)
    Razao = {
        Name = 0,
        TabActive = 0,
        Text = 0.05,
        TabHover = 0.18,
        Inactive = 0.35,
        Subtitle = 0.42,
        TabInactive = 0.44,
        Dim = 0.58,
        Placeholder = 0.6
    },
    Chaves = {},
    Ordem = {},
    Padrao = {},
    Propriedades = {
        { Classe = "GuiObject", Nome = "BackgroundColor3" },
        { Classe = "TextLabel", Nome = "TextColor3" },
        { Classe = "TextButton", Nome = "TextColor3" },
        { Classe = "TextBox", Nome = "TextColor3" },
        { Classe = "TextBox", Nome = "PlaceholderColor3" },
        { Classe = "ImageLabel", Nome = "ImageColor3" },
        { Classe = "ImageButton", Nome = "ImageColor3" },
        { Classe = "ScrollingFrame", Nome = "ScrollBarImageColor3" },
        { Classe = "UIStroke", Nome = "Color" }
    },
    Cache = {},
    Marcas = setmetatable({}, { __mode = "k" }),
    Pedido = 0,
    Ocupado = false,
    Pendente = nil,
    Primaria = nil
}

-- Pega TODAS as cores do Themes da lib (antes eram so 10)
for Chave, Cor in pairs(Themes) do
    if typeof(Cor) == "Color3" then
        table.insert(Temas.Chaves, Chave)
        Temas.Padrao[Chave] = Cor
    end
end

table.sort(Temas.Chaves)

-- Ordem de prioridade: principais primeiro (se duas cores forem iguais, a de depois muda 1 tom)
do
    local Visto = {}

    for _, Chave in ipairs(Temas.Base) do
        if Temas.Padrao[Chave] then
            table.insert(Temas.Ordem, Chave)
            Visto[Chave] = true
        end
    end

    for _, Chave in ipairs(Temas.Chaves) do
        if not Visto[Chave] then
            table.insert(Temas.Ordem, Chave)
        end
    end
end

-- Descobre qual chave do tema uma cor representa
function Temas.Achar(Cor)
    for _, Chave in ipairs(Temas.Ordem) do
        if Themes[Chave] == Cor then
            return Chave
        end
    end

    for _, Chave in ipairs(Temas.Ordem) do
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

-- Cor final de uma propriedade: texto nunca usa a cor de destaque (Active) do tema
function Temas.Cor(Chave, Nome)
    if Chave == "Active" and (Nome == "TextColor3" or Nome == "PlaceholderColor3") and Temas.Primaria then
        return Temas.Primaria
    end

    return Themes[Chave]
end

-- Pinta o objeto com as cores atuais do tema
function Temas.Pintar(Objeto, Marcas)
    for Nome, Chave in pairs(Marcas) do
        local Cor = Temas.Cor(Chave, Nome)

        if Objeto[Nome] ~= Cor then
            Objeto[Nome] = Cor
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

-- Garante que duas chaves nunca tenham a mesma cor (senao o mapeamento confunde titulo com texto etc.)
function Temas.Unico(Paleta)
    local Usadas = {}

    for _, Chave in ipairs(Temas.Ordem) do
        local Cor = Paleta[Chave]

        if typeof(Cor) == "Color3" then
            local R = math.floor(Cor.R * 255 + 0.5)
            local G = math.floor(Cor.G * 255 + 0.5)
            local B = math.floor(Cor.B * 255 + 0.5)
            local Base = B
            local Passo = 0

            while Usadas[R * 65536 + G * 256 + B] and Passo < 12 do
                Passo = Passo + 1

                local Delta = (Passo % 2 == 1) and ((Passo + 1) / 2) or -(Passo / 2)
                B = math.clamp(Base + Delta, 0, 255)
            end

            Usadas[R * 65536 + G * 256 + B] = true

            if Passo > 0 then
                Paleta[Chave] = Color3.fromRGB(R, G, B)
            end
        end
    end

    return Paleta
end

-- Monta a paleta completa a partir do que o tema trouxe
function Temas.Completar(Cores)
    -- Tema Default: volta exatamente ao original
    if Cores == Temas.Padrao then
        local Copia = {}

        for Chave, Cor in pairs(Temas.Padrao) do
            Copia[Chave] = Cor
        end

        Temas.Primaria = Temas.Padrao.Active

        return Copia
    end

    Cores = type(Cores) == "table" and Cores or {}

    local function Trazida(Chave)
        local Valor = Cores[Chave]

        return typeof(Valor) == "Color3" and Valor or nil
    end

    local Paleta = {}

    -- Fundo, bordas, botoes e destaque: vem do tema
    for _, Chave in ipairs(Temas.Base) do
        Paleta[Chave] = Trazida(Chave) or Temas.Padrao[Chave]
    end

    -- Texto: cinza claro em fundo escuro, cinza escuro em fundo claro
    local Fundo = Paleta.Background
    local Luz = (0.299 * Fundo.R) + (0.587 * Fundo.G) + (0.114 * Fundo.B)
    local Principal = Luz > 0.55 and Color3.fromRGB(28, 28, 32) or Color3.fromRGB(240, 240, 240)
    local Alvo = Color3.new(Luz, Luz, Luz)

    Temas.Primaria = Principal

    for Chave, Razao in pairs(Temas.Razao) do
        Paleta[Chave] = Principal:Lerp(Alvo, Razao)
    end

    -- Qualquer outra cor nova da lib
    for _, Chave in ipairs(Temas.Chaves) do
        if not Paleta[Chave] then
            Paleta[Chave] = Trazida(Chave) or Temas.Padrao[Chave]
        end
    end

    return Temas.Unico(Paleta)
end

-- Troca todas as cores de uma vez (painel, tabs, titulos, elements)
function Temas.Trocar(Cores)
    -- Se ja estiver trocando, guarda so o ultimo pedido
    if Temas.Ocupado then
        Temas.Pendente = Cores
        return
    end

    Temas.Ocupado = true

    pcall(function()
        local Lista = {}
        local Antigas = {}

        for _, Chave in ipairs(Temas.Chaves) do
            Antigas[Chave] = Themes[Chave]
        end

        -- Marca tudo ANTES de mudar o tema (assim sabe qual cor era de qual chave)
        for _, Tela in ipairs(Temas.Telas()) do
            Lista[Tela] = Temas.Marcar(Tela)

            for _, Objeto in ipairs(Tela:GetDescendants()) do
                Lista[Objeto] = Temas.Marcar(Objeto)
            end
        end

        local Paleta = Temas.Completar(Cores)

        for _, Chave in ipairs(Temas.Chaves) do
            Themes[Chave] = Paleta[Chave]
        end

        -- Pinta em partes pra nao travar
        local Contador = 0

        for Objeto, Marcas in pairs(Lista) do
            if Objeto.Parent then
                Temas.Pintar(Objeto, Marcas)
            end

            Contador = Contador + 1

            if Contador % 500 == 0 then
                task.wait()
            end
        end

        -- Segunda passada: pega quem ficou com a cor velha (animacao que terminou depois)
        task.delay(0.4, function()
            for Objeto, Marcas in pairs(Lista) do
                if Objeto.Parent then
                    for Nome, Chave in pairs(Marcas) do
                        local Cor = Temas.Cor(Chave, Nome)

                        if Objeto[Nome] == Antigas[Chave] and Antigas[Chave] ~= Cor then
                            Objeto[Nome] = Cor
                        end
                    end
                end
            end
        end)
    end)

    Temas.Ocupado = false

    local Proxima = Temas.Pendente

    if Proxima then
        Temas.Pendente = nil
        Temas.Trocar(Proxima)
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
-- Pasta Ecohub com Ecohub.json (global) e Places/<PlaceId>.json (um por jogo)
local Arquivos = {
    Raiz = "Ecohub",
    Places = "Ecohub/Places",
    Global = "Ecohub/Ecohub.json",
    Ok = type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
}

-- Cria as pastas Ecohub e Ecohub/Places
function Arquivos.Garantir()
    for _, Caminho in ipairs({ Arquivos.Raiz, Arquivos.Places }) do
        if not isfolder(Caminho) then
            makefolder(Caminho)
        end
    end
end

-- Le um JSON do disco (nil se nao existir ou estiver quebrado)
function Arquivos.Ler(Caminho)
    if not Arquivos.Ok then
        return nil
    end

    local Existe, Achou = pcall(isfile, Caminho)

    if not Existe or not Achou then
        return nil
    end

    local Leu, Texto = pcall(readfile, Caminho)

    if not Leu then
        return nil
    end

    local Decodificou, Dados = pcall(HttpService.JSONDecode, HttpService, Texto)

    if Decodificou and type(Dados) == "table" then
        return Dados
    end

    return nil
end

-- Grava um texto no disco
function Arquivos.Escrever(Caminho, Texto)
    if not Arquivos.Ok then
        return false
    end

    return (pcall(function()
        Arquivos.Garantir()
        writefile(Caminho, Texto)
    end))
end

-- Ordena as chaves de uma tabela
local function Ordenar(Tabela)
    local Chaves = {}

    for Chave in pairs(Tabela) do
        table.insert(Chaves, Chave)
    end

    table.sort(Chaves)

    return Chaves
end

-- // Global
-- Ajustes do painel (tema, idioma, tecla...) em Ecohub/Ecohub.json
local Global = {
    Dados = {}
}

function Global.Carregar()
    Global.Dados = Arquivos.Ler(Arquivos.Global) or {}
end

-- Le um ajuste (se nao tiver ainda, pega do Save antigo)
function Global.Get(Chave, Antiga)
    local Valor = Global.Dados[Chave]

    if Valor == nil and Antiga then
        Valor = Save.Get(Antiga)
    end

    return Valor
end

-- Grava o arquivo com uma linha por ajuste
function Global.Gravar()
    local Linhas = {}

    for _, Chave in ipairs(Ordenar(Global.Dados)) do
        table.insert(Linhas, string.format(
            "  %s: %s",
            HttpService:JSONEncode(Chave),
            HttpService:JSONEncode(Global.Dados[Chave])
        ))
    end

    local Texto = #Linhas > 0 and ("{\n" .. table.concat(Linhas, ",\n") .. "\n}") or "{}"

    return Arquivos.Escrever(Arquivos.Global, Texto)
end

function Global.Set(Chave, Valor, Antiga)
    Global.Dados[Chave] = Valor

    -- Sem suporte a arquivos: continua usando o Save da lib
    if not Arquivos.Ok then
        Save.Set(Antiga or Chave, Valor)
        return
    end

    Global.Gravar()
end

-- // Salvar
-- Configuracao de cada jogo em Ecohub/Places/<PlaceId>.json
local Salvar = {
    Intervalo = 2,
    Ativo = false,
    Pronto = false,
    Rodando = false,
    Dados = {},
    Mapa = {},
    Ultimo = nil,
    Leitores = { "Get", "GetValue", "GetState", "GetColor", "GetSelected" },
    Escritores = { "Set", "SetValue", "SetState", "SetColor", "SetSelected" },
    Ignorar = { button = true, paragraph = true, label = true, hologram = true },
    -- KeyBind: o que importa e a tecla, nao o estado
    Especiais = { keybind = { Ler = "GetKey", Escrever = "SetKey" } }
}

function Salvar.Caminho()
    return Arquivos.Places .. "/" .. tostring(game.PlaceId) .. ".json"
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
function Salvar.Ler(Registro)
    local Controle = Registro.Controle
    local Especial = Salvar.Especiais[Registro.Tipo]
    local Nomes = Especial and { Especial.Ler } or Salvar.Leitores

    for _, Nome in ipairs(Nomes) do
        local Funcao = Controle[Nome]

        if type(Funcao) == "function" then
            local Sucesso, Valor = pcall(Funcao, Controle)

            if Sucesso and Valor ~= nil then
                -- Roda do mouse vira texto (o KeyBind entende "WheelUp")
                if type(Valor) == "table" and Valor.Kind == "Wheel" then
                    return Valor.Name
                end

                return Valor
            end
        end
    end

    return nil
end

-- Escreve um valor num elemento
function Salvar.Escrever(Registro, Valor)
    local Controle = Registro.Controle
    local Especial = Salvar.Especiais[Registro.Tipo]
    local Nomes = Especial and { Especial.Escrever } or Salvar.Escritores

    for _, Nome in ipairs(Nomes) do
        local Funcao = Controle[Nome]

        if type(Funcao) == "function" then
            if pcall(Funcao, Controle, Valor) then
                return true
            end
        end
    end

    return false
end

-- Elemento ainda existe na tela?
function Salvar.Vivo(Registro)
    return not (Registro.Elemento and Registro.Elemento.Destroyed)
end

-- Monta o texto do arquivo: uma linha por elemento, organizado por classe
function Salvar.Texto()
    if next(Salvar.Dados) == nil then
        return "{}"
    end

    local Blocos = {}

    for _, Classe in ipairs(Ordenar(Salvar.Dados)) do
        local Linhas = {}

        for _, Rota in ipairs(Ordenar(Salvar.Dados[Classe])) do
            table.insert(Linhas, string.format(
                "    %s: %s",
                HttpService:JSONEncode(Rota),
                HttpService:JSONEncode(Salvar.Dados[Classe][Rota])
            ))
        end

        table.insert(Blocos, string.format("  %s: {\n%s\n  }", HttpService:JSONEncode(Classe), table.concat(Linhas, ",\n")))
    end

    return "{\n" .. table.concat(Blocos, ",\n") .. "\n}"
end

-- Grava o arquivo do jogo atual
function Salvar.Gravar(Forcar)
    if not Arquivos.Ok then
        return false
    end

    -- Atualiza os valores guardados com o que esta na tela agora
    for _, Registro in pairs(Salvar.Mapa) do
        if Registro.Pronto and Salvar.Vivo(Registro) then
            local Valor = Salvar.Ler(Registro)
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

    if Arquivos.Escrever(Salvar.Caminho(), Texto) then
        Salvar.Ultimo = Texto
        return true
    end

    return false
end

-- Le o arquivo do jogo atual
function Salvar.Carregar()
    Salvar.Dados = {}
    Salvar.Ultimo = nil

    local Dados = Arquivos.Ler(Salvar.Caminho())

    if Dados then
        for Classe, Itens in pairs(Dados) do
            if type(Itens) == "table" then
                Salvar.Dados[Classe] = Itens
            end
        end
    end
end

-- Aplica um valor guardado num elemento
function Salvar.Aplicar(Registro)
    local Itens = Salvar.Dados[Registro.Classe]
    local Guardado = Itens and Itens[Registro.Rota]

    if Guardado == nil then
        return
    end

    local Valor = Salvar.Decodificar(Guardado)

    if Valor ~= nil then
        Salvar.Escrever(Registro, Valor)
    end
end

-- Aplica os valores guardados em todos os elementos ja criados
function Salvar.AplicarTodos()
    for _, Registro in pairs(Salvar.Mapa) do
        if Salvar.Vivo(Registro) then
            Salvar.Aplicar(Registro)
        end
    end
end

-- Registra um elemento no auto save (tambem pode ser chamado na mao)
function Salvar.Registrar(Controle, Classe, Rota, Elemento)
    local Registro = {
        Controle = Controle,
        Classe = Classe,
        Tipo = string.lower(Classe),
        Rota = Rota,
        Elemento = Elemento,
        Pronto = false
    }

    Salvar.Mapa[Registro.Tipo .. "|" .. Rota] = Registro

    task.defer(function()
        -- Elemento novo: aplica o valor salvo antes de comecar a gravar
        if Salvar.Ativo and Salvar.Pronto then
            Salvar.Aplicar(Registro)
        end

        Registro.Pronto = true
    end)

    return Registro
end

-- Chamado quando a lib termina de montar um elemento
function Salvar.Capturar(Classe, Escopo, Api)
    local Tipo = string.lower(Classe)

    if Salvar.Ignorar[Tipo] or type(Escopo) ~= "table" then
        return
    end

    -- A aba de Settings tem os ajustes dela em Ecohub.json
    if Escopo.Tab ~= nil and Escopo.Tab == Settings.Aba then
        return
    end

    local Especial = Salvar.Especiais[Tipo]
    local Leitores = Especial and { Especial.Ler } or Salvar.Leitores
    local Escritores = Especial and { Especial.Escrever } or Salvar.Escritores

    if not Salvar.Tem(Api, Leitores) or not Salvar.Tem(Api, Escritores) then
        return
    end

    local Elemento = Escopo.Element
    local Aba = type(Escopo.Tab) == "table" and Pegar(Escopo.Tab, "Name", "Title", "name", "title") or nil
    local Secao = type(Escopo.Section) == "table" and Pegar(Escopo.Section, "Name", "Title", "name", "title") or nil
    local Nome = type(Elemento) == "table" and Elemento.Name or Classe

    Salvar.Registrar(Api, Classe, tostring(Aba or "Tab") .. "/" .. tostring(Secao or "Section") .. "/" .. tostring(Nome), Elemento)
end

-- Embrulha o builder de um elemento pra capturar o que ele devolver
function Salvar.EmbrulharBuilder(Classe, Builder)
    return function(Escopo, Opcoes)
        local Api = Builder(Escopo, Opcoes)

        if type(Api) == "table" then
            pcall(Salvar.Capturar, Classe, Escopo, Api)
        end

        return Api
    end
end

-- Liga o auto save na lib de Elements da janela (Janela.Elements)
function Salvar.Interceptar(Janela)
    local Elementos = Janela.Elements

    if type(Elementos) ~= "table" or type(Elementos.Registry) ~= "table" or type(Elementos.Register) ~= "function" then
        Aviso("Auto Save could not hook the window")
        return
    end

    -- Elementos que ja foram registrados
    for _, Entrada in pairs(Elementos.Registry) do
        if type(Entrada) == "table" and type(Entrada.Builder) == "function" and not Entrada.AutoSave then
            Entrada.Builder = Salvar.EmbrulharBuilder(Entrada.Name, Entrada.Builder)
            Entrada.AutoSave = true
        end
    end

    -- Elementos que ainda vao ser registrados
    local Original = Elementos.Register

    Elementos.Register = function(...)
        local Argumentos = table.pack(...)

        for Indice = 2, Argumentos.n do
            if type(Argumentos[Indice]) == "function" and type(Argumentos[Indice - 1]) == "string" then
                Argumentos[Indice] = Salvar.EmbrulharBuilder(Argumentos[Indice - 1], Argumentos[Indice])
                break
            end
        end

        return Original(table.unpack(Argumentos, 1, Argumentos.n))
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

-- Liga tudo na montagem do painel
function Salvar.Iniciar(Janela, Estado)
    Salvar.Mapa = {}
    Salvar.Ativo = Estado == true

    Salvar.Carregar()
    Salvar.Interceptar(Janela)
    Salvar.Pronto = true

    if Salvar.Ativo then
        Salvar.Loop()
    end
end

-- // Ajustes
-- Chave = nome em Ecohub.json, Antiga = nome no Save antigo (migracao)
local Ajustes = {
    Tema = {
        Chave = "Theme",
        Antiga = "SettingsTheme",
        Padrao = "Default",
        Aplicar = Temas.Aplicar
    },
    Idioma = {
        Chave = "Language",
        Antiga = "SettingsLanguage",
        Padrao = "auto",
        Aplicar = function(Codigo)
            Settings.Janela:SetLanguage(Codigo)
        end
    },
    Traducao = {
        Chave = "TranslateGame",
        Antiga = "SettingsTranslateGame",
        Padrao = false,
        Aplicar = function(Estado)
            Settings.Janela:TranslateGame(Estado)
        end
    },
    Tecla = {
        Chave = "MinimizeKey",
        Antiga = "SettingsMinimizeKey",
        Padrao = "RightShift",
        Aplicar = Tecla.Aplicar
    },
    AutoSave = {
        Chave = "AutoSave",
        Antiga = "SettingsAutoSave",
        Padrao = true,
        Aplicar = Salvar.Ativar
    }
}

-- Carrega os ajustes salvos
function Settings.Restaurar()
    for Nome, Ajuste in pairs(Ajustes) do
        local Salvo = Global.Get(Ajuste.Chave, Ajuste.Antiga)

        if Salvo ~= nil then
            Settings.Atual[Nome] = Salvo
            Ajuste.Aplicar(Salvo)
        else
            Settings.Atual[Nome] = Ajuste.Padrao
        end
    end

    if Global.Get(Ajustes.Tecla.Chave, Ajustes.Tecla.Antiga) == nil then
        Settings.Atual.Tecla = Settings.Janela:GetMinimizeKey().Name
    end
end

-- Muda um ajuste, salva e aplica
function Settings.Mudar(Nome, Valor)
    if Valor == nil or Settings.Atual[Nome] == Valor then
        return
    end

    local Ajuste = Ajustes[Nome]

    Settings.Atual[Nome] = Valor
    Global.Set(Ajuste.Chave, Valor, Ajuste.Antiga)
    Ajuste.Aplicar(Valor)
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

-- Grava agora
function Settings.SalvarAgora()
    if not Arquivos.Ok then
        Aviso("Files not supported")
        return
    end

    if Salvar.Gravar(true) then
        Aviso("Saved")
    end
end

-- Le o arquivo do jogo e aplica no painel
function Settings.CarregarAgora()
    if not Arquivos.Ok then
        Aviso("Files not supported")
        return
    end

    local Existe, Achou = pcall(isfile, Salvar.Caminho())

    if not Existe or not Achou then
        Aviso("Nothing saved yet")
        return
    end

    Salvar.Carregar()
    Salvar.AplicarTodos()
    Aviso("Loaded")
end

-- Apaga o arquivo salvo deste jogo
function Settings.ApagarSalvo()
    if not Arquivos.Ok or type(delfile) ~= "function" then
        Aviso("Files not supported")
        return
    end

    local Existe, Achou = pcall(isfile, Salvar.Caminho())

    if not Existe or not Achou then
        Aviso("Nothing saved yet")
        return
    end

    pcall(delfile, Salvar.Caminho())

    Salvar.Dados = {}
    Salvar.Ultimo = nil
    Aviso("Deleted")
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

-- Section Auto Save: Ecohub/Places/<PlaceId>.json
function Settings.CriarSalvar(Aba)
    local Secao = Aba:CreateSection("Auto Save")

    Settings.Controles.AutoSave = Secao:CreateToggle({
        title = "Auto Save",
        description = "Saves every element of this game",
        default = Settings.Atual.AutoSave,
        callback = function(Estado)
            Settings.Mudar("AutoSave", Estado)
        end
    })

    Secao:CreateButton({
        title = "Save now",
        description = "Saves this game right now",
        callback = Settings.SalvarAgora
    })

    Secao:CreateButton({
        title = "Load saved",
        description = "Applies the saved values to the panel",
        callback = Settings.CarregarAgora
    })

    Secao:CreateButton({
        title = "Delete saved",
        description = "Deletes the saved file of this game",
        callback = Settings.ApagarSalvo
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
    Settings.Aba = Aba
    Settings.Atual = {}
    Settings.Controles = {}

    Global.Carregar()
    Settings.Traduzir()
    Temas.Observar()
    Settings.Restaurar()

    -- O auto save precisa ligar antes das outras tabs serem criadas
    Salvar.Iniciar(Janela, Settings.Atual.AutoSave)

    Settings.CriarServidor(Aba)
    Settings.CriarTemas(Aba)
    Settings.CriarIdioma(Aba)
    Settings.CriarSalvar(Aba)
    Settings.CriarPainel(Aba)
end

return Settings