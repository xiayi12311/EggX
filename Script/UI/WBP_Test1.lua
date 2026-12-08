---@class WBP_Test1_C:UUserWidget
---@field Button_0 UButton
---@field Button_1 UButton
---@field CanvasPanel_1 UCanvasPanel
---@field TextBlock_1 UTextBlock
--Edit Below--
local WBP_Test1 = { bInitDoOnce = false }

WBP_Test1.ClickedCount = 0

function WBP_Test1:Construct()
    self.Button_0.OnPressed:Add(self.OnBtnClicked, self)
    self.Button_1.OnPressed:Add(function()
            self.CanvasPanel_1:SetVisibility(ESlateVisibility.Collapsed)
        end, self
    )
    self.TextBlock_1:SetText(self.ClickedCount)
end

function WBP_Test1:OnBtnClicked()
	self.ClickedCount = self.ClickedCount + 1
	self.TextBlock_1:SetText(self.ClickedCount)
	self.CanvasPanel_1:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
	self:PeelWall()
end

-- 点一下“测试1”，打掉蛋壳的一块
function WBP_Test1:PeelWall()
	local pawns = UGCGameSystem.GetAllPlayerPawn()
	local ctx = pawns and pawns[1] or nil
	if not ctx then
		return
	end
	local ok, cls = pcall(function()
		return UE.LoadClass("/Test/Asset/Blueprint/BP_WallShell.BP_WallShell_C")
	end)
	if not ok or not cls then
		return
	end
	local list = UGCActorComponentUtility.GetAllActorsOfClass(ctx, cls)
	if list and #list > 0 then
		local idx = list[1]:PeelOneLocal()
		print("TEST1_CLICK peel_idx=" .. tostring(idx))
	end
end
-- function WBP_Test1:Tick(MyGeometry, InDeltaTime)

-- end

-- function WBP_Test1:Destruct()

-- end

return WBP_Test1
