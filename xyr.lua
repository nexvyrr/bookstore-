local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Library = { Debug = false }
local Theme = {
    Bg = Color3.fromHex("#000000"),
    Panel = Color3.fromHex("#0a0a0b"),
    Element = Color3.fromHex("#0a0a0b"),
    ElementHover = Color3.fromHex("#111113"),
    Off = Color3.fromHex("#24262b"),
    Text = Color3.fromHex("#f4f5f7"),
    Sub = Color3.fromHex("#9298a5"),
    Accent = Color3.fromHex("#f4f5f7"),
    Gold = Color3.fromHex("#c9d3ff"),
    Danger = Color3.fromRGB(214, 112, 104),
    Success = Color3.fromHex("#f4f5f7"),
    Warning = Color3.fromRGB(200, 204, 212),
    Info = Color3.fromHex("#c9d3ff"),
    Border = Color3.fromHex("#9298a5"),
    Muted = Color3.fromHex("#5b6070"),
}
Library.Themes = {
    Nexvyr = {},
    Dark = {
        Bg = Color3.fromHex("#000000"), Panel = Color3.fromHex("#0a0a0b"), Element = Color3.fromHex("#0a0a0b"),
        ElementHover = Color3.fromHex("#111113"), Off = Color3.fromHex("#24262b"), Text = Color3.fromHex("#f4f5f7"),
        Sub = Color3.fromHex("#9298a5"), Accent = Color3.fromHex("#f4f5f7"), Gold = Color3.fromHex("#c9d3ff"),
        Border = Color3.fromHex("#9298a5"), Muted = Color3.fromHex("#5b6070"),
    },
    Midnight = {
        Bg = Color3.fromRGB(9, 11, 18), Panel = Color3.fromRGB(14, 17, 27), Element = Color3.fromRGB(20, 24, 37),
        ElementHover = Color3.fromRGB(29, 34, 52), Off = Color3.fromRGB(45, 52, 78), Text = Color3.fromRGB(226, 230, 244),
        Sub = Color3.fromRGB(128, 136, 164), Accent = Color3.fromRGB(132, 160, 232), Gold = Color3.fromRGB(176, 150, 220),
    },
}
local DefaultTheme = {}
for k, v in pairs(Theme) do
    DefaultTheme[k] = v
end
function Library:AddTheme(name, t)
    if type(name) == "table" then
        if type(name.Name) == "string" then
            Library.Themes[name.Name] = {}
        end
        return
    end
    Library.Themes[name] = t
end
function Library:SetTheme(name)
    Library.ThemeName = name
end
function Library:Notify(n)
    if Library.LastWindow and not Library.LastWindow.Destroyed then
        return Library.LastWindow:Notify(n)
    end
end
local Fonts = {
    Title = Enum.Font.Michroma,
    Heading = Enum.Font.Michroma,
    Serif = Enum.Font.Garamond,
    Label = Enum.Font.Jura,
    Body = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
    Bold = Enum.Font.GothamBold,
    Mono = Enum.Font.Code,
}
Library.Theme = Theme
Library.Fonts = Fonts
local AnimTweens = {}
local AnimOn = false
local ActiveTweens = setmetatable({}, { __mode = "k" })
local function New(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do
        c.Parent = o
    end
    if parent then
        o.Parent = parent
    end
    return o
end
local function Plain(s)
    return (tostring(s):gsub("<[^>]+>", ""))
end
local function Chrome(label, animate)
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    New("UIStroke", {
        Color = Color3.fromHex("#0B1220"),
        Thickness = 1,
        Transparency = 0.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        LineJoinMode = Enum.LineJoinMode.Round,
        Parent = label,
    })
    local g = New("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#FFFFFF")),
            ColorSequenceKeypoint.new(0.3, Color3.fromHex("#DCE6F5")),
            ColorSequenceKeypoint.new(0.47, Color3.fromHex("#8C9BB2")),
            ColorSequenceKeypoint.new(0.5, Color3.fromHex("#2B3648")),
            ColorSequenceKeypoint.new(0.53, Color3.fromHex("#EAF2FF")),
            ColorSequenceKeypoint.new(0.78, Color3.fromHex("#A9B8CF")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#F5F8FF")),
        }),
        Parent = label,
    })
    if animate and AnimOn then
        g.Offset = Vector2.new(0, -0.18)
        local tw = TweenService:Create(
            g,
            TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Offset = Vector2.new(0, 0.18) }
        )
        tw:Play()
        table.insert(AnimTweens, tw)
    end
    return label
end
local function Stop(o)
    local b = ActiveTweens[o]
    if b then
        for _, tw in pairs(b) do
            tw:Cancel()
        end
    end
end
local function Tween(o, t, props, style, dir)
    local key, n = nil, 0
    for k in pairs(props) do
        n = n + 1
        key = k
    end
    if n > 1 then
        local names = {}
        for k in pairs(props) do
            names[#names + 1] = k
        end
        table.sort(names)
        key = table.concat(names, "|")
    end
    local bucket = ActiveTweens[o]
    if not bucket then
        bucket = {}
        ActiveTweens[o] = bucket
    end
    local prev = bucket[key]
    if prev then
        prev:Cancel()
        bucket[key] = nil
    end
    if not t or t <= 0 then
        for k, v in pairs(props) do
            o[k] = v
        end
        return nil
    end
    local tw = TweenService:Create(
        o,
        TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
        props
    )
    bucket[key] = tw
    tw:Play()
    return tw
end
local function FitText(label, minSize, scaleFn)
    minSize = minSize or 9
    local base = label.TextSize
    local busy = false
    local pending = false
    local lastW, lastText
    local function fit()
        if busy then
            return
        end
        local w = label.AbsoluteSize.X
        if w <= 0 then
            return
        end
        w = w / math.max(scaleFn and scaleFn() or 1, 0.01)
        local text = label.RichText and Plain(label.Text) or label.Text
        if lastText == text and lastW and math.abs(lastW - w) < 1.5 then
            return
        end
        lastW, lastText = w, text
        busy = true
        local function width(sz)
            return TextService:GetTextSize(text, sz, label.Font, Vector2.new(10000, 1000)).X
        end
        local size = base
        while size > minSize and width(size) > w do
            size = size - 1
        end
        if label.TextSize ~= size then
            label.TextSize = size
        end
        local trunc = width(size) > w and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None
        if label.TextTruncate ~= trunc then
            label.TextTruncate = trunc
        end
        busy = false
    end
    local function schedule()
        if pending then
            return
        end
        pending = true
        task.defer(function()
            pending = false
            fit()
        end)
    end
    label:GetPropertyChangedSignal("Text"):Connect(schedule)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule)
    task.defer(fit)
end
local function Corner(o, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = o })
end
local function Stroke(o, tr, th)
    return New("UIStroke", {
        Color = Theme.Border,
        Transparency = tr or 0.9,
        Thickness = th or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = o,
    })
end
local function Safe(cb, ...)
    if type(cb) ~= "function" then
        return
    end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(cb, table.unpack(args, 1, args.n))
        if not ok and Library.Debug then
            warn("[NEXVYRHUB] " .. tostring(err))
        end
    end)
end
local function ToKey(v)
    if typeof(v) == "EnumItem" then
        return v
    end
    if type(v) == "string" then
        local ok, k = pcall(function()
            return Enum.KeyCode[v]
        end)
        if ok and k then
            return k
        end
    end
    return Enum.KeyCode.Unknown
end
local function CopyText(text)
    local fn = setclipboard or toclipboard
    if fn then
        return (pcall(fn, tostring(text)))
    end
    return false
end
local function Hover(btn, base, over)
    btn.MouseEnter:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = over })
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = base })
    end)
end
local function HoverEl(target, bg, base, over)
    local st = bg:FindFirstChildOfClass("UIStroke")
    target.MouseEnter:Connect(function()
        Tween(bg, 0.12, { BackgroundColor3 = over })
        if st then
            Tween(st, 0.14, { Transparency = 0.55 })
        end
    end)
    target.MouseLeave:Connect(function()
        Tween(bg, 0.16, { BackgroundColor3 = base })
        if st then
            Tween(st, 0.18, { Transparency = 0.88 })
        end
    end)
end
local function SinkOn()
    ContextActionService:BindActionAtPriority("NexvyrSink", function()
        return Enum.ContextActionResult.Sink
        end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseMovement, Enum.UserInputType.Touch)
end
local function SinkOff()
    pcall(function()
        ContextActionService:UnbindAction("NexvyrSink")
    end)
end
local function AttachGlow() end
local IconsLib
do
    local ICONS_CACHE = "NexvyrHub_IconsCache.lua"
    local function tryLoad(code)
        if type(code) ~= "string" or #code == 0 then
            return nil
        end
        local fn = loadstring(code)
        if not fn then
            return nil
        end
        local ok, res = pcall(fn)
        if ok and type(res) == "table" and type(res.Icon) == "function" then
            return res
        end
        return nil
    end
    if isfile and readfile then
        local okF, exists = pcall(isfile, ICONS_CACHE)
        if okF and exists then
            local okR, code = pcall(readfile, ICONS_CACHE)
            if okR then
                IconsLib = tryLoad(code)
            end
        end
    end
    if not IconsLib then
        for _, url in ipairs({
            "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",
            "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua",
        }) do
            local okG, code = pcall(function()
                return game:HttpGet(url)
            end)
            if okG then
                local res = tryLoad(code)
                if res then
                    IconsLib = res
                    if writefile then
                        pcall(writefile, ICONS_CACHE, code)
                    end
                    break
                end
            end
        end
    end
    if IconsLib then
        pcall(function()
            if IconsLib.SetIconsType then
                IconsLib.SetIconsType("lucide")
            end
        end)
    end
end
local ImageCache = {}
local ImagePending = {}
local IconCache = {}
local function Hash(s)
    local h = 5381
    for i = 1, #s do
        h = (h * 33 + s:byte(i)) % 4294967296
    end
    return string.format("%08x", h)
end
local function ImageExt(data)
    if data:sub(1, 4) == "\137PNG" then
        return "png"
    elseif data:sub(1, 3) == "\255\216\255" then
        return "jpg"
    elseif data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
        return "webp"
    elseif data:sub(1, 3) == "GIF" then
        return "gif"
    end
    return "png"
end
local function HttpBody(url)
    local req = request or http_request or (syn and syn.request) or (http and http.request)
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    return nil
end
local function FileAsset(path)
    local getAsset = getcustomasset or getsynasset
    if not getAsset then
        return nil
    end
    local ok, res = pcall(getAsset, path)
    if ok and type(res) == "string" and res ~= "" then
        return res
    end
    return nil
end
local function ResolveImage(src, onReady)
    if type(src) == "number" then
        return "rbxassetid://" .. tostring(math.floor(src))
    end
    if type(src) ~= "string" then
        return nil, false
    end
    src = src:match("^%s*(.-)%s*$")
    if src == "" then
        return nil, false
    end
    if src:match("^%d+$") then
        return "rbxassetid://" .. src
    end
    if src:match("^rbx%a*://") then
        return src
    end
    local lower = src:lower()
    if lower:match("^https?://[%w%.%-]*roblox%.com/") then
        return src
    end
    if lower:match("^https?://") then
        if ImageCache[src] then
            return ImageCache[src]
        end
        if not (writefile and (getcustomasset or getsynasset)) then
            return nil, false
        end
        local list = ImagePending[src]
        if list then
            if onReady then
                table.insert(list, onReady)
            end
            return nil, true
        end
        list = {}
        if onReady then
            table.insert(list, onReady)
        end
        ImagePending[src] = list
        task.spawn(function()
            local asset
            local body = HttpBody(src)
            if body then
                local folder = "NexvyrHub_Images"
                pcall(function()
                    if makefolder and isfolder and not isfolder(folder) then
                        makefolder(folder)
                    end
                end)
                local path = folder .. "/" .. Hash(src) .. "." .. ImageExt(body)
                if pcall(writefile, path, body) then
                    asset = FileAsset(path)
                end
            end
            ImagePending[src] = nil
            if asset then
                ImageCache[src] = asset
                for _, cb in ipairs(list) do
                    pcall(cb, asset)
                end
            end
        end)
        return nil, true
    end
    if isfile and (src:find("[/\\]") or src:match("%.%a%a%a%a?$")) then
        local okf, exists = pcall(isfile, src)
        if okf and exists then
            local asset = FileAsset(src)
            if asset then
                return asset
            end
        end
    end
    return nil, false
end
local function SetImage(img, src)
    local asset, pending = ResolveImage(src, function(res)
        pcall(function()
            img.Image = res
        end)
    end)
    if asset then
        img.Image = asset
        return true
    end
    return pending == true
end
Library.ResolveImage = ResolveImage
function Library:SetImage(img, src)
    return SetImage(img, src)
end

local function LoadImageId(src, onReady)
    local id = tostring(src or ""):match("^%s*(%d+)%s*$")
    if not id then
        onReady(src)
        return
    end
    task.spawn(function()
        local candidates = {
            "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420",
            "rbxassetid://" .. id,
            "https://www.roblox.com/asset/?id=" .. id,
        }
        local provider = game:GetService("ContentProvider")
        for _, url in ipairs(candidates) do
            local probe = Instance.new("ImageLabel")
            probe.Image = url
            pcall(function()
                provider:PreloadAsync({ probe })
            end)
            local loaded = false
            pcall(function()
                loaded = probe.IsLoaded
            end)
            probe:Destroy()
            if loaded then
                onReady(url)
                return
            end
        end
        local okObj, objs = pcall(function()
            return game:GetObjects("rbxassetid://" .. id)
        end)
        if okObj and type(objs) == "table" and objs[1] then
            local o = objs[1]
            local tex
            if o:IsA("Decal") or o:IsA("Texture") then
                tex = o.Texture
            elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
                tex = o.Image
            end
            pcall(function()
                o:Destroy()
            end)
            if tex and tex ~= "" then
                onReady(tex)
                return
            end
        end
        onReady(candidates[1])
    end)
end
Library.LoadImageId = LoadImageId
local function ApplyIcon(img, name)
    if type(name) ~= "string" and type(name) ~= "number" then
        return false
    end
    if name == "" then
        return false
    end
    local asset, pending = ResolveImage(name, function(res)
        pcall(function()
            img.Image = res
        end)
    end)
    if asset then
        img.Image = asset
        img.ImageColor3 = Color3.fromRGB(255, 255, 255)
        return true
    end
    if pending then
        img.ImageColor3 = Color3.fromRGB(255, 255, 255)
        return true
    end
    if type(name) ~= "string" or not IconsLib then
        return false
    end
    local cached = IconCache[name]
    if cached == nil then
        local function lookup(...)
            local args = table.pack(...)
            local ok, data = pcall(function()
                return IconsLib.Icon(table.unpack(args, 1, args.n))
            end)
            if ok and type(data) == "table" and data[1] then
                return data
            end
            return nil
        end
        local data = lookup(name)
        if not data then
            local kind, nm = name:match("^([%w%-_]+):(.+)$")
            if kind then
                data = lookup(nm, kind)
            end
        end
        IconCache[name] = data or false
        cached = IconCache[name]
    end
    if cached then
        img.Image = cached[1]
        local d = cached[2]
        if type(d) == "table" and d.ImageRectPosition then
            img.ImageRectOffset = d.ImageRectPosition
            img.ImageRectSize = d.ImageRectSize
        end
        return true
    end
    return false
end
local function DrawBar(parent, w, h, rot)
    return New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(w, h),
        Rotation = rot or 0,
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        Parent = parent,
        }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end
local function DrawBox(parent, size, ox, oy)
    local b = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, ox or 0, 0.5, oy or 0),
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = parent,
    })
    Corner(b, 2)
    New("UIStroke", { Color = Theme.Text, Thickness = 1.4, Parent = b })
    return b
end
local function BuildIcon(holder, kind, px)
    for _, c in ipairs(holder:GetChildren()) do
        c:Destroy()
    end
    local names = {
        min = "minus",
        max = "maximize",
        restore = "minimize",
        close = "x",
        chevron = "chevron-down",
        copy = "copy",
        check = "check",
    }
    local size = px or 16
    local img = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        ImageColor3 = Theme.Text,
        Parent = holder,
    })
    if ApplyIcon(img, names[kind]) then
        return
    end
    img:Destroy()
    if kind == "min" then
        DrawBar(holder, 11, 1.8)
    elseif kind == "max" then
        DrawBox(holder, 10)
    elseif kind == "restore" or kind == "copy" then
        DrawBox(holder, 8, 2, -2)
        DrawBox(holder, 8, -2, 2)
    elseif kind == "close" then
        DrawBar(holder, 14, 1.8, 45)
        DrawBar(holder, 14, 1.8, -45)
    elseif kind == "chevron" then
        local a = DrawBar(holder, 8, 2, 40)
        a.Position = UDim2.new(0.5, -3, 0.5, 0)
        local b = DrawBar(holder, 8, 2, -40)
        b.Position = UDim2.new(0.5, 3, 0.5, 0)
    elseif kind == "check" then
        local a = DrawBar(holder, 5, 1.8, 45)
        a.Position = UDim2.new(0.5, -3, 0.5, 1.5)
        local b = DrawBar(holder, 9, 1.8, -45)
        b.Position = UDim2.new(0.5, 1.5, 0.5, 0)
    end
end
function Library:CreateWindow(cfg)
    cfg = cfg or {}
    table.clear(AnimTweens)
    AnimOn = cfg.Animations == true
    do
        local t = cfg.Theme
        if type(t) == "string" then
            t = Library.Themes[t]
        end
        for k, v in pairs(DefaultTheme) do
            Theme[k] = v
        end
        for k, v in pairs(t or {}) do
            Theme[k] = v
        end
        if typeof(cfg.Color) == "Color3" then
            Theme.Accent = cfg.Color
            Theme.Gold = cfg.Color
        end
    end
    for k, v in pairs(cfg.Fonts or {}) do
        Fonts[k] = v
    end
    local TopCfg = cfg.Topbar or {}
    local TopH = TopCfg.Height or 44
    local MacBtns = TopCfg.ButtonsType == "Mac"
    local ER = cfg.ElementsRadius or 12
    local TitleText = cfg.Title or "NEXVYRHUB"
    local AuthorText = cfg.Author
    if AuthorText == nil then
        AuthorText = "By 7.dui🇲🇽"
    end
    if AuthorText == false then
        AuthorText = ""
    end
    local FloatImage = "rbxthumb://type=Asset&id=140316387608545&w=420&h=420"
    local BackgroundSrc = cfg.Background
    if BackgroundSrc == nil then
        BackgroundSrc = "rbxthumb://type=Asset&id=140316387608545&w=420&h=420"
    end
    local BackgroundTr = cfg.BackgroundImageTransparency or 0.8
    local DefaultSize = cfg.Size or UDim2.fromOffset(580, 460)
    local MinSize = cfg.MinSize or Vector2.new(560, 350)
    local MaxSize = cfg.MaxSize or Vector2.new(850, 560)
    local AutoScale = cfg.AutoScale ~= false
    local ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
    local NotifyPos = cfg.NotifyPosition or "BottomRight"
    local Window = {
        Tabs = {},
        Conns = {},
        Hidden = false,
        Maximized = false,
        Destroyed = false,
        NotificationsEnabled = cfg.Notifications ~= false,
        _cb = { Open = {}, Close = {}, Destroy = {} },
    }
    function Window:SetNotifications(enabled)
        Window.NotificationsEnabled = enabled ~= false
    end
    pcall(function()
        for _, p in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
            local old = p and p:FindFirstChild("NEXVYRHUB_UI")
            if old then
                old:Destroy()
            end
        end
        if gethui then
            local old = gethui():FindFirstChild("NEXVYRHUB_UI")
            if old then
                old:Destroy()
            end
        end
    end)
    local Gui = New("ScreenGui", {
        Name = "NEXVYRHUB_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local okParent = pcall(function()
        Gui.Parent = (gethui and gethui()) or CoreGui
    end)
    if not okParent or not Gui.Parent then
        Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Window.Gui = Gui
    Library.LastWindow = Window
    local function Conn(signal, fn)
        local c = signal:Connect(fn)
        table.insert(Window.Conns, c)
        return c
    end
    local function Fire(k)
        for _, cb in ipairs(Window._cb[k]) do
            Safe(cb)
        end
    end
    local function SetAnims(on)
        for _, tw in ipairs(AnimTweens) do
            if on then
                tw:Play()
            else
                tw:Pause()
            end
        end
    end
    local function BindDrag(handle, canStart, onStart, onMove, onEnd)
        local dragging = false
        local startPos
        handle.InputBegan:Connect(function(input)
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
                then
                if canStart and not canStart() then
                    return
                end
                dragging = true
                startPos = input.Position
                SinkOn()
                if onStart then
                    onStart(input.Position)
                end
                local c
                c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        SinkOff()
                        c:Disconnect()
                        if onEnd then
                            onEnd()
                        end
                    end
                end)
            end
        end)
        Conn(UserInputService.InputChanged, function(input)
            if
                dragging
                and (
                    input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch
                )
                then
                onMove(input.Position - startPos, input.Position)
            end
        end)
    end
    local Root = New("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = DefaultSize,
        BackgroundTransparency = 1,
        Parent = Gui,
    })
    local UIS = New("UIScale", { Scale = 1, Parent = Root })
    local function Fit()
        if not AutoScale or Window.Maximized or Window.Destroyed then
            return
        end
        local vp = Gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then
            return
        end
        local w, h = Root.Size.X.Offset, Root.Size.Y.Offset
        UIS.Scale = math.clamp(math.min((vp.X - 16) / math.max(w, 1), (vp.Y - 72) / math.max(h, 1)), 0.45, 1)
    end
    Conn(Gui:GetPropertyChangedSignal("AbsoluteSize"), Fit)
    task.defer(Fit)
    local function FitLabel(l, m)
        FitText(l, m, function()
            return UIS.Scale
        end)
    end
    local SHADOW, PILL = 0.58, 0.88
    local Shadow = New("ImageLabel", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 2),
        Size = UDim2.new(1, 24, 1, 24),
        ZIndex = 0,
        Parent = Root,
    })
    local Main = New("CanvasGroup", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 1,
        Parent = Root,
    })
    Corner(Main, cfg.Radius or 16)
    local MainStroke = New("UIStroke", {
        Color = Theme.Text,
        Thickness = 1.2,
        Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Main,
    })
    local MainStrokeGradient = New("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Off),
            ColorSequenceKeypoint.new(0.5, Theme.Border),
            ColorSequenceKeypoint.new(1, Theme.Off),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.45),
            NumberSequenceKeypoint.new(0.35, 0.92),
            NumberSequenceKeypoint.new(0.65, 0.94),
            NumberSequenceKeypoint.new(1, 0.55),
        }),
        Parent = MainStroke,
    })
    if AnimOn then
        local tw = TweenService:Create(
            MainStrokeGradient,
            TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, 0),
            { Rotation = 405 }
        )
        tw:Play()
        table.insert(AnimTweens, tw)
    end
    if cfg.Ambient ~= false then
        local Ambient = New("Frame", {
            Name = "Ambient",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 0,
            Parent = Main,
        })
        local function Glow(cx, cy, color, dia, strength)
            local layers = 6
            local tr = 1 - strength / layers
            for k = 0, layers - 1 do
                local d = dia * math.sqrt(1 - k / layers)
                New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(cx, cy),
                    Size = UDim2.fromOffset(d, d),
                    BackgroundColor3 = color,
                    BackgroundTransparency = tr,
                    BorderSizePixel = 0,
                    Parent = Ambient,
                    }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
            end
        end
        Glow(0.08, 1.1, Theme.Off, 560, 0.5)
        Glow(0.98, -0.1, Theme.Off, 420, 0.34)
    end
    local BgImage = New("ImageLabel", {
        Name = "Background",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = "",
        ImageTransparency = BackgroundTr,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 0,
        Visible = false,
        Parent = Main,
    })
    function Window:SetBackground(src, tr)
        if tr ~= nil then
            BgImage.ImageTransparency = tr
        end
        if src == nil or src == false or src == "" then
            BgImage.Visible = false
            BgImage.Image = ""
            return
        end
        BgImage.Image = ""
        BgImage.Visible = SetImage(BgImage, src)
    end
    function Window:SetBackgroundTransparency(tr)
        BgImage.ImageTransparency = tr
    end
    Window:SetBackground(BackgroundSrc)
    local Bar = New("TextButton", {
        Name = "DragBar",
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 5),
        Size = UDim2.fromOffset(150, 26),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = Root,
    })
    local Pill = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(84, 4),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = Bar,
    })
    Corner(Pill, 2)
    Bar.MouseEnter:Connect(function()
        if not Window.Hidden then
            Tween(Pill, 0.12, { BackgroundTransparency = 0.6 })
        end
    end)
    Bar.MouseLeave:Connect(function()
        if not Window.Hidden then
            Tween(Pill, 0.16, { BackgroundTransparency = PILL })
        end
    end)
    local Top = New("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, TopH),
        BackgroundTransparency = 1,
        Active = true,
        Parent = Main,
    })
    local TitleRow = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 6),
        Size = UDim2.new(1, -140, 0, 18),
        Parent = Top,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TitleRow,
    })
    local TitleLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = TitleText,
        RichText = true,
        Font = Fonts.Title,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 0,
        Parent = TitleRow,
    })
    Chrome(TitleLabel, true)
    local AuthorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 25),
        Size = UDim2.new(1, -140, 0, 14),
        Text = AuthorText,
        RichText = true,
        Font = Fonts.Body,
        TextSize = 12,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Top,
    })
    FitLabel(AuthorLabel, 9)
    local IconSz = cfg.IconSize or 22
    local HeaderIcon
    if cfg.Icon then
        HeaderIcon = New("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, MacBtns and 82 or 16, 0.5, 0),
            Size = UDim2.fromOffset(IconSz, IconSz),
            ImageColor3 = Theme.Text,
            Parent = Top,
        })
        if ApplyIcon(HeaderIcon, cfg.Icon) then
            local ci = tostring(cfg.Icon)
            if ci:find("rbx") or ci:match("^%d+$") then
                Corner(HeaderIcon, cfg.IconRadius or 7)
            end
        else
            HeaderIcon:Destroy()
            HeaderIcon = nil
        end
    end
    local hx0 = MacBtns and 82 or 16
    local hx = HeaderIcon and (hx0 + IconSz + 10) or hx0
    local function RefreshHeader()
        local has = AuthorLabel.Text ~= ""
        AuthorLabel.Visible = has
        TitleRow.Position = has and UDim2.fromOffset(hx, 6) or UDim2.fromOffset(hx, 0)
        TitleRow.Size = UDim2.new(1, -(hx + 124), 0, has and 18 or TopH)
        AuthorLabel.Position = UDim2.fromOffset(hx, 25)
        AuthorLabel.Size = UDim2.new(1, -(hx + 124), 0, 14)
    end
    RefreshHeader()
    New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Parent = Top,
    })
    local Ctrls = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(92, 28),
        BackgroundTransparency = 1,
        Parent = Top,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Ctrls,
    })
    local function CtrlButton(order, kind, hoverColor, hoverTr)
        local b = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = Theme.Text,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = order,
            Parent = Ctrls,
        })
        Corner(b, 8)
        local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = b })
        BuildIcon(holder, kind)
        b.MouseEnter:Connect(function()
            b.BackgroundColor3 = hoverColor or Theme.Text
            Tween(b, 0.12, { BackgroundTransparency = hoverTr or 0.88 })
        end)
        b.MouseLeave:Connect(function()
            Tween(b, 0.12, { BackgroundTransparency = 1 })
        end)
        return b, holder
    end
    local BtnMin, BtnMax, BtnClose, MaxHolder
    if MacBtns then
        Ctrls.Visible = false
        local function dot(x, col)
            local b = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, x, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundColor3 = col,
                BorderSizePixel = 0,
                Parent = Top,
            })
            Corner(b, 7)
            b.MouseEnter:Connect(function()
                Tween(b, 0.12, { BackgroundColor3 = col:Lerp(Color3.fromRGB(255, 255, 255), 0.25) })
            end)
            b.MouseLeave:Connect(function()
                Tween(b, 0.12, { BackgroundColor3 = col })
            end)
            return b
        end
        BtnClose = dot(16, Color3.fromRGB(255, 95, 87))
        BtnMin = dot(37, Color3.fromRGB(254, 188, 46))
        BtnMax = dot(58, Color3.fromRGB(40, 200, 64))
        MaxHolder = New("Frame", { Visible = false, Parent = Top })
    else
        BtnMin = CtrlButton(1, "min")
        BtnMax, MaxHolder = CtrlButton(2, "max")
        BtnClose = CtrlButton(3, "close", Theme.Danger, 0.7)
    end
    local tagCount = 0
    function Window:Tag(c)
        c = type(c) == "string" and { Title = c } or c or {}
        local col = c.Color or Theme.Text
        tagCount = tagCount + 1
        local chip = New("Frame", {
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = col,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            LayoutOrder = tagCount,
            Parent = TitleRow,
        })
        Corner(chip, 6)
        local cs = New("UIStroke", { Color = col, Transparency = 0.72, Thickness = 1, Parent = chip })
        New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 7), Parent = chip })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = chip,
        })
        local ic
        local function setIcon(name)
            if ic then
                ic:Destroy()
                ic = nil
            end
            if not name then
                return
            end
            local img = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(11, 11),
                ImageColor3 = col,
                LayoutOrder = 1,
                Parent = chip,
            })
            if ApplyIcon(img, name) then
                ic = img
            else
                img:Destroy()
            end
        end
        setIcon(c.Icon)
        local l = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = c.Title or "TAG",
            Font = Fonts.Bold,
            TextSize = 9,
            TextColor3 = col,
            LayoutOrder = 2,
            Parent = chip,
        })
        local obj = {}
        function obj:SetTitle(t)
            l.Text = tostring(t or "")
        end
        function obj:SetColor(cc)
            col = cc
            chip.BackgroundColor3 = cc
            cs.Color = cc
            l.TextColor3 = cc
            if ic then
                ic.ImageColor3 = cc
            end
        end
        function obj:SetIcon(name)
            setIcon(name)
        end
        function obj:Set(t)
            if type(t) == "table" then
                if t.Title ~= nil then
                    obj:SetTitle(t.Title)
                end
                if t.Color then
                    obj:SetColor(t.Color)
                end
                if t.Icon ~= nil then
                    obj:SetIcon(t.Icon)
                end
            else
                obj:SetTitle(t)
            end
        end
        function obj:Destroy()
            chip:Destroy()
        end
        return obj
    end
    function Window:SetTitle(t)
        TitleLabel.Text = t or ""
    end
    function Window:SetAuthor(t)
        AuthorLabel.Text = t or ""
        RefreshHeader()
    end
    local SIDEBAR = cfg.SideBarWidth or 200
    local Body = New("Frame", {
        Position = UDim2.fromOffset(0, TopH),
        Size = UDim2.new(1, 0, 1, -TopH),
        BackgroundTransparency = 1,
        Parent = Main,
    })
    local TabList = New("ScrollingFrame", {
        Size = UDim2.new(0, SIDEBAR, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Body,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 28),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        Parent = TabList,
    })
    New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    New("Frame", {
        Position = UDim2.fromOffset(SIDEBAR, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Parent = Body,
    })
    local Pages = New("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 1, 0),
        Size = UDim2.new(1, -(SIDEBAR + 1), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Body,
    })
    local Grip = New("TextButton", {
        Name = "Resize",
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1),
        Size = UDim2.fromOffset(36, 36),
        BackgroundTransparency = 1,
        ZIndex = 20,
        Parent = Main,
    })
    local GripClip = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -3, 1, -3),
        Size = UDim2.fromOffset(13, 13),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 20,
        Parent = Grip,
    })
    local GripArc = New("Frame", {
        Position = UDim2.fromOffset(-11, -11),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        ZIndex = 20,
        Parent = GripClip,
    })
    Corner(GripArc, 11)
    local GripStroke = New("UIStroke", {
        Color = Theme.Text,
        Thickness = 1.6,
        Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = GripArc,
    })
    Grip.MouseEnter:Connect(function()
        Tween(GripStroke, 0.12, { Transparency = 0.25 })
    end)
    Grip.MouseLeave:Connect(function()
        Tween(GripStroke, 0.16, { Transparency = 0.6 })
    end)
    local busy = false
    do
        local startSize, startPos
        BindDrag(Grip, function()
            return not Window.Maximized and not Window.Hidden and not busy
            end, function()
                startSize = Vector2.new(Root.Size.X.Offset, Root.Size.Y.Offset)
                startPos = Root.Position
                Tween(GripStroke, 0.12, { Transparency = 0.15 })
            end, function(d)
                local vp = Gui.AbsoluteSize
                local sc = UIS.Scale
                local w = math.clamp(startSize.X + d.X / sc, MinSize.X, math.max(MinSize.X, math.min(MaxSize.X, (vp.X - 20) / sc)))
                local h = math.clamp(startSize.Y + d.Y / sc, MinSize.Y, math.max(MinSize.Y, math.min(MaxSize.Y, (vp.Y - 70) / sc)))
                Root.Size = UDim2.fromOffset(w, h)
                Root.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + (w - startSize.X) * sc / 2,
                    startPos.Y.Scale,
                    startPos.Y.Offset + (h - startSize.Y) * sc / 2
                )
            end, function()
                Tween(GripStroke, 0.16, { Transparency = 0.6 })
        end)
    end
    do
        local startPos
        local function onStart()
            startPos = Root.Position
            Tween(Pill, 0.12, { BackgroundTransparency = 0.45 })
        end
        local function onMove(d)
            local vp = Gui.AbsoluteSize
            local sz = Root.AbsoluteSize
            local cx = startPos.X.Scale * vp.X + startPos.X.Offset + d.X
            local cy = startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y
            local loX = 80 - sz.X / 2
            local hiX = math.max(loX, vp.X - 80 + sz.X / 2)
            local loY = sz.Y / 2 + 4
            local hiY = math.max(loY, vp.Y - 120 + sz.Y / 2)
            local fx = math.clamp(cx, loX, hiX)
            local fy = math.clamp(cy, loY, hiY)
            Root.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + d.X + (fx - cx),
                startPos.Y.Scale,
                startPos.Y.Offset + d.Y + (fy - cy)
            )
        end
        local function onEnd()
            Tween(Pill, 0.18, { BackgroundTransparency = PILL })
        end
        local function can()
            return not Window.Maximized and not Window.Hidden and not busy
        end
        BindDrag(Top, can, onStart, onMove, onEnd)
        BindDrag(Bar, can, onStart, onMove, onEnd)
    end
    local Float = New("ImageButton", {
        Name = "Float",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 96),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Theme.Bg,
        Image = FloatImage,
        ScaleType = Enum.ScaleType.Crop,
        AutoButtonColor = false,
        ImageTransparency = 1,
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 5,
        Parent = Gui,
    })
    Corner(Float, 100)
    Stroke(Float, 0.78, 1.5)
    New("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.7,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 24, 1, 24),
        ZIndex = 4,
        Parent = Float,
    })
    local FLOAT = 54
    local function ShowFloat()
        Float.Visible = true
        Float.Size = UDim2.fromOffset(0, 0)
        Float.ImageTransparency = 1
        Float.BackgroundTransparency = 1
        Tween(Float, 0.3, {
            Size = UDim2.fromOffset(FLOAT, FLOAT),
            ImageTransparency = 0,
            BackgroundTransparency = 0,
            }, Enum.EasingStyle.Back)
    end
    local function HideFloat()
        Tween(Float, 0.16, {
            Size = UDim2.fromOffset(0, 0),
            ImageTransparency = 1,
            BackgroundTransparency = 1,
            }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    end
    do
        local moved, startPos = false, nil
        BindDrag(Float, function()
            return not busy
            end, function()
                moved = false
                startPos = Float.Position
            end, function(d)
                if d.Magnitude > 6 then
                    moved = true
                end
                if moved then
                    local vp = Gui.AbsoluteSize
                    local cx = startPos.X.Scale * vp.X + startPos.X.Offset + d.X
                    local cy = startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y
                    local fx = math.clamp(cx, 30, vp.X - 30)
                    local fy = math.clamp(cy, 30, vp.Y - 30)
                    Float.Position = UDim2.new(
                        startPos.X.Scale,
                        startPos.X.Offset + d.X + (fx - cx),
                        startPos.Y.Scale,
                        startPos.Y.Offset + d.Y + (fy - cy)
                    )
                end
            end, function()
                if not moved then
                    Window:Restore()
                end
        end)
    end
    local restPos
    local function FadeIn(t)
        local base = restPos or Root.Position
        Stop(Root)
        Stop(Main)
        Root.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 26)
        Tween(Root, t, { Position = base }, Enum.EasingStyle.Quint)
        Tween(Main, t * 0.7, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
        Tween(Shadow, t, { ImageTransparency = SHADOW }, Enum.EasingStyle.Sine)
        Tween(Pill, t, { BackgroundTransparency = PILL })
    end
    local function FadeOut(t)
        restPos = Root.Position
        Tween(Root, t, {
            Position = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + 18),
            }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        Tween(Main, t, { GroupTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        Tween(Shadow, t, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
        Tween(Pill, t * 0.6, { BackgroundTransparency = 1 })
    end
    function Window:Minimize()
        if Window.Hidden or Window.Destroyed or busy then
            return
        end
        busy = true
        Window.Hidden = true
        Fire("Close")
        FadeOut(0.2)
        task.delay(0.1, function()
            if Window.Destroyed or not Window.Hidden then
                return
            end
            ShowFloat()
        end)
        task.delay(0.21, function()
            if Window.Destroyed then
                return
            end
            SetAnims(false)
            if restPos then
                Root.Position = restPos
            end
            Root.Visible = false
            busy = false
        end)
    end
    function Window:Restore()
        if not Window.Hidden or Window.Destroyed or busy then
            return
        end
        busy = true
        HideFloat()
        Window.Hidden = false
        Root.Visible = true
        SetAnims(true)
        Fire("Open")
        FadeIn(0.3)
        task.delay(0.17, function()
            if Window.Destroyed or Window.Hidden then
                return
            end
            Float.Visible = false
        end)
        task.delay(0.32, function()
            busy = false
        end)
    end
    function Window:ToggleMaximize()
        if Window.Hidden or Window.Destroyed or busy then
            return
        end
        busy = true
        local vp = Gui.AbsoluteSize
        if not Window.Maximized then
            Window.Prev = { Size = Root.Size, Pos = Root.Position }
            Window.Maximized = true
            BuildIcon(MaxHolder, "restore")
            Grip.Visible = false
            local sc = UIS.Scale
            local h = math.max(MinSize.Y, (vp.Y - 110) / sc)
            Tween(Root, 0.32, {
                Size = UDim2.fromOffset((vp.X - 24) / sc, h),
                Position = UDim2.fromOffset(vp.X / 2, 60 + h * sc / 2),
                }, Enum.EasingStyle.Quint)
        else
            Window.Maximized = false
            BuildIcon(MaxHolder, "max")
            Grip.Visible = true
            Tween(Root, 0.32, { Size = Window.Prev.Size, Position = Window.Prev.Pos }, Enum.EasingStyle.Quint)
        end
        task.delay(0.33, function()
            busy = false
        end)
    end
    Conn(UserInputService.InputBegan, function(input, gp)
        if not gp and ToggleKey and input.KeyCode == ToggleKey then
            if Window.Hidden then
                Window:Restore()
            else
                Window:Minimize()
            end
        end
    end)
    function Window:Destroy()
        if Window.Destroyed then
            return
        end
        Window.Destroyed = true
        Fire("Destroy")
        SinkOff()
        FadeOut(0.42)
        HideFloat()
        task.delay(0.46, function()
            for _, tw in ipairs(AnimTweens) do
                pcall(function()
                    tw:Cancel()
                end)
            end
            for _, c in ipairs(Window.Conns) do
                pcall(function()
                    c:Disconnect()
                end)
            end
            Gui:Destroy()
        end)
    end
    local Overlay = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 100,
        Parent = Main,
    })
    local currentDialog
    local function CloseDialog()
        if not currentDialog then
            return
        end
        local d = currentDialog
        currentDialog = nil
        Overlay.Active = false
        Tween(Overlay, 0.1, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        Tween(d, 0.1, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 6) }, Enum.EasingStyle.Quad)
        task.delay(0.11, function()
            d:Destroy()
            if not currentDialog then
                Overlay.Visible = false
            end
        end)
    end
    function Window:Dialog(c)
        c = c or {}
        if currentDialog then
            CloseDialog()
        end
        Overlay.Visible = true
        Overlay.Active = true
        Tween(Overlay, 0.14, { BackgroundTransparency = 0.5 }, Enum.EasingStyle.Quad)
        local D = New("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 12),
            Size = UDim2.new(0, 300, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            ZIndex = 101,
            Parent = Overlay,
        })
        Corner(D, 14)
        Stroke(D, 0.85)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = D,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Parent = D,
        })
        Chrome(New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = c.Title or "",
            RichText = true,
            Font = Fonts.Heading,
            TextSize = 14,
            TextColor3 = Theme.Text,
            TextWrapped = true,
            LayoutOrder = 1,
            ZIndex = 102,
            Parent = D,
        }))
        if c.Content and c.Content ~= "" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = c.Content,
                RichText = true,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Sub,
                TextWrapped = true,
                LayoutOrder = 2,
                ZIndex = 102,
                Parent = D,
            })
        end
        local btns = c.Buttons or { { Title = "OK", Primary = true } }
        local rowF = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 40),
            LayoutOrder = 3,
            ZIndex = 102,
            Parent = D,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = rowF,
        })
        local n = #btns
        for i, b in ipairs(btns) do
            local base = b.Primary and Theme.Text or Color3.fromHex("#111113")
            local over = b.Primary and Color3.fromHex("#e6e8ec") or Color3.fromHex("#1d1e22")
            local bt = New("TextButton", {
                Text = b.Title or "OK",
                AutoButtonColor = false,
                Size = UDim2.new(1 / n, -(8 * (n - 1)) / n, 1, 0),
                BackgroundColor3 = base,
                BorderSizePixel = 0,
                Font = Fonts.Bold,
                TextSize = 15,
                TextColor3 = b.Primary and Theme.Bg or Theme.Text,
                LayoutOrder = i,
                ZIndex = 102,
                Parent = rowF,
            })
            Corner(bt, 9)
            Hover(bt, base, over)
            bt.MouseButton1Click:Connect(function()
                CloseDialog()
                Safe(b.Callback)
            end)
        end
        currentDialog = D
        Tween(D, 0.18, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint)
    end
    BtnClose.MouseButton1Click:Connect(function()
        Window:Dialog({
            Title = "¿Quieres cerrar la interfaz?",
            Buttons = {
                { Title = "No" },
                {
                    Title = "Si",
                    Primary = true,
                    Callback = function()
                        Window:Destroy()
                    end,
                },
            },
        })
    end)
    BtnMin.MouseButton1Click:Connect(function()
        Window:Minimize()
    end)
    BtnMax.MouseButton1Click:Connect(function()
        Window:ToggleMaximize()
    end)
    local NP = string.lower(NotifyPos)
    local isBottom = NP:find("bottom") ~= nil
    local isRight = NP:find("right") ~= nil
    local isLeft = NP:find("left") ~= nil
    local isCenter = not isRight and not isLeft
    local NW = 232
    local edgeY = isBottom and (UserInputService.TouchEnabled and 96 or 24) or 66
    local NotifyHolder = New("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(isRight and 1 or (isLeft and 0 or 0.5), isBottom and 1 or 0),
        Position = UDim2.new(
            isRight and 1 or (isLeft and 0 or 0.5),
            isRight and -14 or (isLeft and 14 or 0),
            isBottom and 1 or 0,
            isBottom and -edgeY or edgeY
        ),
        Size = UDim2.new(0, NW, 1, -(edgeY + 20)),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = Gui,
    })
    New("UIListLayout", {
        VerticalAlignment = isBottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top,
        HorizontalAlignment = isRight and Enum.HorizontalAlignment.Right
        or (isLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center),
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder,
    })
    local notifyOrder = 0
    local activeToasts = {}
    local typeInfo = {
        info = { color = Theme.Info, icons = { "info" } },
        success = { color = Theme.Success, icons = { "check", "circle-check" } },
        warning = { color = Theme.Warning, icons = { "triangle-alert", "alert-triangle" } },
        error = { color = Theme.Danger, icons = { "circle-x", "x-circle", "x" } },
    }
    local function slideOffset()
        if isCenter then
            return UDim2.new(0, 0, 0, isBottom and 30 or -30)
        end
        return UDim2.new(isRight and 0.4 or -0.4, 0, 0, 0)
    end
    function Window:Notify(n)
        if not Window.NotificationsEnabled then
            return { Close = function() end }
        end
        n = type(n) == "string" and { Title = n } or n or {}
        local info = typeInfo[string.lower(tostring(n.Type or ""))]
        local accent = n.Color or (info and info.color) or Theme.Text
        local dur = n.Duration or 4
        local titleText = n.Title or "NEXVYRHUB"
        local contentText = n.Content or ""
        local TW = NW - 42 - 28
        local tH = TextService:GetTextSize(Plain(titleText), 12, Fonts.Bold, Vector2.new(TW, 1000)).Y
        local cH = 0
        if contentText ~= "" then
            cH = TextService:GetTextSize(Plain(contentText), 11, Fonts.Body, Vector2.new(TW, 1000)).Y
        end
        local H = math.max(42, 10 + tH + (cH > 0 and (3 + cH) or 0) + 15)
        notifyOrder = notifyOrder + 1
        local wrap = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, H + 6),
            LayoutOrder = notifyOrder,
            Parent = NotifyHolder,
        })
        local card = New("CanvasGroup", {
            Position = slideOffset(),
            Size = UDim2.new(1, 0, 0, H),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Parent = wrap,
        })
        Corner(card, 11)
        Stroke(card, 0.88)
        New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = card,
            }, {
                New("UIGradient", {
                    Rotation = 0,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.92),
                        NumberSequenceKeypoint.new(0.55, 0.988),
                        NumberSequenceKeypoint.new(1, 1),
                    }),
                }),
        })
        Chrome(New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(42, 10),
            Size = UDim2.fromOffset(TW, tH),
            Text = titleText,
            RichText = true,
            Font = Fonts.Bold,
            TextSize = 12,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            ZIndex = 2,
            Parent = card,
        }))
        if cH > 0 then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(42, 10 + tH + 3),
                Size = UDim2.fromOffset(TW, cH),
                Text = contentText,
                RichText = true,
                Font = Fonts.Body,
                TextSize = 11,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                ZIndex = 2,
                Parent = card,
            })
        end
        local chip = New("Frame", {
            Position = UDim2.fromOffset(10, math.floor((H - 6 - 24) / 2)),
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = accent,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = card,
        })
        Corner(chip, 8)
        New("UIStroke", {
            Color = accent,
            Transparency = 0.65,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = chip,
        })
        local img = New("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(13, 13),
            ImageColor3 = accent,
            ZIndex = 3,
            Parent = chip,
        })
        local names = {}
        if n.Icon then
            table.insert(names, n.Icon)
        end
        for _, nm in ipairs(info and info.icons or { "bell" }) do
            table.insert(names, nm)
        end
        local okIcon = false
        for _, nm in ipairs(names) do
            if ApplyIcon(img, nm) then
                okIcon = true
                break
            end
        end
        if not okIcon then
            img:Destroy()
            New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(7, 7),
                BackgroundColor3 = accent,
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = chip,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        end
        local xb = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -6, 0, 6),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = Theme.Text,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = n.CanClose ~= false,
            ZIndex = 3,
            Parent = card,
        })
        Corner(xb, 6)
        local xh = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = xb })
        BuildIcon(xh, "close", 8)
        xb.MouseEnter:Connect(function()
            Tween(xb, 0.12, { BackgroundTransparency = 0.88 })
        end)
        xb.MouseLeave:Connect(function()
            Tween(xb, 0.12, { BackgroundTransparency = 1 })
        end)
        local closing = false
        local obj = {}
        local function Close()
            if closing then
                return
            end
            closing = true
            for i, t in ipairs(activeToasts) do
                if t == obj then
                    table.remove(activeToasts, i)
                    break
                end
            end
            Tween(card, 0.2, {
                GroupTransparency = 1,
                Position = slideOffset(),
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(0.21, function()
                if not wrap.Parent then
                    return
                end
                Tween(wrap, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                task.delay(0.19, function()
                    wrap:Destroy()
                end)
            end)
        end
        obj.Close = Close
        xb.MouseButton1Click:Connect(Close)
        table.insert(activeToasts, obj)
        if #activeToasts > 4 then
            activeToasts[1].Close()
        end
        Tween(card, 0.3, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
        task.delay(dur, Close)
        return obj
    end
    local tabOrder = 0
    local function NextOrder()
        tabOrder = tabOrder + 1
        return tabOrder
    end
    local function SelectTab(tab)
        for _, t in ipairs(Window.Tabs) do
            if t ~= tab then
                t:_Deselect()
            end
        end
        tab:_Select()
    end
    local function ElementBase(tab, cfg, rightW, class, noLead)
        tab._order = tab._order + 1
        local slot = New("Frame", {
            Name = "Slot",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = tab._order,
            Parent = tab.Page,
        })
        slot:SetAttribute("NexSlot", true)
        local f = New(class or "Frame", {
            Name = cfg.Title or "Element",
            BackgroundColor3 = Theme.Element,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = slot,
        })
        table.insert(tab._slots, { slot = slot, inner = f })
        if class == "TextButton" then
            f.Text = ""
            f.AutoButtonColor = false
        end
        Corner(f, ER)
        Stroke(f, 0.88)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = f,
        })
        New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f })
        local row = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            Parent = f,
        })
        New("UISizeConstraint", { MinSize = Vector2.new(0, 24), Parent = row })
        local lead = 0
        if cfg.Icon and not noLead then
            local li = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                ImageColor3 = Theme.Text,
                Parent = row,
            })
            if ApplyIcon(li, cfg.Icon) then
                lead = 30
            else
                li:Destroy()
            end
        end
        local holder = New("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, lead, 0.5, 0),
            Size = UDim2.new(1, -(lead + (rightW > 0 and rightW + 10 or 0)), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = row,
        })
        New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
        local title = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = cfg.Title or "",
            RichText = true,
            Font = Fonts.Medium,
            TextSize = 16,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            Parent = holder,
        })
        local desc = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = cfg.Desc or "",
            RichText = true,
            Visible = (cfg.Desc ~= nil and cfg.Desc ~= ""),
            Font = Fonts.Body,
            TextSize = 14,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            Parent = holder,
        })
        return f, title, desc, row, f, f
    end
    local function Finish(obj, wrap, title, desc, cfg)
        function obj:SetTitle(t)
            title.Text = t or ""
        end
        function obj:SetDesc(t)
            desc.Text = t or ""
            desc.Visible = (t or "") ~= ""
        end
        local host = (wrap.Parent and wrap.Parent:GetAttribute("NexSlot")) and wrap.Parent or wrap
        function obj:SetVisible(v)
            host.Visible = v and true or false
        end
        local saved
        function obj:Lock(v)
            if v == nil then
                v = true
            end
            if v then
                if saved then
                    return
                end
                saved = {}
                local function grab(d)
                    if d:IsA("GuiButton") then
                        saved[d] = d.Active
                        d.Active = false
                    elseif d:IsA("TextBox") then
                        saved[d] = d.TextEditable
                        d.TextEditable = false
                    end
                end
                grab(wrap)
                for _, d in ipairs(wrap:GetDescendants()) do
                    grab(d)
                end
                Tween(wrap, 0.16, { BackgroundTransparency = 0.45 })
                title.TextTransparency = 0.5
                desc.TextTransparency = 0.5
            elseif saved then
                for d, val in pairs(saved) do
                    if d.Parent then
                        if d:IsA("TextBox") then
                            d.TextEditable = val
                        else
                            d.Active = val
                        end
                    end
                end
                saved = nil
                Tween(wrap, 0.16, { BackgroundTransparency = 0 })
                title.TextTransparency = 0
                desc.TextTransparency = 0
            end
        end
        function obj:Unlock()
            obj:Lock(false)
        end
        function obj:Highlight()
            local st = wrap:FindFirstChildOfClass("UIStroke")
            if st then
                st.Transparency = 0.1
                Tween(st, 0.7, { Transparency = 0.92 })
            end
            local base = wrap.BackgroundColor3
            wrap.BackgroundColor3 = Color3.fromHex("#26272c")
            Tween(wrap, 0.7, { BackgroundColor3 = base })
        end
        function obj:Destroy()
            host:Destroy()
        end
        if cfg and cfg.Locked then
            obj:Lock(true)
        end
        return obj
    end
    local function AreaPicker(area, strips, scroller, onChange)
        local hitF = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 5,
            Parent = area,
        })
        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = hitF })
        local dragging = false
        local startY, y0
        local function xr(px)
            return math.clamp((px - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)
        end
        for i = 1, strips do
            local b = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1 / strips, 0),
                LayoutOrder = i,
                ZIndex = 5,
                Parent = hitF,
            })
            b.InputBegan:Connect(function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                    then
                    dragging = true
                    startY = input.Position.Y
                    y0 = (i - 0.5) / strips
                    scroller.ScrollingEnabled = false
                    SinkOn()
                    onChange(xr(input.Position.X), y0)
                    local c
                    c = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                            scroller.ScrollingEnabled = true
                            SinkOff()
                            c:Disconnect()
                        end
                    end)
                end
            end)
        end
        Conn(UserInputService.InputChanged, function(input)
            if
                dragging
                and (
                    input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch
                )
                then
                local y = math.clamp(y0 + (input.Position.Y - startY) / math.max(area.AbsoluteSize.Y, 1), 0, 1)
                onChange(xr(input.Position.X), y)
            end
        end)
    end
    local AttachElements
    AttachElements = function(Tab)
        function Tab:Section(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            self._order = self._order + 1
            local sub = cfg.Subtitle or cfg.Desc
            local h = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            table.insert(self._slots, { slot = h })
            New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 2), Parent = h })
            New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = h })
            local l = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = cfg.Title or "",
                RichText = true,
                Font = Fonts.Heading,
                TextSize = cfg.TextSize or 14,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 1,
                Parent = h,
            })
            local sl = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = sub or "",
                RichText = true,
                Visible = sub ~= nil and sub ~= "",
                Font = Fonts.Body,
                TextSize = 13,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 2,
                Parent = h,
            })
            return {
                SetTitle = function(_, t) l.Text = t end,
                SetSubtitle = function(_, t) sl.Text = t or "" sl.Visible = (t or "") ~= "" end,
                Destroy = function() h:Destroy() end,
            }
        end
        function Tab:Divider()
            self._order = self._order + 1
            local h = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 10),
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Border,
                BackgroundTransparency = 0.88,
                BorderSizePixel = 0,
                Parent = h,
            })
            return { Destroy = function() h:Destroy() end }
        end
        function Tab:Space(h)
            self._order = self._order + 1
            local d = New("Frame", {
                Size = UDim2.new(1, 0, 0, h or 8),
                BackgroundTransparency = 1,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            return { Destroy = function() d:Destroy() end }
        end
        function Tab:Label(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            local hasVal = cfg.Value ~= nil
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, hasVal and 130 or 0)
            local val
            if hasVal then
                val = New("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(130, 20),
                    BackgroundTransparency = 1,
                    Text = tostring(cfg.Value),
                    Font = Fonts.Medium,
                    TextSize = 15,
                    TextColor3 = cfg.Color or Theme.Sub,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })
            end
            local obj = {}
            function obj:Set(v)
                if val then
                    val.Text = tostring(v)
                end
            end
            function obj:Get()
                return val and val.Text
            end
            function obj:SetColor(c)
                if val then
                    val.TextColor3 = c
                end
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Paragraph(cfg)
            cfg = cfg or {}
            local f, title, desc, _, _, wrap = ElementBase(self, cfg, 0)
            local al = ({ Left = Enum.TextXAlignment.Left, Center = Enum.TextXAlignment.Center, Right = Enum.TextXAlignment.Right })[cfg.Align or "Left"]
            if al then
                title.TextXAlignment = al
                desc.TextXAlignment = al
            end
            if cfg.Buttons then
                local rowB = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    LayoutOrder = 2,
                    Parent = f,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = rowB,
                })
                for i, b in ipairs(cfg.Buttons) do
                    local bt = New("TextButton", {
                        Text = b.Title or "Botón",
                        AutoButtonColor = false,
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = Theme.Bg,
                        BorderSizePixel = 0,
                        Font = Fonts.Medium,
                        TextSize = 14,
                        TextColor3 = Theme.Text,
                        LayoutOrder = i,
                        Parent = rowB,
                    })
                    Corner(bt, 8)
                    Stroke(bt, 0.9)
                    New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = bt })
                    Hover(bt, Theme.Bg, Color3.fromHex("#111113"))
                    bt.MouseButton1Click:Connect(function()
                        Safe(b.Callback)
                    end)
                end
            end
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Button(cfg)
            cfg = cfg or {}
            local primary = cfg.Variant == "Primary"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, (cfg.Icon and 26 or 0) + (cfg.Key ~= nil and 76 or 0), "TextButton", true)
            local base, over, press = Theme.Element, Theme.ElementHover, Color3.fromHex("#26272c")
            if primary then
                base, over, press = Theme.Text, Color3.fromHex("#e6e8ec"), Color3.fromHex("#c9ccd3")
                bg.BackgroundColor3 = base
                title.TextColor3 = Theme.Bg
                desc.TextColor3 = Color3.fromHex("#5b6070")
            end
            if cfg.Color and not primary then
                base = cfg.Color
                over = cfg.Color:Lerp(Color3.fromRGB(255, 255, 255), 0.15)
                press = cfg.Color:Lerp(Color3.fromRGB(0, 0, 0), 0.2)
                bg.BackgroundColor3 = base
            end
            if cfg.Justify == "Center" then
                title.TextXAlignment = Enum.TextXAlignment.Center
                desc.TextXAlignment = Enum.TextXAlignment.Center
            end
            if cfg.Icon then
                local ih = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundTransparency = 1,
                    Parent = row,
                })
                local ic = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = cfg.IconColor or (primary and Theme.Bg or Theme.Sub),
                    Parent = ih,
                })
                if not ApplyIcon(ic, cfg.Icon) then
                    ic:Destroy()
                end
            end
            HoverEl(f, bg, base, over)
            local ps = New("UIScale", { Scale = 1, Parent = f })
            f.MouseButton1Down:Connect(function()
                Tween(ps, 0.06, { Scale = 0.985 })
            end)
            local function releasePress()
                Tween(ps, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
            end
            f.MouseButton1Up:Connect(releasePress)
            f.MouseLeave:Connect(releasePress)
            local function trigger()
                bg.BackgroundColor3 = press
                Tween(bg, 0.22, { BackgroundColor3 = over })
                Safe(cfg.Callback)
            end
            f.MouseButton1Click:Connect(trigger)
            if cfg.Key ~= nil then
                local key = ToKey(cfg.Key)
                local listening = false
                local kb = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, cfg.Icon and -30 or 0, 0.5, 0),
                    Size = UDim2.fromOffset(66, 26),
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Text,
                    Text = "",
                    Parent = row,
                })
                Corner(kb, 8)
                Stroke(kb, 0.9)
                FitLabel(kb, 9)
                local function kref()
                    kb.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                end
                kref()
                kb.MouseButton1Click:Connect(function()
                    listening = true
                    kref()
                end)
                Conn(UserInputService.InputBegan, function(input, gp)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                            listening = false
                            kref()
                        end
                        return
                    end
                    if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                        trigger()
                    end
                end)
            end
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Copy(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 22, "TextButton")
            local ic = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Parent = row,
            })
            BuildIcon(ic, "copy", 14)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(f, bg)
            f.MouseButton1Click:Connect(function()
                local txt = type(cfg.Text) == "function" and cfg.Text() or cfg.Text or ""
                local ok = CopyText(txt)
                BuildIcon(ic, "check", 14)
                task.delay(1.4, function()
                    if ic.Parent then
                        BuildIcon(ic, "copy", 14)
                    end
                end)
                if cfg.Notify ~= false then
                    if ok then
                        Window:Notify({ Title = "Copiado", Content = cfg.Title or "Texto copiado", Type = "success", Duration = 2.5 })
                    else
                        Window:Notify({ Title = "No se pudo copiar", Content = "Tu ejecutor no soporta el portapapeles", Type = "warning", Duration = 3 })
                    end
                end
                Safe(cfg.Callback, ok)
            end)
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Code(cfg)
            cfg = cfg or {}
            local text = cfg.Code or cfg.Text or ""
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 36)
            local cb = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(30, 30),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Parent = row,
            })
            Corner(cb, 8)
            Stroke(cb, 0.9)
            local ch = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = cb })
            BuildIcon(ch, "copy", 13)
            Hover(cb, Theme.Bg, Color3.fromHex("#111113"))
            local box = New("Frame", {
                BackgroundColor3 = Color3.fromHex("#050506"),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2,
                Parent = f,
            })
            Corner(box, 8)
            Stroke(box, 0.93)
            New("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = box,
            })
            local code = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = text,
                Font = Fonts.Mono,
                TextSize = 13,
                TextColor3 = Color3.fromHex("#d0d3d9"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Parent = box,
            })
            cb.MouseButton1Click:Connect(function()
                local ok = CopyText(code.Text)
                Safe(cfg.OnCopy)
                BuildIcon(ch, "check", 13)
                task.delay(1.4, function()
                    if ch.Parent then
                        BuildIcon(ch, "copy", 13)
                    end
                end)
                if ok then
                    Window:Notify({ Title = "Código copiado", Type = "success", Duration = 2.5 })
                else
                    Window:Notify({ Title = "No se pudo copiar", Content = "Tu ejecutor no soporta el portapapeles", Type = "warning", Duration = 3 })
                end
            end)
            local obj = {}
            function obj:SetCode(t)
                code.Text = t
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Toggle(cfg)
            cfg = cfg or {}
            local checkbox = cfg.Type == "Checkbox"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, (checkbox and 20 or 32) + (cfg.Key ~= nil and 82 or 0), "TextButton")
            local state = (cfg.Value == true) or (cfg.Default == true)
            local obj = {}
            local render
            if checkbox then
                local box = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Parent = row,
                })
                Corner(box, 4)
                local bst = Stroke(box, 0.7, 1.4)
                local ch = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = box })
                BuildIcon(ch, "check", 10)
                for _, d in ipairs(ch:GetDescendants()) do
                    if d:IsA("ImageLabel") then
                        d.ImageColor3 = Theme.Bg
                    elseif d:IsA("Frame") then
                        d.BackgroundColor3 = Theme.Bg
                    end
                end
                ch.Visible = false
                render = function(anim)
                    local t = anim and 0.15 or 0
                    Tween(box, t, { BackgroundColor3 = state and Theme.Accent or Theme.Bg })
                    Tween(bst, t, { Transparency = state and 1 or 0.7 })
                    ch.Visible = state
                end
            else
                local track = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(30, 16),
                    BackgroundColor3 = Theme.Off,
                    BorderSizePixel = 0,
                    Parent = row,
                })
                Corner(track, 8)
                local knob = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 2, 0.5, 0),
                    Size = UDim2.fromOffset(11, 11),
                    BackgroundColor3 = Color3.fromHex("#9298a5"),
                    BorderSizePixel = 0,
                    Parent = track,
                })
                Corner(knob, 6)
                local pressed = false
                render = function(anim)
                    local t = anim and 0.18 or 0
                    local w = pressed and 14 or 11
                    Tween(track, t, { BackgroundColor3 = state and Theme.Accent or Theme.Off })
                    Tween(knob, t, {
                        Size = UDim2.fromOffset(w, 11),
                        Position = state and UDim2.new(0, 28 - w, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                        BackgroundColor3 = state and Theme.Bg or Color3.fromHex("#9298a5"),
                        }, Enum.EasingStyle.Back)
                end
                f.MouseButton1Down:Connect(function()
                    pressed = true
                    render(true)
                end)
                local function release()
                    if pressed then
                        pressed = false
                        render(true)
                    end
                end
                f.MouseButton1Up:Connect(release)
                f.MouseLeave:Connect(release)
            end
            if cfg.Key ~= nil then
                local key = ToKey(cfg.Key)
                local listening = false
                local kb = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, checkbox and -26 or -40, 0.5, 0),
                    Size = UDim2.fromOffset(72, 26),
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Text,
                    Text = "",
                    Parent = row,
                })
                Corner(kb, 8)
                Stroke(kb, 0.9)
                FitLabel(kb, 9)
                local function kref()
                    kb.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                end
                kref()
                kb.MouseButton1Click:Connect(function()
                    listening = true
                    kref()
                end)
                Conn(UserInputService.InputBegan, function(input, gp)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                            listening = false
                            kref()
                        end
                        return
                    end
                    if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                        obj:Set(not state)
                    end
                end)
            end
            render(false)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            function obj:Set(v, silent)
                state = v and true or false
                render(true)
                if not silent then
                    Safe(cfg.Callback, state)
                end
            end
            function obj:Get()
                return state
            end
            f.MouseButton1Click:Connect(function()
                obj:Set(not state)
            end)
            if state then
                Safe(cfg.Callback, state)
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Slider(cfg)
            cfg = cfg or {}
            local vt = type(cfg.Value) == "table" and cfg.Value or {}
            local min, max, step = vt.Min or cfg.Min or 0, vt.Max or cfg.Max or 100, cfg.Step or 1
            local suffix = cfg.Suffix or ""
            local value = math.clamp(vt.Default or (type(cfg.Value) == "number" and cfg.Value) or cfg.Default or min, min, max)
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 56)
            local valLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(56, 18),
                BackgroundTransparency = 1,
                Font = Fonts.Medium,
                TextSize = 13,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = row,
            })
            local hit = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 20),
                LayoutOrder = 2,
                Parent = f,
            })
            local track = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = Theme.Off,
                BorderSizePixel = 0,
                Parent = hit,
            })
            Corner(track, 3)
            local fill = New("Frame", {
                Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = track,
            })
            Corner(fill, 3)
            local knob = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(13, 13),
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = track,
            })
            Corner(knob, 100)
            local bubble = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 0, -8),
                Size = UDim2.fromOffset(40, 18),
                BackgroundColor3 = Theme.Text,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = knob,
            })
            Corner(bubble, 6)
            local bubbleText = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Font = Fonts.Bold,
                TextSize = 10,
                TextColor3 = Theme.Bg,
                TextTransparency = 1,
                ZIndex = 5,
                Parent = bubble,
            })
            local obj = {}
            local function fmt(v)
                return tostring(math.floor(v * 100 + 0.5) / 100) .. suffix
            end
            local function render(anim)
                local r = (max == min) and 0 or (value - min) / (max - min)
                if anim then
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                else
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                end
                valLabel.Text = fmt(value)
                bubbleText.Text = fmt(value)
            end
            local function setValue(v, silent)
                v = math.floor((v - min) / step + 0.5) * step + min
                v = math.clamp(v, min, max)
                local changed = v ~= value
                value = v
                render(true)
                if changed and not silent then
                    Safe(cfg.Callback, value)
                end
            end
            render(false)
            local function fromX(x)
                local r = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                setValue(min + r * (max - min))
            end
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(hit, bg)
            local scroller = self.Scroller
            local dragging = false
            hit.InputBegan:Connect(function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                    then
                    dragging = true
                    scroller.ScrollingEnabled = false
                    Tween(knob, 0.12, { Size = UDim2.fromOffset(17, 17) }, Enum.EasingStyle.Back)
                    Tween(bubble, 0.12, { BackgroundTransparency = 0 })
                    Tween(bubbleText, 0.12, { TextTransparency = 0 })
                    SinkOn()
                    fromX(input.Position.X)
                    local c
                    c = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                            scroller.ScrollingEnabled = true
                            Tween(knob, 0.16, { Size = UDim2.fromOffset(13, 13) })
                            Tween(bubble, 0.16, { BackgroundTransparency = 1 })
                            Tween(bubbleText, 0.16, { TextTransparency = 1 })
                            SinkOff()
                            c:Disconnect()
                        end
                    end)
                end
            end)
            Conn(UserInputService.InputChanged, function(input)
                if
                    dragging
                    and (
                        input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch
                    )
                    then
                    fromX(input.Position.X)
                end
            end)
            function obj:Set(v, silent)
                setValue(v, silent)
            end
            function obj:Get()
                return value
            end
            function obj:SetMin(v)
                min = v
                setValue(value, true)
            end
            function obj:SetMax(v)
                max = v
                setValue(value, true)
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Input(cfg)
            cfg = cfg or {}
            local multi = cfg.Multiline == true or cfg.Type == "Textarea"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, multi and 0 or 130)
            local box = New("TextBox", {
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Text = cfg.Value or cfg.Default or "",
                PlaceholderText = cfg.Placeholder or "...",
                PlaceholderColor3 = Theme.Muted,
                Font = Fonts.Body,
                TextSize = 13,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            if multi then
                box.Size = UDim2.new(1, 0, 0, cfg.Height or 74)
                box.MultiLine = true
                box.TextWrapped = true
                box.TextYAlignment = Enum.TextYAlignment.Top
                box.LayoutOrder = 2
                box.Parent = f
                New("UIPadding", {
                    PaddingTop = UDim.new(0, 7),
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 9),
                    PaddingRight = UDim.new(0, 9),
                    Parent = box,
                })
            else
                box.AnchorPoint = Vector2.new(1, 0.5)
                box.Position = UDim2.new(1, 0, 0.5, 0)
                box.Size = UDim2.fromOffset(130, 26)
                box.TextTruncate = Enum.TextTruncate.AtEnd
                box.Parent = row
                New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })
            end
            Corner(box, 8)
            local st = Stroke(box, 0.9)
            box.Focused:Connect(function()
                Tween(st, 0.12, { Transparency = 0.45 })
            end)
            box.FocusLost:Connect(function(enter)
                if cfg.Numeric then
                    box.Text = box.Text:gsub("[^%d%.%-]", "")
                end
                Tween(st, 0.16, { Transparency = 0.9 })
                Safe(cfg.Callback, box.Text, enter)
            end)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            local obj = {}
            function obj:Set(t)
                box.Text = t
            end
            function obj:Get()
                return box.Text
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Keybind(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 86)
            local key = ToKey(cfg.Value or cfg.Default)
            local listening = false
            local btn = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(86, 26),
                AutoButtonColor = false,
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Font = Fonts.Medium,
                TextSize = 13,
                TextColor3 = Theme.Text,
                Text = "",
                Parent = row,
            })
            Corner(btn, 8)
            local st = Stroke(btn, 0.9)
            FitLabel(btn, 9)
            local function refresh()
                btn.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                Tween(st, 0.12, { Transparency = listening and 0.4 or 0.9 })
            end
            refresh()
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            btn.MouseButton1Click:Connect(function()
                if cfg.CanChange == false then
                    return
                end
                listening = true
                refresh()
            end)
            Conn(UserInputService.InputBegan, function(input, gp)
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                        listening = false
                        refresh()
                        Safe(cfg.OnChange, key)
                    end
                    return
                end
                if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                    Safe(cfg.Callback, key)
                end
            end)
            local obj = {}
            function obj:Set(k)
                key = k
                refresh()
            end
            function obj:Get()
                return key
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Dropdown(cfg)
            cfg = cfg or {}
            local values = cfg.Values or {}
            local multi = cfg.Multi == true
            local selected = {}
            local function setDefault(d)
                selected = {}
                if type(d) == "table" then
                    for _, v in ipairs(d) do
                        selected[v] = true
                    end
                elseif d ~= nil then
                    selected[d] = true
                end
            end
            setDefault(cfg.Value ~= nil and cfg.Value or cfg.Default)
            local searchable = cfg.SearchBarEnabled
            if searchable == nil then
                searchable = cfg.Searchable
            end
            if searchable == nil then
                searchable = #values > 8
            end
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 160, "TextButton")
            local valLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -22, 0.5, 0),
                Size = UDim2.fromOffset(136, 20),
                BackgroundTransparency = 1,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            local chev = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Parent = row,
            })
            BuildIcon(chev, "chevron")
            local search = New("TextBox", {
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 30),
                Text = "",
                PlaceholderText = "Buscar...",
                PlaceholderColor3 = Theme.Muted,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                LayoutOrder = 2,
                Parent = f,
            })
            Corner(search, 8)
            Stroke(search, 0.9)
            New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), Parent = search })
            local list = New("ScrollingFrame", {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = Theme.Text,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ClipsDescendants = true,
                Visible = false,
                LayoutOrder = 3,
                Parent = f,
            })
            New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
            local obj = {}
            local open = false
            local query = ""
            local function listValues()
                local out = {}
                for _, v in ipairs(values) do
                    if selected[v] then
                        table.insert(out, v)
                    end
                end
                return out
            end
            local function updateLabel()
                local l = listValues()
                valLabel.Text = (#l == 0) and (cfg.Placeholder or "Seleccionar") or table.concat(l, ", ")
                valLabel.TextColor3 = (#l == 0) and Theme.Sub or Theme.Text
            end
            local function fire()
                if multi then
                    Safe(cfg.Callback, listValues())
                else
                    Safe(cfg.Callback, listValues()[1])
                end
            end
            local function visibleCount()
                local c = 0
                for _, v in ipairs(values) do
                    if query == "" or string.find(string.lower(tostring(v)), query, 1, true) then
                        c = c + 1
                    end
                end
                return c
            end
            local function height()
                return math.min(math.max(visibleCount(), 1) * 33, 165)
            end
            local rebuild
            rebuild = function()
                for _, c in ipairs(list:GetChildren()) do
                    if c:IsA("TextButton") then
                        c:Destroy()
                    end
                end
                local idx = 0
                for _, v in ipairs(values) do
                    if query == "" or string.find(string.lower(tostring(v)), query, 1, true) then
                        idx = idx + 1
                        local on = selected[v] == true
                        local b = New("TextButton", {
                            Text = tostring(v),
                            AutoButtonColor = false,
                            Size = UDim2.new(1, -4, 0, 30),
                            BackgroundColor3 = on and Color3.fromHex("#1d1e22") or Theme.Bg,
                            BorderSizePixel = 0,
                            Font = on and Fonts.Bold or Fonts.Body,
                            TextSize = 14,
                            TextColor3 = on and Theme.Text or Theme.Sub,
                            LayoutOrder = idx,
                            Parent = list,
                        })
                        Corner(b, 7)
                        b.MouseEnter:Connect(function()
                            if not selected[v] then
                                Tween(b, 0.1, { BackgroundColor3 = Color3.fromHex("#111113") })
                            end
                        end)
                        b.MouseLeave:Connect(function()
                            if not selected[v] then
                                Tween(b, 0.1, { BackgroundColor3 = Theme.Bg })
                            end
                        end)
                        b.MouseButton1Click:Connect(function()
                            if multi then
                                selected[v] = not selected[v] or nil
                            elseif cfg.AllowNone and selected[v] then
                                selected = {}
                            else
                                selected = { [v] = true }
                            end
                            updateLabel()
                            rebuild()
                            fire()
                            if not multi then
                                obj:Close()
                            end
                        end)
                    end
                end
                if open then
                    Tween(list, 0.12, { Size = UDim2.new(1, 0, 0, height()) })
                end
            end
            function obj:Open()
                open = true
                list.Visible = true
                search.Visible = searchable
                Tween(list, 0.2, { Size = UDim2.new(1, 0, 0, height()) })
                Tween(chev, 0.2, { Rotation = 180 })
            end
            function obj:Close()
                open = false
                Tween(list, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                Tween(chev, 0.18, { Rotation = 0 })
                task.delay(0.19, function()
                    if not open then
                        list.Visible = false
                        search.Visible = false
                    end
                end)
            end
            function obj:Set(v, silent)
                setDefault(v)
                updateLabel()
                rebuild()
                if not silent then
                    fire()
                end
            end
            function obj:Get()
                if multi then
                    return listValues()
                end
                return listValues()[1]
            end
            function obj:Refresh(newValues, keep)
                values = newValues or {}
                if not keep then
                    selected = {}
                end
                updateLabel()
                rebuild()
            end
            obj.Select = function(_, v, silent)
                obj:Set(v, silent)
            end
            search:GetPropertyChangedSignal("Text"):Connect(function()
                query = string.lower(search.Text)
                rebuild()
            end)
            updateLabel()
            rebuild()
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(f, bg)
            f.MouseButton1Click:Connect(function()
                if open then
                    obj:Close()
                else
                    obj:Open()
                end
            end)
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:ColorPicker(cfg)
            cfg = cfg or {}
            local color = cfg.Default or Color3.fromRGB(255, 255, 255)
            local h, s, v = color:ToHSV()
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 48, "TextButton")
            local swatch = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(40, 22),
                BackgroundColor3 = color,
                BorderSizePixel = 0,
                Parent = row,
            })
            Corner(swatch, 6)
            Stroke(swatch, 0.7)
            local PH = 120
            local panel = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                Visible = false,
                Active = true,
                LayoutOrder = 2,
                Parent = f,
            })
            local sv = New("Frame", {
                Size = UDim2.new(1, -30, 0, 120),
                BackgroundColor3 = Color3.fromHSV(h, 1, 1),
                BorderSizePixel = 0,
                Parent = panel,
            })
            Corner(sv, 8)
            local white = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                Parent = sv,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 8) }),
                    New("UIGradient", {
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0),
                            NumberSequenceKeypoint.new(1, 1),
                        }),
                    }),
            })
            local black = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BorderSizePixel = 0,
                Parent = sv,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 8) }),
                    New("UIGradient", {
                        Rotation = 90,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1),
                            NumberSequenceKeypoint.new(1, 0),
                        }),
                    }),
            })
            local svCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = sv,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Theme.Text, Thickness = 2 }) })
            local hue = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(20, 120),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                Parent = panel,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    New("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                            ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
                        }),
                    }),
            })
            local hueCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(1, 4, 0, 5),
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = hue,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.5, Thickness = 1 }) })
            local hex = New("TextBox", {
                Position = UDim2.fromOffset(0, 128),
                Size = UDim2.fromOffset(110, 30),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Font = Fonts.Mono,
                TextSize = 13,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                Parent = panel,
            })
            Corner(hex, 7)
            Stroke(hex, 0.9)
            local obj = {}
            local function tohex(c)
                return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
            end
            local function apply(silent)
                color = Color3.fromHSV(h, s, v)
                swatch.BackgroundColor3 = color
                sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                svCursor.Position = UDim2.fromScale(s, 1 - v)
                hueCursor.Position = UDim2.fromScale(0.5, h)
                hex.Text = tohex(color)
                if not silent then
                    Safe(cfg.Callback, color)
                end
            end
            apply(true)
            AreaPicker(sv, 24, self.Scroller, function(x, y)
                s = x
                v = 1 - y
                apply()
            end)
            AreaPicker(hue, 24, self.Scroller, function(_, y)
                h = math.clamp(y, 0, 0.999)
                apply()
            end)
            hex.FocusLost:Connect(function()
                local r, g, b = hex.Text:match("^#?(%x%x)(%x%x)(%x%x)$")
                if r then
                    color = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
                    h, s, v = color:ToHSV()
                    apply()
                else
                    hex.Text = tohex(color)
                end
            end)
            local open = false
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(f, bg)
            f.MouseButton1Click:Connect(function()
                open = not open
                if open then
                    panel.Visible = true
                    Tween(panel, 0.22, { Size = UDim2.new(1, 0, 0, PH + 38) })
                else
                    Tween(panel, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.19, function()
                        if not open then
                            panel.Visible = false
                        end
                    end)
                end
            end)
            function obj:Set(c, silent)
                color = c
                h, s, v = c:ToHSV()
                apply(silent)
            end
            function obj:Get()
                return color
            end
            function obj:Update(c, silent)
                obj:Set(c, silent)
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        Tab.Colorpicker = Tab.ColorPicker
        function Tab:ToggleKeybind(cfg)
            cfg = cfg or {}
            cfg.Key = cfg.Key or "G"
            return Tab.Toggle(self, cfg)
        end
        function Tab:ButtonKeybind(cfg)
            cfg = cfg or {}
            cfg.Key = cfg.Key or "H"
            return Tab.Button(self, cfg)
        end
        function Tab:Image(cfg)
            cfg = type(cfg) == "string" and { Image = cfg } or cfg or {}
            self._order = self._order + 1
            local ratio = 16 / 9
            if type(cfg.AspectRatio) == "string" then
                local a, b = cfg.AspectRatio:match("^(%d+):(%d+)$")
                if a then
                    ratio = tonumber(a) / tonumber(b)
                end
            elseif type(cfg.AspectRatio) == "number" then
                ratio = cfg.AspectRatio
            end
            local img = New("ImageLabel", {
                BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 120),
                Image = "",
                ScaleType = Enum.ScaleType.Crop,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            Corner(img, cfg.Radius or 12)
            Stroke(img, 0.92)
            SetImage(img, cfg.Image)
            img:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local w = img.AbsoluteSize.X
                local sc = UIS.Scale
                if w > 0 then
                    local h = math.floor(w / sc / ratio)
                    if math.abs(img.Size.Y.Offset - h) > 1 then
                        img.Size = UDim2.new(1, 0, 0, h)
                    end
                end
            end)
            return {
                Set = function(_, src)
                    SetImage(img, src)
                end,
                Destroy = function()
                    img:Destroy()
                end,
            }
        end
        function Tab:Gallery(cfg)
            cfg = cfg or {}
            self._order = self._order + 1
            local items = cfg.Items or {}
            local tile = cfg.TileSize or 92
            local radius = cfg.Radius or 14
            local picked = Color3.fromRGB(144, 238, 144)
            if typeof(cfg.SelectedColor) == "Color3" then
                picked = cfg.SelectedColor
            end
            local selected = tonumber(cfg.Selected) or 1
            local box = New("Frame", {
                Name = "Gallery",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            New("UIGridLayout", {
                CellSize = UDim2.fromOffset(tile, tile + 22),
                CellPadding = UDim2.fromOffset(10, 8),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = box,
            })
            New("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = box })
            local cells = {}
            local obj = {}
            local function refresh()
                for i, c in ipairs(cells) do
                    local on = i == selected
                    c.stroke.Color = on and picked or Color3.fromRGB(255, 255, 255)
                    c.stroke.Transparency = on and 0 or 0.8
                    c.stroke.Thickness = on and 3 or 1.5
                    c.label.TextColor3 = on and picked or Theme.Sub
                end
            end
            function obj:Select(i, silent)
                i = tonumber(i)
                if not i or not items[i] then
                    return
                end
                selected = i
                refresh()
                if not silent then
                    items[i]._fired = true
                    Safe(cfg.Callback, i, items[i])
                end
            end
            function obj:Get()
                return selected
            end
            function obj:Destroy()
                box:Destroy()
            end
            for i, item in ipairs(items) do
                if type(item) ~= "table" then
                    item = { Image = item }
                    items[i] = item
                end
                local cell = New("Frame", { BackgroundTransparency = 1, LayoutOrder = i, Parent = box })
                local img = New("ImageButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Element,
                    BorderSizePixel = 0,
                    Size = UDim2.fromOffset(tile, tile),
                    Image = "",
                    ScaleType = Enum.ScaleType.Crop,
                    Parent = cell,
                })
                Corner(img, radius)
                local stroke = New("UIStroke", {
                    Color = Color3.fromRGB(255, 255, 255),
                    Transparency = 0.8,
                    Thickness = 1.5,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Parent = img,
                })
                local label = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, tile + 4),
                    Size = UDim2.new(1, 0, 0, 16),
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Sub,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(item.Name or ("#" .. i)),
                    Parent = cell,
                })
                cells[i] = { stroke = stroke, label = label }
                local rawId = tostring(item.Image or ""):match("^%s*(%d+)%s*$")
                if rawId then
                    img.Image = "rbxthumb://type=Asset&id=" .. rawId .. "&w=150&h=150"
                end
                LoadImageId(item.Image, function(url)
                    item.Url = url
                    if img.Parent and not (rawId and tostring(url):find("^rbxthumb://")) then
                        SetImage(img, url)
                    end
                    if item._fired and selected == i then
                        Safe(cfg.Callback, i, item)
                    end
                end)
                img.Activated:Connect(function()
                    obj:Select(i)
                end)
            end
            refresh()
            return obj
        end
        function Tab:Group(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            self._order = self._order + 1
            local opened = cfg.Opened ~= false
            local wrap = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            table.insert(self._slots, { slot = wrap })
            New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
            local head = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 44),
                LayoutOrder = 1,
                Parent = wrap,
            })
            local hbg = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0,
                ZIndex = 0,
                Parent = head,
            })
            Corner(hbg, ER)
            Stroke(hbg, 0.92)
            local hasIcon = false
            if cfg.Icon then
                local ic = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 12, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Theme.Text,
                    Parent = head,
                })
                if ApplyIcon(ic, cfg.Icon) then
                    hasIcon = true
                else
                    ic:Destroy()
                end
            end
            local gl = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, hasIcon and 36 or 12, 0, 0),
                Size = UDim2.new(1, -(hasIcon and 64 or 40), 1, 0),
                Text = cfg.Title or "Grupo",
                Font = Fonts.Medium,
                TextSize = 16,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = head,
            })
            local chevH = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Rotation = opened and 180 or 0,
                Parent = head,
            })
            BuildIcon(chevH, "chevron")
            HoverEl(head, hbg, Theme.Element, Theme.ElementHover)
            AttachGlow(head, hbg)
            local content = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2,
                Visible = opened,
                Parent = wrap,
            })
            New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = content })
            local layout = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = content,
            })
            local G = { _order = 0, Page = content, Scroller = self.Scroller, _slots = {} }
            AttachElements(G)
            local busyG = false
            local function setOpen(o)
                if busyG or o == opened then
                    return
                end
                busyG = true
                opened = o
                Tween(chevH, 0.2, { Rotation = o and 180 or 0 })
                if o then
                    content.AutomaticSize = Enum.AutomaticSize.None
                    content.Size = UDim2.new(1, 0, 0, 0)
                    content.ClipsDescendants = true
                    content.Visible = true
                    task.wait()
                    Tween(content, 0.22, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y) })
                    task.delay(0.24, function()
                        content.AutomaticSize = Enum.AutomaticSize.Y
                        content.Size = UDim2.new(1, 0, 0, 0)
                        content.ClipsDescendants = false
                        busyG = false
                    end)
                else
                    local hgt = content.AbsoluteSize.Y
                    content.AutomaticSize = Enum.AutomaticSize.None
                    content.Size = UDim2.new(1, 0, 0, hgt)
                    content.ClipsDescendants = true
                    Tween(content, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.21, function()
                        content.Visible = false
                        busyG = false
                    end)
                end
            end
            head.MouseButton1Click:Connect(function()
                setOpen(not opened)
            end)
            G.Open = function()
                setOpen(true)
            end
            G.Close = function()
                setOpen(false)
            end
            G.Destroy = function()
                wrap:Destroy()
            end
            G.SetTitle = function(_, t)
                gl.Text = t
            end
            return G
        end
    end
    local function CreateTab(cfg, parent, nextOrder)
        cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
        local Tab = { _order = 0, Selected = false, Locked = cfg.Locked == true, _slots = {}, _tok = 0 }
        local btn = New("TextButton", {
            Name = cfg.Title or "Tab",
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, cfg.Desc and 54 or 42),
            LayoutOrder = (nextOrder or NextOrder)(),
            Parent = parent or TabList,
        })
        local TabBg = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = btn,
        })
        Corner(TabBg, 10)
        New("UIGradient", {
            Rotation = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.45, 0.35),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = TabBg,
        })
        local chip, iconImg
        local hasIcon = false
        if cfg.Icon then
            chip = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                BackgroundColor3 = Theme.Text,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = btn,
            })
            Corner(chip, 9)
            iconImg = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(18, 18),
                ImageColor3 = Theme.Sub,
                ZIndex = 2,
                Parent = chip,
            })
            if ApplyIcon(iconImg, cfg.Icon) then
                hasIcon = true
            else
                chip:Destroy()
                chip, iconImg = nil, nil
            end
        end
        local labelX = hasIcon and 52 or 18
        local labelY = cfg.Desc and 8 or 0
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, labelX, 0, labelY),
            Size = UDim2.new(1, -(labelX + 8), 0, cfg.Desc and 20 or 42),
            Text = cfg.Title or "Tab",
            Font = Fonts.Medium,
            TextSize = 15,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = btn,
        })
        FitLabel(label, 11)
        if cfg.Desc then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, labelX, 0, 28),
                Size = UDim2.new(1, -(labelX + 8), 0, 16),
                Text = cfg.Desc,
                Font = Fonts.Body,
                TextSize = 12,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 2,
                Parent = btn,
            })
        end
        local Page = New("ScrollingFrame", {
            Name = cfg.Title or "Page",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Text,
            ScrollBarImageTransparency = 0.85,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = Pages,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 30),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 12),
            Parent = Page,
        })
        New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page })
        if cfg.ShowTabTitle then
            Tab._order = Tab._order + 1
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 30),
                Text = cfg.Title or "",
                RichText = true,
                Font = Fonts.Serif,
                TextSize = 26,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = Tab._order,
                Parent = Page,
            })
        end
        Tab.Page = Page
        Tab.Scroller = Page
        function Tab:_Select()
            if self.Selected then
                return
            end
            self.Selected = true
            Tween(TabBg, 0.2, { BackgroundTransparency = 0.86 })
            Tween(label, 0.15, { TextColor3 = Theme.Text, Position = UDim2.new(0, labelX, 0, labelY) })
            if chip then
                Tween(iconImg, 0.15, { ImageColor3 = Theme.Text })
            end
            self._tok = self._tok + 1
            local tok = self._tok
            local list = self._slots
            local ENTER_MAX = 10
            for i, e in ipairs(list) do
                if e.inner then
                    Stop(e.inner)
                    e.inner.Position = i <= ENTER_MAX and UDim2.fromOffset(28, 0) or UDim2.fromOffset(0, 0)
                end
            end
            Page.Visible = true
            for i, e in ipairs(list) do
                if i <= ENTER_MAX and e.inner then
                    task.delay((i - 1) * 0.03, function()
                        if self._tok ~= tok or not e.slot.Parent then
                            return
                        end
                        Tween(e.inner, 0.32, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
                    end)
                end
            end
        end
        function Tab:_Deselect()
            if not self.Selected then
                return
            end
            self.Selected = false
            self._tok = self._tok + 1
            for _, e in ipairs(self._slots) do
                if e.inner then
                    Stop(e.inner)
                    e.inner.Position = UDim2.fromOffset(0, 0)
                end
            end
            Tween(TabBg, 0.15, { BackgroundTransparency = 1 })
            Tween(label, 0.15, { TextColor3 = Theme.Sub })
            if chip then
                Tween(chip, 0.15, { BackgroundTransparency = 1 })
                Tween(iconImg, 0.15, { ImageColor3 = Theme.Sub })
            end
            Page.Visible = false
        end
        function Tab:Select()
            SelectTab(self)
        end
        function Tab:SetTitle(t)
            label.Text = t
        end
        function Tab:Lock()
            Tab.Locked = true
            Tween(label, 0.15, { TextTransparency = 0.55 })
        end
        function Tab:Unlock()
            Tab.Locked = false
            Tween(label, 0.15, { TextTransparency = 0 })
        end
        function Tab:Destroy()
            for i, t in ipairs(Window.Tabs) do
                if t == Tab then
                    table.remove(Window.Tabs, i)
                    break
                end
            end
            btn:Destroy()
            Page:Destroy()
        end
        btn.MouseEnter:Connect(function()
            if not Tab.Selected then
                Tween(TabBg, 0.14, { BackgroundTransparency = 0.95 })
                Tween(label, 0.12, { Position = UDim2.new(0, labelX + 2, 0, labelY), TextColor3 = Theme.Text })
            end
        end)
        btn.MouseLeave:Connect(function()
            if not Tab.Selected then
                Tween(TabBg, 0.18, { BackgroundTransparency = 1 })
                Tween(label, 0.12, { Position = UDim2.new(0, labelX, 0, labelY), TextColor3 = Theme.Sub })
            end
        end)
        AttachGlow(btn, TabBg)
        btn.MouseButton1Click:Connect(function()
            if Tab.Locked then
                return
            end
            SelectTab(Tab)
        end)
        AttachElements(Tab)
        if Tab.Locked then
            Tab:Lock()
        end
        table.insert(Window.Tabs, Tab)
        if #Window.Tabs == 1 then
            task.defer(function()
                SelectTab(Tab)
            end)
        end
        return Tab
    end
    function Window:Tab(cfg)
        return CreateTab(cfg)
    end
    function Window:SelectTab(t)
        if type(t) == "number" then
            t = Window.Tabs[t]
        end
        if t then
            SelectTab(t)
        end
    end
    function Window:Open()
        Window:Restore()
    end
    function Window:Close()
        Window:Minimize()
    end
    function Window:Toggle()
        if Window.Hidden then
            Window:Restore()
        else
            Window:Minimize()
        end
    end
    function Window:ToggleFullscreen()
        Window:ToggleMaximize()
    end
    function Window:SetToggleKey(k)
        ToggleKey = k
    end
    function Window:SetSize(u)
        Root.Size = u
        Fit()
    end
    function Window:OnOpen(cb)
        table.insert(Window._cb.Open, cb)
    end
    function Window:OnClose(cb)
        table.insert(Window._cb.Close, cb)
    end
    function Window:OnDestroy(cb)
        table.insert(Window._cb.Destroy, cb)
    end
    function Window:LockAll()
        for _, t in ipairs(Window.Tabs) do
            t:Lock()
        end
    end
    function Window:UnlockAll()
        for _, t in ipairs(Window.Tabs) do
            t:Unlock()
        end
    end
    function Window:Divider()
        local h = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 10),
            LayoutOrder = NextOrder(),
            Parent = TabList,
        })
        New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, 0),
            Size = UDim2.new(1, -12, 0, 1),
            BackgroundColor3 = Theme.Border,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            Parent = h,
        })
        return { Destroy = function() h:Destroy() end }
    end
    function Window:Section(cfg)
        cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
        local opened = cfg.Opened ~= false
        local Section = {}
        local secOrder = 0
        local function nextTab()
            secOrder = secOrder + 1
            return secOrder
        end
        local wrap = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = NextOrder(),
            Parent = TabList,
        })
        New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
        local head = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
            LayoutOrder = 1,
            Parent = wrap,
        })
        local lx = 6
        if cfg.Icon then
            local ii = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 6, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                ImageColor3 = Theme.Sub,
                Parent = head,
            })
            if ApplyIcon(ii, cfg.Icon) then
                lx = 26
            else
                ii:Destroy()
            end
        end
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, lx, 0, 0),
            Size = UDim2.new(1, -(lx + 28), 1, 0),
            Text = string.upper(cfg.Title or "Sección"),
            Font = Fonts.Label,
            TextSize = 12,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = head,
        })
        FitLabel(label, 9)
        local chev = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            Rotation = opened and 0 or -90,
            Parent = head,
        })
        BuildIcon(chev, "chevron", 12)
        for _, d in ipairs(chev:GetDescendants()) do
            if d:IsA("ImageLabel") then
                d.ImageColor3 = Theme.Sub
            elseif d:IsA("Frame") then
                d.BackgroundColor3 = Theme.Sub
            end
        end
        head.MouseEnter:Connect(function()
            Tween(label, 0.12, { TextColor3 = Theme.Text })
        end)
        head.MouseLeave:Connect(function()
            Tween(label, 0.16, { TextColor3 = Theme.Sub })
        end)
        local content = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2,
            Visible = opened,
            Parent = wrap,
        })
        local layout = New("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = content,
        })
        local busySec = false
        local function setOpen(o)
            if busySec or o == opened then
                return
            end
            busySec = true
            opened = o
            Tween(chev, 0.2, { Rotation = o and 0 or -90 })
            if o then
                content.AutomaticSize = Enum.AutomaticSize.None
                content.Size = UDim2.new(1, 0, 0, 0)
                content.ClipsDescendants = true
                content.Visible = true
                task.wait()
                Tween(content, 0.24, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y) }, Enum.EasingStyle.Quint)
                task.delay(0.26, function()
                    content.AutomaticSize = Enum.AutomaticSize.Y
                    content.Size = UDim2.new(1, 0, 0, 0)
                    content.ClipsDescendants = false
                    busySec = false
                end)
            else
                local hgt = content.AbsoluteSize.Y / math.max(UIS.Scale, 0.01)
                content.AutomaticSize = Enum.AutomaticSize.None
                content.Size = UDim2.new(1, 0, 0, hgt)
                content.ClipsDescendants = true
                Tween(content, 0.2, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint)
                task.delay(0.22, function()
                    content.Visible = false
                    busySec = false
                end)
            end
        end
        head.MouseButton1Click:Connect(function()
            setOpen(not opened)
        end)
        function Section:Tab(c)
            return CreateTab(c, content, nextTab)
        end
        function Section:Open()
            setOpen(true)
        end
        function Section:Close()
            setOpen(false)
        end
        function Section:Toggle()
            setOpen(not opened)
        end
        function Section:IsOpen()
            return opened
        end
        function Section:SetTitle(t)
            label.Text = string.upper(t or "")
        end
        function Section:Destroy()
            wrap:Destroy()
        end
        return Section
    end
    task.defer(function()
        FadeIn(0.35)
    end)
    return Window
end
return Library
