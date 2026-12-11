-- services
local plrs = game:GetService("Players")
local rs = game:GetService("RunService")
local ts = game:GetService("TeleportService")
local uis = game:GetService("UserInputService")
local vim = game:GetService("VirtualInputManager")
local rep = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local lp = plrs.LocalPlayer

-- globals
_G.HitboxSize = 5
_G.HitboxEnabled = false
_G.ThemeColor = Color3.fromRGB(115, 190, 255)
_G.ESP = false
_G.InfJ = false
_G.Noclip = false
_G.AutoClick = false
_G.DmgMult = false
_G.DmgVal = 1
-- hook (Damage multiplier)
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if method == "FireServer" then
        local req = tostring(self)
        if _G.DmgMult and (req:find("Damage") or req:find("Hit")) then
            for _ = 1, (_G.DmgVal - 1) do 
                old(self, unpack(args)) 
            end
        end
    end
    return old(self, ...)
end)

-- clicker thread
task.spawn(function()
    while task.wait(0.1) do
        if _G.AutoClick then
            vim:SendMouseButtonEvent(0,0,0,true,game,0)
            task.wait(0.05)
            vim:SendMouseButtonEvent(0,0,0,false,game,0)
        end
    end
end)


-- North UI: standalone interface
local TweenService = game:GetService("TweenService")
local accent = Color3.fromRGB(115,190,255)
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local function round(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r or 8)}) end
local root=make("ScreenGui",CoreGui,{Name="NorthGUI",ResetOnSpawn=false})
local panel=make("Frame",root,{Size=UDim2.fromOffset(610,440),Position=UDim2.new(.5,-305,.5,-220),BackgroundColor3=Color3.fromRGB(13,17,25),BorderSizePixel=0})
round(panel,14)
local function text(parent,label,size,pos,sz)
    return make("TextLabel",parent,{Text=label,Size=size,Position=pos,BackgroundTransparency=1,TextColor3=Color3.fromRGB(226,235,247),Font=Enum.Font.GothamMedium,TextSize=sz or 14,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,label,size,pos,fn)
    local b=make("TextButton",parent,{Text=label,Size=size,Position=pos or UDim2.new(),BackgroundColor3=Color3.fromRGB(30,42,58),TextColor3=Color3.fromRGB(226,235,247),Font=Enum.Font.GothamMedium,TextSize=13,AutoButtonColor=true,BorderSizePixel=0})
    round(b,7); b.Activated:Connect(fn); return b
end
local header=text(panel,"NORTH'S GUI",UDim2.fromOffset(300,48),UDim2.fromOffset(18,0),20)
header.TextColor3=accent
header.Active=true
local drag,start,origin
header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i; start=i.Position; origin=panel.Position end end)
uis.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i==drag) then local d=i.Position-start; panel.Position=origin+UDim2.fromOffset(d.X,d.Y) end end)
uis.InputEnded:Connect(function(i) if i==drag then drag=nil end end)
local nav=make("Frame",panel,{Position=UDim2.fromOffset(12,60),Size=UDim2.new(0,128,1,-76),BackgroundTransparency=1})
make("UIListLayout",nav,{Padding=UDim.new(0,8)})
local body=make("Frame",panel,{Position=UDim2.fromOffset(154,60),Size=UDim2.new(1,-168,1,-76),BackgroundTransparency=1})
local minimized=false
button(panel,"−",UDim2.fromOffset(32,30),UDim2.new(1,-78,0,9),function() minimized=not minimized; nav.Visible=not minimized; body.Visible=not minimized; panel.Size=UDim2.fromOffset(610,minimized and 48 or 440) end)
local Library={}
function Library:Unload() root:Destroy() end
button(panel,"×",UDim2.fromOffset(32,30),UDim2.new(1,-40,0,9),function() Library:Unload() end)
local pages,navButtons={},{}
local Window={}
function Window:AddTab(name)
    local page=make("ScrollingFrame",body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false})
    make("UIListLayout",page,{Padding=UDim.new(0,10)})
    pages[name]=page
    local function selectPage()
        for n,p in pairs(pages) do p.Visible=n==name; navButtons[n].BackgroundColor3=n==name and Color3.fromRGB(39,68,96) or Color3.fromRGB(30,42,58) end
    end
    navButtons[name]=button(nav,name,UDim2.new(1,0,0,40),nil,selectPage)
    if name=="Main" then selectPage() end
    local tab={}
    function tab:AddLeftGroupbox(title)
        local group=make("Frame",page,{Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=Color3.fromRGB(21,29,41),BorderSizePixel=0})
        round(group,10)
        make("UIPadding",group,{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
        make("UIListLayout",group,{Padding=UDim.new(0,8)})
        text(group,title,UDim2.new(1,0,0,24),UDim2.new(),15).TextColor3=accent
        local g={}
        local function row(label)
            local r=make("Frame",group,{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1})
            text(r,label,UDim2.new(.68,0,1,0),UDim2.new(),13)
            return r
        end
        function g:AddToggle(id,c)
            local r=row(c.Text); local v=c.Default==true; local b
            local function paint() b.Text=v and "ON" or "OFF"; TweenService:Create(b,TweenInfo.new(.15),{BackgroundColor3=v and Color3.fromRGB(36,100,145) or Color3.fromRGB(43,52,65)}):Play() end
            b=button(r,"",UDim2.fromOffset(64,30),UDim2.new(1,-64,0,2),function() v=not v; paint(); c.Callback(v) end); paint()
        end
        function g:AddInput(id,c)
            local r=row(c.Text)
            local b=make("TextBox",r,{Size=UDim2.fromOffset(100,30),Position=UDim2.new(1,-100,0,2),Text=c.Default or "",PlaceholderText=c.Placeholder or "",ClearTextOnFocus=false,BackgroundColor3=Color3.fromRGB(30,42,58),TextColor3=accent,Font=Enum.Font.Gotham,TextSize=13}); round(b,6)
            b.FocusLost:Connect(function() if c.Numeric and not tonumber(b.Text) then b.Text=c.Default end; c.Callback(b.Text) end)
        end
        function g:AddSlider(id,c)
            local r=row(c.Text); local v=c.Default
            local value=text(r,tostring(v),UDim2.fromOffset(45,34),UDim2.new(1,-45,0,0),13)
            local track=make("TextButton",group,{Size=UDim2.new(1,0,0,14),Text="",BackgroundColor3=Color3.fromRGB(43,52,65),BorderSizePixel=0}); round(track,7)
            local fill=make("Frame",track,{Size=UDim2.fromScale((v-c.Min)/(c.Max-c.Min),1),BackgroundColor3=accent,BorderSizePixel=0}); round(fill,7)
            local held=false
            local function update(x) local f=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1); v=math.floor(c.Min+f*(c.Max-c.Min)+.5); fill.Size=UDim2.fromScale((v-c.Min)/(c.Max-c.Min),1); value.Text=tostring(v); c.Callback(v) end
            track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=true; update(i.Position.X) end end)
            uis.InputChanged:Connect(function(i) if held and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then update(i.Position.X) end end)
            uis.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=false end end)
        end
        function g:AddButton(label,fn) button(group,label,UDim2.new(1,0,0,36),nil,fn) end
        function g:AddLabel(label) text(group,label,UDim2.new(1,0,0,28),UDim2.new(),13) end
        return g
    end
    tab.AddRightGroupbox=tab.AddLeftGroupbox
    return tab
end
function Library:Notify(message) print(message) end
-- tabs 
local Tabs = {
    Main = Window:AddTab("Main", "star"),
    Local = Window:AddTab("Local", "user"),
    Scripts = Window:AddTab("Scripts", "file"),
    Settings = Window:AddTab("Settings", "settings"),
    Credits = Window:AddTab("Credits", "award")
}

-- groupboxes
local CombatBox = Tabs.Main:AddLeftGroupbox("Combat", "swords")
local ESPBox = Tabs.Main:AddRightGroupbox("Hitbox & ESP", "eye")
local MoveBox = Tabs.Main:AddLeftGroupbox("Movement", "navigation")
local LocalBox = Tabs.Local:AddLeftGroupbox("Player Adjustments", "user")
local ScriptsBox = Tabs.Scripts:AddLeftGroupbox("Useful Scripts", "file")
local SettingsBox = Tabs.Settings:AddLeftGroupbox("UI & Server Configuration", "settings")
local CreditsGroupBox = Tabs.Credits:AddLeftGroupbox("Credits", "award")

-- MAIN TAB (Combat)
CombatBox:AddToggle("AutoClick", {
    Text = "Universal Autoclicker",
    Default = false,
    Callback = function(Value) _G.AutoClick = Value end
})

CombatBox:AddToggle("DmgMulti", {
    Text = "Damage Multiplier",
    Default = false,
    Callback = function(Value) _G.DmgMult = Value end
})

CombatBox:AddInput("DmgValue", {
    Text = "Multiplier Amount",
    Default = "1",
    Numeric = true,
    Finished = true,
    Placeholder = "Enter Multiplier",
    Callback = function(Value) _G.DmgVal = tonumber(Value) or 1 end
})

-- MAIN TAB (Hitbox & ESP)
ESPBox:AddToggle("HitboxEnabled", {
    Text = "Hitbox Expander",
    Default = false,
    Callback = function(Value)
        _G.HitboxEnabled = Value
        for _, v in pairs(plrs:GetPlayers()) do
            if v ~= lp and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = v.Character.HumanoidRootPart
                if Value then
                    hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.Color = _G.ThemeColor
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end
})

ESPBox:AddInput("HitboxSize", {
    Text = "Hitbox Size",
    Default = "5",
    Numeric = true,
    Finished = true,
    Placeholder = "Enter Size",
    Callback = function(Value)
        _G.HitboxSize = tonumber(Value) or 5
        if _G.HitboxEnabled then
            for _, v in pairs(plrs:GetPlayers()) do
                if v ~= lp and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                    v.Character.HumanoidRootPart.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                end
            end
        end
    end
})

ESPBox:AddToggle("ESPEnabled", {
    Text = "ESP",
    Default = false,
    Callback = function(Value) _G.ESP = Value end
})

-- MAIN TAB (Movement)
MoveBox:AddToggle("InfJumpToggle", {
    Text = "Infinite Jump",
    Default = false,
    Callback = function(Value) _G.InfJ = Value end
})

MoveBox:AddToggle("NoclipToggle", {
    Text = "Noclip",
    Default = false,
    Callback = function(Value) _G.Noclip = Value end
})

-- LOCAL TAB
LocalBox:AddSlider("WalkSpeed", {
    Text = "WalkSpeed",
    Min = 16, Max = 250, Default = 16, Rounding = 0,
    Callback = function(Value) if lp.Character and lp.Character:FindFirstChild("Humanoid") then lp.Character.Humanoid.WalkSpeed = Value end end
})

-- SCRIPTS TAB
ScriptsBox:AddButton("Load Dark Dex", function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
end)

-- SETTINGS TAB
SettingsBox:AddButton("Serverhop", function()
    local s, res = pcall(function() return game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end)
    if s then
        for _, srv in pairs(res.data) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then ts:TeleportToPlaceInstance(game.PlaceId, srv.id) break end
        end
    end
end)

SettingsBox:AddButton("Rejoin Server", function() ts:TeleportToPlaceInstance(game.PlaceId, game.JobId) end)
SettingsBox:AddButton("Unload UI", function() Library:Unload() end)

-- CREDITS TAB
CreditsGroupBox:AddLabel("Made by North")
CreditsGroupBox:AddLabel("UI Library : North")

-- SCREEN GUI FPS/UPTIME
local gui = Instance.new("ScreenGui", game.CoreGui)
local info = Instance.new("TextLabel", gui)
info.Size, info.Position = UDim2.new(0, 200, 0, 50), UDim2.new(1, -210, 1, -60)
info.BackgroundTransparency, info.TextSize = 1, 14
info.TextColor3 = _G.ThemeColor
info.TextXAlignment, info.Font = Enum.TextXAlignment.Right, Enum.Font.Code

local st = os.time()
rs.RenderStepped:Connect(function(dt)
    local u = os.time() - st
    info.Text = string.format("FPS: %d | Uptime: %dm %ds", math.floor(1/dt), math.floor(u/60), u%60)
end)

-- ESP & AUTO-HITBOX FOR NEW PLAYERS
local ESPFolder = CoreGui:FindFirstChild("NorthESP") or Instance.new("Folder", CoreGui)
ESPFolder.Name = "NorthESP"

task.spawn(function()
    while task.wait(0.5) do
        for _, v in pairs(plrs:GetPlayers()) do
            if v ~= lp and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local char = v.Character
                local hrp = char.HumanoidRootPart

                -- Highlight ESP
                local hl = ESPFolder:FindFirstChild(v.Name .. "_ESP")
                if _G.ESP then
                    if not hl then 
                        hl = Instance.new("Highlight")
                        hl.Name = v.Name .. "_ESP"
                        hl.Parent = ESPFolder
                    end
                    hl.Adornee = char
                    hl.FillColor = _G.ThemeColor
                    hl.OutlineColor = Color3.fromRGB(0, 0, 0)
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                else
                    if hl then hl:Destroy() end
                end
            end
        end
        
        -- Cleanup
        for _, hl in pairs(ESPFolder:GetChildren()) do
            local plrName = string.gsub(hl.Name, "_ESP", "")
            if not plrs:FindFirstChild(plrName) or not _G.ESP then
                hl:Destroy()
            end
        end
    end
end)

-- ENSURE HITBOX APPLIES WHEN PLAYERS RESPAWN
plrs.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(char)
        task.wait(1)
        if _G.HitboxEnabled and p ~= lp then
            local hrp = char:WaitForChild("HumanoidRootPart", 5)
            if hrp then
                hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                hrp.Transparency = 0.7
                hrp.Color = _G.ThemeColor
                hrp.CanCollide = false
            end
        end
    end)
end)

-- INFINITE JUMP
uis.JumpRequest:Connect(function()
    if _G.InfJ and lp.Character then
        local humanoid = lp.Character:FindFirstChildOfClass("Humanoid")
        local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
        if humanoid then humanoid:ChangeState("Jumping") end
        if hrp then hrp.Velocity = Vector3.new(hrp.Velocity.X, 50, hrp.Velocity.Z) end
    end
end)

-- NOCLIP
rs.Stepped:Connect(function()
    if _G.Noclip and lp.Character then
        for _, v in pairs(lp.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

Library:Notify("North's GUI Loaded!", 5)
