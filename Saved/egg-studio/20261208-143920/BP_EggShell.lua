--[[ 由做蛋工坊 2.0 生成：BP_EggShell
     组件名 = Shell_l<层>_s<片>（与「挂组件」脚本一致）；命中定位用切网格时的同一套种子。 ]]
---@class BP_EggShell_C:BP_UGC_DamagableActor_C
---@field Shell_l00_s000 UStaticMeshComponent
---@field Shell_l00_s001 UStaticMeshComponent
---@field Shell_l00_s002 UStaticMeshComponent
---@field Shell_l00_s003 UStaticMeshComponent
---@field Shell_l00_s004 UStaticMeshComponent
---@field Shell_l00_s005 UStaticMeshComponent
---@field Shell_l00_s006 UStaticMeshComponent
---@field Shell_l00_s007 UStaticMeshComponent
---@field Shell_l00_s008 UStaticMeshComponent
---@field Shell_l00_s009 UStaticMeshComponent
---@field Shell_l00_s010 UStaticMeshComponent
---@field Shell_l00_s011 UStaticMeshComponent
---@field Shell_l00_s012 UStaticMeshComponent
---@field Shell_l00_s013 UStaticMeshComponent
---@field Shell_l00_s014 UStaticMeshComponent
---@field Shell_l00_s015 UStaticMeshComponent
---@field Shell_l00_s016 UStaticMeshComponent
---@field Shell_l00_s017 UStaticMeshComponent
---@field Shell_l00_s018 UStaticMeshComponent
---@field Shell_l00_s019 UStaticMeshComponent
---@field Shell_l00_s020 UStaticMeshComponent
---@field Shell_l00_s021 UStaticMeshComponent
---@field Shell_l00_s022 UStaticMeshComponent
---@field Shell_l00_s023 UStaticMeshComponent
---@field Shell_l00_s024 UStaticMeshComponent
---@field Shell_l00_s025 UStaticMeshComponent
---@field Shell_l00_s026 UStaticMeshComponent
---@field Shell_l00_s027 UStaticMeshComponent
---@field Shell_l00_s028 UStaticMeshComponent
---@field Shell_l00_s029 UStaticMeshComponent
---@field Shell_l00_s030 UStaticMeshComponent
---@field Shell_l00_s031 UStaticMeshComponent
---@field Shell_l00_s032 UStaticMeshComponent
---@field Shell_l00_s033 UStaticMeshComponent
---@field Shell_l00_s034 UStaticMeshComponent
---@field Shell_l00_s035 UStaticMeshComponent
---@field Shell_l00_s036 UStaticMeshComponent
---@field Shell_l00_s037 UStaticMeshComponent
---@field Shell_l00_s038 UStaticMeshComponent
---@field Shell_l00_s039 UStaticMeshComponent
--Edit Below--
---@type BP_EggShell_C
local BP_EggShell = {}

local PREFIX = 'Shell'
local LAYERS = 1
local SHARDS = 40
local CHUNK_NUM = LAYERS * SHARDS
local EGG_R = 35.0      -- 赤道半径（与壳片网格一致）
local EGG_H = 50.0      -- 半高（与壳片网格一致）
-- 碎片低速多久就算「停住」：疑似被别的碎片撑着，放行同类碰撞后交给引擎自己 sleep
local DEBRIS_STOP_SPEED = 5.0
local DEBRIS_STUCK_TIME = 0.5
-- 兜底：一直不减速（滚动、被反复唤醒）的碎片到这个时长停止跟踪
local DEBRIS_MAX_LIFE = 30.0
-- 碎片统一的碰撞物体类型：同类之间才能单独关掉碰撞响应
local CH_PHYS = (ECollisionChannel and ECollisionChannel.ECC_PhysicsBody) or 5
-- 近战能打到蛋的最远距离（从蛋面算）与准星射线长度
local ATTACK_REACH = 700.0
local AIM_TRACE_LEN = 1000.0
-- 同一次攻击会连续命中几帧，用它去重
local PEEL_COOLDOWN = 0.25
-- 碎片脱落多久后开碰撞、交给物理（先飞一会儿，避开与蛋壳的初始穿插）
local DEBRIS_COLLIDE_DELAY = 0.2
-- 准星射线用 ESceneQueryType.Teleport，打的是 Visibility 通道(3)
local SHELL_TRACE_CHANNEL = 3

-- 每片壳片的种子方向（椭球按 EGG_R / EGG_H 归一化后的单位向量）
local SEEDS = {
    {0.180837, -0.167950, 0.969067}, -- s000
    {-0.231968, 0.177365, 0.956417}, -- s001
    {0.572298, 0.163443, 0.803593}, -- s002
    {-0.434367, -0.485571, 0.758647}, -- s003
    {-0.188255, 0.616697, 0.764359}, -- s004
    {0.665089, -0.368065, 0.649757}, -- s005
    {-0.728893, 0.036722, 0.683642}, -- s006
    {0.399020, 0.583694, 0.707167}, -- s007
    {0.136785, -0.721453, 0.678819}, -- s008
    {-0.688218, 0.614952, 0.384955}, -- s009
    {0.903592, 0.069333, 0.422746}, -- s010
    {-0.799797, -0.527613, 0.286266}, -- s011
    {0.063118, 0.888067, 0.455361}, -- s012
    {0.421375, -0.853077, 0.307739}, -- s013
    {-0.978967, 0.132904, 0.154793}, -- s014
    {0.836841, 0.542511, 0.073347}, -- s015
    {-0.291720, -0.920323, 0.260585}, -- s016
    {-0.396453, 0.913726, 0.089047}, -- s017
    {0.898070, -0.436447, 0.054637}, -- s018
    {-0.950427, -0.296313, -0.094270}, -- s019
    {0.473156, 0.880924, 0.009826}, -- s020
    {0.206293, -0.976057, -0.068964}, -- s021
    {-0.871583, 0.458627, -0.173221}, -- s022
    {0.985008, 0.034507, -0.169023}, -- s023
    {-0.670698, -0.722108, -0.169479}, -- s024
    {-0.063520, 0.986591, -0.150344}, -- s025
    {0.576396, -0.704031, -0.414860}, -- s026
    {-0.849018, -0.115089, -0.515677}, -- s027
    {0.674376, 0.555269, -0.486716}, -- s028
    {-0.197510, -0.912418, -0.358446}, -- s029
    {-0.425570, 0.741227, -0.519107}, -- s030
    {0.794241, -0.265094, -0.546724}, -- s031
    {-0.517190, -0.488878, -0.702505}, -- s032
    {0.196747, 0.748867, -0.632841}, -- s033
    {0.205881, -0.650991, -0.730632}, -- s034
    {-0.552783, 0.279044, -0.785217}, -- s035
    {0.536577, 0.213830, -0.816310}, -- s036
    {-0.192634, -0.229618, -0.954027}, -- s037
    {-0.094524, 0.417012, -0.903973}, -- s038
    {0.238930, -0.139004, -0.961036}, -- s039
}

-- 仅本文件使用：每个蛋的运行期状态
local State = {}

-- 仅本文件使用：拼出壳片组件名（layer / idx 都从 1 开始）
function BP_EggShell.ChunkName(layer, idx)
    return string.format('%s_l%02d_s%03d', PREFIX, layer - 1, idx - 1)
end

-- 仅本文件使用：第 layer 层第 idx 格在 bit 串里的下标
function BP_EggShell.BitIndex(layer, idx)
    return (layer - 1) * SHARDS + idx
end

-- 仅本文件使用：按组件名解出 (layer, idx)，解不出返回 nil
function BP_EggShell.KeyFromComponent(comp)
    if not comp or not UE.IsValid(comp) then
        return nil
    end
    local l, s = string.match(UGCObjectUtility.GetObjectName(comp) or '', '^' .. PREFIX .. '_l(%d+)_s(%d+)')
    if not l or not s then
        return nil
    end
    local layer = tonumber(l) + 1
    local idx = tonumber(s) + 1
    if layer < 1 or layer > LAYERS or idx < 1 or idx > SHARDS then
        return nil
    end
    return layer, idx
end

function BP_EggShell.Runtime(self)
    local s = State[self]
    if not s then
        s = { Comps = {}, Bits = string.rep('0', CHUNK_NUM), Falling = {}, CoolDown = 0.0, bWasMelee = false }
        State[self] = s
    end
    return s
end

-- 仅本文件使用：收集资产里已有的壳片；只有最外层先显示，内层先藏起来
function BP_EggShell:CollectShells()
    local s = BP_EggShell.Runtime(self)
    local compCls = UE.LoadClass('/Script/Engine.StaticMeshComponent')
    for _, comp in ipairs(self:GetComponentsByClass(compCls)) do
        local layer, idx = BP_EggShell.KeyFromComponent(comp)
        if layer then
            s.Comps[BP_EggShell.BitIndex(layer, idx)] = comp
            pcall(function()
                comp.bCanEverAffectNavigation = false
                comp:SetCollisionProfileName('BlockAllDynamic')
                comp:SetCollisionEnabled(1)
                -- 脱落前关闭物理，碎片只在被打掉之后才交给刚体
                UGCPhysicsUtility.SetSimulatePhysics(comp, false)
            end)
            if layer > 1 then
                pcall(function()
                    comp:SetVisibility(false, false)
                end)
            end
        end
    end
end

-- 仅本文件使用：胶囊如果存在就撑成蛋的外形，并让出 Visibility 通道给壳片
function BP_EggShell:SetupHitBody()
    local capCls = UE.LoadClass('/Script/Engine.CapsuleComponent')
    for _, comp in ipairs(self:GetComponentsByClass(capCls)) do
        pcall(function()
            comp:SetCapsuleSize(EGG_R, EGG_H, true)
            comp:SetCollisionProfileName('BlockAllDynamic')
            comp:SetCollisionResponseToChannel(SHELL_TRACE_CHANNEL, 0)
            -- 胶囊是实心圆柱，比壳面还外凸，对玩家放行后打穿的洞才走得进去
            comp:SetCollisionResponseToChannel(2, 0)
        end)
    end
    local boxCls = UE.LoadClass('/Script/Engine.BoxComponent')
    for _, comp in ipairs(self:GetComponentsByClass(boxCls)) do
        pcall(function()
            comp:SetCollisionResponseToChannel(SHELL_TRACE_CHANNEL, 0)
        end)
    end
end

function BP_EggShell:ReceiveBeginPlay()
    self:CollectShells()
    self:SetupHitBody()
end

-- 仅本文件使用：第 layer 层第 idx 格是否已经剥掉
function BP_EggShell:IsPeeled(layer, idx)
    local s = BP_EggShell.Runtime(self)
    local bit = BP_EggShell.BitIndex(layer, idx)
    return string.sub(s.Bits or '', bit, bit) == '1'
end

-- 仅本文件使用：该格最外层还没剥的那一层，全剥完返回 -1
function BP_EggShell:PeelLayer(idx)
    for layer = 1, LAYERS do
        if not self:IsPeeled(layer, idx) then
            return layer
        end
    end
    return -1
end

function BP_EggShell.SetBit(bits, bit)
    if #bits < CHUNK_NUM then
        bits = string.rep('0', CHUNK_NUM)
    end
    return string.sub(bits, 1, bit - 1) .. '1' .. string.sub(bits, bit + 1)
end

function BP_EggShell:DropChunk(comp, HitNormal)
    local s = BP_EggShell.Runtime(self)
    if not comp or not UE.IsValid(comp) then
        return
    end
    local dirX, dirY = -1.0, 0.0
    if HitNormal then
        dirX = -HitNormal.X
        dirY = -HitNormal.Y
    end
    pcall(function()
        comp:DetachFromParent(true, false)
    end)
    -- 碎片对玩家碰撞忽略：Pawn 通道(2) 响应 Ignore(0)，从脱落这一刻起就不挡人
    pcall(function()
        comp:SetCollisionResponseToChannel(2, 0)
    end)
    local loc = comp:K2_GetComponentLocation()
    table.insert(s.Falling, {
        Comp = comp,
        Still = 0.0,
        Age = 0.0,
        bPhysicsOn = false,
        Loc = { X = loc.X, Y = loc.Y, Z = loc.Z },
        Vel = { X = dirX * 90.0, Y = dirY * 90.0, Z = 120.0 },
        Spin = { X = 60.0, Y = 45.0, Z = 90.0 },
    })
end

-- 仅本文件使用：脱落 0.2s 后开 BlockAll 碰撞并把下落交给物理，使碎片撞地板后停住
-- 置模拟标志不会重建已有刚体（壳片在 BeginPlay 就带着运动学体），只改标志时碎片会冻在原地，
-- 必须再让碰撞 off->on 逼引擎按新标志重建刚体
function BP_EggShell:StartChunkPhysics(item)
    item.bPhysicsOn = true
    local comp = item.Comp
    pcall(function()
        comp:SetCollisionProfileName('BlockAll')
        comp:SetCollisionEnabled(3)
        -- BlockAll 会把 Pawn 通道重置成 Block，这里再让开，落地碎片才不挡玩家
        comp:SetCollisionResponseToChannel(2, 0)
        -- 碎片统一成物理体类型（必须在 BlockAll 之后，否则被重置成 WorldStatic）
        comp:SetCollisionObjectType(CH_PHYS)
    end)
    pcall(function()
        UGCPhysicsUtility.SetSimulatePhysics(comp, true)
        comp:SetCollisionEnabled(0)
        comp:SetCollisionEnabled(3)
    end)
    -- 重建刚体会清掉速度，速度必须在重建之后设
    pcall(function()
        UGCPhysicsUtility.SetLinearVelocity(comp, Vector.New(item.Vel.X, item.Vel.Y, item.Vel.Z))
    end)
    pcall(function()
        UGCPhysicsUtility.SetAngularVelocity(comp, Vector.New(item.Spin.X, item.Spin.Y, item.Spin.Z))
    end)
end

-- 按片号剥掉该格最外层，并把下一层露出来
function BP_EggShell:ApplyHit(idx, HitNormal)
    local s = BP_EggShell.Runtime(self)
    local layer = self:PeelLayer(idx)
    if layer < 0 then
        return
    end
    local bit = BP_EggShell.BitIndex(layer, idx)
    s.Bits = BP_EggShell.SetBit(s.Bits, bit)
    print('EGG_PEEL idx=' .. tostring(idx) .. ' layer=' .. tostring(layer))
    self:DropChunk(s.Comps[bit], HitNormal)
    local nextComp = s.Comps[BP_EggShell.BitIndex(layer + 1, idx)]
    if nextComp and layer < LAYERS then
        pcall(function()
            nextComp:SetVisibility(true, false)
        end)
    end
end

-- 仅本文件使用：命中点 -> 最近种子（球面 Voronoi 归属），返回 1..SHARDS
-- 种子是蛋的局部方向，命中点要先按蛋的朝向求逆再比，否则蛋一转就剥错片
function BP_EggShell:LocateChunk(HitLocation)
    local origin = self:K2_GetActorLocation()
    local yaw = math.rad(self:K2_GetActorRotation().Yaw or 0.0)
    local cy, sy = math.cos(yaw), math.sin(yaw)
    local wx, wy = HitLocation.X - origin.X, HitLocation.Y - origin.Y
    local dx = (wx * cy + wy * sy) / EGG_R
    local dy = (-wx * sy + wy * cy) / EGG_R
    local dz = (HitLocation.Z - origin.Z) / EGG_H
    local len = math.sqrt(dx * dx + dy * dy + dz * dz)
    if len < 0.0001 then
        return 1
    end
    dx, dy, dz = dx / len, dy / len, dz / len
    local best, bestDot = 1, -2.0
    for i = 1, SHARDS do
        local seed = SEEDS[i]
        local d = dx * seed[1] + dy * seed[2] + dz * seed[3]
        if d > bestDot then
            bestDot = d
            best = i
        end
    end
    return best
end

-- 仅本文件使用：准星射线的起点与方向
-- 第三人称相机在角色身后 2.2m、偏右 25cm，拿角色位置当起点会让射线整体左移，打到准星旁边那片
function BP_EggShell.GetAimRay(pawn)
    if not pawn then
        return nil, nil
    end
    local eye, rot = nil, nil
    pcall(function()
        local pcm = pawn.Controller.PlayerCameraManager
        if pcm then
            eye = pcm:GetCameraLocation()
            rot = pcm:GetCameraRotation()
        end
    end)
    if not eye then
        local loc = pawn:K2_GetActorLocation()
        eye = Vector.New(loc.X, loc.Y, loc.Z + 100.0)
    end
    if not rot then
        pcall(function()
            rot = pawn.Controller:GetControlRotation()
        end)
    end
    local dir = nil
    if rot then
        local pitch = math.rad(rot.Pitch or 0.0)
        local yaw = math.rad(rot.Yaw or 0.0)
        local cp = math.cos(pitch)
        dir = Vector.New(cp * math.cos(yaw), cp * math.sin(yaw), math.sin(pitch))
    end
    if not dir then
        pcall(function()
            dir = pawn:GetActorForwardVector()
        end)
    end
    return Vector.New(eye.X, eye.Y, eye.Z), dir
end

-- 仅本文件使用：准星射线命中哪片壳就返回哪片与命中点；打不到返回 0
function BP_EggShell:TraceChunk(pawn, eye, dir)
    local s = BP_EggShell.Runtime(self)
    local stop = Vector.New(eye.X + dir.X * AIM_TRACE_LEN,
        eye.Y + dir.Y * AIM_TRACE_LEN, eye.Z + dir.Z * AIM_TRACE_LEN)
    local qtype = (ESceneQueryType and ESceneQueryType.Teleport) or 0
    local ok, bHit, hit = pcall(function()
        return UGCSceneQueryUtility.QueryByLineSingle(pawn, eye, stop, qtype, {}, true)
    end)
    if not ok or not bHit or not hit or not hit.Component then
        return 0, nil
    end
    local hitComp = hit.Component
    for bit, comp in pairs(s.Comps) do
        if comp == hitComp then
            local loc = hit.Location
            return (bit - 1) % SHARDS + 1, Vector.New(loc.X, loc.Y, loc.Z)
        end
    end
    return 0, nil
end

-- 准星射线打到哪片就剥那片；射线打不到壳时退回「朝玩家那一面」
function BP_EggShell:PeelByCrosshair(pawn)
    local s = BP_EggShell.Runtime(self)
    if (s.CoolDown or 0.0) > 0.0 or not pawn then
        return
    end
    local eye, dir = BP_EggShell.GetAimRay(pawn)
    if not dir then
        return
    end
    s.CoolDown = PEEL_COOLDOWN
    local origin = self:K2_GetActorLocation()
    local idx, hitLoc = self:TraceChunk(pawn, eye, dir)
    if idx <= 0 then
        local dx, dy, dz = eye.X - origin.X, eye.Y - origin.Y, eye.Z - origin.Z
        local len = math.sqrt(dx * dx + dy * dy + dz * dz)
        if len < 1.0 then
            return
        end
        hitLoc = Vector.New(origin.X + dx / len * EGG_R,
            origin.Y + dy / len * EGG_R, origin.Z + dz / len * EGG_H)
        idx = self:LocateChunk(hitLoc)
    end
    local hx, hy, hz = hitLoc.X - origin.X, hitLoc.Y - origin.Y, hitLoc.Z - origin.Z
    local len = math.sqrt(hx * hx + hy * hy + hz * hz)
    local normal = nil
    if len > 0.001 then
        normal = Vector.New(-hx / len, -hy / len, -hz / len)
    end
    self:ApplyHit(idx, normal)
end

-- 仅本文件使用：玩家进入近战状态的那一帧当作「被打了」
function BP_EggShell:TryPeelByMelee()
    local s = BP_EggShell.Runtime(self)
    local origin = self:K2_GetActorLocation()
    local hitPawn = nil
    for _, pawn in ipairs(UGCGameSystem.GetAllPlayerPawn() or {}) do
        local ok, bInMelee = pcall(function()
            return UGCPlayerPawnSystem.HasPawnState(pawn, EPawnState.MeleeAttack)
        end)
        if ok and bInMelee then
            local pl = pawn:K2_GetActorLocation()
            local dx, dy, dz = pl.X - origin.X, pl.Y - origin.Y, pl.Z - origin.Z
            if math.sqrt(dx * dx + dy * dy + dz * dz) - EGG_H <= ATTACK_REACH then
                hitPawn = pawn
            end
        end
    end
    local bJustStarted = hitPawn and not s.bWasMelee
    s.bWasMelee = hitPawn and true or false
    if bJustStarted then
        self:PeelByCrosshair(hitPawn)
    end
end

function BP_EggShell:ReceiveTick(DeltaTime)
    local s = BP_EggShell.Runtime(self)
    if (s.CoolDown or 0.0) > 0.0 then
        s.CoolDown = s.CoolDown - DeltaTime
    end

    self:TryPeelByMelee()

    local list = s.Falling
    for i = #list, 1, -1 do
        local item = list[i]
        item.Age = item.Age + DeltaTime
        if item.Comp and UE.IsValid(item.Comp) then
            if not item.bPhysicsOn then
                item.Vel.Z = item.Vel.Z - 600.0 * DeltaTime
                item.Loc.X = item.Loc.X + item.Vel.X * DeltaTime
                item.Loc.Y = item.Loc.Y + item.Vel.Y * DeltaTime
                item.Loc.Z = item.Loc.Z + item.Vel.Z * DeltaTime
                item.Comp:K2_SetWorldLocation(Vector.New(item.Loc.X, item.Loc.Y, item.Loc.Z), false, nil, true)
                if item.Age >= DEBRIS_COLLIDE_DELAY then
                    self:StartChunkPhysics(item)
                end
            else
                -- 已在物理驱动：速度降到阈值以下并持续一小段时间，就认为停住了
                local v = UGCPhysicsUtility.GetLinearVelocity(item.Comp)
                if v.X * v.X + v.Y * v.Y + v.Z * v.Z < DEBRIS_STOP_SPEED * DEBRIS_STOP_SPEED then
                    item.Still = item.Still + DeltaTime
                else
                    item.Still = 0.0
                end
            end
        end
        if item.Still >= DEBRIS_STUCK_TIME then
            -- 疑似被别的碎片撑着：放行同类碰撞、唤醒自己，之后交给引擎自己 sleep
            if item.Comp and UE.IsValid(item.Comp) then
                pcall(function()
                    item.Comp:SetCollisionResponseToChannel(CH_PHYS, 0)
                    item.Comp:WakeRigidBody()
                end)
            end
            table.remove(list, i)
        elseif item.Age >= DEBRIS_MAX_LIFE then
            table.remove(list, i)
        end
    end
end

return BP_EggShell
