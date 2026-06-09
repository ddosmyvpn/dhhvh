-- UI ISNT MINE!!! full credits for arcane ui go to "192.0.0.2" on discord!
-- credits to code.leak (Whoever Care) for uprightroot
-- if i skidded off of anyone but didn’t credit it properly RIGHT HERE sorry! plz dm me and i’ll fix it i don’t remember who i skidded a few functions from SORRY
-- I KNOW THIS TESTER VERSION IS IN MY PUBLIC GITHUB REPO AND I COULDNT CARE LESS CUS TS PROLLY DOESNT WORK, thanks!
loadstring(game:HttpGet("https://raw.githubusercontent.com/debrainers/scripts/refs/heads/main/ArcaneUiNOTMINE"))()
repeat wait() until Arcane

local Window = Arcane:CreateWindow("@debrainers", Vector2.new(650, 350), "Default")

Window:CreateTabSection("Cheats")
local Tab = Window:CreateTab("Main")

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Mouse = Players.LocalPlayer:GetMouse()
local player = Players.LocalPlayer
local targetPlayer = nil
local orbitEnabled = false
local autoStompEnabled = false
local antiStompEnabled = false
local antiStompActive = false
local manualVoidEnabled = false
local teleporting = false
local autoVoidActive = false
local lastKnownTargetPosition = nil
local lastKnownTarget = nil
local lastKnownTargetName = nil
local voidStartPosition = nil
local orbitStartPosition = nil
local lastStompTime = 0
local stompActive = false
local stompEndTime = 0
local orbitActive = false
local orbitRadius = 15
local healthThreshold = 30
local healthSaveEnabled = true
local healthVoidActive = false
local knockedVoidActive = false
local knockedVoidDone = false
local deadVoidActive = false
local actionActive = false

local teleportsPerFrame = 10000
local orbitLoopConnection = nil

local OFFSETS_URL = "https://offsets.ntgetwritewatch.workers.dev/offsets.json"
local offsets = {}

local function fetchOffsets()
    local success, response = pcall(function()
        return game:HttpGet(OFFSETS_URL)
    end)
    if success and response then
        local success2, data = pcall(function()
            return HttpService:JSONDecode(response)
        end)
        if success2 and data then
            offsets = data
            return true
        end
    end
    return false
end

local fetchAttempts = 0
while fetchAttempts < 3 and not next(offsets) do
    fetchOffsets()
    fetchAttempts = fetchAttempts + 1
    if not next(offsets) and fetchAttempts < 3 then
        task.wait(1)
    end
end

local OFF_PRIMITIVE = tonumber(offsets.Primitive) or 0x148
local OFF_CFRAME = tonumber(offsets.CFrame) or 0xC0
local HUMANUID_STATE_OFFSET = tonumber(offsets.HumanoidState) or 0x890
local STATE_ID_OFFSET = tonumber(offsets.HumanoidStateId) or 0x20
local USER_ID_OFFSET = tonumber(offsets.UserId) or 0x2D8
local HUMANUID_HEALTH_OFFSET = tonumber(offsets.Health) or 0x194
local VELOCITY_OFFSET = tonumber(offsets.Velocity) or 0xF0
local OFFSET_HUMANOID = 0x18C

local SIT_STATE = 13

local playerNames = {}
local dropdown = nil

local RunService = {}
local Render_Step_Priority_Bindings = {}
local Thread_Execution_Active_State = true
local Performance_Last_Tick_Timestamp = os.clock()
local Metrics_Accumulated_Frame_Counter = 0
local Cache_Sorted_Binding_Registry = {}
local Cache_Validated_Bind_Count = 0
local Error_Handling_Max_Threshold_Limit = 10
local Error_Tracking_Current_Count = 0

local function Signal()
    local SignalObject = {}
    SignalObject.ActiveConnections = {}

    function SignalObject:Connect(CallbackFunction)
        local ConnectionObject = {Function = CallbackFunction, Connected = true}
        table.insert(SignalObject.ActiveConnections, ConnectionObject)
        return {
            Disconnect = function()
                ConnectionObject.Connected = false
                ConnectionObject.Function = nil
            end
        }
    end

    function SignalObject:Fire(...)
        local ConnectionIndex = 1
        while ConnectionIndex <= #SignalObject.ActiveConnections do
            local ConnectionObject = SignalObject.ActiveConnections[ConnectionIndex]
            if ConnectionObject.Connected then
                local ExecutionSuccess, ExecutionError = pcall(ConnectionObject.Function, ...)
                if not ExecutionSuccess then
                    Error_Tracking_Current_Count = Error_Tracking_Current_Count + 1
                    if Error_Tracking_Current_Count >= Error_Handling_Max_Threshold_Limit then
                        warn(string.format("[RunService] Maximum errors reached (%d), shutting down", Error_Handling_Max_Threshold_Limit))
                        Thread_Execution_Active_State = false
                        return
                    end
                end
                ConnectionIndex = ConnectionIndex + 1
            else
                table.remove(SignalObject.ActiveConnections, ConnectionIndex)
            end
        end
    end

    function SignalObject:Wait()
        local CurrentThread = coroutine.running()
        local WaitConnection
        WaitConnection = SignalObject:Connect(function(...)
            if WaitConnection then
                WaitConnection:Disconnect()
            end
            task.spawn(CurrentThread, ...)
        end)
        return coroutine.yield()
    end

    return SignalObject
end

RunService.Heartbeat = Signal()
RunService.RenderStepped = Signal()
RunService.Stepped = Signal()

function RunService:BindToRenderStep(BindName, BindPriority, BindFunction)
    if type(BindName) ~= "string" or type(BindFunction) ~= "function" then
        return
    end
    Render_Step_Priority_Bindings[BindName] = {Priority = BindPriority or 0, Function = BindFunction}
end

function RunService:UnbindFromRenderStep(BindName)
    Render_Step_Priority_Bindings[BindName] = nil
end

function RunService:IsRunning()
    return Thread_Execution_Active_State
end

task.spawn(function()
    while Thread_Execution_Active_State do
        local Loop_Execution_Success = pcall(function()
            local Timing_Current_Frame_Timestamp = os.clock()
            local Timing_Delta_Frame_Interval = math.min(Timing_Current_Frame_Timestamp - Performance_Last_Tick_Timestamp, 1)
            Performance_Last_Tick_Timestamp = Timing_Current_Frame_Timestamp
            Metrics_Accumulated_Frame_Counter = Metrics_Accumulated_Frame_Counter + 1

            if Thread_Execution_Active_State then
                RunService.Stepped:Fire(Timing_Current_Frame_Timestamp, Timing_Delta_Frame_Interval)
            end

            if Thread_Execution_Active_State then
                local Binding_Active_Count_Snapshot = 0
                for _ in pairs(Render_Step_Priority_Bindings) do
                    Binding_Active_Count_Snapshot = Binding_Active_Count_Snapshot + 1
                end

                if Binding_Active_Count_Snapshot ~= Cache_Validated_Bind_Count then
                    Cache_Sorted_Binding_Registry = {}
                    for Bind_Name, Bind_Data in pairs(Render_Step_Priority_Bindings) do
                        if Bind_Data and type(Bind_Data.Function) == "function" then
                            table.insert(Cache_Sorted_Binding_Registry, Bind_Data)
                        end
                    end

                    table.sort(Cache_Sorted_Binding_Registry, function(Bind_A, Bind_B)
                        return Bind_A.Priority < Bind_B.Priority
                    end)

                    Cache_Validated_Bind_Count = Binding_Active_Count_Snapshot
                end

                for Bind_Index = 1, #Cache_Sorted_Binding_Registry do
                    if not Thread_Execution_Active_State then
                        break
                    end
                    
                    local Binding_Current_Execution_Target = Cache_Sorted_Binding_Registry[Bind_Index]
                    if Binding_Current_Execution_Target and Binding_Current_Execution_Target.Function then
                        pcall(Binding_Current_Execution_Target.Function, Timing_Delta_Frame_Interval)
                    end
                end
            end

            if Thread_Execution_Active_State then
                RunService.RenderStepped:Fire(Timing_Delta_Frame_Interval)
            end

            if Thread_Execution_Active_State then
                RunService.Heartbeat:Fire(Timing_Delta_Frame_Interval)
            end
        end)

        if not Loop_Execution_Success then
            Error_Tracking_Current_Count = Error_Tracking_Current_Count + 1
            if Error_Tracking_Current_Count >= Error_Handling_Max_Threshold_Limit then
                Thread_Execution_Active_State = false
                break
            end
        else
            Error_Tracking_Current_Count = math.max(0, Error_Tracking_Current_Count - 1)
        end

        if Thread_Execution_Active_State then
            task.wait()
        end
    end
end)

task.spawn(function()
    local function getHumanoid()
        local character = player.Character
        return character and character:FindFirstChildOfClass("Humanoid")
    end
    
    local function isSitting()
        local humanoid = getHumanoid()
        if not humanoid then return false end
        
        local success, statePtr = pcall(memory_read, "uintptr_t", humanoid.Address + HUMANUID_STATE_OFFSET)
        if not success or not statePtr or statePtr == 0 then return false end
        
        local success2, stateId = pcall(memory_read, "int", statePtr + STATE_ID_OFFSET)
        return success2 and stateId == SIT_STATE
    end
    
    while true do
        task.wait(0.1)
        if actionActive then
            if player.Character and getHumanoid() and isSitting() then
                keypress(0x20)
                task.wait(0.05)
                keyrelease(0x20)
            end
        end
    end
end)

local function getPrimitive(part)
    local addr = part.Address
    if not addr or addr == 0 then return nil end
    local prim = memory_read("uintptr", addr + OFF_PRIMITIVE)
    if not prim or prim == 0 then return nil end
    return prim
end

local function writeUprightRot(primAddr)
    if not primAddr then return end
    local base = primAddr + OFF_CFRAME
    memory_write("float", base + 0x00, 1)
    memory_write("float", base + 0x04, 0)
    memory_write("float", base + 0x08, 0)
    memory_write("float", base + 0x0C, 0)
    memory_write("float", base + 0x10, 1)
    memory_write("float", base + 0x14, 0)
    memory_write("float", base + 0x18, 0)
    memory_write("float", base + 0x1C, 0)
    memory_write("float", base + 0x20, 1)
end

local function cancelVelocity(part)
    if not part then return end
    local prim = getPrimitive(part)
    if not prim then return end
    memory_write("float", prim + VELOCITY_OFFSET, 0)
    memory_write("float", prim + VELOCITY_OFFSET + 4, 0)
    memory_write("float", prim + VELOCITY_OFFSET + 8, 0)
end

local function sortPlayerNames(names)
    table.sort(names, function(a, b)
        return a:lower() < b:lower()
    end)
    return names
end

local function updatePlayerList()
    local newNames = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            table.insert(newNames, plr.Name)
        end
    end
    playerNames = sortPlayerNames(newNames)
    if dropdown then
        dropdown:Refresh(playerNames)
    end
end

local function setPartCFrame(part, cf)
    if not part then return end
    pcall(function()
        part.CFrame = cf
    end)
end

function teleportToTargetTorso()
    if not targetPlayer or not targetPlayer.Character then return end
    local targetCFrame = getTargetCFrame(targetPlayer)
    if not targetCFrame then return end
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = character.HumanoidRootPart
    setPartCFrame(hrp, targetCFrame * CFrame.new(0, 2.5, 0))
end

local function performStomp(targetPosition)
    if not targetPosition or not player.Character then return end
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local hrpPrim = getPrimitive(hrp)
    setPartCFrame(hrp, CFrame.new(targetPosition.X, targetPosition.Y + 2.5, targetPosition.Z))
    if hrpPrim then
        writeUprightRot(hrpPrim)
        cancelVelocity(hrp)
    end
    keypress(0x45)
    keyrelease(0x45)
end

function pressRKey()
    keypress(0x52)
    keyrelease(0x52)
end

function crashGame()
    local playerAddr = player.Address
    if playerAddr then
        pcall(function()
            memory_write("int", playerAddr + USER_ID_OFFSET, 1)
        end)
    end
end

function kickPlayer(targetPlayer)
    if not targetPlayer then return false end
    local playerAddr = targetPlayer.Address
    if not playerAddr then return false end
    local success = pcall(function()
        memory_write("int", playerAddr + USER_ID_OFFSET, 0)
    end)
    if success then
        return true
    end
    pcall(function()
        if targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid") then
            local humanoid = targetPlayer.Character:FindFirstChild("Humanoid")
            local humanoidAddr = humanoid.Address
            if humanoidAddr then
                memory_write("float", humanoidAddr + HUMANUID_HEALTH_OFFSET, 0)
            end
        end
    end)
    return false
end

local groupMonitor = {}
groupMonitor.crashOnStaff = false

groupMonitor.GROUPS = {
    {id = 8068202, name = "da hood stars", url = "https://groups.roblox.com/v1/groups/8068202/users?limit=100&sortOrder=Asc"},
    {id = 10604500, name = "da hood verified", url = "https://groups.roblox.com/v1/groups/10604500/users?limit=100&sortOrder=Asc"},
    {id = 17215700, name = "stars staff", url = "https://groups.roblox.com/v1/groups/17215700/users?limit=100&sortOrder=Asc"}
}
groupMonitor.trackedUsers = {}
groupMonitor.activeUsers = {}
groupMonitor.notifiedThisSession = {}
groupMonitor.loadingComplete = false
groupMonitor.groupsLoading = 0

function groupMonitor:fetchGroupMembers(group, cursor)
    local url = group.url
    if cursor and cursor ~= "" then
        url = url .. "&cursor=" .. cursor
    end
    local success, result = pcall(function()
        return game:HttpGet(url)
    end)
    if success and result then
        local success2, data = pcall(function()
            return HttpService:JSONDecode(result)
        end)
        if success2 and data and data.data then
            for _, member in ipairs(data.data) do
                local username = member.user.username
                local usernameLower = username:lower()
                local displayName = member.user.displayName or username
                local rank = member.role.name
                if not self.trackedUsers[usernameLower] then
                    self.trackedUsers[usernameLower] = {}
                end
                self.trackedUsers[usernameLower][group.name] = {
                    username = username,
                    displayName = displayName,
                    rank = rank,
                    group = group.name,
                    hasBadge = member.user.hasVerifiedBadge
                }
            end
            if data.nextPageCursor and data.nextPageCursor ~= "" then
                self:fetchGroupMembers(group, data.nextPageCursor)
            else
                self.groupsLoading = self.groupsLoading - 1
                if self.groupsLoading == 0 then
                    self:loadingComplete()
                end
            end
        end
    end
end

function groupMonitor:loadingComplete()
    self:checkCurrentPlayers()
    self:setupEventListeners()
    self.loadingComplete = true
end

function groupMonitor:getUserInfo(username)
    if not username then return nil end
    local userInfo = self.trackedUsers[username:lower()]
    if not userInfo then 
        return nil 
    end
    for _, group in ipairs(self.GROUPS) do
        if userInfo[group.name] then
            return userInfo[group.name]
        end
    end
    return nil
end

function groupMonitor:isUserTracked(username)
    if not username then return false end
    return self.trackedUsers[username:lower()] ~= nil
end

function groupMonitor:checkCurrentPlayers()
    local currentPlayers = Players:GetPlayers()
    for _, plr in ipairs(currentPlayers) do
        local username = plr.Name
        if self:isUserTracked(username) and not self.activeUsers[username] then
            self.activeUsers[username] = true
            local userInfo = self:getUserInfo(username)
            if userInfo then
                for i = 1, 20 do
                    notify("STAFF DETECTED: " .. username, "RANK: " .. userInfo.rank, 1)
                    task.wait(0.05)
                end
                notify("STAFF IN SERVER: " .. username .. " ( " .. userInfo.rank .. " )", "STAFF ALERT", 180)
                
                if self.crashOnStaff then
                    crashGame()
                end
            end
        end
    end
end

function groupMonitor:setupEventListeners()
    Players.PlayerAdded:Connect(function(plr)
        wait(1)
        local username = plr.Name
        if self:isUserTracked(username) then
            local userInfo = self:getUserInfo(username)
            if userInfo and not self.activeUsers[username] then
                self.activeUsers[username] = true
                for i = 1, 20 do
                    notify("STAFF JOINED: " .. username, "RANK: " .. userInfo.rank, 1)
                    task.wait(0.05)
                end
                notify("STAFF JOINED: " .. username .. " ( " .. userInfo.rank .. " )", "STAFF ALERT", 180)
                
                if self.crashOnStaff then
                    crashGame()
                end
            end
        end
    end)
end

function groupMonitor:initialize()
    self.groupsLoading = #self.GROUPS
    for _, group in ipairs(self.GROUPS) do
        self:fetchGroupMembers(group)
    end
end

updatePlayerList()

Players.PlayerAdded:Connect(function(plr)
    updatePlayerList()
    if lastKnownTargetName and plr.Name == lastKnownTargetName then
        targetPlayer = plr
        lastKnownTarget = plr
        notify("target rejoined", "orbit", 5)
        if orbitEnabled then
            teleporting = false
            startOrbit()
        end
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    updatePlayerList()
    if plr == targetPlayer or (lastKnownTargetName and plr.Name == lastKnownTargetName) then
        lastKnownTarget = targetPlayer
        lastKnownTargetName = targetPlayer and targetPlayer.Name or lastKnownTargetName
        if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            lastKnownTargetPosition = targetPlayer.Character.HumanoidRootPart.Position
        end
        targetPlayer = nil
        if orbitEnabled then
            stopOrbitAndReturn("target left - returning")
        end
    end
end)

function resetHumanoidState()
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    local addr = humanoid.Address
    if not addr then return end
    local v = Vector3.new(0, 0, 0)
    pcall(function()
        memory_write("float", addr + OFFSET_HUMANOID, v.X)
        memory_write("float", addr + OFFSET_HUMANOID + 4, v.Y)
        memory_write("float", addr + OFFSET_HUMANOID + 8, v.Z)
    end)
end

RunService.Heartbeat:Connect(function(deltaTime)
    if not antiStompEnabled then 
        antiStompActive = false
        return 
    end
    local character = player.Character
    if not character then return end
    local bodyEffects = character:FindFirstChild("BodyEffects")
    if not bodyEffects then return end
    local koValue = bodyEffects:FindFirstChild("K.O")
    if koValue and koValue.Value then
        resetHumanoidState()
        if not antiStompActive then
            antiStompActive = true
            notify("anti stomp activated", "anti stomp", 5)
        end
    else
        antiStompActive = false
    end
end)

function returnToStartPosition()
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") and orbitStartPosition then
        local hrp = character.HumanoidRootPart
        pcall(function()
            setPartCFrame(hrp, CFrame.new(orbitStartPosition))
            cancelVelocity(hrp)
        end)
        notify("returned to start", "orbit", 5)
    end
end

function returnToVoidStartPosition()
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") and voidStartPosition then
        local hrp = character.HumanoidRootPart
        pcall(function()
            setPartCFrame(hrp, CFrame.new(voidStartPosition))
            cancelVelocity(hrp)
        end)
        voidStartPosition = nil
        notify("returned from void", "void", 5)
    end
end

function stopOrbitAndReturn(reason)
    if orbitEnabled or orbitActive then
        orbitEnabled = false
        orbitActive = false
        teleporting = false
        actionActive = false
        if orbitToggle then orbitToggle:SetValue(false) end
        returnToStartPosition()
        if reason then
            notify(reason, "orbit", 5)
        end
    end
end

function getPlayerStatus(plr)
    if not plr or not plr.Character then return "no char" end
    local bodyEffects = plr.Character:FindFirstChild("BodyEffects")
    if not bodyEffects then return "no body" end
    local koValue = bodyEffects:FindFirstChild("K.O")
    local deadValue = bodyEffects:FindFirstChild("Dead")
    local sDeathValue = bodyEffects:FindFirstChild("SDeath")
    if not koValue or not deadValue then return "no vals" end
    if deadValue.Value or (sDeathValue and sDeathValue.Value) then
        return "dead"
    elseif koValue.Value then
        return "ko"
    else
        return "alive"
    end
end

function getTorsoPosition(plr)
    if not plr or not plr.Character then return nil end
    local torso = plr.Character:FindFirstChild("UpperTorso")
    if not torso then
        torso = plr.Character:FindFirstChild("Torso")
    end
    if not torso then
        torso = plr.Character:FindFirstChild("LowerTorso")
    end
    if not torso then
        torso = plr.Character:FindFirstChild("HumanoidRootPart")
    end
    if torso then
        return torso.Position
    end
    return nil
end

function getTargetCFrame(plr)
    if not plr or not plr.Character then return nil end
    local torso = plr.Character:FindFirstChild("UpperTorso")
    if not torso then
        torso = plr.Character:FindFirstChild("Torso")
    end
    if not torso then
        torso = plr.Character:FindFirstChild("LowerTorso")
    end
    if not torso then
        torso = plr.Character:FindFirstChild("HumanoidRootPart")
    end
    if torso then
        return torso.CFrame
    end
    return nil
end

function hasSpawnProtection(plr)
    if not plr or not plr.Character then return false end
    local character = plr.Character
    if character:FindFirstChildOfClass("ForceField") then
        return true
    end
    return false
end

function shouldAutoVoid()
    if targetPlayer and hasSpawnProtection(targetPlayer) then
        return true, "spawn protection"
    end
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid and humanoid.Health < healthThreshold then
            return true, "health below " .. healthThreshold
        end
    end
    return false, nil
end

function getRandomOrbitCFrame(centerCFrame, radius)
    local x = (math.random() * 2 - 1) * radius
    local y = (math.random() * 2 - 1) * radius
    local z = (math.random() * 2 - 1) * radius
    return centerCFrame * CFrame.new(x, y, z)
end

local voidHeartbeatConnection = nil
local manualVoidActive = false

function startVoid(isAutoVoid)
    if orbitEnabled then
        orbitEnabled = false
        orbitActive = false
        teleporting = false
        if orbitToggle then orbitToggle:SetValue(false) end
        if orbitLoopConnection then
            orbitLoopConnection:Disconnect()
            orbitLoopConnection = nil
        end
    end
    
    actionActive = true
    
    if isAutoVoid then
        pressRKey()
    end
    
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        return
    end
    local humanoidRootPart = character.HumanoidRootPart
    if not isAutoVoid then
        if voidStartPosition == nil then
            voidStartPosition = humanoidRootPart.Position
        end
    end
    
    if voidHeartbeatConnection then
        voidHeartbeatConnection:Disconnect()
        voidHeartbeatConnection = nil
    end
    
    manualVoidActive = true
    
    voidHeartbeatConnection = RunService.Heartbeat:Connect(function()
        if not manualVoidActive then
            if voidHeartbeatConnection then
                voidHeartbeatConnection:Disconnect()
                voidHeartbeatConnection = nil
            end
            actionActive = false
            return
        end
        
        if isAutoVoid then
            local shouldStillVoid, voidReason = shouldAutoVoid()
            local targetValid = false
            local status = "no target"
            if lastKnownTargetName then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr.Name == lastKnownTargetName then
                        targetValid = true
                        if targetPlayer ~= plr then
                            targetPlayer = plr
                        end
                        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            status = getPlayerStatus(plr)
                        end
                        break
                    end
                end
            end
            if not shouldStillVoid and targetValid and status == "alive" then
                manualVoidActive = false
                autoVoidActive = false
                if voidHeartbeatConnection then
                    voidHeartbeatConnection:Disconnect()
                    voidHeartbeatConnection = nil
                end
                actionActive = false
                notify("void conditions ended", "void", 5)
                if orbitEnabled then
                    teleporting = false
                    startOrbit()
                end
            else
                pcall(function()
                    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = player.Character.HumanoidRootPart
                        local randomCFrame = CFrame.new(
                            math.random(-999999, 999999),
                            math.random(0, 999999),
                            math.random(-999999, 999999)
                        )
                        setPartCFrame(hrp, randomCFrame)
                    end
                end)
            end
        else
            if not manualVoidEnabled then
                manualVoidActive = false
                if voidHeartbeatConnection then
                    voidHeartbeatConnection:Disconnect()
                    voidHeartbeatConnection = nil
                end
                actionActive = false
                returnToVoidStartPosition()
            else
                pcall(function()
                    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = player.Character.HumanoidRootPart
                        local randomCFrame = CFrame.new(
                            math.random(-999999, 999999),
                            math.random(0, 999999),
                            math.random(-999999, 999999)
                        )
                        setPartCFrame(hrp, randomCFrame)
                    end
                end)
            end
        end
    end)
end

function startOrbit()
    if manualVoidEnabled then
        manualVoidEnabled = false
        manualVoidActive = false
        if voidToggle then voidToggle:SetValue(false) end
        if voidHeartbeatConnection then
            voidHeartbeatConnection:Disconnect()
            voidHeartbeatConnection = nil
        end
    end
    
    actionActive = true
    
    if not player.Character then
        local timeout = 0
        while not player.Character and timeout < 100 do
            task.wait(0.1)
            timeout = timeout + 1
        end
    end
    if not targetPlayer then
        notify("no target selected", "orbit", 5)
        orbitEnabled = false
        if orbitToggle then orbitToggle:SetValue(false) end
        actionActive = false
        return
    end
    local targetStillExists = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Name == targetPlayer.Name then
            targetStillExists = true
            targetPlayer = plr
            break
        end
    end
    if not targetStillExists then
        notify("target left the game", "orbit", 5)
        stopOrbitAndReturn()
        actionActive = false
        return
    end
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") and orbitStartPosition == nil then
        orbitStartPosition = character.HumanoidRootPart.Position
    end
    teleporting = true
    orbitActive = true
    knockedVoidDone = false
    deadVoidActive = false
    lastKnownTarget = targetPlayer
    lastKnownTargetName = targetPlayer.Name
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        teleporting = false
        actionActive = false
        return
    end
    
    if orbitLoopConnection then
        orbitLoopConnection:Disconnect()
        orbitLoopConnection = nil
    end
    
    notify("orbit started", "orbit", 5)
    
    local teleportCount = 0
    local lastPrintTime = os.clock()
    
    orbitLoopConnection = RunService.Heartbeat:Connect(function()
        if not teleporting or not orbitEnabled or not orbitActive then
            if orbitLoopConnection then
                orbitLoopConnection:Disconnect()
                orbitLoopConnection = nil
            end
            actionActive = false
            return
        end
        
        if not player.Character then
            return
        end
        
        local targetExists = false
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Name == lastKnownTargetName then
                targetExists = true
                if targetPlayer ~= plr then
                    targetPlayer = plr
                end
                break
            end
        end
        if not targetExists then
            stopOrbitAndReturn("target left - returning")
            return
        end
        
        if not targetPlayer then
            stopOrbitAndReturn("target lost - returning")
            return
        end
        
        local status = "no char"
        if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            status = getPlayerStatus(targetPlayer)
        end
        
        local voidReason
        autoVoidActive, voidReason = shouldAutoVoid()
        if autoVoidActive then
            teleporting = false
            orbitActive = false
            if orbitLoopConnection then
                orbitLoopConnection:Disconnect()
                orbitLoopConnection = nil
            end
            notify(voidReason, "void", 5)
            task.spawn(function()
                startVoid(true)
            end)
            return
        end
        
        if autoStompEnabled then
            if status == "ko" then
                if not knockedVoidDone then
                    knockedVoidActive = true
                    local startTime = tick()
                    while tick() - startTime < 0.5 and knockedVoidActive do
                        pcall(function()
                            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                                local hrp = player.Character.HumanoidRootPart
                                local randomCFrame = CFrame.new(
                                    math.random(-999999, 999999),
                                    math.random(0, 999999),
                                    math.random(-999999, 999999)
                                )
                                setPartCFrame(hrp, randomCFrame)
                            end
                        end)
                    end
                    knockedVoidActive = false
                    knockedVoidDone = true
                end
                if knockedVoidDone and not deadVoidActive then
                    local targetPos = getTorsoPosition(targetPlayer)
                    if targetPos and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        performStomp(targetPos)
                        stompActive = true
                        stompEndTime = tick() + 0.05
                        while stompActive and tick() < stompEndTime do
                            if not player.Character then break end
                            if targetPlayer and targetPlayer.Character then
                                if getPlayerStatus(targetPlayer) == "dead" then
                                    stompActive = false
                                    deadVoidActive = true
                                    teleporting = false
                                    orbitActive = false
                                    if orbitLoopConnection then
                                        orbitLoopConnection:Disconnect()
                                        orbitLoopConnection = nil
                                    end
                                    notify("dead - void activated", "void", 5)
                                    task.spawn(function()
                                        startVoid(true)
                                    end)
                                    break
                                end
                            end
                        end
                        stompActive = false
                    end
                end
            elseif status == "dead" and not deadVoidActive then
                deadVoidActive = true
                teleporting = false
                orbitActive = false
                if orbitLoopConnection then
                    orbitLoopConnection:Disconnect()
                    orbitLoopConnection = nil
                end
                notify("target dead - void activated", "void", 5)
                task.spawn(function()
                    startVoid(true)
                end)
                return
            else
                knockedVoidDone = false
            end
        end
        
        if status == "alive" and not stompActive then
            if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local targetCFrame = getTargetCFrame(targetPlayer)
                if targetCFrame then
                    lastKnownTargetPosition = targetCFrame.Position
                    lastKnownTarget = targetPlayer
                    lastKnownTargetName = targetPlayer.Name
                    
                    for i = 1, teleportsPerFrame do
                        if not teleporting or not orbitEnabled or not orbitActive then
                            break
                        end
                        local newCFrame = getRandomOrbitCFrame(targetCFrame, orbitRadius)
                        pcall(function()
                            local hrp = player.Character.HumanoidRootPart
                            setPartCFrame(hrp, newCFrame)
                            teleportCount = teleportCount + 1
                        end)
                    end
                    
                    local currentTime = os.clock()
                    if currentTime - lastPrintTime >= 1 then
                        local rate = teleportCount / (currentTime - lastPrintTime)
                        print(string.format("Orbit teleport rate: %.0f teleports/sec (%.0f per frame)", rate, teleportsPerFrame))
                        teleportCount = 0
                        lastPrintTime = currentTime
                    end
                end
            end
        end
    end)
end

local orbitToggle, orbitRadiusSlider, teleportsSlider, stompToggle, voidToggle, antiStompToggle, healthSlider, healthToggle, crashOnStaffToggle
local orbitKeybind, voidKeybind
local playerInput

local controlsSection = Window:CreateSection("Controls", "Main")

orbitRadiusSlider = controlsSection:AddSlider("Orbit Radius", {
    Min = 1, 
    Max = 30, 
    Default = 15, 
    Callback = function(v)
        orbitRadius = v
    end
})

teleportsSlider = controlsSection:AddSlider("Teleports Per Frame", {
    Min = 1,
    Max = 100000,
    Default = 10000,
    Callback = function(v)
        teleportsPerFrame = v
        notify("Teleports per frame set to " .. v, "Orbit", 3)
    end
})

healthToggle = controlsSection:AddToggle("Health Save", true, function(state)
    healthSaveEnabled = state
end)

healthSlider = controlsSection:AddSlider("Health Threshold", {
    Min = 1,
    Max = 99,
    Default = 30,
    Callback = function(v)
        healthThreshold = v
    end
})

local targetSection = Window:CreateSection("Target Selection", "Main")

dropdown = targetSection:AddDropdown("Select Player", playerNames, "", function(selected)
    if selected and selected ~= "" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Name == selected then
                targetPlayer = plr
                lastKnownTarget = targetPlayer
                lastKnownTargetName = targetPlayer and targetPlayer.Name
                if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    lastKnownTargetPosition = targetPlayer.Character.HumanoidRootPart.Position
                end
                if orbitEnabled then
                    teleporting = false
                    orbitActive = false
                    autoVoidActive = false
                    startOrbit()
                end
                break
            end
        end
    end
end)

playerInput = targetSection:AddTextBox("Search Player", "", function(text)
    if text and text ~= "" then
        local found = false
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and string.find(plr.Name:lower(), text:lower()) then
                targetPlayer = plr
                lastKnownTarget = targetPlayer
                lastKnownTargetName = targetPlayer and targetPlayer.Name
                dropdown:SetValue(plr.Name)
                found = true
                if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    lastKnownTargetPosition = targetPlayer.Character.HumanoidRootPart.Position
                end
                if orbitEnabled then
                    teleporting = false
                    orbitActive = false
                    autoVoidActive = false
                    startOrbit()
                end
                break
            end
        end
        if not found then
            notify("No player found with that name", "Search", 3)
        end
    end
end)

local togglesSection = Window:CreateSection("Toggles", "Main")

orbitToggle = togglesSection:AddToggle("Orbit", false, function(state)
    orbitEnabled = state
    if state then
        autoVoidActive = false
        knockedVoidDone = false
        deadVoidActive = false
        startOrbit()
    else
        teleporting = false
        orbitActive = false
        autoVoidActive = false
        if orbitLoopConnection then
            orbitLoopConnection:Disconnect()
            orbitLoopConnection = nil
        end
        returnToStartPosition()
        orbitStartPosition = nil
        actionActive = false
    end
end)

stompToggle = togglesSection:AddToggle("Auto Stomp", false, function(state)
    autoStompEnabled = state
end)

voidToggle = togglesSection:AddToggle("Manual Void", false, function(state)
    manualVoidEnabled = state
    if state then
        if orbitEnabled then
            orbitEnabled = false
            orbitActive = false
            orbitToggle:SetValue(false)
            teleporting = false
            if orbitLoopConnection then
                orbitLoopConnection:Disconnect()
                orbitLoopConnection = nil
            end
        end
        startVoid(false)
    else
        manualVoidActive = false
        if voidHeartbeatConnection then
            voidHeartbeatConnection:Disconnect()
            voidHeartbeatConnection = nil
        end
        returnToVoidStartPosition()
        actionActive = false
    end
end)

antiStompToggle = togglesSection:AddToggle("Anti Stomp", false, function(state)
    antiStompEnabled = state
    if not state then
        antiStompActive = false
    end
end)

crashOnStaffToggle = togglesSection:AddToggle("Crash on Staff", false, function(state)
    groupMonitor.crashOnStaff = state
end)

local keybindsSection = Window:CreateSection("Keybinds", "Main")

local function createToggleKeybind(name, defaultKey, toggleRef, toggleFunction)
    local isActive = false
    local keybindButton = keybindsSection:AddKeybind(name, defaultKey, function()
        isActive = not isActive
        toggleFunction(isActive)
    end, true)
    return keybindButton
end

orbitKeybind = createToggleKeybind("Orbit Key", "X", orbitToggle, function(state)
    if state then
        if not orbitEnabled then
            if targetPlayer then
                orbitEnabled = true
                orbitToggle:SetValue(true)
                autoVoidActive = false
                knockedVoidDone = false
                deadVoidActive = false
                startOrbit()
            else
                orbitEnabled = false
                orbitToggle:SetValue(false)
            end
        end
    else
        if orbitEnabled then
            orbitEnabled = false
            orbitToggle:SetValue(false)
            teleporting = false
            orbitActive = false
            autoVoidActive = false
            if orbitLoopConnection then
                orbitLoopConnection:Disconnect()
                orbitLoopConnection = nil
            end
            returnToStartPosition()
            orbitStartPosition = nil
            actionActive = false
        end
    end
end)

voidKeybind = createToggleKeybind("Void Key", "V", voidToggle, function(state)
    if state then
        if not manualVoidEnabled then
            manualVoidEnabled = true
            voidToggle:SetValue(true)
            if orbitEnabled then
                orbitEnabled = false
                orbitActive = false
                orbitToggle:SetValue(false)
                teleporting = false
                if orbitLoopConnection then
                    orbitLoopConnection:Disconnect()
                    orbitLoopConnection = nil
                end
            end
            startVoid(false)
        end
    else
        if manualVoidEnabled then
            manualVoidEnabled = false
            voidToggle:SetValue(false)
            manualVoidActive = false
            if voidHeartbeatConnection then
                voidHeartbeatConnection:Disconnect()
                voidHeartbeatConnection = nil
            end
            returnToVoidStartPosition()
            actionActive = false
        end
    end
end)

Window:Finalize()
print("anti staff loooaded")
notify("new void and cframe use now!", "debrainers made this!!", 12)
groupMonitor:initialize()

while true do
    wait(60)
    if groupMonitor.loadingComplete then
        local players = Players:GetPlayers()
        local currentUsernames = {}
        for _, plr in ipairs(players) do
            currentUsernames[plr.Name] = true
        end
        for username, isActive in pairs(groupMonitor.activeUsers) do
            if not currentUsernames[username] then
                groupMonitor.activeUsers[username] = nil
            end
        end
    end
end
