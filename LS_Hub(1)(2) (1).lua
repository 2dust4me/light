-- ========== LSHub - 门房间号高亮 + 实体检测 + 物品ESP工具 ==========
-- 优化版：棕色主题 + 性能优化 + 使用ESPLibrary库 + 中文汉化 + 整合速度绕过系统
-- 新增：改进的上帝模式系统（基于godmode doors.lua）

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local PathfindingService = game:GetService("PathfindingService")

local player = Players.LocalPlayer
local LocalPlayer = player
local scriptRunning = true

-- ========== 上帝模式配置（从godmode doors.lua移植）==========
local GodmodeConfig = {
    AutoMode = "Automatic", -- "Always", "Automatic", "Hold"
    HoldKey = Enum.KeyCode.G,
    AutoDistance = 166,
    ActiveEntities = {},
    GodmodeActive = false,
    -- 实体检测列表
    EntList = {"a60", "ambushmoving", "backdoorrush", "rushmoving", "mandrake"}
}

-- 上帝模式相关变量
local lp = player

-- ========== 加载ESPLibrary库 ==========
local ESPLibrary = loadstring(game:HttpGet("https://raw.githubusercontent.com/TheHunterSolo1/Scripts/main/ESPLibrary"))()

-- 棕色系配置
local BROWN_COLORS = {
    Color3.fromRGB(160, 82, 45),   -- 黄土色
    Color3.fromRGB(205, 133, 63),  -- 陶土色
    Color3.fromRGB(210, 105, 30),  -- 巧克力色
    Color3.fromRGB(222, 184, 135), -- 鹿皮色
    Color3.fromRGB(244, 164, 96),  -- 沙棕色
    Color3.fromRGB(210, 180, 140), -- 黄褐色
    Color3.fromRGB(188, 143, 143)  -- 玫瑰棕色
}

-- 棕色系主题（更显眼的配色）
local COLORS = {
    background = Color3.fromRGB(50, 40, 35),        -- 深棕色背景
    cardBackground = Color3.fromRGB(70, 55, 45),    -- 卡片棕色
    primary = Color3.fromRGB(210, 105, 30),         -- 亮棕色
    secondary = Color3.fromRGB(120, 90, 60),        -- 中棕色
    accent = Color3.fromRGB(255, 140, 0),           -- 橙色
    text = Color3.fromRGB(255, 228, 196),           -- 小麦色文字（更亮）
    lightText = Color3.fromRGB(230, 200, 170),      -- 浅棕色文字
    border = Color3.fromRGB(100, 80, 65)            -- 边框棕色
}

-- ========== ESP功能配置 ==========
local ESP_COLORS = {
    Door = Color3.new(0, 1, 1),           -- 门：青色
    Key = Color3.new(0, 1, 0),            -- 钥匙：绿色
    HidingSpot = Color3.new(0, 0.5, 0),   -- 藏身处：深绿色
    Players = Color3.new(1, 1, 1),        -- 玩家：白色
    Books = Color3.new(0, 1, 0),          -- 书籍：绿色
    Breaker = Color3.new(0, 1, 0),        -- 电闸：绿色
    Items = Color3.new(0, 0, 1),          -- 物品：蓝色
    Gold = Color3.new(1, 0.8, 0)          -- 金币：金色
}

-- ESP开关状态
local ESP_SETTINGS = {
    Door = { enabled = false },
    Key = { enabled = false },
    HidingSpot = { enabled = false },
    Players = { enabled = false },
    Books = { enabled = false },
    Breaker = { enabled = false },
    Items = { enabled = false },
    Gold = { enabled = false }
}

-- 存储ESP对象
local espObjects = {
    Door = {},
    Key = {},
    HidingSpot = {},
    Players = {},
    Books = {},
    Breaker = {},
    Items = {},
    Gold = {}
}

-- 玩家功能设置
local PLAYER_SETTINGS = {
    SpeedBoost = { enabled = false, speed = 15 },
    Noclip = { enabled = false },
    EnableJump = { enabled = false },
    InfiniteJump = { enabled = false },
    Noacceleration = { enabled = false },
    NoClosetExitDelay = { enabled = false },
    Fly = { enabled = false, speed = 15 },
    Fullbright = { enabled = false },
    NoCameraShake = { enabled = false },
    ThirdPerson = { enabled = false, x = 6, y = 10, z = 45 },
    SpectateEntity = { enabled = false },
    AntiAfk = { enabled = false }
}

-- 漏洞功能设置
local EXPLOIT_SETTINGS = {
    SpeedBypass = { enabled = false },
    GodMode = { enabled = false },
    AnticheatManipulation = { enabled = false }
}

-- ========== 上帝模式函数（从godmode doors.lua移植）==========
local function IsValidEntity(entity)
    return table.find(GodmodeConfig.EntList, entity.Name:lower()) ~= nil
end

-- 初始化实体检测
local function setupEntityDetection()
    workspace.DescendantAdded:Connect(function(entity)
        if not IsValidEntity(entity) then return end
        local part = entity:FindFirstChildWhichIsA("BasePart")
        if part then 
            GodmodeConfig.ActiveEntities[entity] = part 
        end
    end)
end

-- 主上帝模式函数
local function setGodmode(state)
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    local collision = char:FindFirstChild("Collision")
    if not (hum and root and collision) then return end

    local crouch = collision:FindFirstChild("CollisionCrouch")

    if state then
        if ReplicatedStorage.RemotesFolder and ReplicatedStorage.RemotesFolder:FindFirstChild("Crouch") then
            ReplicatedStorage.RemotesFolder.Crouch:FireServer(true)
        end
        collision.Size = Vector3.new(1, 0.001, 3)
        if crouch then
            crouch.Size = Vector3.new(1, 0.001, 3)
            crouch.Position = root.Position - Vector3.new(0,1,0)
        end
        hum.HipHeight = 0.0001
        -- 设置隐藏属性
        char:SetAttribute("Hiding", true)
    else
        if ReplicatedStorage.RemotesFolder and ReplicatedStorage.RemotesFolder:FindFirstChild("Crouch") then
            ReplicatedStorage.RemotesFolder.Crouch:FireServer(false)
        end
        collision.Size = Vector3.new(5.5,3,3)
        if crouch then
            crouch.Size = Vector3.new(3,3,3)
            crouch.Position = root.Position - Vector3.new(0,1,0)
        end
        hum.HipHeight = 2.4
        -- 移除隐藏属性
        char:SetAttribute("Hiding", false)
    end
end

-- 安全禁用上帝模式
local function safeDisableGod()
    if GodmodeConfig.AutoMode == "Always" then return end
    setGodmode(false)
end

-- 更新上帝模式状态
local function updateGodmode()
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if GodmodeConfig.GodmodeActive then
        setGodmode(true)
        return
    end

    if GodmodeConfig.AutoMode == "Always" then
        setGodmode(true)
    elseif GodmodeConfig.AutoMode == "Automatic" then
        local shouldEnable = false
        for entity, part in pairs(GodmodeConfig.ActiveEntities) do
            if not entity.Parent then
                GodmodeConfig.ActiveEntities[entity] = nil
            elseif part then
                local dist = (root.Position - part.Position).Magnitude
                if dist < GodmodeConfig.AutoDistance then
                    shouldEnable = true
                    break
                end
            end
        end
        if shouldEnable then
            setGodmode(true)
        else
            safeDisableGod()
        end
    elseif GodmodeConfig.AutoMode == "Hold" then
        if UserInputService:IsKeyDown(GodmodeConfig.HoldKey) then
            setGodmode(true)
        else
            safeDisableGod()
        end
    end
end

-- 速度绕过系统变量
local SpeedBypass = {
    CollisionClone = nil,
    BypassThread = nil,
    SwitchInterval = 0.215
}

-- 飞行功能变量
local Fly = {
    Enabled = false,
    Speed = 15,
    FlyBody = nil,
    FlyGyro = nil,
    renderConn = nil,
    charAddedConn = nil
}

-- 配置面板管理
local currentConfigPanel = nil

-- 获取RemoteFolder（用于酒店楼层）
local RemoteFolder = ReplicatedStorage:FindFirstChild("EntityInfo") or ReplicatedStorage:FindFirstChild("RemotesFolder") or ReplicatedStorage:FindFirstChild("Bricks")

-- 藏身处类型映射（中文汉化）
local HidingSpots = {
    Wardrobe = "衣柜",
    Rooms_Locker = "储物柜",
    Backdoor_Wardrobe = "衣柜",
    Toolshed = "工具柜",
    Locker_Large = "大储物柜",
    Bed = "床",
    CircularVent = "通风口",
    Rooms_Locker_Fridge = "冰箱",
    RetroWardrobe = "复古衣柜",
    Dumpster = "垃圾桶",
    Double_Bed = "双人床"
}

-- 物品名称映射（中文汉化 - 已修正）
local Item = {
    Flashlight = "手电筒",
    Lockpick = "开锁器",
    Vitamins = "维生素",
    Bandage = "创可贴",
    StarVial = "星光瓶",
    StarBottle = "星光瓶",
    StarJug = "星光壶",
    Shakelight = "摇摆手电",
    Straplight = "绑带灯",
    Bulklight = "聚光灯",
    Battery = "电池",
    Candle = "蜡烛",
    Crucifix = "十字架",
    CrucifixWall = "十字架",
    Glowsticks = "荧光棒",
    SkeletonKey = "万能钥匙",
    Candy = "糖果",
    ShieldMini = "小盾牌",
    ShieldBig = "大盾牌",
    BandagePack = "创可贴包",
    BatteryPack = "电池包",
    RiftCandle = "月光蜡烛",
    LaserPointer = "激光笔",
    HolyGrenade = "圣手榴弹",
    Shears = "剪刀",
    Smoothie = "冰沙",
    Cheese = "奶酪",
    Bread = "面包",
    AlarmClock = "闹钟",
    RiftSmoothie = "月光冰沙",
    GweenSoda = "格林苏打",
    GlitchCub = "故障方块",
    RiftJar = "月光罐",
    Compass = "指南针",
    Lantern = "灯笼",
    Multitool = "多功能工具",
    Lotus = "莲花",
    TipJar = "杰夫小费",
    LotusPetalPickup = "莲花花瓣",
    KeyIron = "铁钥匙",
    Donut = "甜甜圈",
    Toolshed_Small = "小剪刀柜",
    Chest_Vine = "藤蔓宝箱",
    ChestBoxLocked = "[已锁] 宝箱",
    ChestBox = "宝箱",
    StardustPickup = "星尘"
}

-- ========== 第三人称变量 ==========
local ThirdPersonSettings = {
    X = 6,
    Y = 10,
    Z = 45
}

-- ========== 速度绕过系统函数 ==========
local function CreateCollisionClone()
    if not player.Character then return false end
    
    -- 清理现有的克隆体
    if SpeedBypass.CollisionClone and SpeedBypass.CollisionClone.Parent then
        SpeedBypass.CollisionClone:Destroy()
        SpeedBypass.CollisionClone = nil
    end
    
    -- 查找原始的Collision部件
    local OriginalCollision = player.Character:FindFirstChild("Collision")
    if not OriginalCollision then
        warn("[LSHub] 找不到Collision部件，速度绕过可能无法正常工作。")
        return false
    end
    
    -- 克隆Collision部件
    SpeedBypass.CollisionClone = OriginalCollision:Clone()
    SpeedBypass.CollisionClone.Name = "SpeedBypassClone"
    SpeedBypass.CollisionClone.Parent = player.Character
    SpeedBypass.CollisionClone.CanCollide = false
    SpeedBypass.CollisionClone.Massless = true
    SpeedBypass.CollisionClone.Transparency = 1
    
    return true
end

local function StartSpeedBypass()
    if not CreateCollisionClone() then
        warn("[LSHub] 无法创建Collision克隆体，速度绕过启动失败。")
        return
    end
    
    -- 停止现有线程
    if SpeedBypass.BypassThread then
        task.cancel(SpeedBypass.BypassThread)
        SpeedBypass.BypassThread = nil
    end
    
    -- 启动绕过线程
    SpeedBypass.BypassThread = task.spawn(function()
        while EXPLOIT_SETTINGS.SpeedBypass.enabled and player.Character and player.Character.Parent do
            local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
            local clone = player.Character:FindFirstChild("SpeedBypassClone")
            
            if not rootPart or not clone then
                -- 如果部件丢失，尝试重新创建
                CreateCollisionClone()
                task.wait(0.5)
                continue
            end
            
            -- 核心绕过逻辑
            if rootPart.Anchored then
                -- 角色被锚定
                clone.Massless = true
                rootPart.Massless = false
                rootPart.RootPriority = 0
                task.wait(0.5)
            else
                -- 角色未被锚定（核心切换逻辑）
                clone.Massless = not clone.Massless
                rootPart.Massless = not rootPart.Massless
                rootPart.RootPriority = (rootPart.Massless == true and 1 or 0)
                
                -- 添加微小随机变化
                local randomOffset = math.random() * 0.02 - 0.01
                task.wait(SpeedBypass.SwitchInterval + randomOffset)
            end
        end
    end)
    
    -- 防重置线程
    task.spawn(function()
        while EXPLOIT_SETTINGS.SpeedBypass.enabled do
            task.wait(0.4)
            
            if player.Character and player.Character:FindFirstChild("Humanoid") then
                local humanoid = player.Character.Humanoid
                
                -- 检查速度是否被重置
                if PLAYER_SETTINGS.SpeedBoost.enabled then
                    if math.abs(humanoid.WalkSpeed - PLAYER_SETTINGS.SpeedBoost.speed) > 2 then
                        humanoid.WalkSpeed = PLAYER_SETTINGS.SpeedBoost.speed
                    end
                end
            end
        end
    end)
end

local function StopSpeedBypass()
    -- 停止线程
    if SpeedBypass.BypassThread then
        task.cancel(SpeedBypass.BypassThread)
        SpeedBypass.BypassThread = nil
    end
    
    -- 清理克隆体
    if SpeedBypass.CollisionClone and SpeedBypass.CollisionClone.Parent then
        SpeedBypass.CollisionClone:Destroy()
        SpeedBypass.CollisionClone = nil
    end
    
    -- 恢复原始状态
    if player.Character then
        local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            rootPart.Massless = false
            rootPart.RootPriority = 0
        end
    end
end

-- ========== 第三人称相机逻辑 ==========
local thirdPersonConnection = nil

local function setupThirdPerson()
    if thirdPersonConnection then
        thirdPersonConnection:Disconnect()
        thirdPersonConnection = nil
    end
    
    if PLAYER_SETTINGS.ThirdPerson.enabled then
        thirdPersonConnection = RunService.RenderStepped:Connect(function()
            if not scriptRunning then return end
            
            local character = player.Character
            local cam = workspace.CurrentCamera
            if not character or not cam then return end
            
            local root = character:FindFirstChild("HumanoidRootPart")
            if not root then return end
            
            -- 计算目标位置
            local targetCFrame = root.CFrame * CFrame.new(ThirdPersonSettings.X, ThirdPersonSettings.Y, ThirdPersonSettings.Z)
            
            -- 平滑移动相机
            cam.CFrame = cam.CFrame:Lerp(targetCFrame, 0.1)
            
            -- 隐藏角色头部和配件
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name == "Head" then
                    part.LocalTransparencyModifier = 1  -- 完全透明
                elseif part:IsA("Accessory") and part:FindFirstChild("Handle") then
                    part.Handle.LocalTransparencyModifier = 1
                end
            end
        end)
    else
        -- 恢复角色透明度
        local character = player.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name == "Head" then
                    part.LocalTransparencyModifier = 0  -- 恢复不透明
                elseif part:IsA("Accessory") and part:FindFirstChild("Handle") then
                    part.Handle.LocalTransparencyModifier = 0
                end
            end
        end
    end
end

-- ========== 飞行功能函数 ==========
local function setupFlyBodies(char)
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    -- BodyVelocity: 保持目标速度
    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyBodyVelocity"
    bv.MaxForce = Vector3.new(9e99, 9e99, 9e99)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    Fly.FlyBody = bv
    
    -- BodyGyro: 保持与相机一致的方向
    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyBodyGyro"
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    local cam = workspace.CurrentCamera
    if cam then
        bg.CFrame = cam.CFrame
    end
    bg.Parent = root
    Fly.FlyGyro = bg
    
    -- 禁用默认的人类物理
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.PlatformStand = true
    end
end

local function cleanupFlyBodies()
    if Fly.FlyBody then
        Fly.FlyBody:Destroy()
        Fly.FlyBody = nil
    end
    if Fly.FlyGyro then
        Fly.FlyGyro:Destroy()
        Fly.FlyGyro = nil
    end
    
    -- 恢复默认物理
    if player.Character then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

local function onRenderStepped()
    if not Fly.Enabled then return end
    
    local char = player.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not humanoid or not root or not Fly.FlyBody or not Fly.FlyGyro or not cam then
        return
    end
    
    local dir = Vector3.zero
    
    if UserInputService.KeyboardEnabled then
        -- 桌面: WASD键
        local forward = UserInputService:IsKeyDown(Enum.KeyCode.W)
        local back    = UserInputService:IsKeyDown(Enum.KeyCode.S)
        local left    = UserInputService:IsKeyDown(Enum.KeyCode.A)
        local right   = UserInputService:IsKeyDown(Enum.KeyCode.D)
        
        local camCFrame = cam.CFrame
        local lookVec = camCFrame.LookVector
        local rightVec = camCFrame.RightVector
        
        if forward then
            dir = dir + lookVec
        end
        if back then
            dir = dir - lookVec
        end
        if left then
            dir = dir - rightVec
        end
        if right then
            dir = dir + rightVec
        end
    else
        -- 移动端: 使用humanoid.MoveDirection
        local moveDir = humanoid.MoveDirection
        if moveDir.Magnitude > 0 then
            local camCFrame = cam.CFrame
            local flatLook = Vector3.new(camCFrame.LookVector.X, 0, camCFrame.LookVector.Z)
            local flatRight = Vector3.new(camCFrame.RightVector.X, 0, camCFrame.RightVector.Z)
            if flatLook.Magnitude > 0 then
                flatLook = flatLook.Unit
            end
            if flatRight.Magnitude > 0 then
                flatRight = flatRight.Unit
            end
            
            local forwardWeight = moveDir:Dot(flatLook)
            local rightWeight = moveDir:Dot(flatRight)
            dir = camCFrame.LookVector * forwardWeight + camCFrame.RightVector * rightWeight
        end
    end
    
    -- 应用速度
    if dir.Magnitude > 0 then
        Fly.FlyBody.Velocity = dir.Unit * Fly.Speed
    else
        Fly.FlyBody.Velocity = Vector3.zero
    end
    
    -- 匹配相机方向
    Fly.FlyGyro.CFrame = cam.CFrame
    
    -- 保持PlatformStand状态
    humanoid.PlatformStand = true
end

local function enableFly()
    if Fly.Enabled then return end
    Fly.Enabled = true
    
    -- 如果角色存在则设置身体
    local char = player.Character
    if char then
        setupFlyBodies(char)
    end
    
    -- 连接RenderStepped
    if not Fly.renderConn then
        Fly.renderConn = RunService.RenderStepped:Connect(onRenderStepped)
    end
    
    -- 连接CharacterAdded以便在重生时重新应用
    if not Fly.charAddedConn then
        Fly.charAddedConn = player.CharacterAdded:Connect(function(char2)
            if Fly.Enabled then
                char2:WaitForChild("HumanoidRootPart")
                setupFlyBodies(char2)
            end
        end)
    end
end

local function disableFly()
    if not Fly.Enabled then return end
    Fly.Enabled = false
    
    -- 清理身体
    cleanupFlyBodies()
    
    -- 断开RenderStepped连接
    if Fly.renderConn then
        Fly.renderConn:Disconnect()
        Fly.renderConn = nil
    end
    
    -- 断开CharacterAdded连接
    if Fly.charAddedConn then
        Fly.charAddedConn:Disconnect()
        Fly.charAddedConn = nil
    end
end

-- ========== ESP核心功能 ==========

-- ESP查找和创建机制：
-- 1. ESP是通过遍历游戏中的特定对象（如门、钥匙、藏身处等）来查找的
-- 2. 每种类型的ESP都有对应的更新函数（如updateDoorESP, updateKeyESP等）
-- 3. 这些函数会在主更新循环中被定期调用，检查是否有新的对象需要添加ESP
-- 4. 当找到目标对象时，会调用addESP函数将其添加到ESPLibrary中显示
-- 5. 房间变化时会清理上一个房间的ESP，防止卡顿和内存泄漏
-- 6. 玩家ESP通过监听玩家加入/离开事件来动态添加/移除

-- 清理特定类型的ESP对象
local function clearESP(espType)
    if espObjects[espType] then
        for obj, espData in pairs(espObjects[espType]) do
            if espData then
                ESPLibrary:RemoveESP(obj)
            end
        end
        espObjects[espType] = {}
    end
end

-- 清理所有ESP
local function clearAllESP()
    for espType, _ in pairs(ESP_SETTINGS) do
        clearESP(espType)
    end
end

-- 添加ESP对象
local function addESP(obj, text, color, espType)
    if not obj or not espObjects[espType] then return end
    
    if not espObjects[espType][obj] then
        ESPLibrary:AddESP(obj, text, color)
        espObjects[espType][obj] = {
            object = obj,
            text = text,
            color = color
        }
    end
end

-- 移除ESP对象
local function removeESP(obj, espType)
    if not obj or not espObjects[espType] then return end
    
    if espObjects[espType][obj] then
        ESPLibrary:RemoveESP(obj)
        espObjects[espType][obj] = nil
    end
end

-- ========== 获取金币数量函数 ==========
local function getGoldValue(goldObj)
    if not goldObj or not goldObj:IsA("Model") then return nil end
    
    if goldObj:GetAttribute("GoldValue") then
        return goldObj:GetAttribute("GoldValue")
    end
    
    for _, child in pairs(goldObj:GetChildren()) do
        if child:IsA("NumberValue") and child.Name == "GoldValue" then
            return child.Value
        end
    end
    
    for _, child in pairs(goldObj:GetChildren()) do
        if child:IsA("StringValue") and child.Name == "GoldValue" then
            return tonumber(child.Value) or nil
        end
    end
    
    local goldPattern = goldObj:FindFirstChild("GoldPile") or goldObj:FindFirstChild("Gold")
    if goldPattern then
        local goldValueObj = goldPattern:FindFirstChild("GoldValue")
        if goldValueObj and goldValueObj:IsA("NumberValue") then
            return goldValueObj.Value
        end
    end
    
    return nil
end

-- ========== 门ESP功能 ==========
local function updateDoorESP()
    if not ESP_SETTINGS.Door.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local lastRoom = currentRoom - 1
    
    -- 清理上一个房间的门（参考第2个文件逻辑）
    if lastRoom > 0 then
        local lastRoomObj = workspace.CurrentRooms:FindFirstChild(tostring(lastRoom))
        if lastRoomObj and lastRoomObj:FindFirstChild("Door") and lastRoomObj.Door:FindFirstChild("Door") then
            local door = lastRoomObj.Door.Door
            if espObjects.Door[door] then
                removeESP(door, "Door")
            end
        end
    end
    
    -- 显示当前房间的门
    local currentRoomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    if currentRoomObj and currentRoomObj:FindFirstChild("Door") and currentRoomObj.Door:FindFirstChild("Door") then
        local door = currentRoomObj.Door.Door
        
        if not door:GetAttribute("Used") then
            local roomID = currentRoomObj.Door:GetAttribute("RoomID") or currentRoom
            
            -- 修复：只有在门有锁时才显示"已锁"
            local lockText = ""
            if currentRoomObj.Door:FindFirstChild("Lock") then
                lockText = "[已锁] "
            end
            local text = string.format("%s门 %s", lockText, roomID)
            
            addESP(door, text, ESP_COLORS.Door, "Door")
        end
    end
end

-- ========== 钥匙ESP功能 ==========
local function updateKeyESP()
    if not ESP_SETTINGS.Key.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个钥匙（参考第2个文件逻辑）
    for key, _ in pairs(espObjects.Key) do
        removeESP(key, "Key")
    end
    
    -- 在当前房间中查找钥匙
    local function recursiveSearch(obj)
        if not scriptRunning then return end
        
        if obj.Name == "Key" then
            local parent = obj.Parent
            if parent and parent.Name == "Hitbox" then
                parent = parent.Parent
                if parent and parent.Name == "KeyObtain" then
                    if not parent:GetAttribute("Used") then
                        local text = "钥匙"
                        addESP(obj, text, ESP_COLORS.Key, "Key")
                    end
                end
            end
        end
        
        for _, child in pairs(obj:GetChildren()) do
            recursiveSearch(child)
        end
    end
    
    recursiveSearch(roomObj)
end

-- ========== 藏身处ESP功能 ==========
local function updateHidingSpotESP()
    if not ESP_SETTINGS.HidingSpot.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个房间的藏身处
    for spot, _ in pairs(espObjects.HidingSpot) do
        removeESP(spot, "HidingSpot")
    end
    
    local assets = roomObj:FindFirstChild("Assets")
    if assets then
        for _, v in ipairs(assets:GetChildren()) do
            local textName = HidingSpots[v.Name]
            if textName and v.PrimaryPart then
                addESP(v, textName, ESP_COLORS.HidingSpot, "HidingSpot")
            end
        end
    end
end

-- ========== 玩家ESP功能 ==========
local function updatePlayersESP()
    if not ESP_SETTINGS.Players.enabled then return end
    
    local currentPlayers = {}
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            addESP(plr.Character, plr.Name, ESP_COLORS.Players, "Players")
            currentPlayers[plr.Character] = true
        end
    end
    
    -- 清理已离开的玩家
    for char, _ in pairs(espObjects.Players) do
        if not currentPlayers[char] then
            removeESP(char, "Players")
        end
    end
end

-- ========== 书籍ESP功能 ==========
local function updateBooksESP()
    if not ESP_SETTINGS.Books.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个房间的书籍
    for book, _ in pairs(espObjects.Books) do
        removeESP(book, "Books")
    end
    
    for _, v in ipairs(roomObj:GetDescendants()) do
        if v.Name == "LiveHintBook" then
            addESP(v, "书", ESP_COLORS.Books, "Books")
        end
    end
end

-- ========== 电闸ESP功能 ==========
local function updateBreakerESP()
    if not ESP_SETTINGS.Breaker.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个房间的电闸
    for breaker, _ in pairs(espObjects.Breaker) do
        removeESP(breaker, "Breaker")
    end
    
    for _, v in ipairs(roomObj:GetDescendants()) do
        if v.Name == "LiveBreakerPolePickup" then
            addESP(v, "电闸", ESP_COLORS.Breaker, "Breaker")
        end
    end
end

-- ========== 物品ESP功能 ==========
local function updateItemsESP()
    if not ESP_SETTINGS.Items.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个房间的物品
    for item, _ in pairs(espObjects.Items) do
        removeESP(item, "Items")
    end
    
    for _, i in ipairs(roomObj:GetDescendants()) do
        local name = Item[i.Name]
        if name and i.PrimaryPart then
            addESP(i, name, ESP_COLORS.Items, "Items")
        end
    end
end

-- ========== 金币ESP功能 ==========
local function updateGoldESP()
    if not ESP_SETTINGS.Gold.enabled then return end
    
    local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    local roomObj = workspace.CurrentRooms:FindFirstChild(tostring(currentRoom))
    
    if not roomObj then return end
    
    -- 清理上一个房间的金币
    for gold, _ in pairs(espObjects.Gold) do
        removeESP(gold, "Gold")
    end
    
    for _, v in ipairs(roomObj:GetDescendants()) do
        if v.Name == "GoldPile" or v.Name == "Gold" then
            local goldValue = getGoldValue(v)
            local text = "金币"
            
            if goldValue then
                text = string.format("金币 x%d", goldValue)
            end
            
            addESP(v, text, ESP_COLORS.Gold, "Gold")
        end
    end
end

-- ========== 主更新循环 ==========
local updateConnection
local playerUpdateConnection
local godmodeUpdateConnection
local updateCounter = 0

local function startESPUpdates()
    if updateConnection then
        updateConnection:Disconnect()
    end
    
    updateConnection = RunService.Heartbeat:Connect(function()
        if not scriptRunning then
            if updateConnection then
                updateConnection:Disconnect()
            end
            return
        end
        
        updateCounter = updateCounter + 1
        
        -- 每10帧更新一次（平衡性能）
        if updateCounter >= 10 then
            updateDoorESP()
            updateKeyESP()
            updateHidingSpotESP()
            updatePlayersESP()
            updateBooksESP()
            updateBreakerESP()
            updateItemsESP()
            updateGoldESP()
            updateCounter = 0
        end
    end)
end

-- 上帝模式更新循环
local function startGodmodeUpdates()
    if godmodeUpdateConnection then
        godmodeUpdateConnection:Disconnect()
    end
    
    godmodeUpdateConnection = RunService.RenderStepped:Connect(function()
        if not scriptRunning then
            if godmodeUpdateConnection then
                godmodeUpdateConnection:Disconnect()
            end
            return
        end
        
        -- 更新上帝模式
        if EXPLOIT_SETTINGS.GodMode.enabled then
            GodmodeConfig.GodmodeActive = true
            updateGodmode()
        else
            GodmodeConfig.GodmodeActive = false
            safeDisableGod()
        end
    end)
end

local function startPlayerUpdates()
    if playerUpdateConnection then
        playerUpdateConnection:Disconnect()
    end
    
    playerUpdateConnection = RunService.Heartbeat:Connect(function()
        if not scriptRunning then
            if playerUpdateConnection then
                playerUpdateConnection:Disconnect()
            end
            return
        end
        
        local character = player.Character
        if not character then return end
        
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        -- 速度提升（使用速度绕过系统）
        if PLAYER_SETTINGS.SpeedBoost.enabled then
            -- 根据是否开启速度绕过决定最大速度
            local maxSpeed
            if EXPLOIT_SETTINGS.SpeedBypass.enabled then
                maxSpeed = 50
            else
                maxSpeed = 21
            end
            
            -- 限制速度在合理范围内
            PLAYER_SETTINGS.SpeedBoost.speed = math.clamp(PLAYER_SETTINGS.SpeedBoost.speed, 15, maxSpeed)
            humanoid.WalkSpeed = PLAYER_SETTINGS.SpeedBoost.speed
        end
        
        -- 穿墙
        if PLAYER_SETTINGS.Noclip.enabled then
            if character:FindFirstChild("Collision") then
                character.Collision.CanCollide = false
            end
            if character:FindFirstChild("HumanoidRootPart") then
                character.HumanoidRootPart.CanCollide = false
            end
        end
        
        -- 无加速度
        if PLAYER_SETTINGS.Noacceleration.enabled then
            if character.HumanoidRootPart then
                character.HumanoidRootPart.CustomPhysicalProperties = PhysicalProperties.new(100, 0.5, 0.2)
            end
            if character:FindFirstChild("Collision") then
                character.Collision.CustomPhysicalProperties = PhysicalProperties.new(100, 0.5, 0.2)
            end
        else
            if character.HumanoidRootPart then
                character.HumanoidRootPart.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.2, 0.2)
            end
            if character:FindFirstChild("Collision") then
                character.Collision.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.2, 0.2)
            end
        end
        
        -- 全亮
        if PLAYER_SETTINGS.Fullbright.enabled then
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        end
        
        -- 飞行速度限制
        if Fly.Enabled then
            -- 根据是否开启速度绕过决定最大飞行速度
            local maxFlySpeed
            if EXPLOIT_SETTINGS.SpeedBypass.enabled then
                maxFlySpeed = 50
            else
                maxFlySpeed = 50  -- 飞行默认上限50
            end
            
            -- 限制飞行速度在合理范围内
            Fly.Speed = math.clamp(Fly.Speed, 10, maxFlySpeed)
        end
    end)
end

local function stopESPUpdates()
    if updateConnection then
        updateConnection:Disconnect()
        updateConnection = nil
    end
end

local function stopGodmodeUpdates()
    if godmodeUpdateConnection then
        godmodeUpdateConnection:Disconnect()
        godmodeUpdateConnection = nil
    end
end

local function stopPlayerUpdates()
    if playerUpdateConnection then
        playerUpdateConnection:Disconnect()
        playerUpdateConnection = nil
    end
end

-- ========== 房间变化监听（核心防卡顿逻辑）==========
local function setupRoomChangeListener()
    local lastRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
    
    LocalPlayer:GetAttributeChangedSignal("CurrentRoom"):Connect(function()
        local currentRoom = LocalPlayer:GetAttribute("CurrentRoom") or 1
        
        -- 当房间变化时，清理上一个房间的ESP（参考第2个文件逻辑）
        if currentRoom ~= lastRoom then
            -- 房间变化时，清理所有ESP（除了玩家ESP）
            clearESP("Key")
            clearESP("HidingSpot")
            clearESP("Books")
            clearESP("Breaker")
            clearESP("Items")
            clearESP("Gold")
            
            lastRoom = currentRoom
        end
    end)
end

-- ========== 玩家连接监听 ==========
local playerConnections = {}

local function setupPlayerESPListeners()
    -- 监听玩家加入
    Players.PlayerAdded:Connect(function(plr)
        if not ESP_SETTINGS.Players.enabled then return end
        
        playerConnections[plr] = plr.CharacterAdded:Connect(function(char)
            if ESP_SETTINGS.Players.enabled then
                addESP(char, plr.Name, ESP_COLORS.Players, "Players")
            end
        end)
    end)
    
    -- 监听玩家离开
    Players.PlayerRemoving:Connect(function(plr)
        if playerConnections[plr] then
            playerConnections[plr]:Disconnect()
            playerConnections[plr] = nil
        end
    end)
    
    -- 为已存在的玩家添加监听
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            playerConnections[plr] = plr.CharacterAdded:Connect(function(char)
                if ESP_SETTINGS.Players.enabled then
                    addESP(char, plr.Name, ESP_COLORS.Players, "Players")
                end
            end)
        end
    end
end

-- ========== 无限跳跃功能 ==========
local function setupInfiniteJump()
    UserInputService.JumpRequest:Connect(function()
        if PLAYER_SETTINGS.InfiniteJump.enabled and player.Character then
            player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

-- ========== 启用跳跃功能 ==========
local function setupEnableJump()
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if player.Character then
            player.Character:SetAttribute("CanJump", PLAYER_SETTINGS.EnableJump.enabled)
        end
    end)
    
    if player.Character then
        player.Character:SetAttribute("CanJump", PLAYER_SETTINGS.EnableJump.enabled)
    end
end

-- ========== 防AFK功能 ==========
local function setupAntiAFK()
    player.Idled:Connect(function()
        if PLAYER_SETTINGS.AntiAfk.enabled then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end
    end)
end

-- ========== 环境高亮功能 ==========
local ENVIRONMENT_HIGHLIGHT = {
    enabled = false,
    originalSettings = {}
}

local function enableEnvironmentHighlight()
    if ENVIRONMENT_HIGHLIGHT.enabled then return end
    
    ENVIRONMENT_HIGHLIGHT.originalSettings = {
        Ambient = Lighting.Ambient,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows
    }
    
    Lighting.Ambient = Color3.new(0.8, 0.8, 0.8)
    Lighting.Brightness = 3
    Lighting.GlobalShadows = false
    
    ENVIRONMENT_HIGHLIGHT.enabled = true
end

local function disableEnvironmentHighlight()
    if not ENVIRONMENT_HIGHLIGHT.enabled then return end
    
    if ENVIRONMENT_HIGHLIGHT.originalSettings.Ambient then
        Lighting.Ambient = ENVIRONMENT_HIGHLIGHT.originalSettings.Ambient
    end
    if ENVIRONMENT_HIGHLIGHT.originalSettings.Brightness then
        Lighting.Brightness = ENVIRONMENT_HIGHLIGHT.originalSettings.Brightness
    end
    if ENVIRONMENT_HIGHLIGHT.originalSettings.GlobalShadows ~= nil then
        Lighting.GlobalShadows = ENVIRONMENT_HIGHLIGHT.originalSettings.GlobalShadows
    end
    
    ENVIRONMENT_HIGHLIGHT.enabled = false
end

-- ========== 快速关闭脚本功能 ==========
local function shutdownScript()
    if not scriptRunning then return end
    
    scriptRunning = false
    
    -- 停止所有更新
    stopESPUpdates()
    stopPlayerUpdates()
    stopGodmodeUpdates()
    
    -- 清理所有ESP
    clearAllESP()
    
    -- 卸载ESPLibrary
    if ESPLibrary then
        ESPLibrary:Unload()
    end
    
    -- 恢复环境设置
    if ENVIRONMENT_HIGHLIGHT.enabled then
        disableEnvironmentHighlight()
    end
    
    -- 禁用飞行
    disableFly()
    
    -- 禁用速度绕过
    if EXPLOIT_SETTINGS.SpeedBypass.enabled then
        StopSpeedBypass()
    end
    
    -- 禁用上帝模式
    if EXPLOIT_SETTINGS.GodMode.enabled then
        safeDisableGod()
        GodmodeConfig.ActiveEntities = {}
    end
    
    -- 禁用第三人称
    PLAYER_SETTINGS.ThirdPerson.enabled = false
    if thirdPersonConnection then
        thirdPersonConnection:Disconnect()
        thirdPersonConnection = nil
    end
    
    -- 恢复玩家设置
    if player.Character then
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
        end
        
        -- 恢复碰撞
        if player.Character:FindFirstChild("Collision") then
            player.Character.Collision.CanCollide = true
        end
        if player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CanCollide = true
        end
        
        -- 恢复上帝模式
        if EXPLOIT_SETTINGS.GodMode.enabled then
            player.Character.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
        end
    end
    
    -- 恢复光照
    Lighting.Ambient = Color3.fromRGB(0, 0, 0)
    
    -- 清理玩家连接
    for _, connection in pairs(playerConnections) do
        connection:Disconnect()
    end
    playerConnections = {}
    
    -- 销毁UI
    pcall(function()
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            local lsDoorsUI = playerGui:FindFirstChild("LSDoorsUI")
            if lsDoorsUI then
                lsDoorsUI:Destroy()
            end
        end
    end)
    
    -- 清理所有引用
    ESPLibrary = nil
end

-- ========== UI 界面代码 ==========

-- 创建主ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LSDoorsUI"
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- 创建悬浮球（更显眼的棕色）
local floatingBall = Instance.new("ImageButton")
floatingBall.Name = "FloatingBall"
floatingBall.Size = UDim2.new(0, 65, 0, 65)
floatingBall.BackgroundColor3 = Color3.fromRGB(139, 69, 19)  -- 深棕色
floatingBall.BackgroundTransparency = 0.3
floatingBall.AutoButtonColor = false
floatingBall.BorderSizePixel = 0
floatingBall.ZIndex = 100

local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = UDim.new(1, 0)
ballCorner.Parent = floatingBall

-- 悬浮球边框
local ballStroke = Instance.new("UIStroke")
ballStroke.Color = Color3.fromRGB(210, 105, 30)  -- 亮棕色边框
ballStroke.Thickness = 2
ballStroke.Transparency = 0.2
ballStroke.Parent = floatingBall

-- 悬浮球文字 "LS"
local ballText = Instance.new("TextLabel")
ballText.Name = "LSText"
ballText.Size = UDim2.new(1, 0, 1, 0)
ballText.Position = UDim2.new(0, 0, 0, 0)
ballText.BackgroundTransparency = 1
ballText.Text = "LS"
ballText.TextColor3 = Color3.fromRGB(255, 228, 196)  -- 亮小麦色
ballText.TextSize = 24
ballText.Font = Enum.Font.SourceSansBold
ballText.ZIndex = 101
ballText.Parent = floatingBall

-- 创建主UI容器
local mainUIContainer = Instance.new("Frame")
mainUIContainer.Name = "MainUIContainer"
mainUIContainer.BackgroundTransparency = 1
mainUIContainer.BorderSizePixel = 0
mainUIContainer.Visible = false
mainUIContainer.ZIndex = 50

-- 创建主UI
local mainUI = Instance.new("Frame")
mainUI.Name = "MainUI"
mainUI.Size = UDim2.new(1, 0, 1, 0)
mainUI.BackgroundColor3 = Color3.fromRGB(60, 48, 40)  -- 深棕色
mainUI.BackgroundTransparency = 0.2
mainUI.BorderSizePixel = 0
mainUI.ZIndex = 51

local mainUICorner = Instance.new("UICorner")
mainUICorner.CornerRadius = UDim.new(0.08, 0)
mainUICorner.Parent = mainUI

-- 主UI边框
local mainUIStroke = Instance.new("UIStroke")
mainUIStroke.Color = Color3.fromRGB(210, 105, 30)  -- 亮棕色边框
mainUIStroke.Thickness = 2
mainUIStroke.Transparency = 0.3
mainUIStroke.Parent = mainUI

-- 标题文字
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(0, 180, 0, 35)
titleLabel.Position = UDim2.new(0, 20, 0, 15)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "LS DOORS"
titleLabel.TextColor3 = Color3.fromRGB(255, 228, 196)  -- 亮小麦色
titleLabel.TextSize = 22
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 53
titleLabel.Parent = mainUI

-- 作者标签
local authorLabel = Instance.new("TextLabel")
authorLabel.Name = "Author"
authorLabel.Size = UDim2.new(0, 180, 0, 30)
authorLabel.Position = UDim2.new(0, 20, 0, 45)
authorLabel.BackgroundTransparency = 1
authorLabel.Text = "by BearLing"
authorLabel.TextColor3 = Color3.fromRGB(210, 180, 140)
authorLabel.TextSize = 14
authorLabel.Font = Enum.Font.SourceSansSemibold
authorLabel.TextXAlignment = Enum.TextXAlignment.Left
authorLabel.ZIndex = 53
authorLabel.Parent = mainUI

-- 关闭按钮
local closeButton = Instance.new("ImageButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 35, 0, 35)
closeButton.Position = UDim2.new(1, -45, 0, 15)
closeButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
closeButton.BackgroundTransparency = 0.4
closeButton.BorderSizePixel = 0
closeButton.ZIndex = 53

local closeButtonCorner = Instance.new("UICorner")
closeButtonCorner.CornerRadius = UDim.new(0.5, 0)
closeButtonCorner.Parent = closeButton

local closeIcon = Instance.new("ImageLabel")
closeIcon.Name = "CloseIcon"
closeIcon.Size = UDim2.new(0.6, 0, 0.6, 0)
closeIcon.Position = UDim2.new(0.2, 0, 0.2, 0)
closeIcon.BackgroundTransparency = 1
closeIcon.Image = "rbxassetid://3926305904"
closeIcon.ImageColor3 = Color3.fromRGB(255, 228, 196)
closeIcon.ImageRectOffset = Vector2.new(284, 4)
closeIcon.ImageRectSize = Vector2.new(24, 24)
closeIcon.ZIndex = 54
closeIcon.Parent = closeButton

closeButton.Parent = mainUI

-- 内容区域
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -40, 1, -90)
contentFrame.Position = UDim2.new(0, 20, 0, 70)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ZIndex = 51
contentFrame.Parent = mainUI

-- 侧边栏
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 90, 1, 0)
sidebar.Position = UDim2.new(0, 0, 0, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(50, 40, 35)
sidebar.BackgroundTransparency = 0.4
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 52

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 8)
sidebarCorner.Parent = sidebar

-- 侧边栏滚动框
local sidebarScrolling = Instance.new("ScrollingFrame")
sidebarScrolling.Name = "SidebarScrolling"
sidebarScrolling.Size = UDim2.new(1, 0, 1, 0)
sidebarScrolling.Position = UDim2.new(0, 0, 0, 0)
sidebarScrolling.BackgroundTransparency = 1
sidebarScrolling.BorderSizePixel = 0
sidebarScrolling.ScrollBarThickness = 4
sidebarScrolling.ScrollBarImageColor3 = COLORS.lightText
sidebarScrolling.ZIndex = 53
sidebarScrolling.Parent = sidebar

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Name = "SidebarLayout"
sidebarLayout.Padding = UDim.new(0, 8)
sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Parent = sidebarScrolling

-- 主功能区域
local mainContent = Instance.new("Frame")
mainContent.Name = "MainContent"
mainContent.Size = UDim2.new(1, -100, 1, 0)
mainContent.Position = UDim2.new(0, 100, 0, 0)
mainContent.BackgroundColor3 = Color3.fromRGB(50, 40, 35)
mainContent.BackgroundTransparency = 0.4
mainContent.BorderSizePixel = 0
mainContent.ZIndex = 52

local mainContentCorner = Instance.new("UICorner")
mainContentCorner.CornerRadius = UDim.new(0, 8)
mainContentCorner.Parent = mainContent

-- 主内容滚动框
local mainContentScrolling = Instance.new("ScrollingFrame")
mainContentScrolling.Name = "MainContentScrolling"
mainContentScrolling.Size = UDim2.new(1, 0, 1, 0)
mainContentScrolling.Position = UDim2.new(0, 0, 0, 0)
mainContentScrolling.BackgroundTransparency = 1
mainContentScrolling.BorderSizePixel = 0
mainContentScrolling.ScrollBarThickness = 4
mainContentScrolling.ScrollBarImageColor3 = COLORS.lightText
mainContentScrolling.ZIndex = 53
mainContentScrolling.Parent = mainContent

local mainContentLayout = Instance.new("UIListLayout")
mainContentLayout.Name = "MainContentLayout"
mainContentLayout.Padding = UDim.new(0, 15)
mainContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
mainContentLayout.Parent = mainContentScrolling

-- ========== 创建开关样式函数 ==========
local function createToggleSwitch(parent, text, initialState, callback, layoutOrder)
    local toggleContainer = Instance.new("Frame")
    toggleContainer.Name = "ToggleContainer"
    toggleContainer.Size = UDim2.new(0.9, 0, 0, 40)
    toggleContainer.BackgroundTransparency = 1
    toggleContainer.BorderSizePixel = 0
    toggleContainer.ZIndex = 55
    
    local toggleLayout = Instance.new("UIListLayout")
    toggleLayout.Name = "ToggleLayout"
    toggleLayout.FillDirection = Enum.FillDirection.Horizontal
    toggleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    toggleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    toggleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    toggleLayout.Padding = UDim.new(0, 10)
    toggleLayout.Parent = toggleContainer
    
    -- 标签
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = COLORS.text
    label.TextSize = 14
    label.Font = Enum.Font.SourceSansSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 56
    label.LayoutOrder = 1
    label.Parent = toggleContainer
    
    -- 开关背景
    local toggleBackground = Instance.new("TextButton")
    toggleBackground.Name = "ToggleBackground"
    toggleBackground.Size = UDim2.new(0, 45, 0, 22)
    toggleBackground.BackgroundColor3 = initialState and Color3.fromRGB(210, 105, 30) or Color3.fromRGB(100, 80, 65)
    toggleBackground.BackgroundTransparency = 0.4
    toggleBackground.BorderSizePixel = 0
    toggleBackground.Text = ""
    toggleBackground.ZIndex = 56
    toggleBackground.LayoutOrder = 2
    
    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0.5, 0)
    toggleCorner.Parent = toggleBackground
    
    -- 开关按钮
    local toggleButton = Instance.new("Frame")
    toggleButton.Name = "ToggleButton"
    toggleButton.Size = UDim2.new(0, 18, 0, 18)
    toggleButton.Position = UDim2.new(0, initialState and 23 or 4, 0, 2)
    toggleButton.BackgroundColor3 = COLORS.text
    toggleButton.BorderSizePixel = 0
    toggleButton.ZIndex = 57
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0.5, 0)
    buttonCorner.Parent = toggleButton
    
    toggleButton.Parent = toggleBackground
    
    -- 点击事件
    local isOn = initialState
    
    local function toggleState()
        isOn = not isOn
        
        if isOn then
            TweenService:Create(toggleBackground, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(210, 105, 30),
                BackgroundTransparency = 0.3
            }):Play()
            TweenService:Create(toggleButton, TweenInfo.new(0.2), {
                Position = UDim2.new(0, 23, 0, 2)
            }):Play()
        else
            TweenService:Create(toggleBackground, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(100, 80, 65),
                BackgroundTransparency = 0.4
            }):Play()
            TweenService:Create(toggleButton, TweenInfo.new(0.2), {
                Position = UDim2.new(0, 4, 0, 2)
            }):Play()
        end
        
        if callback then
            callback(isOn)
        end
    end
    
    toggleBackground.MouseButton1Click:Connect(toggleState)
    
    toggleBackground.Parent = toggleContainer
    toggleContainer.Parent = parent
    
    return toggleContainer
end

-- ========== 创建功能模块背景板 ==========
local function createModuleFrame(layoutOrder, height)
    local moduleFrame = Instance.new("Frame")
    moduleFrame.Name = "ModuleFrame"
    moduleFrame.Size = UDim2.new(0.9, 0, 0, height)
    moduleFrame.BackgroundColor3 = Color3.fromRGB(60, 50, 40)
    moduleFrame.BackgroundTransparency = 0.6
    moduleFrame.BorderSizePixel = 0
    moduleFrame.ZIndex = 55
    moduleFrame.LayoutOrder = layoutOrder
    
    local moduleCorner = Instance.new("UICorner")
    moduleCorner.CornerRadius = UDim.new(0, 8)
    moduleCorner.Parent = moduleFrame
    
    local moduleStroke = Instance.new("UIStroke")
    moduleStroke.Color = Color3.fromRGB(210, 105, 30)
    moduleStroke.Thickness = 1
    moduleStroke.Transparency = 0.6
    moduleStroke.Parent = moduleFrame
    
    return moduleFrame
end

-- ========== 创建配置按钮函数 ==========
local function createConfigButton(parent, callback)
    local configButton = Instance.new("TextButton")
    configButton.Name = "ConfigButton"
    configButton.Size = UDim2.new(0, 80, 0, 25)
    configButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    configButton.BackgroundTransparency = 0.4
    configButton.BorderSizePixel = 0
    configButton.Text = "配置"
    configButton.TextColor3 = COLORS.text
    configButton.TextSize = 12
    configButton.Font = Enum.Font.SourceSansSemibold
    configButton.ZIndex = 56
    
    local configCorner = Instance.new("UICorner")
    configCorner.CornerRadius = UDim.new(0, 6)
    configCorner.Parent = configButton
    
    -- 悬停效果
    configButton.MouseButton1Down:Connect(function()
        TweenService:Create(configButton, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.3
        }):Play()
    end)
    
    configButton.MouseButton1Up:Connect(function()
        TweenService:Create(configButton, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.4
        }):Play()
    end)
    
    -- 点击事件
    configButton.MouseButton1Click:Connect(function()
        if callback then
            callback()
        end
    end)
    
    return configButton
end

-- ========== 平滑拖动功能函数 ==========
local function makeDraggable(frame, handle)
    local dragging = false
    local dragInput
    local dragStart
    local startPos
    
    local function update(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X,
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
    end
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

-- ========== 创建配置面板函数 ==========
local function createConfigPanel(title, defaultValue, minValue, maxValue, step, callback)
    -- 如果已经有配置面板打开，先关闭它
    if currentConfigPanel then
        currentConfigPanel:Destroy()
        currentConfigPanel = nil
    end
    
    -- 创建配置面板容器
    local configPanel = Instance.new("Frame")
    configPanel.Name = "ConfigPanel"
    configPanel.Size = UDim2.new(0, 220, 0, 140)
    configPanel.Position = UDim2.new(0.5, -110, 0.5, -70)
    configPanel.AnchorPoint = Vector2.new(0.5, 0.5)
    configPanel.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
    configPanel.BackgroundTransparency = 0.2
    configPanel.BorderSizePixel = 0
    configPanel.ZIndex = 100
    
    local configCorner = Instance.new("UICorner")
    configCorner.CornerRadius = UDim.new(0, 10)
    configCorner.Parent = configPanel
    
    local configStroke = Instance.new("UIStroke")
    configStroke.Color = Color3.fromRGB(210, 105, 30)
    configStroke.Thickness = 2
    configStroke.Transparency = 0.3
    configStroke.Parent = configPanel
    
    -- 添加拖动功能
    makeDraggable(configPanel, configPanel)
    
    -- 标题
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 30)
    titleLabel.Position = UDim2.new(0, 0, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = COLORS.text
    titleLabel.TextSize = 16
    titleLabel.Font = Enum.Font.SourceSansSemibold
    titleLabel.ZIndex = 101
    titleLabel.Parent = configPanel
    
    -- 当前值显示
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "ValueLabel"
    valueLabel.Size = UDim2.new(1, 0, 0, 40)
    valueLabel.Position = UDim2.new(0, 0, 0.3, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(defaultValue)
    valueLabel.TextColor3 = COLORS.text
    valueLabel.TextSize = 24
    valueLabel.Font = Enum.Font.SourceSansBold
    valueLabel.ZIndex = 101
    valueLabel.Parent = configPanel
    
    -- 减按钮
    local minusButton = Instance.new("TextButton")
    minusButton.Name = "MinusButton"
    minusButton.Size = UDim2.new(0, 50, 0, 30)
    minusButton.Position = UDim2.new(0.2, 0, 0.7, -15)
    minusButton.AnchorPoint = Vector2.new(0.5, 0.5)
    minusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    minusButton.BackgroundTransparency = 0.4
    minusButton.BorderSizePixel = 0
    minusButton.Text = "-"
    minusButton.TextColor3 = COLORS.text
    minusButton.TextSize = 20
    minusButton.Font = Enum.Font.SourceSansBold
    minusButton.ZIndex = 101
    
    local minusCorner = Instance.new("UICorner")
    minusCorner.CornerRadius = UDim.new(0, 6)
    minusCorner.Parent = minusButton
    
    -- 加按钮
    local plusButton = Instance.new("TextButton")
    plusButton.Name = "PlusButton"
    plusButton.Size = UDim2.new(0, 50, 0, 30)
    plusButton.Position = UDim2.new(0.8, 0, 0.7, -15)
    plusButton.AnchorPoint = Vector2.new(0.5, 0.5)
    plusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    plusButton.BackgroundTransparency = 0.4
    plusButton.BorderSizePixel = 0
    plusButton.Text = "+"
    plusButton.TextColor3 = COLORS.text
    plusButton.TextSize = 20
    plusButton.Font = Enum.Font.SourceSansBold
    plusButton.ZIndex = 101
    
    local plusCorner = Instance.new("UICorner")
    plusCorner.CornerRadius = UDim.new(0, 6)
    plusCorner.Parent = plusButton
    
    -- 确定按钮
    local confirmButton = Instance.new("TextButton")
    confirmButton.Name = "ConfirmButton"
    confirmButton.Size = UDim2.new(0, 60, 0, 30)
    confirmButton.Position = UDim2.new(0.5, 0, 0.9, -15)
    confirmButton.AnchorPoint = Vector2.new(0.5, 0.5)
    confirmButton.BackgroundColor3 = Color3.fromRGB(210, 105, 30)
    confirmButton.BackgroundTransparency = 0.3
    confirmButton.BorderSizePixel = 0
    confirmButton.Text = "确定"
    confirmButton.TextColor3 = COLORS.text
    confirmButton.TextSize = 14
    confirmButton.Font = Enum.Font.SourceSansSemibold
    confirmButton.ZIndex = 101
    
    local confirmCorner = Instance.new("UICorner")
    confirmCorner.CornerRadius = UDim.new(0, 6)
    confirmCorner.Parent = confirmButton
    
    -- 悬停效果函数
    local function setupButtonHover(button)
        button.MouseButton1Down:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundTransparency = 0.2
            }):Play()
        end)
        
        button.MouseButton1Up:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.2), {
                BackgroundTransparency = (button == confirmButton) and 0.3 or 0.4
            }):Play()
        end)
    end
    
    setupButtonHover(minusButton)
    setupButtonHover(plusButton)
    setupButtonHover(confirmButton)
    
    -- 当前值
    local currentValue = defaultValue
    
    -- 更新显示
    local function updateDisplay()
        valueLabel.Text = tostring(currentValue)
    end
    
    -- 减按钮事件
    minusButton.MouseButton1Click:Connect(function()
        if currentValue > minValue then
            currentValue = currentValue - step
            if currentValue < minValue then
                currentValue = minValue
            end
            updateDisplay()
        end
    end)
    
    -- 加按钮事件
    plusButton.MouseButton1Click:Connect(function()
        if currentValue < maxValue then
            currentValue = currentValue + step
            if currentValue > maxValue then
                currentValue = maxValue
            end
            updateDisplay()
        end
    end)
    
    -- 确定按钮事件
    confirmButton.MouseButton1Click:Connect(function()
        if callback then
            callback(currentValue)
        end
        configPanel:Destroy()
        currentConfigPanel = nil
    end)
    
    -- 将按钮添加到面板
    minusButton.Parent = configPanel
    plusButton.Parent = configPanel
    confirmButton.Parent = configPanel
    
    -- 初始化显示
    updateDisplay()
    
    -- 记录当前配置面板
    currentConfigPanel = configPanel
    
    return configPanel
end

-- ========== 创建上帝模式配置面板函数 ==========
local function createGodmodeConfigPanel()
    -- 如果已经有配置面板打开，先关闭它
    if currentConfigPanel then
        currentConfigPanel:Destroy()
        currentConfigPanel = nil
    end
    
    -- 创建配置面板容器
    local configPanel = Instance.new("Frame")
    configPanel.Name = "GodmodeConfigPanel"
    configPanel.Size = UDim2.new(0, 250, 0, 220)
    configPanel.Position = UDim2.new(0.5, -125, 0.5, -110)
    configPanel.AnchorPoint = Vector2.new(0.5, 0.5)
    configPanel.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
    configPanel.BackgroundTransparency = 0.2
    configPanel.BorderSizePixel = 0
    configPanel.ZIndex = 100
    
    local configCorner = Instance.new("UICorner")
    configCorner.CornerRadius = UDim.new(0, 10)
    configCorner.Parent = configPanel
    
    local configStroke = Instance.new("UIStroke")
    configStroke.Color = Color3.fromRGB(210, 105, 30)
    configStroke.Thickness = 2
    configStroke.Transparency = 0.3
    configStroke.Parent = configPanel
    
    -- 添加拖动功能
    makeDraggable(configPanel, configPanel)
    
    -- 标题
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 30)
    titleLabel.Position = UDim2.new(0, 0, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "上帝模式配置"
    titleLabel.TextColor3 = COLORS.text
    titleLabel.TextSize = 18
    titleLabel.Font = Enum.Font.SourceSansSemibold
    titleLabel.ZIndex = 101
    titleLabel.Parent = configPanel
    
    -- 模式选择
    local modeFrame = Instance.new("Frame")
    modeFrame.Name = "ModeFrame"
    modeFrame.Size = UDim2.new(0.9, 0, 0, 80)
    modeFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
    modeFrame.BackgroundTransparency = 1
    modeFrame.ZIndex = 101
    
    local modeLabel = Instance.new("TextLabel")
    modeLabel.Name = "ModeLabel"
    modeLabel.Size = UDim2.new(1, 0, 0, 30)
    modeLabel.Position = UDim2.new(0, 0, 0, 0)
    modeLabel.BackgroundTransparency = 1
    modeLabel.Text = "当前模式: " .. GodmodeConfig.AutoMode
    modeLabel.TextColor3 = COLORS.text
    modeLabel.TextSize = 16
    modeLabel.Font = Enum.Font.SourceSansSemibold
    modeLabel.TextXAlignment = Enum.TextXAlignment.Left
    modeLabel.ZIndex = 102
    modeLabel.Parent = modeFrame
    
    -- 模式切换按钮
    local modeButton = Instance.new("TextButton")
    modeButton.Name = "ModeButton"
    modeButton.Size = UDim2.new(0, 120, 0, 35)
    modeButton.Position = UDim2.new(0.5, -60, 0.6, 0)
    modeButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    modeButton.BackgroundTransparency = 0.4
    modeButton.BorderSizePixel = 0
    modeButton.Text = "切换模式"
    modeButton.TextColor3 = COLORS.text
    modeButton.TextSize = 14
    modeButton.Font = Enum.Font.SourceSansSemibold
    modeButton.ZIndex = 102
    
    local modeButtonCorner = Instance.new("UICorner")
    modeButtonCorner.CornerRadius = UDim.new(0, 6)
    modeButtonCorner.Parent = modeButton
    
    -- 距离配置
    local distanceFrame = Instance.new("Frame")
    distanceFrame.Name = "DistanceFrame"
    distanceFrame.Size = UDim2.new(0.9, 0, 0, 60)
    distanceFrame.Position = UDim2.new(0.05, 0, 0.55, 0)
    distanceFrame.BackgroundTransparency = 1
    distanceFrame.ZIndex = 101
    
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Name = "DistanceLabel"
    distanceLabel.Size = UDim2.new(0.6, 0, 0, 30)
    distanceLabel.Position = UDim2.new(0, 0, 0.2, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "触发距离: " .. GodmodeConfig.AutoDistance
    distanceLabel.TextColor3 = COLORS.text
    distanceLabel.TextSize = 14
    distanceLabel.Font = Enum.Font.SourceSansSemibold
    distanceLabel.TextXAlignment = Enum.TextXAlignment.Left
    distanceLabel.ZIndex = 102
    distanceLabel.Parent = distanceFrame
    
    -- 距离减按钮
    local distanceMinusButton = Instance.new("TextButton")
    distanceMinusButton.Name = "DistanceMinusButton"
    distanceMinusButton.Size = UDim2.new(0, 30, 0, 30)
    distanceMinusButton.Position = UDim2.new(0.7, 0, 0.2, 0)
    distanceMinusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    distanceMinusButton.BackgroundTransparency = 0.4
    distanceMinusButton.BorderSizePixel = 0
    distanceMinusButton.Text = "-"
    distanceMinusButton.TextColor3 = COLORS.text
    distanceMinusButton.TextSize = 18
    distanceMinusButton.Font = Enum.Font.SourceSansBold
    distanceMinusButton.ZIndex = 102
    
    local distanceMinusCorner = Instance.new("UICorner")
    distanceMinusCorner.CornerRadius = UDim.new(0, 6)
    distanceMinusCorner.Parent = distanceMinusButton
    
    -- 距离加按钮
    local distancePlusButton = Instance.new("TextButton")
    distancePlusButton.Name = "DistancePlusButton"
    distancePlusButton.Size = UDim2.new(0, 30, 0, 30)
    distancePlusButton.Position = UDim2.new(0.9, 0, 0.2, 0)
    distancePlusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    distancePlusButton.BackgroundTransparency = 0.4
    distancePlusButton.BorderSizePixel = 0
    distancePlusButton.Text = "+"
    distancePlusButton.TextColor3 = COLORS.text
    distancePlusButton.TextSize = 18
    distancePlusButton.Font = Enum.Font.SourceSansBold
    distancePlusButton.ZIndex = 102
    
    local distancePlusCorner = Instance.new("UICorner")
    distancePlusCorner.CornerRadius = UDim.new(0, 6)
    distancePlusCorner.Parent = distancePlusButton
    
    -- 确定按钮
    local confirmButton = Instance.new("TextButton")
    confirmButton.Name = "ConfirmButton"
    confirmButton.Size = UDim2.new(0, 80, 0, 30)
    confirmButton.Position = UDim2.new(0.5, -40, 0.9, -15)
    confirmButton.AnchorPoint = Vector2.new(0.5, 0.5)
    confirmButton.BackgroundColor3 = Color3.fromRGB(210, 105, 30)
    confirmButton.BackgroundTransparency = 0.3
    confirmButton.BorderSizePixel = 0
    confirmButton.Text = "确定"
    confirmButton.TextColor3 = COLORS.text
    confirmButton.TextSize = 14
    confirmButton.Font = Enum.Font.SourceSansSemibold
    confirmButton.ZIndex = 102
    
    local confirmCorner = Instance.new("UICorner")
    confirmCorner.CornerRadius = UDim.new(0, 6)
    confirmCorner.Parent = confirmButton
    
    -- 悬停效果函数
    local function setupButtonHover(button)
        button.MouseButton1Down:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundTransparency = 0.2
            }):Play()
        end)
        
        button.MouseButton1Up:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.2), {
                BackgroundTransparency = (button == confirmButton) and 0.3 or 0.4
            }):Play()
        end)
    end
    
    setupButtonHover(modeButton)
    setupButtonHover(distanceMinusButton)
    setupButtonHover(distancePlusButton)
    setupButtonHover(confirmButton)
    
    -- 模式切换函数
    local modeCycle = {"Automatic", "Always", "Hold"}
    local currentModeIndex = table.find(modeCycle, GodmodeConfig.AutoMode) or 1
    
    local function updateModeDisplay()
        modeLabel.Text = "当前模式: " .. GodmodeConfig.AutoMode
        if GodmodeConfig.AutoMode == "Hold" then
            modeLabel.Text = modeLabel.Text .. " (G键)"
        end
    end
    
    -- 模式按钮事件
    modeButton.MouseButton1Click:Connect(function()
        currentModeIndex = currentModeIndex + 1
        if currentModeIndex > #modeCycle then
            currentModeIndex = 1
        end
        GodmodeConfig.AutoMode = modeCycle[currentModeIndex]
        updateModeDisplay()
    end)
    
    -- 距离按钮事件
    distanceMinusButton.MouseButton1Click:Connect(function()
        if GodmodeConfig.AutoDistance > 50 then
            GodmodeConfig.AutoDistance = GodmodeConfig.AutoDistance - 10
            distanceLabel.Text = "触发距离: " .. GodmodeConfig.AutoDistance
        end
    end)
    
    distancePlusButton.MouseButton1Click:Connect(function()
        if GodmodeConfig.AutoDistance < 300 then
            GodmodeConfig.AutoDistance = GodmodeConfig.AutoDistance + 10
            distanceLabel.Text = "触发距离: " .. GodmodeConfig.AutoDistance
        end
    end)
    
    -- 确定按钮事件
    confirmButton.MouseButton1Click:Connect(function()
        configPanel:Destroy()
        currentConfigPanel = nil
    end)
    
    -- 将按钮添加到面板
    modeFrame.Parent = configPanel
    modeButton.Parent = modeFrame
    
    distanceFrame.Parent = configPanel
    distanceMinusButton.Parent = distanceFrame
    distancePlusButton.Parent = distanceFrame
    
    confirmButton.Parent = configPanel
    
    -- 初始化显示
    updateModeDisplay()
    
    -- 记录当前配置面板
    currentConfigPanel = configPanel
    
    return configPanel
end

-- ========== 创建第三人称配置面板函数 ==========
local function createThirdPersonConfigPanel()
    -- 如果已经有配置面板打开，先关闭它
    if currentConfigPanel then
        currentConfigPanel:Destroy()
        currentConfigPanel = nil
    end
    
    -- 创建配置面板容器
    local configPanel = Instance.new("Frame")
    configPanel.Name = "ThirdPersonConfigPanel"
    configPanel.Size = UDim2.new(0, 250, 0, 220)
    configPanel.Position = UDim2.new(0.5, -125, 0.5, -110)
    configPanel.AnchorPoint = Vector2.new(0.5, 0.5)
    configPanel.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
    configPanel.BackgroundTransparency = 0.2
    configPanel.BorderSizePixel = 0
    configPanel.ZIndex = 100
    
    local configCorner = Instance.new("UICorner")
    configCorner.CornerRadius = UDim.new(0, 10)
    configCorner.Parent = configPanel
    
    local configStroke = Instance.new("UIStroke")
    configStroke.Color = Color3.fromRGB(210, 105, 30)
    configStroke.Thickness = 2
    configStroke.Transparency = 0.3
    configStroke.Parent = configPanel
    
    -- 添加拖动功能
    makeDraggable(configPanel, configPanel)
    
    -- 标题
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 30)
    titleLabel.Position = UDim2.new(0, 0, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "第三人称配置"
    titleLabel.TextColor3 = COLORS.text
    titleLabel.TextSize = 18
    titleLabel.Font = Enum.Font.SourceSansSemibold
    titleLabel.ZIndex = 101
    titleLabel.Parent = configPanel
    
    -- X轴配置
    local xConfigFrame = Instance.new("Frame")
    xConfigFrame.Name = "XConfigFrame"
    xConfigFrame.Size = UDim2.new(0.9, 0, 0, 50)
    xConfigFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
    xConfigFrame.BackgroundTransparency = 1
    xConfigFrame.ZIndex = 101
    
    local xLabel = Instance.new("TextLabel")
    xLabel.Name = "XLabel"
    xLabel.Size = UDim2.new(0.4, 0, 0, 30)
    xLabel.Position = UDim2.new(0, 0, 0.2, 0)
    xLabel.BackgroundTransparency = 1
    xLabel.Text = "X轴: " .. ThirdPersonSettings.X
    xLabel.TextColor3 = COLORS.text
    xLabel.TextSize = 14
    xLabel.Font = Enum.Font.SourceSansSemibold
    xLabel.TextXAlignment = Enum.TextXAlignment.Left
    xLabel.ZIndex = 102
    xLabel.Parent = xConfigFrame
    
    -- X轴减按钮
    local xMinusButton = Instance.new("TextButton")
    xMinusButton.Name = "XMinusButton"
    xMinusButton.Size = UDim2.new(0, 30, 0, 30)
    xMinusButton.Position = UDim2.new(0.6, 0, 0.2, 0)
    xMinusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    xMinusButton.BackgroundTransparency = 0.4
    xMinusButton.BorderSizePixel = 0
    xMinusButton.Text = "-"
    xMinusButton.TextColor3 = COLORS.text
    xMinusButton.TextSize = 18
    xMinusButton.Font = Enum.Font.SourceSansBold
    xMinusButton.ZIndex = 102
    
    local xMinusCorner = Instance.new("UICorner")
    xMinusCorner.CornerRadius = UDim.new(0, 6)
    xMinusCorner.Parent = xMinusButton
    
    -- X轴加按钮
    local xPlusButton = Instance.new("TextButton")
    xPlusButton.Name = "XPlusButton"
    xPlusButton.Size = UDim2.new(0, 30, 0, 30)
    xPlusButton.Position = UDim2.new(0.85, 0, 0.2, 0)
    xPlusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    xPlusButton.BackgroundTransparency = 0.4
    xPlusButton.BorderSizePixel = 0
    xPlusButton.Text = "+"
    xPlusButton.TextColor3 = COLORS.text
    xPlusButton.TextSize = 18
    xPlusButton.Font = Enum.Font.SourceSansBold
    xPlusButton.ZIndex = 102
    
    local xPlusCorner = Instance.new("UICorner")
    xPlusCorner.CornerRadius = UDim.new(0, 6)
    xPlusCorner.Parent = xPlusButton
    
    -- Y轴配置
    local yConfigFrame = Instance.new("Frame")
    yConfigFrame.Name = "YConfigFrame"
    yConfigFrame.Size = UDim2.new(0.9, 0, 0, 50)
    yConfigFrame.Position = UDim2.new(0.05, 0, 0.45, 0)
    yConfigFrame.BackgroundTransparency = 1
    yConfigFrame.ZIndex = 101
    
    local yLabel = Instance.new("TextLabel")
    yLabel.Name = "YLabel"
    yLabel.Size = UDim2.new(0.4, 0, 0, 30)
    yLabel.Position = UDim2.new(0, 0, 0.2, 0)
    yLabel.BackgroundTransparency = 1
    yLabel.Text = "Y轴: " .. ThirdPersonSettings.Y
    yLabel.TextColor3 = COLORS.text
    yLabel.TextSize = 14
    yLabel.Font = Enum.Font.SourceSansSemibold
    yLabel.TextXAlignment = Enum.TextXAlignment.Left
    yLabel.ZIndex = 102
    yLabel.Parent = yConfigFrame
    
    -- Y轴减按钮
    local yMinusButton = Instance.new("TextButton")
    yMinusButton.Name = "YMinusButton"
    yMinusButton.Size = UDim2.new(0, 30, 0, 30)
    yMinusButton.Position = UDim2.new(0.6, 0, 0.2, 0)
    yMinusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    yMinusButton.BackgroundTransparency = 0.4
    yMinusButton.BorderSizePixel = 0
    yMinusButton.Text = "-"
    yMinusButton.TextColor3 = COLORS.text
    yMinusButton.TextSize = 18
    yMinusButton.Font = Enum.Font.SourceSansBold
    yMinusButton.ZIndex = 102
    
    local yMinusCorner = Instance.new("UICorner")
    yMinusCorner.CornerRadius = UDim.new(0, 6)
    yMinusCorner.Parent = yMinusButton
    
    -- Y轴加按钮
    local yPlusButton = Instance.new("TextButton")
    yPlusButton.Name = "YPlusButton"
    yPlusButton.Size = UDim2.new(0, 30, 0, 30)
    yPlusButton.Position = UDim2.new(0.85, 0, 0.2, 0)
    yPlusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    yPlusButton.BackgroundTransparency = 0.4
    yPlusButton.BorderSizePixel = 0
    yPlusButton.Text = "+"
    yPlusButton.TextColor3 = COLORS.text
    yPlusButton.TextSize = 18
    yPlusButton.Font = Enum.Font.SourceSansBold
    yPlusButton.ZIndex = 102
    
    local yPlusCorner = Instance.new("UICorner")
    yPlusCorner.CornerRadius = UDim.new(0, 6)
    yPlusCorner.Parent = yPlusButton
    
    -- Z轴配置
    local zConfigFrame = Instance.new("Frame")
    zConfigFrame.Name = "ZConfigFrame"
    zConfigFrame.Size = UDim2.new(0.9, 0, 0, 50)
    zConfigFrame.Position = UDim2.new(0.05, 0, 0.7, 0)
    zConfigFrame.BackgroundTransparency = 1
    zConfigFrame.ZIndex = 101
    
    local zLabel = Instance.new("TextLabel")
    zLabel.Name = "ZLabel"
    zLabel.Size = UDim2.new(0.4, 0, 0, 30)
    zLabel.Position = UDim2.new(0, 0, 0.2, 0)
    zLabel.BackgroundTransparency = 1
    zLabel.Text = "Z轴: " .. ThirdPersonSettings.Z
    zLabel.TextColor3 = COLORS.text
    zLabel.TextSize = 14
    zLabel.Font = Enum.Font.SourceSansSemibold
    zLabel.TextXAlignment = Enum.TextXAlignment.Left
    zLabel.ZIndex = 102
    zLabel.Parent = zConfigFrame
    
    -- Z轴减按钮
    local zMinusButton = Instance.new("TextButton")
    zMinusButton.Name = "ZMinusButton"
    zMinusButton.Size = UDim2.new(0, 30, 0, 30)
    zMinusButton.Position = UDim2.new(0.6, 0, 0.2, 0)
    zMinusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    zMinusButton.BackgroundTransparency = 0.4
    zMinusButton.BorderSizePixel = 0
    zMinusButton.Text = "-"
    zMinusButton.TextColor3 = COLORS.text
    zMinusButton.TextSize = 18
    zMinusButton.Font = Enum.Font.SourceSansBold
    zMinusButton.ZIndex = 102
    
    local zMinusCorner = Instance.new("UICorner")
    zMinusCorner.CornerRadius = UDim.new(0, 6)
    zMinusCorner.Parent = zMinusButton
    
    -- Z轴加按钮
    local zPlusButton = Instance.new("TextButton")
    zPlusButton.Name = "ZPlusButton"
    zPlusButton.Size = UDim2.new(0, 30, 0, 30)
    zPlusButton.Position = UDim2.new(0.85, 0, 0.2, 0)
    zPlusButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    zPlusButton.BackgroundTransparency = 0.4
    zPlusButton.BorderSizePixel = 0
    zPlusButton.Text = "+"
    zPlusButton.TextColor3 = COLORS.text
    zPlusButton.TextSize = 18
    zPlusButton.Font = Enum.Font.SourceSansBold
    zPlusButton.ZIndex = 102
    
    local zPlusCorner = Instance.new("UICorner")
    zPlusCorner.CornerRadius = UDim.new(0, 6)
    zPlusCorner.Parent = zPlusButton
    
    -- 确定按钮
    local confirmButton = Instance.new("TextButton")
    confirmButton.Name = "ConfirmButton"
    confirmButton.Size = UDim2.new(0, 80, 0, 30)
    confirmButton.Position = UDim2.new(0.5, -40, 0.95, -15)
    confirmButton.AnchorPoint = Vector2.new(0.5, 0.5)
    confirmButton.BackgroundColor3 = Color3.fromRGB(210, 105, 30)
    confirmButton.BackgroundTransparency = 0.3
    confirmButton.BorderSizePixel = 0
    confirmButton.Text = "确定"
    confirmButton.TextColor3 = COLORS.text
    confirmButton.TextSize = 14
    confirmButton.Font = Enum.Font.SourceSansSemibold
    confirmButton.ZIndex = 102
    
    local confirmCorner = Instance.new("UICorner")
    confirmCorner.CornerRadius = UDim.new(0, 6)
    confirmCorner.Parent = confirmButton
    
    -- 悬停效果函数
    local function setupButtonHover(button)
        button.MouseButton1Down:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.1), {
                BackgroundTransparency = 0.2
            }):Play()
        end)
        
        button.MouseButton1Up:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.2), {
                BackgroundTransparency = (button == confirmButton) and 0.3 or 0.4
            }):Play()
        end)
    end
    
    setupButtonHover(xMinusButton)
    setupButtonHover(xPlusButton)
    setupButtonHover(yMinusButton)
    setupButtonHover(yPlusButton)
    setupButtonHover(zMinusButton)
    setupButtonHover(zPlusButton)
    setupButtonHover(confirmButton)
    
    -- 更新显示函数
    local function updateDisplay()
        xLabel.Text = "X轴: " .. ThirdPersonSettings.X
        yLabel.Text = "Y轴: " .. ThirdPersonSettings.Y
        zLabel.Text = "Z轴: " .. ThirdPersonSettings.Z
    end
    
    -- X轴按钮事件
    xMinusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.X = ThirdPersonSettings.X - 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    xPlusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.X = ThirdPersonSettings.X + 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    -- Y轴按钮事件
    yMinusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.Y = ThirdPersonSettings.Y - 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    yPlusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.Y = ThirdPersonSettings.Y + 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    -- Z轴按钮事件
    zMinusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.Z = ThirdPersonSettings.Z - 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    zPlusButton.MouseButton1Click:Connect(function()
        ThirdPersonSettings.Z = ThirdPersonSettings.Z + 0.5
        updateDisplay()
        if PLAYER_SETTINGS.ThirdPerson.enabled then
            setupThirdPerson()
        end
    end)
    
    -- 确定按钮事件
    confirmButton.MouseButton1Click:Connect(function()
        configPanel:Destroy()
        currentConfigPanel = nil
    end)
    
    -- 将按钮添加到面板
    xConfigFrame.Parent = configPanel
    xMinusButton.Parent = xConfigFrame
    xPlusButton.Parent = xConfigFrame
    
    yConfigFrame.Parent = configPanel
    yMinusButton.Parent = yConfigFrame
    yPlusButton.Parent = yConfigFrame
    
    zConfigFrame.Parent = configPanel
    zMinusButton.Parent = zConfigFrame
    zPlusButton.Parent = zConfigFrame
    
    confirmButton.Parent = configPanel
    
    -- 初始化显示
    updateDisplay()
    
    -- 记录当前配置面板
    currentConfigPanel = configPanel
    
    return configPanel
end

-- ========== ESP界面内容 ==========
local function createESPContent()
    local espContent = Instance.new("Frame")
    espContent.Name = "ESPContent"
    espContent.Size = UDim2.new(1, 0, 0, 0)
    espContent.BackgroundTransparency = 1
    espContent.BorderSizePixel = 0
    espContent.ZIndex = 54
    espContent.LayoutOrder = 1
    
    local espLayout = Instance.new("UIListLayout")
    espLayout.Name = "ESPLayout"
    espLayout.Padding = UDim.new(0, 15)
    espLayout.SortOrder = Enum.SortOrder.LayoutOrder
    espLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    espLayout.Parent = espContent
    
    -- ESP功能标题
    local espTitle = Instance.new("TextLabel")
    espTitle.Name = "ESPTitle"
    espTitle.Size = UDim2.new(0.9, 0, 0, 40)
    espTitle.BackgroundTransparency = 1
    espTitle.Text = "ESP功能"
    espTitle.TextColor3 = COLORS.text
    espTitle.TextSize = 18
    espTitle.Font = Enum.Font.SourceSansSemibold
    espTitle.TextXAlignment = Enum.TextXAlignment.Center
    espTitle.ZIndex = 55
    espTitle.LayoutOrder = 1
    espTitle.Parent = espContent
    
    -- 门ESP模块
    local doorModuleFrame = createModuleFrame(2, 60)
    
    local doorModuleLayout = Instance.new("UIListLayout")
    doorModuleLayout.Name = "DoorModuleLayout"
    doorModuleLayout.Padding = UDim.new(0, 8)
    doorModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    doorModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    doorModuleLayout.Parent = doorModuleFrame
    
    local doorModulePadding = Instance.new("UIPadding")
    doorModulePadding.Name = "DoorModulePadding"
    doorModulePadding.PaddingTop = UDim.new(0, 8)
    doorModulePadding.PaddingBottom = UDim.new(0, 8)
    doorModulePadding.Parent = doorModuleFrame
    
    local doorToggleContainer = createToggleSwitch(doorModuleFrame, "门透视", ESP_SETTINGS.Door.enabled, function(isOn)
        ESP_SETTINGS.Door.enabled = isOn
        if not isOn then
            clearESP("Door")
        end
    end, 1)
    
    doorModuleFrame.Parent = espContent
    
    -- 钥匙ESP模块
    local keyModuleFrame = createModuleFrame(3, 60)
    
    local keyModuleLayout = Instance.new("UIListLayout")
    keyModuleLayout.Name = "KeyModuleLayout"
    keyModuleLayout.Padding = UDim.new(0, 8)
    keyModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    keyModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    keyModuleLayout.Parent = keyModuleFrame
    
    local keyModulePadding = Instance.new("UIPadding")
    keyModulePadding.Name = "KeyModulePadding"
    keyModulePadding.PaddingTop = UDim.new(0, 8)
    keyModulePadding.PaddingBottom = UDim.new(0, 8)
    keyModulePadding.Parent = keyModuleFrame
    
    local keyToggleContainer = createToggleSwitch(keyModuleFrame, "钥匙透视", ESP_SETTINGS.Key.enabled, function(isOn)
        ESP_SETTINGS.Key.enabled = isOn
        if not isOn then
            clearESP("Key")
        end
    end, 1)
    
    keyModuleFrame.Parent = espContent
    
    -- 藏身处ESP模块
    local hidingSpotModuleFrame = createModuleFrame(4, 60)
    
    local hidingSpotModuleLayout = Instance.new("UIListLayout")
    hidingSpotModuleLayout.Name = "HidingSpotModuleLayout"
    hidingSpotModuleLayout.Padding = UDim.new(0, 8)
    hidingSpotModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    hidingSpotModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    hidingSpotModuleLayout.Parent = hidingSpotModuleFrame
    
    local hidingSpotModulePadding = Instance.new("UIPadding")
    hidingSpotModulePadding.Name = "HidingSpotModulePadding"
    hidingSpotModulePadding.PaddingTop = UDim.new(0, 8)
    hidingSpotModulePadding.PaddingBottom = UDim.new(0, 8)
    hidingSpotModulePadding.Parent = hidingSpotModuleFrame
    
    local hidingSpotToggleContainer = createToggleSwitch(hidingSpotModuleFrame, "藏身处透视", ESP_SETTINGS.HidingSpot.enabled, function(isOn)
        ESP_SETTINGS.HidingSpot.enabled = isOn
        if not isOn then
            clearESP("HidingSpot")
        end
    end, 1)
    
    hidingSpotModuleFrame.Parent = espContent
    
    -- 玩家ESP模块
    local playersModuleFrame = createModuleFrame(5, 60)
    
    local playersModuleLayout = Instance.new("UIListLayout")
    playersModuleLayout.Name = "PlayersModuleLayout"
    playersModuleLayout.Padding = UDim.new(0, 8)
    playersModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    playersModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    playersModuleLayout.Parent = playersModuleFrame
    
    local playersModulePadding = Instance.new("UIPadding")
    playersModulePadding.Name = "PlayersModulePadding"
    playersModulePadding.PaddingTop = UDim.new(0, 8)
    playersModulePadding.PaddingBottom = UDim.new(0, 8)
    playersModulePadding.Parent = playersModuleFrame
    
    local playersToggleContainer = createToggleSwitch(playersModuleFrame, "玩家透视", ESP_SETTINGS.Players.enabled, function(isOn)
        ESP_SETTINGS.Players.enabled = isOn
        if not isOn then
            clearESP("Players")
        else
            -- 立即为所有已存在的玩家添加ESP
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    addESP(plr.Character, plr.Name, ESP_COLORS.Players, "Players")
                end
            end
        end
    end, 1)
    
    playersModuleFrame.Parent = espContent
    
    -- 书籍ESP模块
    local booksModuleFrame = createModuleFrame(6, 60)
    
    local booksModuleLayout = Instance.new("UIListLayout")
    booksModuleLayout.Name = "BooksModuleLayout"
    booksModuleLayout.Padding = UDim.new(0, 8)
    booksModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    booksModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    booksModuleLayout.Parent = booksModuleFrame
    
    local booksModulePadding = Instance.new("UIPadding")
    booksModulePadding.Name = "BooksModulePadding"
    booksModulePadding.PaddingTop = UDim.new(0, 8)
    booksModulePadding.PaddingBottom = UDim.new(0, 8)
    booksModulePadding.Parent = booksModuleFrame
    
    local booksToggleContainer = createToggleSwitch(booksModuleFrame, "书籍透视", ESP_SETTINGS.Books.enabled, function(isOn)
        ESP_SETTINGS.Books.enabled = isOn
        if not isOn then
            clearESP("Books")
        end
    end, 1)
    
    booksModuleFrame.Parent = espContent
    
    -- 电闸ESP模块
    local breakerModuleFrame = createModuleFrame(7, 60)
    
    local breakerModuleLayout = Instance.new("UIListLayout")
    breakerModuleLayout.Name = "BreakerModuleLayout"
    breakerModuleLayout.Padding = UDim.new(0, 8)
    breakerModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    breakerModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    breakerModuleLayout.Parent = breakerModuleFrame
    
    local breakerModulePadding = Instance.new("UIPadding")
    breakerModulePadding.Name = "BreakerModulePadding"
    breakerModulePadding.PaddingTop = UDim.new(0, 8)
    breakerModulePadding.PaddingBottom = UDim.new(0, 8)
    breakerModulePadding.Parent = breakerModuleFrame
    
    local breakerToggleContainer = createToggleSwitch(breakerModuleFrame, "电闸透视", ESP_SETTINGS.Breaker.enabled, function(isOn)
        ESP_SETTINGS.Breaker.enabled = isOn
        if not isOn then
            clearESP("Breaker")
        end
    end, 1)
    
    breakerModuleFrame.Parent = espContent
    
    -- 物品ESP模块
    local itemsModuleFrame = createModuleFrame(8, 60)
    
    local itemsModuleLayout = Instance.new("UIListLayout")
    itemsModuleLayout.Name = "ItemsModuleLayout"
    itemsModuleLayout.Padding = UDim.new(0, 8)
    itemsModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    itemsModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    itemsModuleLayout.Parent = itemsModuleFrame
    
    local itemsModulePadding = Instance.new("UIPadding")
    itemsModulePadding.Name = "ItemsModulePadding"
    itemsModulePadding.PaddingTop = UDim.new(0, 8)
    itemsModulePadding.PaddingBottom = UDim.new(0, 8)
    itemsModulePadding.Parent = itemsModuleFrame
    
    local itemsToggleContainer = createToggleSwitch(itemsModuleFrame, "物品透视", ESP_SETTINGS.Items.enabled, function(isOn)
        ESP_SETTINGS.Items.enabled = isOn
        if not isOn then
            clearESP("Items")
        end
    end, 1)
    
    itemsModuleFrame.Parent = espContent
    
    -- 金币ESP模块
    local goldModuleFrame = createModuleFrame(9, 60)
    
    local goldModuleLayout = Instance.new("UIListLayout")
    goldModuleLayout.Name = "GoldModuleLayout"
    goldModuleLayout.Padding = UDim.new(0, 8)
    goldModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    goldModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    goldModuleLayout.Parent = goldModuleFrame
    
    local goldModulePadding = Instance.new("UIPadding")
    goldModulePadding.Name = "GoldModulePadding"
    goldModulePadding.PaddingTop = UDim.new(0, 8)
    goldModulePadding.PaddingBottom = UDim.new(0, 8)
    goldModulePadding.Parent = goldModuleFrame
    
    local goldToggleContainer = createToggleSwitch(goldModuleFrame, "金币透视", ESP_SETTINGS.Gold.enabled, function(isOn)
        ESP_SETTINGS.Gold.enabled = isOn
        if not isOn then
            clearESP("Gold")
        end
    end, 1)
    
    goldModuleFrame.Parent = espContent
    
    -- 自动调整高度
    espLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        espContent.Size = UDim2.new(1, 0, 0, espLayout.AbsoluteContentSize.Y)
    end)
    
    return espContent
end

-- ========== 玩家界面内容 ==========
local function createPlayerContent()
    local playerContent = Instance.new("Frame")
    playerContent.Name = "PlayerContent"
    playerContent.Size = UDim2.new(1, 0, 0, 0)
    playerContent.BackgroundTransparency = 1
    playerContent.BorderSizePixel = 0
    playerContent.ZIndex = 54
    playerContent.LayoutOrder = 1
    
    local playerLayout = Instance.new("UIListLayout")
    playerLayout.Name = "PlayerLayout"
    playerLayout.Padding = UDim.new(0, 15)
    playerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    playerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    playerLayout.Parent = playerContent
    
    -- 玩家功能标题
    local playerTitle = Instance.new("TextLabel")
    playerTitle.Name = "PlayerTitle"
    playerTitle.Size = UDim2.new(0.9, 0, 0, 40)
    playerTitle.BackgroundTransparency = 1
    playerTitle.Text = "玩家功能"
    playerTitle.TextColor3 = COLORS.text
    playerTitle.TextSize = 18
    playerTitle.Font = Enum.Font.SourceSansSemibold
    playerTitle.TextXAlignment = Enum.TextXAlignment.Center
    playerTitle.ZIndex = 55
    playerTitle.LayoutOrder = 1
    playerTitle.Parent = playerContent
    
    -- 速度提升模块
    local speedModuleFrame = createModuleFrame(2, 80)
    
    local speedModuleLayout = Instance.new("UIListLayout")
    speedModuleLayout.Name = "SpeedModuleLayout"
    speedModuleLayout.Padding = UDim.new(0, 8)
    speedModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    speedModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    speedModuleLayout.Parent = speedModuleFrame
    
    local speedModulePadding = Instance.new("UIPadding")
    speedModulePadding.Name = "SpeedModulePadding"
    speedModulePadding.PaddingTop = UDim.new(0, 8)
    speedModulePadding.PaddingBottom = UDim.new(0, 8)
    speedModulePadding.Parent = speedModuleFrame
    
    local speedToggleContainer = createToggleSwitch(speedModuleFrame, "速度提升", PLAYER_SETTINGS.SpeedBoost.enabled, function(isOn)
        PLAYER_SETTINGS.SpeedBoost.enabled = isOn
        if not isOn and player.Character then
            player.Character.Humanoid.WalkSpeed = 16
        end
    end, 1)
    
    -- 速度配置按钮
    local speedConfigButton = createConfigButton(speedModuleFrame, function()
        -- 根据是否开启速度绕过决定范围
        local minValue = 15
        local maxValue
        local step = 1
        
        if EXPLOIT_SETTINGS.SpeedBypass.enabled then
            maxValue = 50
        else
            maxValue = 21
        end
        
        local configPanel = createConfigPanel("速度配置", PLAYER_SETTINGS.SpeedBoost.speed, minValue, maxValue, step, function(newValue)
            PLAYER_SETTINGS.SpeedBoost.speed = newValue
            if PLAYER_SETTINGS.SpeedBoost.enabled and player.Character then
                player.Character.Humanoid.WalkSpeed = newValue
            end
        end)
        
        configPanel.Parent = screenGui
    end)
    
    speedConfigButton.Parent = speedModuleFrame
    
    speedModuleFrame.Parent = playerContent
    
    -- 穿墙模块
    local noclipModuleFrame = createModuleFrame(3, 60)
    
    local noclipModuleLayout = Instance.new("UIListLayout")
    noclipModuleLayout.Name = "NoclipModuleLayout"
    noclipModuleLayout.Padding = UDim.new(0, 8)
    noclipModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    noclipModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    noclipModuleLayout.Parent = noclipModuleFrame
    
    local noclipModulePadding = Instance.new("UIPadding")
    noclipModulePadding.Name = "NoclipModulePadding"
    noclipModulePadding.PaddingTop = UDim.new(0, 8)
    noclipModulePadding.PaddingBottom = UDim.new(0, 8)
    noclipModulePadding.Parent = noclipModuleFrame
    
    local noclipToggleContainer = createToggleSwitch(noclipModuleFrame, "穿墙模式", PLAYER_SETTINGS.Noclip.enabled, function(isOn)
        PLAYER_SETTINGS.Noclip.enabled = isOn
        if not isOn and player.Character then
            if player.Character:FindFirstChild("Collision") then
                player.Character.Collision.CanCollide = true
            end
            if player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CanCollide = true
            end
        end
    end, 1)
    
    noclipModuleFrame.Parent = playerContent
    
    -- 飞行模块
    local flyModuleFrame = createModuleFrame(4, 80)
    
    local flyModuleLayout = Instance.new("UIListLayout")
    flyModuleLayout.Name = "FlyModuleLayout"
    flyModuleLayout.Padding = UDim.new(0, 8)
    flyModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    flyModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    flyModuleLayout.Parent = flyModuleFrame
    
    local flyModulePadding = Instance.new("UIPadding")
    flyModulePadding.Name = "FlyModulePadding"
    flyModulePadding.PaddingTop = UDim.new(0, 8)
    flyModulePadding.PaddingBottom = UDim.new(0, 8)
    flyModulePadding.Parent = flyModuleFrame
    
    local flyToggleContainer = createToggleSwitch(flyModuleFrame, "飞行模式", PLAYER_SETTINGS.Fly.enabled, function(isOn)
        PLAYER_SETTINGS.Fly.enabled = isOn
        if isOn then
            enableFly()
        else
            disableFly()
        end
    end, 1)
    
    -- 飞行速度配置按钮
    local flyConfigButton = createConfigButton(flyModuleFrame, function()
        -- 根据是否开启速度绕过决定范围
        local minValue = 10
        local maxValue
        local step = 1
        
        if EXPLOIT_SETTINGS.SpeedBypass.enabled then
            maxValue = 50
        else
            maxValue = 50  -- 飞行默认上限50
        end
        
        local configPanel = createConfigPanel("飞行速度配置", Fly.Speed, minValue, maxValue, step, function(newValue)
            Fly.Speed = newValue
            if PLAYER_SETTINGS.Fly.enabled then
                -- 飞行速度将在下一次onRenderStepped中应用
            end
        end)
        
        configPanel.Parent = screenGui
    end)
    
    flyConfigButton.Parent = flyModuleFrame
    
    flyModuleFrame.Parent = playerContent
    
    -- 跳跃功能模块
    local jumpModuleFrame = createModuleFrame(5, 90)
    
    local jumpModuleLayout = Instance.new("UIListLayout")
    jumpModuleLayout.Name = "JumpModuleLayout"
    jumpModuleLayout.Padding = UDim.new(0, 8)
    jumpModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    jumpModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    jumpModuleLayout.Parent = jumpModuleFrame
    
    local jumpModulePadding = Instance.new("UIPadding")
    jumpModulePadding.Name = "JumpModulePadding"
    jumpModulePadding.PaddingTop = UDim.new(0, 8)
    jumpModulePadding.PaddingBottom = UDim.new(0, 8)
    jumpModulePadding.Parent = jumpModuleFrame
    
    local enableJumpToggle = createToggleSwitch(jumpModuleFrame, "启用跳跃", PLAYER_SETTINGS.EnableJump.enabled, function(isOn)
        PLAYER_SETTINGS.EnableJump.enabled = isOn
        if player.Character then
            player.Character:SetAttribute("CanJump", isOn)
        end
    end, 1)
    
    local infiniteJumpToggle = createToggleSwitch(jumpModuleFrame, "无限跳跃", PLAYER_SETTINGS.InfiniteJump.enabled, function(isOn)
        PLAYER_SETTINGS.InfiniteJump.enabled = isOn
    end, 2)
    
    jumpModuleFrame.Parent = playerContent
    
    -- 全亮模式模块
    local fullbrightModuleFrame = createModuleFrame(6, 60)
    
    local fullbrightModuleLayout = Instance.new("UIListLayout")
    fullbrightModuleLayout.Name = "FullbrightModuleLayout"
    fullbrightModuleLayout.Padding = UDim.new(0, 8)
    fullbrightModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    fullbrightModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    fullbrightModuleLayout.Parent = fullbrightModuleFrame
    
    local fullbrightModulePadding = Instance.new("UIPadding")
    fullbrightModulePadding.Name = "FullbrightModulePadding"
    fullbrightModulePadding.PaddingTop = UDim.new(0, 8)
    fullbrightModulePadding.PaddingBottom = UDim.new(0, 8)
    fullbrightModulePadding.Parent = fullbrightModuleFrame
    
    local fullbrightToggle = createToggleSwitch(fullbrightModuleFrame, "全亮模式", PLAYER_SETTINGS.Fullbright.enabled, function(isOn)
        PLAYER_SETTINGS.Fullbright.enabled = isOn
        if not isOn then
            Lighting.Ambient = Color3.fromRGB(0, 0, 0)
        end
    end, 1)
    
    fullbrightModuleFrame.Parent = playerContent
    
    -- 第三人称模块
    local thirdPersonModuleFrame = createModuleFrame(7, 80)
    
    local thirdPersonModuleLayout = Instance.new("UIListLayout")
    thirdPersonModuleLayout.Name = "ThirdPersonModuleLayout"
    thirdPersonModuleLayout.Padding = UDim.new(0, 8)
    thirdPersonModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    thirdPersonModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    thirdPersonModuleLayout.Parent = thirdPersonModuleFrame
    
    local thirdPersonModulePadding = Instance.new("UIPadding")
    thirdPersonModulePadding.Name = "ThirdPersonModulePadding"
    thirdPersonModulePadding.PaddingTop = UDim.new(0, 8)
    thirdPersonModulePadding.PaddingBottom = UDim.new(0, 8)
    thirdPersonModulePadding.Parent = thirdPersonModuleFrame
    
    local thirdPersonToggle = createToggleSwitch(thirdPersonModuleFrame, "第三人称", PLAYER_SETTINGS.ThirdPerson.enabled, function(isOn)
        PLAYER_SETTINGS.ThirdPerson.enabled = isOn
        setupThirdPerson()
    end, 1)
    
    -- 第三人称配置按钮
    local thirdPersonConfigButton = createConfigButton(thirdPersonModuleFrame, function()
        local configPanel = createThirdPersonConfigPanel()
        configPanel.Parent = screenGui
    end)
    
    thirdPersonConfigButton.Parent = thirdPersonModuleFrame
    
    thirdPersonModuleFrame.Parent = playerContent
    
    -- 无加速度模块
    local noaccelerationModuleFrame = createModuleFrame(8, 60)
    
    local noaccelerationModuleLayout = Instance.new("UIListLayout")
    noaccelerationModuleLayout.Name = "NoaccelerationModuleLayout"
    noaccelerationModuleLayout.Padding = UDim.new(0, 8)
    noaccelerationModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    noaccelerationModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    noaccelerationModuleLayout.Parent = noaccelerationModuleFrame
    
    local noaccelerationModulePadding = Instance.new("UIPadding")
    noaccelerationModulePadding.Name = "NoaccelerationModulePadding"
    noaccelerationModulePadding.PaddingTop = UDim.new(0, 8)
    noaccelerationModulePadding.PaddingBottom = UDim.new(0, 8)
    noaccelerationModulePadding.Parent = noaccelerationModuleFrame
    
    local noaccelerationToggle = createToggleSwitch(noaccelerationModuleFrame, "无加速度", PLAYER_SETTINGS.Noacceleration.enabled, function(isOn)
        PLAYER_SETTINGS.Noacceleration.enabled = isOn
    end, 1)
    
    noaccelerationModuleFrame.Parent = playerContent
    
    -- 无储物柜延迟模块
    noClosetDelayModuleFrame = createModuleFrame(9, 60)
    
    local noClosetDelayModuleLayout = Instance.new("UIListLayout")
    noClosetDelayModuleLayout.Name = "NoClosetDelayModuleLayout"
    noClosetDelayModuleLayout.Padding = UDim.new(0, 8)
    noClosetDelayModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    noClosetDelayModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    noClosetDelayModuleLayout.Parent = noClosetDelayModuleFrame
    
    local noClosetDelayModulePadding = Instance.new("UIPadding")
    noClosetDelayModulePadding.Name = "NoClosetDelayModulePadding"
    noClosetDelayModulePadding.PaddingTop = UDim.new(0, 8)
    noClosetDelayModulePadding.PaddingBottom = UDim.new(0, 8)
    noClosetDelayModulePadding.Parent = noClosetDelayModuleFrame
    
    local noClosetDelayToggle = createToggleSwitch(noClosetDelayModuleFrame, "无储物柜延迟", PLAYER_SETTINGS.NoClosetExitDelay.enabled, function(isOn)
        PLAYER_SETTINGS.NoClosetExitDelay.enabled = isOn
    end, 1)
    
    noClosetDelayModuleFrame.Parent = playerContent
    
    -- 防AFK模块
    local antiAfkModuleFrame = createModuleFrame(10, 60)
    
    local antiAfkModuleLayout = Instance.new("UIListLayout")
    antiAfkModuleLayout.Name = "AntiAfkModuleLayout"
    antiAfkModuleLayout.Padding = UDim.new(0, 8)
    antiAfkModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    antiAfkModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    antiAfkModuleLayout.Parent = antiAfkModuleFrame
    
    local antiAfkModulePadding = Instance.new("UIPadding")
    antiAfkModulePadding.Name = "AntiAfkModulePadding"
    antiAfkModulePadding.PaddingTop = UDim.new(0, 8)
    antiAfkModulePadding.PaddingBottom = UDim.new(0, 8)
    antiAfkModulePadding.Parent = antiAfkModuleFrame
    
    local antiAfkToggle = createToggleSwitch(antiAfkModuleFrame, "防AFK", PLAYER_SETTINGS.AntiAfk.enabled, function(isOn)
        PLAYER_SETTINGS.AntiAfk.enabled = isOn
    end, 1)
    
    antiAfkModuleFrame.Parent = playerContent
    
    -- 自动调整高度
    playerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        playerContent.Size = UDim2.new(1, 0, 0, playerLayout.AbsoluteContentSize.Y)
    end)
    
    return playerContent
end

-- ========== MOD界面内容 ==========
local function createMODContent()
    local modContent = Instance.new("Frame")
    modContent.Name = "MODContent"
    modContent.Size = UDim2.new(1, 0, 0, 0)
    modContent.BackgroundTransparency = 1
    modContent.BorderSizePixel = 0
    modContent.ZIndex = 54
    modContent.LayoutOrder = 1
    
    local modLayout = Instance.new("UIListLayout")
    modLayout.Name = "MODLayout"
    modLayout.Padding = UDim.new(0, 15)
    modLayout.SortOrder = Enum.SortOrder.LayoutOrder
    modLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    modLayout.Parent = modContent
    
    -- MOD功能标题
    local modTitle = Instance.new("TextLabel")
    modTitle.Name = "MODTitle"
    modTitle.Size = UDim2.new(0.9, 0, 0, 40)
    modTitle.BackgroundTransparency = 1
    modTitle.Text = "MOD功能"
    modTitle.TextColor3 = COLORS.text
    modTitle.TextSize = 18
    modTitle.Font = Enum.Font.SourceSansSemibold
    modTitle.TextXAlignment = Enum.TextXAlignment.Center
    modTitle.ZIndex = 55
    modTitle.LayoutOrder = 1
    modTitle.Parent = modContent
    
    -- 环境高亮模块
    local envModuleFrame = createModuleFrame(2, 60)
    
    local envModuleLayout = Instance.new("UIListLayout")
    envModuleLayout.Name = "EnvModuleLayout"
    envModuleLayout.Padding = UDim.new(0, 8)
    envModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    envModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    envModuleLayout.Parent = envModuleFrame
    
    local envModulePadding = Instance.new("UIPadding")
    envModulePadding.Name = "EnvModulePadding"
    envModulePadding.PaddingTop = UDim.new(0, 8)
    envModulePadding.PaddingBottom = UDim.new(0, 8)
    envModulePadding.Parent = envModuleFrame
    
    -- 环境高亮开关
    local envToggleContainer = createToggleSwitch(envModuleFrame, "环境高亮", ENVIRONMENT_HIGHLIGHT.enabled, function(isOn)
        if isOn then
            enableEnvironmentHighlight()
        else
            disableEnvironmentHighlight()
        end
    end, 1)
    
    envModuleFrame.Parent = modContent
    
    -- 自动调整高度
    modLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        modContent.Size = UDim2.new(1, 0, 0, modLayout.AbsoluteContentSize.Y)
    end)
    
    return modContent
end

-- ========== 漏洞界面内容 ==========
local function createExploitContent()
    local exploitContent = Instance.new("Frame")
    exploitContent.Name = "ExploitContent"
    exploitContent.Size = UDim2.new(1, 0, 0, 0)
    exploitContent.BackgroundTransparency = 1
    exploitContent.BorderSizePixel = 0
    exploitContent.ZIndex = 54
    exploitContent.LayoutOrder = 1
    
    local exploitLayout = Instance.new("UIListLayout")
    exploitLayout.Name = "ExploitLayout"
    exploitLayout.Padding = UDim.new(0, 15)
    exploitLayout.SortOrder = Enum.SortOrder.LayoutOrder
    exploitLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    exploitLayout.Parent = exploitContent
    
    -- 漏洞功能标题
    local exploitTitle = Instance.new("TextLabel")
    exploitTitle.Name = "ExploitTitle"
    exploitTitle.Size = UDim2.new(0.9, 0, 0, 40)
    exploitTitle.BackgroundTransparency = 1
    exploitTitle.Text = "漏洞功能"
    exploitTitle.TextColor3 = COLORS.text
    exploitTitle.TextSize = 18
    exploitTitle.Font = Enum.Font.SourceSansSemibold
    exploitTitle.TextXAlignment = Enum.TextXAlignment.Center
    exploitTitle.ZIndex = 55
    exploitTitle.LayoutOrder = 1
    exploitTitle.Parent = exploitContent
    
    -- 速度绕过模块（仅限酒店）
    if RemoteFolder then
        local speedBypassModuleFrame = createModuleFrame(2, 60)
        
        local speedBypassModuleLayout = Instance.new("UIListLayout")
        speedBypassModuleLayout.Name = "SpeedBypassModuleLayout"
        speedBypassModuleLayout.Padding = UDim.new(0, 8)
        speedBypassModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        speedBypassModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        speedBypassModuleLayout.Parent = speedBypassModuleFrame
        
        local speedBypassModulePadding = Instance.new("UIPadding")
        speedBypassModulePadding.Name = "SpeedBypassModulePadding"
        speedBypassModulePadding.PaddingTop = UDim.new(0, 8)
        speedBypassModulePadding.PaddingBottom = UDim.new(0, 8)
        speedBypassModulePadding.Parent = speedBypassModuleFrame
        
        local speedBypassToggle = createToggleSwitch(speedBypassModuleFrame, "速度绕过", EXPLOIT_SETTINGS.SpeedBypass.enabled, function(isOn)
            EXPLOIT_SETTINGS.SpeedBypass.enabled = isOn
            if isOn then
                StartSpeedBypass()
            else
                StopSpeedBypass()
            end
        end, 1)
        
        speedBypassModuleFrame.Parent = exploitContent
    end
    
    -- 上帝模式模块（从godmode doors.lua移植）
    local godmodeModuleFrame = createModuleFrame(3, 80)
    
    local godmodeModuleLayout = Instance.new("UIListLayout")
    godmodeModuleLayout.Name = "GodmodeModuleLayout"
    godmodeModuleLayout.Padding = UDim.new(0, 8)
    godmodeModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    godmodeModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    godmodeModuleLayout.Parent = godmodeModuleFrame
    
    local godmodeModulePadding = Instance.new("UIPadding")
    godmodeModulePadding.Name = "GodmodeModulePadding"
    godmodeModulePadding.PaddingTop = UDim.new(0, 8)
    godmodeModulePadding.PaddingBottom = UDim.new(0, 8)
    godmodeModulePadding.Parent = godmodeModuleFrame
    
    local godmodeToggle = createToggleSwitch(godmodeModuleFrame, "上帝模式", EXPLOIT_SETTINGS.GodMode.enabled, function(isOn)
        EXPLOIT_SETTINGS.GodMode.enabled = isOn
        if isOn then
            GodmodeConfig.GodmodeActive = true
            -- 启动实体检测
            setupEntityDetection()
        else
            GodmodeConfig.GodmodeActive = false
            safeDisableGod()
            -- 清理活动实体
            GodmodeConfig.ActiveEntities = {}
        end
    end, 1)
    
    -- 上帝模式配置按钮
    local godmodeConfigButton = createConfigButton(godmodeModuleFrame, function()
        local configPanel = createGodmodeConfigPanel()
        configPanel.Parent = screenGui
    end)
    
    godmodeConfigButton.Parent = godmodeModuleFrame
    
    godmodeModuleFrame.Parent = exploitContent
    
    -- 反作弊操纵模块（仅限酒店）
    if RemoteFolder then
        local anticheatModuleFrame = createModuleFrame(4, 60)
        
        local anticheatModuleLayout = Instance.new("UIListLayout")
        anticheatModuleLayout.Name = "AnticheatModuleLayout"
        anticheatModuleLayout.Padding = UDim.new(0, 8)
        anticheatModuleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        anticheatModuleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        anticheatModuleLayout.Parent = anticheatModuleFrame
        
        local anticheatModulePadding = Instance.new("UIPadding")
        anticheatModulePadding.Name = "AnticheatModulePadding"
        anticheatModulePadding.PaddingTop = UDim.new(0, 8)
        anticheatModulePadding.PaddingBottom = UDim.new(0, 8)
        anticheatModulePadding.Parent = anticheatModuleFrame
        
        local anticheatToggle = createToggleSwitch(anticheatModuleFrame, "反作弊操纵", EXPLOIT_SETTINGS.AnticheatManipulation.enabled, function(isOn)
            EXPLOIT_SETTINGS.AnticheatManipulation.enabled = isOn
        end, 1)
        
        anticheatModuleFrame.Parent = exploitContent
    end
    
    -- 自动调整高度
    exploitLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        exploitContent.Size = UDim2.new(1, 0, 0, exploitLayout.AbsoluteContentSize.Y)
    end)
    
    return exploitContent
end

-- ========== 设置界面内容 ==========
local function createSettingsContent()
    local settingsContent = Instance.new("Frame")
    settingsContent.Name = "SettingsContent"
    settingsContent.Size = UDim2.new(1, 0, 0, 200)
    settingsContent.BackgroundTransparency = 1
    settingsContent.BorderSizePixel = 0
    settingsContent.ZIndex = 54
    settingsContent.LayoutOrder = 1
    
    local settingsLayout = Instance.new("UIListLayout")
    settingsLayout.Name = "SettingsLayout"
    settingsLayout.Padding = UDim.new(0, 15)
    settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    settingsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    settingsLayout.Parent = settingsContent
    
    -- 设置标题
    local settingsTitle = Instance.new("TextLabel")
    settingsTitle.Name = "SettingsTitle"
    settingsTitle.Size = UDim2.new(1, 0, 0, 40)
    settingsTitle.BackgroundTransparency = 1
    settingsTitle.Text = "设置"
    settingsTitle.TextColor3 = COLORS.text
    settingsTitle.TextSize = 18
    settingsTitle.Font = Enum.Font.SourceSansSemibold
    settingsTitle.TextXAlignment = Enum.TextXAlignment.Center
    settingsTitle.ZIndex = 55
    settingsTitle.LayoutOrder = 1
    settingsTitle.Parent = settingsContent
    
    -- 关闭脚本按钮
    local closeScriptButton = Instance.new("TextButton")
    closeScriptButton.Name = "CloseScriptButton"
    closeScriptButton.Size = UDim2.new(0.7, 0, 0, 50)
    closeScriptButton.BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    closeScriptButton.BackgroundTransparency = 0.4
    closeScriptButton.BorderSizePixel = 0
    closeScriptButton.Text = "关闭脚本"
    closeScriptButton.TextColor3 = COLORS.text
    closeScriptButton.TextSize = 16
    closeScriptButton.Font = Enum.Font.SourceSansSemibold
    closeScriptButton.ZIndex = 55
    closeScriptButton.LayoutOrder = 2
    
    local closeScriptCorner = Instance.new("UICorner")
    closeScriptCorner.CornerRadius = UDim.new(0, 8)
    closeScriptCorner.Parent = closeScriptButton
    
    -- 悬停效果
    closeScriptButton.MouseButton1Down:Connect(function()
        TweenService:Create(closeScriptButton, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.3
        }):Play()
    end)
    
    closeScriptButton.MouseButton1Up:Connect(function()
        TweenService:Create(closeScriptButton, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.4
        }):Play()
    end)
    
    -- 关闭脚本功能
    closeScriptButton.MouseButton1Click:Connect(function()
        closeScriptButton.Text = "正在关闭..."
        closeScriptButton.BackgroundColor3 = Color3.fromRGB(139, 69, 19)
        
        spawn(function()
            shutdownScript()
            wait(0.5)
        end)
    end)
    
    closeScriptButton.Parent = settingsContent
    
    -- 自动调整高度
    settingsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        settingsContent.Size = UDim2.new(1, 0, 0, settingsLayout.AbsoluteContentSize.Y)
    end)
    
    return settingsContent
end

-- ========== UI交互功能 ==========

-- 创建侧边栏按钮
local function createSidebarButton(name, text, layoutOrder)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0.85, 0, 0, 45)
    button.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
    button.BackgroundTransparency = 0.5
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = COLORS.text
    button.TextSize = 14
    button.Font = Enum.Font.SourceSansSemibold
    button.ZIndex = 54
    button.LayoutOrder = layoutOrder
    button.AutoButtonColor = false

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 6)
    buttonCorner.Parent = button

    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(210, 105, 30)
    buttonStroke.Thickness = 1
    buttonStroke.Transparency = 0.5
    buttonStroke.Parent = button

    return button
end

-- 组装UI结构
sidebar.Parent = contentFrame
mainContent.Parent = contentFrame

-- 创建侧边栏按钮
local espButton = createSidebarButton("ESPButton", "ESP", 1)
local playerButton = createSidebarButton("PlayerButton", "玩家", 2)
local modButton = createSidebarButton("MODButton", "MOD", 3)
local exploitButton = createSidebarButton("ExploitButton", "漏洞", 4)
local settingsButton = createSidebarButton("SettingsButton", "设置", 5)

espButton.Parent = sidebarScrolling
playerButton.Parent = sidebarScrolling
modButton.Parent = sidebarScrolling
exploitButton.Parent = sidebarScrolling
settingsButton.Parent = sidebarScrolling

mainUI.Parent = mainUIContainer
mainUIContainer.Parent = screenGui
floatingBall.Parent = screenGui

-- 为悬浮球和主UI添加拖动功能
makeDraggable(floatingBall, floatingBall)
makeDraggable(mainUIContainer, mainUI)

-- 屏幕自适应系统
local function getScreenOrientation()
    local viewportSize = workspace.CurrentCamera.ViewportSize
    return viewportSize.X > viewportSize.Y and "landscape" or "portrait"
end

local function calculateUISize()
    local viewportSize = workspace.CurrentCamera.ViewportSize
    local orientation = getScreenOrientation()
    
    if orientation == "landscape" then
        return UDim2.new(0, math.min(650, viewportSize.X * 0.85), 0, math.min(550, viewportSize.Y * 0.85))
    else
        return UDim2.new(0, math.min(380, viewportSize.X * 0.95), 0, math.min(600, viewportSize.Y * 0.85))
    end
end

-- 竖屏适配函数
local function adaptPortraitMode()
    local orientation = getScreenOrientation()
    
    if orientation == "portrait" then
        sidebar.Size = UDim2.new(0, 80, 1, 0)
        mainContent.Size = UDim2.new(1, -90, 1, 0)
        mainContent.Position = UDim2.new(0, 90, 0, 0)
        
        espButton.Size = UDim2.new(0.8, 0, 0, 40)
        espButton.TextSize = 13
        
        playerButton.Size = UDim2.new(0.8, 0, 0, 40)
        playerButton.TextSize = 13
        
        modButton.Size = UDim2.new(0.8, 0, 0, 40)
        modButton.TextSize = 13
        
        exploitButton.Size = UDim2.new(0.8, 0, 0, 40)
        exploitButton.TextSize = 13
        
        settingsButton.Size = UDim2.new(0.8, 0, 0, 40)
        settingsButton.TextSize = 13
        
        titleLabel.TextSize = 20
        titleLabel.Size = UDim2.new(0, 160, 0, 30)
        titleLabel.Position = UDim2.new(0, 15, 0, 10)
        
        authorLabel.TextSize = 12
        authorLabel.Size = UDim2.new(0, 160, 0, 25)
        authorLabel.Position = UDim2.new(0, 15, 0, 40)
        
        closeButton.Size = UDim2.new(0, 30, 0, 30)
        closeButton.Position = UDim2.new(1, -40, 0, 10)
    else
        sidebar.Size = UDim2.new(0, 90, 1, 0)
        mainContent.Size = UDim2.new(1, -100, 1, 0)
        mainContent.Position = UDim2.new(0, 100, 0, 0)
        
        espButton.Size = UDim2.new(0.85, 0, 0, 45)
        espButton.TextSize = 14
        
        playerButton.Size = UDim2.new(0.85, 0, 0, 45)
        playerButton.TextSize = 14
        
        modButton.Size = UDim2.new(0.85, 0, 0, 45)
        modButton.TextSize = 14
        
        exploitButton.Size = UDim2.new(0.85, 0, 0, 45)
        exploitButton.TextSize = 14
        
        settingsButton.Size = UDim2.new(0.85, 0, 0, 45)
        settingsButton.TextSize = 14
        
        titleLabel.TextSize = 22
        titleLabel.Size = UDim2.new(0, 180, 0, 35)
        titleLabel.Position = UDim2.new(0, 20, 0, 15)
        
        authorLabel.TextSize = 14
        authorLabel.Size = UDim2.new(0, 180, 0, 30)
        authorLabel.Position = UDim2.new(0, 20, 0, 45)
        
        closeButton.Size = UDim2.new(0, 35, 0, 35)
        closeButton.Position = UDim2.new(1, -45, 0, 15)
    end
end

-- 初始位置设置
local function setInitialPositions()
    local viewportSize = workspace.CurrentCamera.ViewportSize
    floatingBall.Position = UDim2.new(0.03, 0, 0.15, 0)
    mainUIContainer.Size = calculateUISize()
    mainUIContainer.Position = UDim2.new(0.5, -mainUIContainer.Size.X.Offset/2, 0.5, -mainUIContainer.Size.Y.Offset/2)
    adaptPortraitMode()
end

setInitialPositions()

-- UI状态管理
local isUIOpen = false
local currentContent = nil

-- 动画函数
local function toggleUI()
    if isUIOpen then
        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        
        TweenService:Create(contentFrame, tweenInfo, {
            BackgroundTransparency = 1
        }):Play()
        
        TweenService:Create(titleLabel, tweenInfo, {
            TextTransparency = 1
        }):Play()
        
        TweenService:Create(authorLabel, tweenInfo, {
            TextTransparency = 1
        }):Play()
        
        TweenService:Create(closeButton, tweenInfo, {
            BackgroundTransparency = 1,
            ImageTransparency = 1
        }):Play()
        
        wait(0.1)
        local scaleTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        
        local tween = TweenService:Create(mainUIContainer, scaleTweenInfo, {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0, floatingBall.AbsolutePosition.X + 30, 0, floatingBall.AbsolutePosition.Y + 30)
        })
        
        tween:Play()
        tween.Completed:Connect(function()
            mainUIContainer.Visible = false
            isUIOpen = false
            contentFrame.BackgroundTransparency = 1
            titleLabel.TextTransparency = 0
            authorLabel.TextTransparency = 0
            closeButton.BackgroundTransparency = 0.4
            closeIcon.ImageTransparency = 0
        end)
        
        TweenService:Create(floatingBall, tweenInfo, {
            Size = UDim2.new(0, 65, 0, 65),
            BackgroundTransparency = 0.3
        }):Play()
    else
        mainUIContainer.Visible = true
        mainUIContainer.Size = UDim2.new(0, 0, 0, 0)
        mainUIContainer.Position = UDim2.new(0, floatingBall.AbsolutePosition.X + 30, 0, floatingBall.AbsolutePosition.Y + 30)
        
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        local targetSize = calculateUISize()
        local targetPosition = UDim2.new(0.5, -targetSize.X.Offset/2, 0.5, -targetSize.Y.Offset/2)
        
        local tween = TweenService:Create(mainUIContainer, tweenInfo, {
            Size = targetSize,
            Position = targetPosition
        })
        
        tween:Play()
        
        TweenService:Create(floatingBall, tweenInfo, {
            Size = UDim2.new(0, 55, 0, 55),
            BackgroundTransparency = 0.4
        }):Play()
        
        isUIOpen = true
        
        -- 默认显示ESP界面
        if not currentContent then
            for _, child in ipairs(mainContentScrolling:GetChildren()) do
                if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
                    child:Destroy()
                end
            end
            currentContent = createESPContent()
            currentContent.Parent = mainContentScrolling
        end
    end
end

-- 点击事件
floatingBall.MouseButton1Click:Connect(function()
    if scriptRunning then
        toggleUI()
    end
end)

closeButton.MouseButton1Click:Connect(function()
    if scriptRunning then
        toggleUI()
    end
end)

-- ESP按钮点击事件
espButton.MouseButton1Click:Connect(function()
    if not scriptRunning then return end
    
    for _, child in ipairs(mainContentScrolling:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
            child:Destroy()
        end
    end
    
    currentContent = createESPContent()
    currentContent.Parent = mainContentScrolling
end)

-- 玩家按钮点击事件
playerButton.MouseButton1Click:Connect(function()
    if not scriptRunning then return end
    
    for _, child in ipairs(mainContentScrolling:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
            child:Destroy()
        end
    end
    
    currentContent = createPlayerContent()
    currentContent.Parent = mainContentScrolling
end)

-- MOD按钮点击事件
modButton.MouseButton1Click:Connect(function()
    if not scriptRunning then return end
    
    for _, child in ipairs(mainContentScrolling:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
            child:Destroy()
        end
    end
    
    currentContent = createMODContent()
    currentContent.Parent = mainContentScrolling
end)

-- 漏洞按钮点击事件
exploitButton.MouseButton1Click:Connect(function()
    if not scriptRunning then return end
    
    for _, child in ipairs(mainContentScrolling:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
            child:Destroy()
        end
    end
    
    currentContent = createExploitContent()
    currentContent.Parent = mainContentScrolling
end)

-- 设置按钮点击事件
settingsButton.MouseButton1Click:Connect(function()
    if not scriptRunning then return end
    
    for _, child in ipairs(mainContentScrolling:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "MainContentLayout" then
            child:Destroy()
        end
    end
    
    currentContent = createSettingsContent()
    currentContent.Parent = mainContentScrolling
end)

-- 悬浮球悬停效果
floatingBall.MouseButton1Down:Connect(function()
    TweenService:Create(floatingBall, TweenInfo.new(0.1), {
        BackgroundTransparency = 0.2
    }):Play()
end)

floatingBall.MouseButton1Up:Connect(function()
    TweenService:Create(floatingBall, TweenInfo.new(0.2), {
        BackgroundTransparency = 0.3
    }):Play()
end)

-- 关闭按钮悬停效果
closeButton.MouseButton1Down:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.1), {
        BackgroundTransparency = 0.3,
        BackgroundColor3 = Color3.fromRGB(139, 69, 19)
    }):Play()
end)

closeButton.MouseButton1Up:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {
        BackgroundTransparency = 0.4,
        BackgroundColor3 = Color3.fromRGB(160, 82, 45)
    }):Play()
end)

-- 屏幕自适应系统
local function setupScreenAdaptation()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        adaptPortraitMode()
        if isUIOpen then
            local targetSize = calculateUISize()
            local targetPosition = UDim2.new(0.5, -targetSize.X.Offset/2, 0.5, -targetSize.Y.Offset/2)
            
            TweenService:Create(mainUIContainer, TweenInfo.new(0.2), {
                Size = targetSize,
                Position = targetPosition
            }):Play()
        end
    end)
end

-- 自动调整滚动框大小
local function setupScrollingFrames()
    sidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sidebarScrolling.CanvasSize = UDim2.new(0, 0, 0, sidebarLayout.AbsoluteContentSize.Y)
    end)
    
    mainContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        mainContentScrolling.CanvasSize = UDim2.new(0, 0, 0, mainContentLayout.AbsoluteContentSize.Y)
    end)
end

-- ========== 初始化 ==========
setupScreenAdaptation()
setupScrollingFrames()

-- 设置房间变化监听（核心防卡顿逻辑）
setupRoomChangeListener()

-- 设置玩家ESP监听
setupPlayerESPListeners()

-- 设置无限跳跃
setupInfiniteJump()

-- 设置启用跳跃
setupEnableJump()

-- 设置防setupAntiAFK()

-- 启动ESP更新循环
startESPUpdates()

-- 启动玩家更新循环
startPlayerUpdates()

-- 启动上帝模式更新循环
startGodmodeUpdates()

-- 角色加载时重新开始更新
player.CharacterAdded:Connect(function()
    if scriptRunning then
        wait(2)
        startESPUpdates()
        startPlayerUpdates()
        startGodmodeUpdates()
        setupRoomChangeListener()
        setupEnableJump()
        -- 重新设置第三人称
        setupThirdPerson()
        -- 重新设置速度绕过
        if EXPLOIT_SETTINGS.SpeedBypass.enabled then
            StartSpeedBypass()
        end
        -- 重新设置上帝模式
        if EXPLOIT_SETTINGS.GodMode.enabled then
            setupEntityDetection()
        end
    end
end)

-- 初始启动
if player.Character then
    wait(2)
    startESPUpdates()
    startPlayerUpdates()
    startGodmodeUpdates()
    setupRoomChangeListener()
    setupEnableJump()
    setupThirdPerson()
    
    -- 如果速度绕过已启用，启动它
    if EXPLOIT_SETTINGS.SpeedBypass.enabled then
        StartSpeedBypass()
    end
    
    -- 如果上帝模式已启用，启动实体检测
    if EXPLOIT_SETTINGS.GodMode.enabled then
        setupEntityDetection()
    end
end

-- 显示成功加载消息
print("[LSHub] 脚本已成功加载！")
print("[LSHub] 改进的上帝模式系统已集成")
print("[LSHub] 包含自动、常开、按住三种模式")
print("[LSHub] 实体检测: a60, ambushmoving, backdoorrush, rushmoving, mandrake")