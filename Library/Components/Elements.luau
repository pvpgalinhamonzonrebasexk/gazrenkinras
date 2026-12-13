-- // Services
local HttpService = game:GetService("HttpService")

-- // Context
local Context = ...

local Util = Context.Util
local Http = Context.Http
local Github = Context.Github
local Themes = Context.Themes
local Report = Context.Report
local Locale = Context.Locale
local env = Context.Env
local IsTouch = Context.IsTouch

-- // Registry
local Registry = {
    Config = {
        LoadTimeout = 45,
        LoadRounds = 3,
        RetryDelay = 2,
        BuildRetries = 5,
        BuildLateRetries = 6,
        BuildLateDelay = 10,
        LoadAttempts = 3,
        WatchRetries = 4,
        WatchDelay = 15,
        MaxParallel = 4
    },
    Aliases = { toggle = "checkbox", colorpick = "colorpicker" }
}

Registry.__index = Registry

local Config = Registry.Config

function Registry.ResolveKey(Name)
    local Key = string.lower(tostring(Name))
    return Registry.Aliases[Key] or Key
end

local function Bind(Self, Impl)
    return function(First, ...)
        if rawequal(First, Self) then
            return Impl(Self, ...)
        end

        return Impl(Self, First, ...)
    end
end

function Registry.new()
    local self = setmetatable({}, Registry)

    self.Registry = {}
    self.Pending = {}
    self.Files = {}
    self.Attempts = {}
    self.Active = 0
    self.Fetching = 0
    self.Watching = false
    self.Panel = nil
    self.Destroyed = false
    self.OnChanged = nil

    self.Register = Bind(self, Registry._Register)
    self.Get = Bind(self, Registry._Get)
    self.List = Bind(self, Registry._List)
    self.Load = Bind(self, Registry._Load)

    return self
end

function Registry:_Changed()
    if self.OnChanged and not self.Destroyed then
        self.OnChanged()
    end
end

function Registry:_Register(Name, Builder, Meta)
    if self.Destroyed or type(Name) ~= "string" or type(Builder) ~= "function" then
        return
    end

    local Key = Registry.ResolveKey(Name)
    local Frameless = Key == "button"

    if type(Meta) == "table" and Meta.Frameless ~= nil then
        Frameless = Meta.Frameless and true or false
    end

    local Entry = { Name = Name, Builder = Builder, Frameless = Frameless }
    self.Registry[Key] = Entry

    local Queue = self.Pending[Key]

    if Queue then
        self.Pending[Key] = nil

        for _, Job in ipairs(Queue) do
            local Element = Job.Element

            task.spawn(function()
                local Success, Failure = pcall(Element.Build, Element, Entry, Job.Options)

                if not Success then
                    Report("Element failed", tostring(Element.Type) .. ": " .. tostring(Failure))
                end
            end)
        end
    end

    self:_Changed()
end

function Registry:_Get(Name)
    return self.Registry[Registry.ResolveKey(Name)]
end

function Registry:_List()
    local Names = {}

    for _, Entry in pairs(self.Registry) do
        table.insert(Names, Entry.Name)
    end

    table.sort(Names)
    return Names
end

function Registry:_Candidates(Name)
    local Key = Registry.ResolveKey(Name)
    local Names = {}

    local function Add(Value)
        local File = string.upper(string.sub(Value, 1, 1)) .. string.sub(Value, 2)

        if not table.find(Names, File) then
            table.insert(Names, File)
        end
    end

    Add(tostring(Name))

    for Alias, Target in pairs(Registry.Aliases) do
        if Target == Key then
            Add(Alias)
        end
    end

    return Names
end

function Registry:_Demand(Name)
    self.Fetching = self.Fetching + 1

    task.spawn(function()
        pcall(self._LoadRound, self, self:_Candidates(Name), true)
        self.Fetching = self.Fetching - 1
    end)
end

function Registry:Enqueue(Key, Element, Options)
    local Queue = self.Pending[Key]

    if not Queue then
        Queue = {}
        self.Pending[Key] = Queue
        table.insert(Queue, { Element = Element, Options = Options })
        self:_Demand(Element.Type)
    else
        table.insert(Queue, { Element = Element, Options = Options })
    end

    if self.Active == 0 then
        self:_Watch()
    end
end

function Registry:_RunChunk(Source)
    env.Elements = self
    env.Panel = self.Panel

    local Chunk, CompileError = loadstring(Util.Prepare(Source, "local Elements, Panel = ...; "))

    if not Chunk then
        error(CompileError, 0)
    end

    return Chunk(self, self.Panel)
end

function Registry:_LoadFile(File, Optional)
    local Names = { File }

    if not string.match(File, "%.luau?$") then
        Names = { File .. ".lua", File .. ".luau" }
    end

    local Stamp = "?t=" .. tostring(os.time())
    local Urls = {}

    for _, Candidate in ipairs(Names) do
        table.insert(Urls, Github.ElementsRaw .. Candidate .. Stamp)
    end

    for _, Candidate in ipairs(Names) do
        table.insert(Urls, Github.ElementsCdn .. Candidate)
    end

    local Source, Failure, Missing = Http.Try(Urls, 2)

    if not Source then
        if not Optional then
            Report("Element load failed", File .. ": " .. tostring(Failure))
        end

        return false, Missing, false
    end

    local Ran, Result = pcall(self._RunChunk, self, Source)

    if not Ran then
        Report("Element load failed", File .. ": " .. tostring(Result))
        return false, false, true
    end

    return true, false, false
end

function Registry:_LoadRound(Files, Optional)
    local Queue = {}

    for _, File in ipairs(Files) do
        local Id = string.lower((string.gsub(File, "%.luau?$", "")))

        if not self.Files[Id] then
            self.Files[Id] = true
            table.insert(Queue, { File = File, Id = Id })
        end
    end

    local Cursor = 0
    local Running = 0
    local Loaded = 0
    local Retryable = 0
    local Progress = os.clock()
    local Finished = {}

    local function Worker()
        while not self.Destroyed do
            Cursor = Cursor + 1

            local Job = Queue[Cursor]

            if not Job then
                break
            end

            local Success, Permanent, Broken = self:_LoadFile(Job.File, Optional)
            Finished[Job.Id] = true

            if Success then
                Loaded = Loaded + 1
                self.Files[Job.Id] = true
                self.Attempts[Job.Id] = nil
            elseif Permanent then
                self.Files[Job.Id] = "missing"
            else
                local Count = (self.Attempts[Job.Id] or 0) + (Broken and 1 or 0)
                self.Attempts[Job.Id] = Count

                if Broken and Count >= Config.LoadAttempts then
                    self.Files[Job.Id] = "broken"
                else
                    self.Files[Job.Id] = nil
                    Retryable = Retryable + 1
                end
            end

            Progress = os.clock()
        end

        Running = Running - 1
    end

    for _ = 1, math.min(Config.MaxParallel, #Queue) do
        Running = Running + 1
        task.spawn(Worker)
    end

    while Running > 0 and os.clock() - Progress < Config.LoadTimeout and not self.Destroyed do
        task.wait(0.1)
    end

    for _, Job in ipairs(Queue) do
        if not Finished[Job.Id] and self.Files[Job.Id] == true then
            self.Files[Job.Id] = nil
            Retryable = Retryable + 1
        end
    end

    return Loaded, #Queue, Retryable
end

function Registry:_ParseApi(Body)
    local Files = {}
    local Success, List = pcall(HttpService.JSONDecode, HttpService, Body)

    if Success and type(List) == "table" then
        for _, Item in ipairs(List) do
            if type(Item) == "table" and Item.type == "file" and type(Item.name) == "string" then
                if string.match(Item.name, "%.luau?$") then
                    table.insert(Files, Item.name)
                end
            end
        end
    end

    table.sort(Files)
    return Files
end

function Registry:_ParseCdn(Body)
    local Files = {}
    local Success, Data = pcall(HttpService.JSONDecode, HttpService, Body)

    if Success and type(Data) == "table" and type(Data.files) == "table" then
        local Prefix = "/" .. Github.ElementsPath .. "/"

        for _, Item in ipairs(Data.files) do
            local Path = type(Item) == "table" and Item.name

            if type(Path) == "string" and string.sub(Path, 1, #Prefix) == Prefix then
                local Name = string.sub(Path, #Prefix + 1)

                if not string.find(Name, "/", 1, true) and string.match(Name, "%.luau?$") then
                    table.insert(Files, Name)
                end
            end
        end
    end

    table.sort(Files)
    return Files
end

function Registry:_ListFiles(Names)
    if type(Names) == "table" then
        local Files = {}

        for _, Name in ipairs(Names) do
            table.insert(Files, Name)
        end

        return Files, false
    end

    local Sources = {
        { Github.ElementsApi, self._ParseApi },
        { Github.ElementsList, self._ParseCdn }
    }

    for _, Source in ipairs(Sources) do
        local Success, Body = pcall(Http.Fetch, { Source[1] }, 1)

        if Success then
            local Files = Source[2](self, Body)

            if #Files > 0 then
                return Files, false
            end
        end
    end

    return {}, true
end

function Registry:_WarnPending()
    for Key, Queue in pairs(self.Pending) do
        local Alive = {}

        for _, Job in ipairs(Queue) do
            if not Job.Element.Destroyed then
                table.insert(Alive, Job)

                if not Job.Warned then
                    Job.Warned = true
                    Report("Element missing", Job.Element.Type .. " was not found in " .. Github.ElementsPath)
                end
            end
        end

        if #Alive > 0 then
            self.Pending[Key] = Alive
        else
            self.Pending[Key] = nil
        end
    end
end

function Registry:_HasPending()
    for Key, Queue in pairs(self.Pending) do
        local Alive = {}

        for _, Job in ipairs(Queue) do
            if not Job.Element.Destroyed then
                table.insert(Alive, Job)
            end
        end

        if #Alive > 0 then
            self.Pending[Key] = Alive
        else
            self.Pending[Key] = nil
        end
    end

    return next(self.Pending) ~= nil
end

function Registry:_PendingNames()
    local Names = {}

    for _, Queue in pairs(self.Pending) do
        for _, Job in ipairs(Queue) do
            if not Job.Element.Destroyed then
                for _, Name in ipairs(self:_Candidates(Job.Element.Type)) do
                    if not table.find(Names, Name) then
                        table.insert(Names, Name)
                    end
                end
            end
        end
    end

    table.sort(Names)
    return Names
end

function Registry:_Watch()
    if self.Watching or self.Destroyed then
        return
    end

    self.Watching = true

    task.spawn(function()
        for Attempt = 1, Config.WatchRetries do
            task.wait(Config.WatchDelay * Attempt)

            if self.Destroyed or not self:_HasPending() then
                break
            end

            if self.Active == 0 then
                for Id, State in pairs(self.Files) do
                    if State == "missing" or State == "broken" then
                        self.Files[Id] = nil
                    end
                end

                self.Attempts = {}
                self:_Load(nil, false, true)
            end
        end

        self.Watching = false
    end)
end

function Registry:_Load(Names, Force, Quiet)
    if self.Active > 0 and not Force then
        return
    end

    Names = Names or env.EcoHubElementList

    if Force then
        self.Files = {}
        self.Attempts = {}
    end

    self.Active = self.Active + 1

    task.spawn(function()
        local Queued = 0
        local Loaded = 0
        local Files, Optional = self:_ListFiles(Names)

        for Round = 1, Config.LoadRounds do
            if self.Destroyed then
                break
            end

            local RoundLoaded, RoundQueued, Retryable = self:_LoadRound(Files, Optional)
            Loaded = Loaded + RoundLoaded
            Queued = Queued + RoundQueued

            local Missing = next(self.Pending) ~= nil

            if Round == Config.LoadRounds or (Retryable == 0 and not (Optional and Missing)) then
                break
            end

            task.wait(Config.RetryDelay * Round)

            if Optional and not self.Destroyed then
                Files, Optional = self:_ListFiles(Names)
            end
        end

        while self.Fetching > 0 and not self.Destroyed do
            task.wait(0.1)
        end

        if not self.Destroyed and self:_HasPending() then
            local Extra = self:_PendingNames()

            if #Extra > 0 then
                self:_LoadRound(Extra, true)
            end
        end

        self.Active = self.Active - 1

        if self.Destroyed then
            return
        end

        if Queued > 0 and Loaded == 0 and not Quiet then
            Report("Elements failed", "no elements could be loaded, check your connection or the repository")
        end

        if self.Active == 0 then
            if not Quiet then
                self:_WarnPending()
            end

            self:_Watch()
        end
    end)
end

-- // Builder
local Builder = {
    Info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    HoverAlpha = 0.94,
    MinHeight = 38,
    FramePad = 5,
    FrameSide = 12,
    FramelessPad = 3,
    FramelessSide = 8
}

function Builder.Create(Window, Section, Name, Options)
    local Elements = Window.Elements

    Options = type(Options) == "table" and Options or {}
    Name = tostring(Name)

    local Key = Registry.ResolveKey(Name)
    local Owner = Util.Owners[coroutine.running()]
    local ElementName = tostring(Options.title or Options.Title or Options.name or Options.Name or Options.Text or Options.Label or Name)
    local DedupeKey = string.gsub(ElementName, "%d+%s*[dhms]%f[%A]", "#")
    local Order = nil

    for Index = #Section.Tab.Elements, 1, -1 do
        local Existing = Section.Tab.Elements[Index]

        if Existing and not Existing.Destroyed and Existing.Section == Section and Existing.Type == Name and Existing.Key == DedupeKey then
            Order = Existing.Container.LayoutOrder
            Existing:Destroy()
        end
    end

    Section.Count = Section.Count + 1

    local Container = Util.Create("Frame", {
        Name = Name,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = Order or Section.Count,
        Visible = false
    }, Section.Holder or Section.Frame)
    Container:SetAttribute("NoTheme", true)

    local Constraint = Util.Create("UISizeConstraint", { MinSize = Vector2.new(0, Builder.MinHeight) }, Container)
    local Border = Util.Create("UIStroke", { Name = "Border", Color = Themes.Border, Thickness = 1, Enabled = false }, Container)
    local Flash = Util.Create("UIStroke", { Name = "Flash", Color = Themes.Active, Thickness = 1.5, Transparency = 1 }, Container)
    local Inset = Util.Create("UIPadding", { Name = "Inset" }, Container)

    local Deco = Util.Create("Frame", {
        Name = "Hover",
        BackgroundColor3 = Themes.Active,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false
    }, Container)
    Util.Corner(Deco, 8)

    if not IsTouch then
        Container.MouseEnter:Connect(function()
            Util.Tween(Deco, Builder.Info, { BackgroundTransparency = Builder.HoverAlpha })
        end)

        Container.MouseLeave:Connect(function()
            Util.Tween(Deco, Builder.Info, { BackgroundTransparency = 1 })
        end)
    end

    local Core = {
        Type = Name,
        Name = ElementName,
        Key = DedupeKey,
        Group = Section.Name,
        Description = tostring(Options.description or Options.Description or ""),
        Tab = Section.Tab,
        Section = Section,
        Container = Container,
        Constraint = Constraint,
        Border = Border,
        Flash = Flash,
        Inset = Inset,
        Deco = Deco,
        Calls = {},
        Built = false,
        Building = false,
        Destroyed = false,
        Instance = nil,
        Owner = Owner,
        Registry = Elements
    }

    local function ApplyFrame(Frameless)
        local Pad = Frameless and Builder.FramelessPad or Builder.FramePad
        local Side = Frameless and Builder.FramelessSide or Builder.FrameSide

        Container.BackgroundTransparency = 1
        Constraint.MinSize = Vector2.new(0, Frameless and 0 or Builder.MinHeight)
        Border.Enabled = false
        Inset.PaddingTop = UDim.new(0, Pad)
        Inset.PaddingBottom = UDim.new(0, Pad)
        Inset.PaddingLeft = UDim.new(0, Side)
        Inset.PaddingRight = UDim.new(0, Side)
        Deco.Position = UDim2.fromOffset(-Side, -Pad)
        Deco.Size = UDim2.new(1, Side * 2, 1, Pad * 2)
        Deco.Visible = not Frameless
    end

    function Core:Build(Entry, BuildOptions, Attempt)
        if self.Destroyed or self.Built or self.Building then
            return
        end

        self.Building = true
        Attempt = Attempt or 1
        ApplyFrame(Entry.Frameless)

        local Scope = {
            frame = Container,
            Panel = Elements.Panel,
            Tab = Section.Tab,
            Section = Section,
            Element = self,
            Elements = Elements,
            CreateIcon = Util.Icon
        }

        local Existing = {}

        for _, Child in ipairs(Container:GetChildren()) do
            Existing[Child] = true
        end

        local Success, Result = pcall(Entry.Builder, Scope, BuildOptions or Options)
        self.Building = false

        if self.Destroyed then
            return
        end

        if not Success then
            for _, Child in ipairs(Container:GetChildren()) do
                if not Existing[Child] then
                    Child:Destroy()
                end
            end

            if Attempt == 1 or Attempt == Config.BuildRetries then
                Report("Element failed", Name .. " (try " .. Attempt .. "): " .. tostring(Result))
            end

            if Attempt < Config.BuildRetries + Config.BuildLateRetries then
                local Delay = Attempt < Config.BuildRetries and 0.5 * Attempt or Config.BuildLateDelay

                task.delay(Delay, function()
                    if not self.Destroyed and not self.Built then
                        self:Build(Entry, BuildOptions, Attempt + 1)
                        Elements:_Changed()
                    end
                end)

                return
            end

            Report("Element failed", Name .. " could not be built: " .. tostring(Result))
            return
        end

        Locale.Attach(Container)

        Container.Visible = true
        self.Built = true
        self.Instance = type(Result) == "table" and Result or {}

        local Calls = self.Calls
        self.Calls = {}

        for _, Call in ipairs(Calls) do
            local Method = self.Instance[Call.Name]

            if type(Method) == "function" then
                pcall(Method, self.Instance, table.unpack(Call.Args, 1, Call.Count))
            end
        end

        Elements:_Changed()
    end

    function Core:Destroy()
        if self.Destroyed then
            return
        end

        self.Destroyed = true

        local Api = self.Instance

        if type(Api) == "table" and type(Api.Destroy) == "function" then
            pcall(Api.Destroy, Api)
        end

        local Index = table.find(Section.Tab.Elements, self)

        if Index then
            table.remove(Section.Tab.Elements, Index)
        end

        Container:Destroy()
        Elements:_Changed()
    end

    table.insert(Section.Tab.Elements, Core)

    local Handle = setmetatable({ Element = Core }, {
        __index = function(_, Method)
            if Method == "Destroy" then
                return function()
                    Core:Destroy()
                end
            end

            if Core.Destroyed then
                return function() end
            end

            if Core.Built then
                local Value = Core.Instance[Method]

                if type(Value) == "function" then
                    return function(_, ...)
                        return Value(Core.Instance, ...)
                    end
                end

                return Value
            end

            return function(_, ...)
                Core.Calls[#Core.Calls + 1] = { Name = Method, Args = { ... }, Count = select("#", ...) }
            end
        end
    })

    local Entry = Elements.Registry[Key]

    if Entry then
        Core:Build(Entry, Options)
    else
        ApplyFrame(Key == "button")
        Elements:Enqueue(Key, Core, Options)
    end

    return Handle
end

return { Registry = Registry, Builder = Builder }