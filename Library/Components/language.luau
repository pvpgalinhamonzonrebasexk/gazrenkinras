-- // Services
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

-- // Context
local Context = ...

local Util = Context.Util
local Http = Context.Http
local Save = Context.Save

-- // Locale
local Locale = {
    Lang = nil,
    Detected = nil,
    Version = 0,
    States = {},
    Custom = {},
    Keep = { ["ecohub"] = true, ["eco hub"] = true },
    Builtin = {
        pt = {
            ["panel"] = "Painel",
            ["close ecohub?"] = "Deseja fechar o Ecohub?",
            ["the panel will be removed from the screen. to open it again, run the script again."] = "O painel será removido da tela. Para abri-lo de novo, execute o script outra vez.",
            ["cancel"] = "Cancelar",
            ["confirm"] = "Confirmar",
            ["settings"] = "Configurações"
        }
    },
    Records = setmetatable({}, { __mode = "k" }),
    Roots = setmetatable({}, { __mode = "k" }),
    Listeners = {},
    NextListener = 0,
    Properties = { TextLabel = "Text", TextButton = "Text", TextBox = "PlaceholderText" },
    Wide = "[\195-\197\208-\219\224\227-\237]",
    Fold = Util.Fold
}

function Locale.GetId()
    local Player = Players.LocalPlayer
    local Readers = {
        function()
            return Player and Player.LocaleId
        end,
        function()
            return LocalizationService.RobloxLocaleId
        end,
        function()
            return LocalizationService.SystemLocaleId
        end
    }

    for _, Read in ipairs(Readers) do
        local Success, Id = pcall(Read)

        if Success and type(Id) == "string" and Id ~= "" then
            return string.lower(Id)
        end
    end

    return nil
end

function Locale.Detect()
    local Id = Locale.GetId()

    if Id then
        Locale.Detected = string.match(Id, "^([^%-_]+)") or "en"
    end

    return Locale.Detected
end

function Locale.GetLang()
    return Locale.Lang or Locale.Detected or Locale.Detect() or "en"
end

function Locale.Watch(Maid)
    local function Update()
        local Before = Locale.Detected
        Locale.Detected = nil
        Locale.Detect()

        if Locale.Detected ~= Before and not Locale.Lang then
            Locale.Refresh()
        end
    end

    local Player = Players.LocalPlayer

    if Player then
        Maid:Connect(Player:GetPropertyChangedSignal("LocaleId"), Update)
    end

    for _, Name in ipairs({ "RobloxLocaleId", "SystemLocaleId" }) do
        local Success, Signal = pcall(function()
            return LocalizationService:GetPropertyChangedSignal(Name)
        end)

        if Success and Signal then
            Maid:Connect(Signal, Update)
        end
    end

    task.spawn(function()
        local Tries = 0

        while not Locale.GetId() and Tries < 20 do
            Tries = Tries + 1
            task.wait(0.5)
        end

        Update()
    end)
end

function Locale.SetLang(Lang)
    local Code = nil

    if type(Lang) == "string" then
        Code = string.match(string.lower(Lang), "^([^%-_]+)")
    end

    if Code == "auto" then
        Code = nil
    end

    Locale.Lang = Code
    Locale.Refresh()
end

function Locale.Is(Lang)
    return Locale.GetLang() == string.lower(tostring(Lang))
end

function Locale.Upper(Text)
    Text = string.upper(Text)

    if not string.find(Text, "\195", 1, true) then
        return Text
    end

    return (string.gsub(Text, "\195([\160-\190])", function(Byte)
        local Code = string.byte(Byte)

        if Code == 183 then
            return nil
        end

        return "\195" .. string.char(Code - 32)
    end))
end

function Locale.Adapt(Source, Translated)
    if not string.find(Source, "%l") then
        if string.find(Source, "%u") then
            return Locale.Upper(Translated)
        end

        return Translated
    end

    if string.find(Source, "^%l") then
        return (string.gsub(Translated, "^%u", string.lower))
    end

    return Translated
end

function Locale.State(Lang)
    local State = Locale.States[Lang]

    if State ~= nil then
        return State or nil
    end

    local Index = {}
    local Count = 0
    local Longest = 1

    local function Put(Key, Value)
        Key = string.lower(Key)

        if Index[Key] == nil then
            Count = Count + 1
        end

        Index[Key] = Value

        local Words = select(2, string.gsub(Key, "%S+", ""))

        if Words > Longest then
            Longest = math.min(Words, 6)
        end
    end

    for Key, Value in pairs(Locale.Custom[Lang] or {}) do
        Put(Key, Value)
    end

    if Count == 0 then
        Locale.States[Lang] = false
        return nil
    end

    State = { Index = Index, Max = Longest, Cache = {}, Miss = {}, MissCount = 0 }
    Locale.States[Lang] = State

    return State
end

function Locale.IsActive()
    return Locale.Lang ~= nil or Locale.GetLang() ~= "en"
end

function Locale.Resolve(State, Text, Lang)
    local Direct = State.Index[string.lower(Text)]

    if Direct then
        return Locale.Adapt(Text, Direct)
    end

    if string.find(Text, "<", 1, true) and string.find(Text, ">", 1, true) then
        local Parts = {}
        local Cursor = 1
        local Tagged = false

        for First, After in string.gmatch(Text, "()%b<>()") do
            Tagged = true

            if First > Cursor then
                Parts[#Parts + 1] = Locale.Translate(string.sub(Text, Cursor, First - 1))
            end

            Parts[#Parts + 1] = string.sub(Text, First, After - 1)
            Cursor = After
        end

        if Tagged then
            if Cursor <= #Text then
                Parts[#Parts + 1] = Locale.Translate(string.sub(Text, Cursor))
            end

            return table.concat(Parts)
        end
    end

    local Words = {}

    for First, _, After in string.gmatch(Text, "()(%a[%w']*)()") do
        Words[#Words + 1] = { First, After - 1 }

        if #Words > 6 then
            return Text
        end
    end

    local Total = #Words

    if Total == 0 then
        return Text
    end

    local Joinable = {}

    for Position = 1, Total - 1 do
        Joinable[Position] = string.sub(Text, Words[Position][2] + 1, Words[Position + 1][1] - 1) == " "
    end

    local Parts = {}
    local Cursor = 1
    local Changed = false
    local Position = 1

    while Position <= Total do
        local Reach = 1

        while Reach < State.Max and Position + Reach <= Total and Joinable[Position + Reach - 1] do
            Reach = Reach + 1
        end

        local Matched = false

        for Span = Reach, 1, -1 do
            local First = Words[Position][1]
            local Last = Words[Position + Span - 1][2]
            local Piece = string.sub(Text, First, Last)
            local Hit = State.Index[string.lower(Piece)]

            if Hit then
                Parts[#Parts + 1] = string.sub(Text, Cursor, First - 1)
                Parts[#Parts + 1] = Locale.Adapt(Piece, Hit)
                Cursor = Last + 1
                Position = Position + Span
                Changed = true
                Matched = true
                break
            end
        end

        if not Matched then
            Position = Position + 1
        end
    end

    if not Changed then
        return Text
    end

    Parts[#Parts + 1] = string.sub(Text, Cursor)

    return table.concat(Parts)
end

function Locale.TranslateTagged(Text)
    local Parts = {}
    local Cursor = 1
    local Tagged = false

    for First, After in string.gmatch(Text, "()%b<>()") do
        Tagged = true

        if First > Cursor then
            Parts[#Parts + 1] = Locale.Translate(string.sub(Text, Cursor, First - 1))
        end

        Parts[#Parts + 1] = string.sub(Text, First, After - 1)
        Cursor = After
    end

    if not Tagged then
        return nil
    end

    if Cursor <= #Text then
        Parts[#Parts + 1] = Locale.Translate(string.sub(Text, Cursor))
    end

    return table.concat(Parts)
end

function Locale.Translate(Text)
    if type(Text) ~= "string" or Text == "" then
        return Text
    end

    local Lang = Locale.GetLang()

    if not Locale.IsActive() or (not string.find(Text, "%a") and not string.find(Text, Locale.Wide)) then
        return Text
    end

    if Locale.Keep[string.lower(Text)] then
        return Text
    end

    local State = Locale.State(Lang)

    if State then
        local Cached = State.Cache[Text]

        if Cached then
            return Cached
        end

        local Direct = State.Index[string.lower(Text)]

        if Direct then
            local Result = Locale.Adapt(Text, Direct)
            State.Cache[Text] = Result
            return Result
        end
    end

    local Fixed = Locale.Builtin[Lang] and Locale.Builtin[Lang][string.lower(Text)]

    if Fixed then
        return Locale.Adapt(Text, Fixed)
    end

    if string.find(Text, "<", 1, true) and string.find(Text, ">", 1, true) then
        local Tagged = Locale.TranslateTagged(Text)

        if Tagged then
            return Tagged
        end
    end

    local Roblox = Locale.Roblox

    if Roblox then
        local Result = Roblox.Get(Text, Lang)

        if Result then
            return Result
        end
    end

    local Machine = Locale.Machine

    if Machine then
        local Result = Machine.Get(Text, Lang)

        if Result then
            return Result
        end
    end

    if State then
        return Locale.Resolve(State, Text, Lang)
    end

    return Text
end

function Locale.Add(Lang, Map, Silent)
    if type(Lang) ~= "string" or type(Map) ~= "table" then
        return false
    end

    Lang = string.lower(Lang)
    Lang = string.match(Lang, "^([^%-_]+)") or Lang

    local Custom = Locale.Custom[Lang]

    if not Custom then
        Custom = {}
        Locale.Custom[Lang] = Custom
    end

    for Key, Value in pairs(Map) do
        if type(Key) == "string" and type(Value) == "string" then
            Custom[Key] = Value
        elseif type(Value) == "table" and type(Value[1]) == "string" and type(Value[2]) == "string" then
            Custom[Value[1]] = Value[2]
        end
    end

    Locale.States[Lang] = nil

    if not Silent then
        Locale.Refresh()
    end

    return true
end

function Locale.AddMany(Languages)
    if type(Languages) ~= "table" then
        return false
    end

    for Lang, Map in pairs(Languages) do
        Locale.Add(Lang, Map, true)
    end

    Locale.Refresh()

    return true
end

function Locale.Paint(Instance, Property, Record)
    local Translated = Locale.Translate(Record.Source)

    if Record.Transform then
        Translated = Record.Transform(Translated)
    end

    Record.Applied = Translated

    if Instance[Property] ~= Translated then
        Instance[Property] = Translated
    end
end

function Locale.Bind(Instance, Property, Transform)
    local Records = Locale.Records[Instance]

    if not Records then
        Records = {}
        Locale.Records[Instance] = Records
    end

    local Existing = Records[Property]

    if Existing then
        if Transform and not Existing.Transform then
            Existing.Transform = Transform
            Locale.Paint(Instance, Property, Existing)
        end

        return
    end

    local Record = { Source = Instance[Property], Applied = nil, Transform = Transform }
    Records[Property] = Record
    Locale.Paint(Instance, Property, Record)

    Instance:GetPropertyChangedSignal(Property):Connect(function()
        local Text = Instance[Property]

        if Text == Record.Applied then
            return
        end

        Record.Source = Text
        Locale.Paint(Instance, Property, Record)
    end)
end

function Locale.BindInstance(Instance)
    local Property = Locale.Properties[Instance.ClassName]

    if not Property then
        return
    end

    if Instance.ClassName ~= "TextLabel" and Instance[Property] == "" then
        return
    end

    Locale.Bind(Instance, Property)
end

function Locale.Scan(Root, Entry)
    if Entry.Done then
        return
    end

    if not Root.Parent then
        Locale.Roots[Root] = nil
        return
    end

    Entry.Done = true
    Locale.BindInstance(Root)

    for _, Descendant in ipairs(Root:GetDescendants()) do
        Locale.BindInstance(Descendant)
    end

    Root.DescendantAdded:Connect(Locale.BindInstance)
end

function Locale.Attach(Root)
    if Locale.Roots[Root] then
        return
    end

    local Entry = { Done = false }
    Locale.Roots[Root] = Entry

    if Locale.IsActive() then
        Locale.Scan(Root, Entry)
    end
end

function Locale.OnChange(Callback)
    Locale.NextListener = Locale.NextListener + 1

    local Id = Locale.NextListener
    Locale.Listeners[Id] = Callback

    return function()
        Locale.Listeners[Id] = nil
    end
end

function Locale.Refresh()
    Locale.Version = Locale.Version + 1

    for Instance, Records in pairs(Locale.Records) do
        for Property, Record in pairs(Records) do
            Locale.Paint(Instance, Property, Record)
        end
    end

    if Locale.IsActive() then
        for Root, Entry in pairs(Locale.Roots) do
            if not Entry.Done then
                Locale.Scan(Root, Entry)
            end
        end
    end

    for _, Listener in pairs(Locale.Listeners) do
        task.spawn(pcall, Listener)
    end
end

-- // Roblox
local Roblox = { Translator = nil, Lang = nil, Loading = false, Cache = {}, Count = 0, Limit = 2000 }

Locale.Roblox = Roblox

function Roblox.Load()
    if Roblox.Translator or Roblox.Loading then
        return
    end

    Roblox.Loading = true

    task.spawn(function()
        local Success, Translator = pcall(function()
            return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
        end)

        Roblox.Loading = false

        if not Success or not Translator then
            return
        end

        local Readable, Id = pcall(function()
            return Translator.LocaleId
        end)

        if not Readable or type(Id) ~= "string" then
            return
        end

        Roblox.Lang = string.match(string.lower(Id), "^([^%-_]+)")
        Roblox.Translator = Translator
        Roblox.Cache = {}
        Roblox.Count = 0
        Locale.Refresh()
    end)
end

function Roblox.Get(Text, Lang)
    local Translator = Roblox.Translator

    if not Translator or Roblox.Lang ~= Lang then
        return nil
    end

    local Cached = Roblox.Cache[Text]

    if Cached ~= nil then
        return Cached or nil
    end

    if Roblox.Count > Roblox.Limit then
        Roblox.Cache = {}
        Roblox.Count = 0
    end

    Roblox.Count = Roblox.Count + 1

    local Success, Result = pcall(Translator.Translate, Translator, Context.GetPlayerGui(), Text)

    if Success and type(Result) == "string" and Result ~= "" and Result ~= Text then
        Roblox.Cache[Text] = Result
        return Result
    end

    Roblox.Cache[Text] = false

    return nil
end

-- // Machine
local Machine = {
    Cache = {},
    Queue = {},
    Queued = {},
    Failed = {},
    Active = 0,
    Limit = 6,
    Retries = 4,
    Cooldown = 20,
    BatchSize = 30,
    BatchChars = 1000,
    SingleChars = 200,
    Waiting = false,
    Recovering = false,
    Codes = { zh = "zh-CN", he = "iw", fil = "tl" },
    Hosts = { "translate.googleapis.com", "translate.google.com" }
}

Locale.Machine = Machine

function Machine.Trim(Text)
    return (string.gsub(string.gsub(Text, "^%s+", ""), "%s+$", ""))
end

function Machine.Template(Text)
    local Tokens = {}

    local function Hold(Token)
        Tokens[#Tokens + 1] = Token
        return "{" .. #Tokens .. "}"
    end

    local Template = string.gsub(Text, "[%w_]+", function(Word)
        if string.find(Word, "_", 1, true) then
            return Hold(Word)
        end

        return (string.gsub(Word, "%d+", Hold))
    end)

    return Template, Tokens
end

function Machine.Restore(Text, Numbers)
    return (string.gsub(Text, "{%s*(%d+)%s*}", function(Index)
        return Numbers[tonumber(Index)]
    end))
end

function Machine.Valid(Text, Slots)
    local Found = 0

    for Index in string.gmatch(Text, "{%s*(%d+)%s*}") do
        local Number = tonumber(Index)

        if not Number or Number < 1 or Number > Slots then
            return false
        end

        Found = Found + 1
    end

    return Found == Slots
end

function Machine.Chunks(Text)
    if #Text <= 300 then
        return { Text }
    end

    local Chunks = {}
    local Current = ""

    for Sentence in string.gmatch(Text, "[^%.!?\n]*[%.!?\n]*%s*") do
        if Sentence ~= "" then
            if #Current + #Sentence > 300 and Current ~= "" then
                Chunks[#Chunks + 1] = Current
                Current = ""
            end

            Current = Current .. Sentence
        end
    end

    if Current ~= "" then
        Chunks[#Chunks + 1] = Current
    end

    return Chunks
end

function Machine.Request(Text, Code)
    local Failure = "request failed"
    local Query = HttpService:UrlEncode(Text)

    for _, Host in ipairs(Machine.Hosts) do
        local Url = "https://" .. Host .. "/translate_a/single?client=gtx&sl=auto&tl=" .. Code .. "&dt=t&q=" .. Query
        local Success, Body = pcall(Http.Get, Url)

        if Success then
            local Parsed, Data = pcall(HttpService.JSONDecode, HttpService, Body)

            if Parsed and type(Data) == "table" and type(Data[1]) == "table" then
                local Pieces = {}

                for _, Segment in ipairs(Data[1]) do
                    if type(Segment) == "table" and type(Segment[1]) == "string" then
                        Pieces[#Pieces + 1] = Segment[1]
                    end
                end

                local Joined = table.concat(Pieces)

                if Joined ~= "" then
                    return Joined
                end

                Failure = "empty translation"
            else
                Failure = "invalid response"
            end
        else
            Failure = tostring(Body)
        end
    end

    error(Failure, 0)
end

function Machine.FetchOne(Text, Lang)
    local Code = Machine.Codes[Lang] or Lang
    local Result = ""

    for _, Chunk in ipairs(Machine.Chunks(Text)) do
        local Piece = Machine.Request(Chunk, Code)

        if Result ~= "" and not string.find(Result, "%s$") and not string.find(Piece, "^%s") then
            Result = Result .. " "
        end

        Result = Result .. Piece
    end

    Result = Machine.Trim(Result)

    if Result == "" then
        error("empty translation", 0)
    end

    return Result
end

function Machine.FetchBatch(Jobs, Lang)
    local Code = Machine.Codes[Lang] or Lang
    local Lines = {}

    for Index, Job in ipairs(Jobs) do
        Lines[Index] = Job.Text
    end

    local Joined = Machine.Trim(Machine.Request(table.concat(Lines, "\n"), Code))
    local Results = {}

    for Line in string.gmatch(Joined .. "\n", "([^\n]*)\n") do
        Results[#Results + 1] = Machine.Trim(Line)
    end

    if #Results ~= #Jobs then
        return nil
    end

    for _, Line in ipairs(Results) do
        if Line == "" then
            return nil
        end
    end

    return Results
end

function Machine.Schedule()
    if Machine.Waiting then
        return
    end

    Machine.Waiting = true

    task.delay(0.1, function()
        Machine.Waiting = false
        Locale.Refresh()
    end)
end

function Machine.Recover()
    if Machine.Recovering then
        return
    end

    Machine.Recovering = true

    task.delay(Machine.Cooldown + 1, function()
        Machine.Recovering = false

        if Locale.IsActive() then
            Locale.Refresh()
        end
    end)
end

function Machine.Bucket(Lang)
    local Bucket = Machine.Cache[Lang]

    if Bucket then
        return Bucket
    end

    Bucket = {}

    if Save then
        local Stored = Save.Get("Translations_" .. Lang)

        if type(Stored) == "table" then
            for Key, Value in pairs(Stored) do
                Bucket[Key] = Value
            end
        end
    end

    Machine.Cache[Lang] = Bucket

    return Bucket
end

function Machine.Store(Lang, Key, Result)
    local Bucket = Machine.Bucket(Lang)
    Bucket[Key] = Result

    if Save then
        Save.Set("Translations_" .. Lang, Bucket)
    end

    Machine.Schedule()
end

function Machine.Fail(Job)
    if not Machine.Queued[Job.Key] then
        return
    end

    Job.Attempts = (Job.Attempts or 0) + 1

    if Job.Attempts < Machine.Retries then
        task.delay(Job.Attempts * 1.5, function()
            Machine.Queue[#Machine.Queue + 1] = Job
            Machine.Start()
        end)

        return
    end

    Machine.Queued[Job.Key] = nil
    Machine.Failed[Job.Key] = os.clock()
    Machine.Recover()
end

function Machine.Batchable(Job)
    return #Job.Text <= Machine.SingleChars and not string.find(Job.Text, "\n", 1, true)
end

function Machine.Take()
    local First = table.remove(Machine.Queue, 1)

    if not First then
        return nil
    end

    local Jobs = { First }

    if not Machine.Batchable(First) then
        return Jobs, First.Lang
    end

    local Chars = #First.Text + 1
    local Index = 1

    while Index <= #Machine.Queue and #Jobs < Machine.BatchSize do
        local Job = Machine.Queue[Index]

        if Job.Lang == First.Lang and Machine.Batchable(Job) and Chars + #Job.Text + 1 <= Machine.BatchChars then
            table.remove(Machine.Queue, Index)
            Jobs[#Jobs + 1] = Job
            Chars = Chars + #Job.Text + 1
        else
            Index = Index + 1
        end
    end

    return Jobs, First.Lang
end

function Machine.Solve(Job, Lang, Preset)
    if Preset then
        if Machine.Valid(Preset, Job.Slots) then
            return Job.Text, Preset
        end
    else
        local Success, Value = pcall(Machine.FetchOne, Job.Text, Lang)

        if Success and Machine.Valid(Value, Job.Slots) then
            return Job.Text, Value
        end

        if not Success then
            return nil
        end
    end

    if Job.Raw then
        local Success, Value = pcall(Machine.FetchOne, Job.Raw, Lang)

        if Success then
            return Job.Raw, Value
        end
    end

    return nil
end

function Machine.Finish(Job, Lang, Preset)
    local Key, Value = Machine.Solve(Job, Lang, Preset)

    if Key then
        Machine.Queued[Job.Key] = nil
        Machine.Store(Lang, Key, Value)
    else
        Machine.Fail(Job)
    end
end

function Machine.Process(Jobs, Lang)
    local Results = nil

    if #Jobs > 1 then
        local Success, Value = pcall(Machine.FetchBatch, Jobs, Lang)

        if not Success then
            for _, Job in ipairs(Jobs) do
                Machine.Fail(Job)
            end

            return
        end

        Results = Value
    end

    for Index, Job in ipairs(Jobs) do
        task.spawn(Machine.Finish, Job, Lang, Results and Results[Index] or nil)
    end
end

function Machine.Start()
    if Machine.Active >= Machine.Limit then
        return
    end

    Machine.Active = Machine.Active + 1

    task.spawn(function()
        task.wait(0.05)

        while true do
            local Jobs, Lang = Machine.Take()

            if not Jobs then
                break
            end

            local Success = pcall(Machine.Process, Jobs, Lang)

            if not Success then
                for _, Job in ipairs(Jobs) do
                    Machine.Fail(Job)
                end
            end
        end

        Machine.Active = Machine.Active - 1
    end)
end

function Machine.Enqueue(Template, Lang, Slots, Raw)
    local Key = Lang .. "|" .. Template

    if Machine.Queued[Key] then
        return
    end

    local Failed = Machine.Failed[Key]

    if Failed and os.clock() - Failed < Machine.Cooldown then
        return
    end

    Machine.Failed[Key] = nil
    Machine.Queued[Key] = true
    Machine.Queue[#Machine.Queue + 1] = {
        Text = Template,
        Lang = Lang,
        Key = Key,
        Slots = Slots,
        Raw = Slots > 0 and Raw or nil,
        Attempts = 0
    }

    Machine.Start()
end

function Machine.Get(Text, Lang)
    local Lead, Core, Tail = string.match(Text, "^(%s*)(.-)(%s*)$")

    if Core == "" then
        return nil
    end

    local Template, Numbers = Machine.Template(Core)

    if not string.find(Template, "%a%a") and not string.find(Template, Locale.Wide) then
        return nil
    end

    local Bucket = Machine.Bucket(Lang)
    local Hit = Bucket[Template]

    if type(Hit) == "string" and Machine.Valid(Hit, #Numbers) then
        return Lead .. Machine.Restore(Hit, Numbers) .. Tail
    end

    local Exact = Bucket[Core]

    if type(Exact) == "string" then
        return Lead .. Exact .. Tail
    end

    Machine.Enqueue(Template, Lang, #Numbers, Core)

    return nil
end

return Locale