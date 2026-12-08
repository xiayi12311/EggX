---@class UGCPlayerPawn_C:BP_UGCPlayerPawn_C
--Edit Below--
local UGCPlayerPawn = {}

-- 开局发给玩家的枪：物编「枪械」条目的物品ID（AKM，带武器句柄与装备槽配置）
local GUN_ITEM_ID = 8310000

-- 背包部件在 Pawn 出生之后才挂上、装备也是异步的：按这个间隔重试
local GUN_RETRY_TIMES = 20
local GUN_RETRY_INTERVAL = 0.1

function UGCPlayerPawn:ReceiveBeginPlay()
    UGCPlayerPawn.SuperClass.ReceiveBeginPlay(self)

    if not UGCGameSystem.IsServer() then
        return
    end
    self:GiveGun(GUN_RETRY_TIMES)
end

-- 发一把枪、装到武器槽并开无限子弹（服务器侧）
function UGCPlayerPawn:GiveGun(RemainTimes)
    if not self.bGunGiven then
        self.bGunGiven = UGCBackpackSystemV2.AddItemV2(self, GUN_ITEM_ID, 1, 0) > 0
    end

    local Weapon = UGCWeaponManagerSystem.GetCurrentWeapon(self)
    if not Weapon or UGCWeaponManagerSystem.GetWeaponItemID(Weapon) ~= GUN_ITEM_ID then
        Weapon = self:EquipGun()
    end
    if Weapon then
        UGCGunSystem.ForceReloadAndEnableInfiniteBullets(Weapon, true)
        return
    end

    if RemainTimes <= 0 then
        return
    end
    UGCTimerUtility.CreateLuaTimer(GUN_RETRY_INTERVAL, function()
        self:GiveGun(RemainTimes - 1)
    end, false)
end

-- 把背包里的这把枪装进可装备槽位，装好就返回它
function UGCPlayerPawn:EquipGun()
    local DefineIDs = UGCBackpackSystemV2.GetAllItemDefineIDsV2(self)
    for i = 1, #DefineIDs do
        if DefineIDs[i].TypeSpecificID == GUN_ITEM_ID then
            UGCBackpackSystemV2.EquipItemToAnySlotV2(self, DefineIDs[i])
            return UGCWeaponManagerSystem.GetCurrentWeapon(self)
        end
    end
    return nil
end

--[[
function UGCPlayerPawn:ReceiveTick(DeltaTime)
    UGCPlayerPawn.SuperClass.ReceiveTick(self, DeltaTime)
end
--]]

--[[
function UGCPlayerPawn:ReceiveEndPlay()
    UGCPlayerPawn.SuperClass.ReceiveEndPlay(self) 
end
--]]

--[[
function UGCPlayerPawn:GetAvailableServerRPCs()
    return
end
--]]

function UGCPlayerPawn:GetReplicatedProperties()
    return {"__SubObjectRepList", "Lazy"}
end


return UGCPlayerPawn