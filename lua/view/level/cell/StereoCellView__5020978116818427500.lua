local StereoCellView = class("StereoCellView", import("view.level.cell.LevelCellView"))

function StereoCellView:Ctor(arg_1_1, arg_1_2)
	StereoCellView.super.Ctor(self)

	self.assetName = nil
	self.line = {
		row = arg_1_1,
		column = arg_1_2
	}
	self.buffer = FuncBuffer.New()
end

function StereoCellView:UpdateGO(arg_2_1, arg_2_2)
	if self.request and self.requestName == self.assetName then
		return
	end

	if self.request then
		self:GetLoader():CancelRequest(self.request)

		self.request = nil
	end

	self.buffer:Clear()
	self.buffer:SetNotifier(nil)

	self.requestName = self.assetName
	self.request = self:GetLoader():GetPrefab(arg_2_1, arg_2_2, true, function(arg_3_0)
		self.go = arg_3_0
		self.tf = self.go.transform

		self:OnLoaded(arg_3_0)
		self.buffer:SetNotifier(self)
		self.buffer:ExcuteAll()
		self:OverrideCanvas()
		self:ResetCanvasOrder()
	end)
end

function StereoCellView:OnLoaded(arg_4_1)
	return
end

return StereoCellView
