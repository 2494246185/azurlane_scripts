local LevelCellView = class("LevelCellView")

function LevelCellView:Ctor()
	self.go = nil
	self.tf = nil
	self.orderTable = {}
end

function LevelCellView:SetActive(arg_2_1)
	setActive(self.go, arg_2_1)
end

function LevelCellView:GetOrder()
	return ChapterConst.CellPriorityNone
end

function LevelCellView:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("level", AutoLoader)
end

function LevelCellView:ClearLoader()
	self:GetLoader():RemoveInst(self.tf)
end

function LevelCellView:GetLine()
	return self.line
end

function LevelCellView:SetLine(arg_7_1)
	self.line = {
		row = arg_7_1.row,
		column = arg_7_1.column
	}
end

function LevelCellView:OverrideCanvas()
	pg.ViewUtils.SetLayer(tf(self.go), Layer.UI)

	self.canvas = GetOrAddComponent(self.go, typeof(Canvas))
	self.canvas.overrideSorting = true
end

function LevelCellView:ResetCanvasOrder()
	if not self.canvas then
		return
	end

	pg.ViewUtils.SetSortingOrder(self.tf, self.line.row * ChapterConst.PriorityPerRow + self:GetOrder())
	self:OnCanvasUpDate()
end

function LevelCellView:OnCanvasUpDate()
	return
end

function LevelCellView:GetCurrentOrder()
	return self.line.row * ChapterConst.PriorityPerRow + self:GetOrder()
end

function LevelCellView:AddCanvasOrder(arg_12_1, arg_12_2)
	arg_12_1 = tf(arg_12_1)

	for iter_12_0, iter_12_1 in ipairs((arg_12_1:GetComponents(typeof(Renderer)):ToTable())) do
		iter_12_1.sortingOrder = (self.orderTable[iter_12_1] or 0) + arg_12_2
	end

	local var_12_1 = arg_12_1:GetComponent(typeof(Canvas))

	if var_12_1 then
		var_12_1.sortingOrder = (self.orderTable[var_12_1] or 0) + arg_12_2
	end

	for iter_12_2 = 0, arg_12_1.childCount - 1 do
		self:AddCanvasOrder(arg_12_1:GetChild(iter_12_2), arg_12_2)
	end
end

function LevelCellView:RecordCanvasOrder(arg_13_1)
	arg_13_1 = tf(arg_13_1)

	for iter_13_0, iter_13_1 in ipairs((arg_13_1:GetComponents(typeof(Renderer)):ToTable())) do
		self.orderTable[iter_13_1] = iter_13_1.sortingOrder
	end

	local var_13_0 = arg_13_1:GetComponent(typeof(Canvas))

	if var_13_0 then
		self.orderTable[var_13_0] = var_13_0.sortingOrder
	end

	for iter_13_2 = 0, arg_13_1.childCount - 1 do
		self:RecordCanvasOrder(arg_13_1:GetChild(iter_13_2))
	end
end

function LevelCellView:RefreshLinePosition(arg_14_1, arg_14_2)
	if arg_14_2 then
		self:SetLine(arg_14_2)
		self:ResetCanvasOrder()
	end

	self.tf.anchoredPosition = arg_14_1.theme:GetLinePosition(self.line.row, self.line.column)
end

function LevelCellView:Clear()
	for iter_15_0, iter_15_1 in pairs(self.orderTable) do
		if not IsNil(iter_15_0) then
			iter_15_0.sortingOrder = iter_15_1
		end
	end

	table.clear(self.orderTable)
	self:ClearLoader()
end

return LevelCellView
