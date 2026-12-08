---@class BP_Test_Step_C:AActor
---@field StaticMesh1 UStaticMeshComponent
---@field StaticMesh UStaticMeshComponent
---@field DefaultSceneRoot USceneComponent
--Edit Below--
---@type BP_Test_Step_C
local BP_Test_Step = {}
 
--[[
function BP_Test_Step:ReceiveBeginPlay()
    BP_Test_Step.SuperClass.ReceiveBeginPlay(self)
end
--]]

--[[
function BP_Test_Step:ReceiveTick(DeltaTime)
    BP_Test_Step.SuperClass.ReceiveTick(self, DeltaTime)
end
--]]

--[[
function BP_Test_Step:ReceiveEndPlay()
    BP_Test_Step.SuperClass.ReceiveEndPlay(self) 
end
--]]

--[[
function BP_Test_Step:GetReplicatedProperties()
    return
end
--]]

--[[
function BP_Test_Step:GetAvailableServerRPCs()
    return
end
--]]

return BP_Test_Step