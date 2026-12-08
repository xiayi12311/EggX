---@class WBP_Test1_2_C:UUserWidget
---@field Button_0 UButton
---@field Button_1 UButton
---@field CanvasPanel_1 UCanvasPanel
---@field TextBlock_1 UTextBlock
--Edit Below--
local WBP_Test1_2 = { bInitDoOnce = false }

WBP_Test1_2.ClickedCount = 0

WBP_Test1_2.EggCount = 0

function WBP_Test1_2:Construct()
    self.Button_0.OnPressed:Add(self.OnBtnClicked, self)
    self.Button_1.OnPressed:Add(function()
            self.CanvasPanel_1:SetVisibility(ESlateVisibility.Collapsed)
        end, self
    )
    self.TextBlock_1:SetText(self.ClickedCount)
end

function WBP_Test1_2:OnBtnClicked()
	self.ClickedCount = self.ClickedCount + 1
	self.TextBlock_1:SetText(self.ClickedCount)
	self.CanvasPanel_1:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
	self:SpawnEgg()
end

-- 点一下“测试2”：在本地玩家前方生成一颗蛋（走服务器 RPC，这样拳击才打得到）
-- 水平方向离玩家 1200cm（蛋半径 500，不会把玩家套进去），垂直方向贴地 +500
function WBP_Test1_2:SpawnEgg()
	local pc = UGCGameSystem.GetLocalPlayerController()
	local pawn = UGCGameSystem.GetLocalPlayerPawn()
	if not pc or not pawn then
		return
	end
	local base = pawn:K2_GetActorLocation()
	local dir = pawn:GetActorForwardVector()
	local dist = 1200.0 + 550.0 * self.EggCount
	local tx = base.X + dir.X * dist
	local ty = base.Y + dir.Y * dist
	local z = base.Z + 410.0
	local qtype = (ESceneQueryType and ESceneQueryType.Teleport) or 0
	local ok, bHit, hit = pcall(function()
		return UGCSceneQueryUtility.QueryByLineSingle(pc,
			Vector.New(tx, ty, base.Z + 500.0), Vector.New(tx, ty, base.Z - 2000.0), qtype, {}, true)
	end)
	if ok and bHit and hit then
		z = hit.Location.Z + 500.0
	end
	-- RPC 必须走 UnrealNetwork.CallUnrealRPC，直接调 pc:RPC_SpawnEgg 只会在本地执行
	UnrealNetwork.CallUnrealRPC(pc, pc, "RPC_SpawnEgg", tx, ty, z)
	self.EggCount = self.EggCount + 1
end

-- function WBP_Test1_2:Tick(MyGeometry, InDeltaTime)

-- end

-- function WBP_Test1_2:Destruct()

-- end

return WBP_Test1_2
