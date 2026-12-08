---@class UGCPlayerController_C:BP_UGCPlayerController_C
--Edit Below--
---@type UGCPlayerController_C
local UGCPlayerController = {}


function UGCPlayerController:ReceiveBeginPlay()
    UGCPlayerController.SuperClass.ReceiveBeginPlay(self)

    if not UGCGameSystem.IsServer() then
        local WidgetClass = UE.LoadClass(UGCGameSystem.GetUGCResourcesFullPath('Asset/UI/WBP_Test1.WBP_Test1_C'))
        ---@type UUserWidget
        local Widget = UserWidget.NewWidgetObjectBP(self, WidgetClass)
        Widget:AddToViewport(10099)
    end
end

--[[
function UGCPlayerController:ReceiveTick(DeltaTime)
    UGCPlayerController.SuperClass.ReceiveTick(self, DeltaTime)
end
--]]

--[[
function UGCPlayerController:ReceiveEndPlay()
    UGCPlayerController.SuperClass.ReceiveEndPlay(self)
end
--]]

--[[
function UGCPlayerController:GetReplicatedProperties()
    return
end
--]]

-- C2S：客户端请求生成一颗蛋（服务器权威生成，客户端才打得到）
function UGCPlayerController:GetAvailableServerRPCs()
    return "RPC_SpawnEgg"
end

function UGCPlayerController:RPC_SpawnEgg(LocationX, LocationY, LocationZ)
    if not UGCGameSystem.IsServer() then
        return
    end
    local cls = UE.LoadClass("/Test/Asset/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.BP_TextDamagableGift_C")
    if not cls then
        return
    end
    local rot = self:K2_GetActorRotation()
    pcall(function()
        rot = self.Pawn:K2_GetActorRotation()
    end)
    UGCActorComponentUtility.SpawnActor(self, cls, Vector.New(LocationX, LocationY, LocationZ), rot,
        Vector.New(1.0, 1.0, 1.0), self)
end

return UGCPlayerController
