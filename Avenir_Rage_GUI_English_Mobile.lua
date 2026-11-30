-- Avenir Rage [BETA VERSION] - GUI-only edition
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- This recreates the original English tab/section layout as an in-game,
-- cosmetic control panel for your own Roblox experience.
-- Controls update local demo state only; no executor APIs, external code loading,
-- third-party game manipulation, or combat automation is included.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Mobile detection: touch input without a physical keyboard.
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local old = playerGui:FindFirstChild("AvenirRageGui")
if old then old:Destroy() end

local theme = {
    Background = Color3.fromRGB(17, 18, 24),
    Panel = Color3.fromRGB(23, 24, 32),
    Panel2 = Color3.fromRGB(30, 31, 41),
    Accent = Color3.fromRGB(219, 68, 103),
    Text = Color3.fromRGB(240, 240, 245),
    Muted = Color3.fromRGB(150, 152, 165),
    Off = Color3.fromRGB(65, 67, 80),
    On = Color3.fromRGB(219, 68, 103),
}

local demoState = {}
local gui = Instance.new("ScreenGui")
gui.Name = "AvenirRageGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 7)
    c.Parent = object
end

local function stroke(object, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(55, 57, 70)
    s.Transparency = transparency or 0
    s.Thickness = 1
    s.Parent = object
end

local function make(className, props, parent)
    local object = Instance.new(className)
    for k, v in pairs(props or {}) do object[k] = v end
    object.Parent = parent
    return object
end

local window = make("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = isMobile and UDim2.fromScale(0.96, 0.78) or UDim2.fromOffset(780, 520),
    BackgroundColor3 = theme.Background,
    BorderSizePixel = 0,
}, gui)
corner(window, 10)
stroke(window, Color3.fromRGB(75, 58, 72), 0.15)

local uiScale = make("UIScale", {
    Scale = isMobile and 0.88 or 1,
}, window)

local top = make("Frame", {
    Name = "TopBar", Size = UDim2.new(1, 0, 0, isMobile and 40 or 48),
    BackgroundColor3 = theme.Panel, BorderSizePixel = 0,
}, window)
corner(top, 10)

make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(isMobile and 10 or 17, 0),
    Size = UDim2.new(1, -70, 1, 0), Font = Enum.Font.GothamBold,
    Text = "Avenir Rage [BETA VERSION]", TextColor3 = theme.Text,
    TextSize = isMobile and 12 or 16, TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(isMobile and 25 or 28, isMobile and 25 or 28), BackgroundColor3 = theme.Panel2,
    Text = "×", TextColor3 = theme.Text, TextSize = 20,
    Font = Enum.Font.GothamBold, AutoButtonColor = true,
}, top)
corner(close, 7)
close.MouseButton1Click:Connect(function() window.Visible = false end)

-- This button stays visible when the menu is closed, so mobile players can reopen it.
local mobileMenuButton = make("TextButton", {
    Name = "MobileMenuButton",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 14, 1, -14),
    Size = UDim2.fromOffset(54, 54),
    BackgroundColor3 = theme.Accent,
    Text = "MENU",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    Visible = isMobile,
    ZIndex = 20,
    AutoButtonColor = true,
}, gui)
corner(mobileMenuButton, 27)
stroke(mobileMenuButton, Color3.fromRGB(255, 255, 255), 0.65)
mobileMenuButton.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

local tabBar = make("Frame", {
    Position = UDim2.fromOffset(isMobile and 7 or 12, isMobile and 48 or 58),
    Size = UDim2.new(0, isMobile and 88 or 128, 1, isMobile and -56 or -70),
    BackgroundColor3 = theme.Panel, BorderSizePixel = 0,
}, window)
corner(tabBar, 8)

local content = make("Frame", {
    Position = UDim2.fromOffset(isMobile and 103 or 150, isMobile and 48 or 58),
    Size = UDim2.new(1, isMobile and -111 or -162, 1, isMobile and -56 or -70),
    BackgroundTransparency = 1,
}, window)

local pages = {}
local tabButtons = {}
local activeTab

local function setActiveTab(name)
    activeTab = name
    for tabName, page in pairs(pages) do
        page.Visible = tabName == name
        local button = tabButtons[tabName]
        button.BackgroundColor3 = tabName == name and theme.Accent or theme.Panel
        button.TextColor3 = tabName == name and Color3.new(1,1,1) or theme.Muted
    end
end

local function makeSection(parent, title, column, order)
    local section = make("Frame", {
        Name = title:gsub("%W", "") .. "Section",
        BackgroundColor3 = theme.Panel, BorderSizePixel = 0,
        LayoutOrder = order or 1,
        Size = UDim2.new(1, 0, 0, 100),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)
    corner(section, 8)
    stroke(section, Color3.fromRGB(52, 54, 67), 0.25)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 24), Font = Enum.Font.GothamBold,
        Text = title, TextColor3 = theme.Accent, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, section)
    local list = make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 38),
        Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    }, section)
    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    }, list)
    make("UIPadding", {PaddingBottom = UDim.new(0, 10)}, list)
    return list
end

local function addToggle(parent, name, default)
    demoState[name] = default == true
    local row = make("Frame", {
        BackgroundColor3 = theme.Panel2, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 32),
    }, parent)
    corner(row, 6)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 0),
        Size = UDim2.new(1, -62, 1, 0), Font = Enum.Font.Gotham,
        Text = name, TextColor3 = theme.Text, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0),
        Size = UDim2.fromOffset(38, 20),
        BackgroundColor3 = demoState[name] and theme.On or theme.Off,
        Text = demoState[name] and "ON" or "OFF",
        TextColor3 = Color3.new(1,1,1), TextSize = 9,
        Font = Enum.Font.GothamBold, AutoButtonColor = true,
    }, row)
    corner(button, 10)
    button.MouseButton1Click:Connect(function()
        demoState[name] = not demoState[name]
        button.Text = demoState[name] and "ON" or "OFF"
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = demoState[name] and theme.On or theme.Off
        }):Play()
    end)
end

local function addInfo(parent, text)
    make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
        Font = Enum.Font.Gotham, Text = text, TextColor3 = theme.Muted,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function addAction(parent, text)
    local b = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = theme.Panel2,
        Text = text, TextColor3 = theme.Text, TextSize = 11,
        Font = Enum.Font.GothamSemibold, AutoButtonColor = true,
    }, parent)
    corner(b, 6)
    b.MouseButton1Click:Connect(function()
        local oldText = b.Text
        b.Text = "Demo action"
        task.delay(0.8, function()
            if b.Parent then b.Text = oldText end
        end)
    end)
end

local function addDropdown(parent, title, values, default)
    local holder = make("Frame", {
        BackgroundColor3 = theme.Panel2, Size = UDim2.new(1, 0, 0, 48),
        BorderSizePixel = 0,
    }, parent)
    corner(holder, 6)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 3),
        Size = UDim2.new(1, -16, 0, 17), Font = Enum.Font.Gotham,
        Text = title, TextColor3 = theme.Muted, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local current = 1
    for i, v in ipairs(values) do if v == default then current = i end end
    local choose = make("TextButton", {
        Position = UDim2.fromOffset(7, 22), Size = UDim2.new(1, -14, 0, 20),
        BackgroundColor3 = theme.Background, Text = values[current] or "Select",
        TextColor3 = theme.Text, TextSize = 10, Font = Enum.Font.Gotham,
    }, holder)
    corner(choose, 4)
    choose.MouseButton1Click:Connect(function()
        current = current % #values + 1
        choose.Text = values[current]
        demoState[title] = values[current]
    end)
end

local function addSlider(parent, title, minValue, maxValue, initial)
    local holder = make("Frame", {
        BackgroundColor3 = theme.Panel2, Size = UDim2.new(1, 0, 0, 48),
        BorderSizePixel = 0,
    }, parent)
    corner(holder, 6)
    local value = initial
    local label = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 2),
        Size = UDim2.new(1, -16, 0, 18), Font = Enum.Font.Gotham,
        Text = title .. "  [" .. tostring(value) .. "]",
        TextColor3 = theme.Text, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local bar = make("TextButton", {
        Position = UDim2.fromOffset(8, 27), Size = UDim2.new(1, -16, 0, 8),
        BackgroundColor3 = theme.Off, Text = "", AutoButtonColor = false,
    }, holder)
    corner(bar, 5)
    local fill = make("Frame", {
        Size = UDim2.new((value-minValue)/(maxValue-minValue), 0, 1, 0),
        BackgroundColor3 = theme.Accent, BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)
    bar.MouseButton1Click:Connect(function()
        value = value + (maxValue-minValue)/10
        if value > maxValue then value = minValue end
        value = math.floor(value*100)/100
        label.Text = title .. "  [" .. tostring(value) .. "]"
        fill.Size = UDim2.new((value-minValue)/(maxValue-minValue), 0, 1, 0)
        demoState[title] = value
    end)
end

local definitions = {
    Rage = {
        {"Target Aim", "left", {
            {"toggle","Enabled"}, {"info","Keybind: RightShift"},
            {"dropdown","Aim Part",{"Head","HumanoidRootPart","UpperTorso","LowerTorso"},"HumanoidRootPart"},
            {"toggle","Auto Shoot"}, {"toggle","Auto Reload"}, {"toggle","Look At Target"},
            {"toggle","Spectate Target"}, {"toggle","Auto Switch"}, {"toggle","Closest Body Part"},
            {"toggle","Use Air Part"}, {"dropdown","Air Part",{"Head","HumanoidRootPart","UpperTorso","LowerTorso"},"LowerTorso"},
            {"toggle","Anti Ground Shots"}, {"slider","Takeoff Amount",1,20,7},
            {"toggle","Use FOV"}, {"toggle","Visualize FOV"}, {"slider","FOV Radius",10,500,100},
            {"toggle","Use Checks"}, {"dropdown","Checks",{"Knocked","Grabbed","Friend","Wall"},"Knocked"},
        }},
        {"Prediction", "left", {
            {"toggle","Auto Prediction",true}, {"info","Prediction value: cosmetic demo setting"},
            {"slider","Prediction",0,1,0.135}, {"toggle","Enable Resolver"},
            {"info","Resolver Key: RightControl"},
            {"dropdown","Method",{"Hybrid","Interpolation","Extrapolation"},"Hybrid"},
            {"slider","Samples",2,15,5}, {"slider","Smoothing",0.1,1,0.5},
        }},
        {"Target Strafe", "right", {
            {"toggle","Enabled"}, {"info","Keybind: None"}, {"toggle","Bypass Destroy"},
            {"dropdown","Pattern",{"Normal","Elliptical","Figure-8","Heart","Star","Infinity","Square","Diamond","Butterfly","Rose","Helix","Wave","Clover","Pentagon","Hexagon","Spiral","Zigzag"},"Normal"},
            {"slider","Speed",0.1,10,1}, {"slider","Height",0,30,5}, {"slider","Distance",1,50,10},
        }},
        {"Stomp", "right", {
            {"toggle","Auto Stomp"}, {"toggle","Target Only (TP Mode)"},
            {"toggle","Knock Stomp"}, {"toggle","Target Only"}, {"toggle","Use Range",true},
            {"slider","Range (studs)",1,100,50},
        }},
    },
    Visuals = {
        {"ESP", "left", {
            {"toggle","Enable ESP"}, {"slider","Max Distance",50,20000,200},
            {"toggle","Names"}, {"toggle","Chams"}, {"toggle","Boxes"},
            {"toggle","Filled Boxes"}, {"toggle","Corner Boxes"}, {"toggle","Healthbar"},
        }},
        {"Self Aura", "left", {
            {"toggle","Enabled"}, {"dropdown","Aura Type",{"Default","Glow","Pulse","Outline"},"Default"},
        }},
        {"Hit Detection", "right", {
            {"toggle","Enabled"}, {"toggle","Hit Sound"},
            {"dropdown","Sound",{"RIFK7","Bubble","Minecraft","Cod","Bameware","Neverlose","Gamesense","Rust"},"RIFK7"},
            {"slider","Volume",0.1,10,5}, {"toggle","Notify"}, {"toggle","Hit Chams"},
            {"slider","Duration",0.1,3,0.5},
        }},
        {"Local Player", "right", {{"toggle","Chams"}, {"info","Fill Color: Default"}, {"info","Outline Color: Default"}}},
        {"Target Visuals", "right", {
            {"toggle","Enabled"}, {"toggle","Tracer"}, {"info","Tracer Color: Default"},
            {"toggle","Dot"}, {"info","Dot Color: Default"}, {"toggle","Chams"},
            {"info","Chams Fill: Default"}, {"toggle","Notify"},
        }},
    },
    World = {
        {"Lighting", "left", {
            {"toggle","Custom Fog"}, {"info","Fog Color: Default"},
            {"slider","Fog Start",0,5000,0}, {"slider","Fog End",100,10000,1000},
            {"toggle","Custom Ambient"}, {"info","Ambient Color: Default"},
            {"toggle","Custom Time"}, {"slider","Time",0,24,14},
            {"toggle","Custom Brightness"}, {"slider","Brightness",0,5,1},
        }},
        {"Auto Buy", "right", {
            {"toggle","Auto Buy On Respawn"}, {"slider","Armor Threshold",30,130,70},
            {"dropdown","Items to Buy",{"Shotgun","Revolver","SMG","AK47","Medkit","Armor"},"Shotgun"},
            {"action","Buy Selected Now"}, {"action","Refresh Shop Cache"},
        }},
        {"Safety", "right", {{"toggle","Anti Void"}, {"toggle","Remove Seats"}}},
    },
    Exploits = {
        {"Movement", "left", {
            {"toggle","CFrame Speed"}, {"info","Speed Key: None"},
            {"slider","Speed",0.1,20,1}, {"toggle","Fly"}, {"info","Fly Key: None"},
            {"slider","Fly Speed",0.5,50,2},
        }},
        {"Anti-Lock", "left", {
            {"toggle","Enabled"}, {"info","Keybind: None"},
            {"dropdown","Mode",{"Jitter","Reverse","Side"},"Jitter"},
        }},
        {"Anti-Aim", "right", {
            {"toggle","Velocity Spoofer"}, {"info","Velocity Key: None"},
            {"dropdown","Type",{"Strafe","Static","Random"},"Strafe"},
            {"slider","Strafe Speed",0.1,5,1}, {"slider","Strafe Distance",1,100,10},
            {"slider","Randomization",1,200,50}, {"toggle","Network Desync"},
            {"info","Desync Key: None"}, {"toggle","C-Sync"}, {"info","C-Sync Key: None"},
            {"dropdown","C-Sync Type",{"Static Local","Static Target","Random Local","Random Target"},"Static Local"},
            {"slider","Offset X",-100,100,0}, {"slider","Offset Y",-100,100,0},
            {"slider","Randomization",1,100,10},
        }},
        {"Misc", "right", {{"toggle","No Jump Cooldown"}, {"toggle","No Slow"}}},
        {"Animation", "right", {
            {"toggle","Enable"}, {"info","Animation ID: 14352343065"},
            {"slider","Speed",0.1,5,1},
        }},
    },
    Settings = {
        {"Menu", "left", {
            {"info","Menu Keybind: RightShift"},
            {"action","Unload Script"},
            {"info","Avenir Rage - GUI-only demo build"},
        }},
    },
}

local tabNames = {"Rage", "Visuals", "World", "Exploits", "Settings"}
for index, tabName in ipairs(tabNames) do
    local button = make("TextButton", {
        Position = UDim2.fromOffset(isMobile and 5 or 8, (isMobile and 7 or 9) + (index-1)*(isMobile and 38 or 42)),
        Size = UDim2.new(1, isMobile and -10 or -16, 0, isMobile and 31 or 34),
        BackgroundColor3 = theme.Panel, Text = tabName,
        TextColor3 = theme.Muted, TextSize = isMobile and 10 or 12,
        Font = Enum.Font.GothamSemibold, AutoButtonColor = true,
    }, tabBar)
    corner(button, 6)
    tabButtons[tabName] = button

    local page = make("ScrollingFrame", {
        Name = tabName .. "Page", Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, ScrollBarImageColor3 = theme.Accent,
        CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    local leftColumn = make("Frame", {
        BackgroundTransparency = 1,
        Position = isMobile and UDim2.fromScale(0, 0) or UDim2.fromScale(0, 0),
        Size = isMobile and UDim2.new(1, -4, 0, 0) or UDim2.new(0.5, -6, 1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1,
    }, page)
    local rightColumn = make("Frame", {
        BackgroundTransparency = 1,
        Position = isMobile and UDim2.fromScale(0, 0) or UDim2.new(0.5, 6, 0, 0),
        Size = isMobile and UDim2.new(1, -4, 0, 0) or UDim2.new(0.5, -6, 1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 2,
    }, page)
    for _, column in ipairs({leftColumn, rightColumn}) do
        make("UIListLayout", {
            Padding = UDim.new(0, isMobile and 8 or 12), SortOrder = Enum.SortOrder.LayoutOrder,
        }, column)
    end
    if isMobile then
        make("UIListLayout", {
            Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)
    end
    pages[tabName] = page

    for order, sectionDef in ipairs(definitions[tabName]) do
        local sectionName, side, controls = sectionDef[1], sectionDef[2], sectionDef[3]
        local sectionParent = side == "right" and rightColumn or leftColumn
        local section = makeSection(sectionParent, sectionName, nil, order)
        for _, item in ipairs(controls) do
            if item[1] == "toggle" then
                addToggle(section, item[2], item[3])
            elseif item[1] == "info" then
                addInfo(section, item[2])
            elseif item[1] == "dropdown" then
                addDropdown(section, item[2], item[3], item[4])
            elseif item[1] == "slider" then
                addSlider(section, item[2], item[3], item[4], item[5])
            elseif item[1] == "action" then
                addAction(section, item[2])
            end
        end
    end

    button.MouseButton1Click:Connect(function() setActiveTab(tabName) end)
end

setActiveTab("Rage")

-- Drag the panel by its top bar.
local dragging, dragStart, startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- RightShift toggles the menu on keyboard devices.
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        window.Visible = not window.Visible
    end
end)
