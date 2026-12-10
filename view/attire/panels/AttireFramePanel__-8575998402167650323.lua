local AttireFramePanel = class("AttireFramePanel", import("...base.BaseSubView"))

function AttireFramePanel:Card()
	local var_1_0 = {}

	function var_1_0.GetLoader(arg_3_0)
		return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
	end

	function var_1_0:isEmpty()
		return not self.attireFrame or self.attireFrame.id == -1
	end

	local function var_1_1(arg_5_0, arg_5_1, arg_5_2)
		arg_5_0.state = arg_5_1:getState()

		_.each(arg_5_0.tags, function(arg_6_0)
			setActive(arg_6_0, false)
		end)
		setActive(arg_5_0.mask, arg_5_0.state == AttireFrame.STATE_LOCK)
		setActive(arg_5_0.tags[1], arg_5_0.state == AttireFrame.STATE_UNLOCK and arg_5_2:getAttireByType(arg_5_1:getType()) == arg_5_1.id)
		setActive(arg_5_0.tags[2], arg_5_0.state == AttireFrame.STATE_UNLOCK and arg_5_1:isNew())
	end

	function var_1_0:Update(arg_7_1, arg_7_2, arg_7_3)
		self:UpdateSelected(false)

		self.attireFrame = arg_7_1

		local var_7_0 = self:isEmpty()

		if not var_7_0 then
			var_1_1(self, arg_7_1, arg_7_2)
		end

		setActive(self.infoTF, not var_7_0)
		setActive(self.emptyTF, var_7_0)
		setActive(self.print5, not arg_7_3)
		setActive(self.print6, not arg_7_3)
	end

	function var_1_0:LoadPrefab(arg_8_1, arg_8_2)
		local var_8_0 = arg_8_1:getType()
		local var_8_1 = arg_8_1:getPrefabName()

		self:GetLoader():RegisterInst(self.icon, self:GetLoader():GetPrefab(arg_8_1:getIcon(), var_8_1, true, function(arg_9_0)
			arg_9_0.name = var_8_1

			setParent(arg_9_0, self.icon, false)

			local var_9_0 = arg_8_1:getState() == AttireFrame.STATE_LOCK

			arg_8_2(arg_9_0)
		end))
	end

	function var_1_0:ReturnIconFrame(arg_10_1)
		self:GetLoader():RemoveInst(self.icon)
	end

	function var_1_0:UpdateSelected(arg_11_1)
		setActive(self.mark, arg_11_1)
	end

	function var_1_0.Dispose(arg_12_0)
		return
	end

	;(function(arg_2_0)
		arg_2_0._go = self
		arg_2_0._tf = tf(self)
		arg_2_0.mark = arg_2_0._tf:Find("info/mark")
		arg_2_0.print5 = arg_2_0._tf:Find("prints/line5")
		arg_2_0.print6 = arg_2_0._tf:Find("prints/line6")
		arg_2_0.emptyTF = arg_2_0._tf:Find("empty")
		arg_2_0.infoTF = arg_2_0._tf:Find("info")
		arg_2_0.tags = {
			arg_2_0._tf:Find("info/tags/e"),
			arg_2_0._tf:Find("info/tags/new")
		}
		arg_2_0.icon = arg_2_0._tf:Find("info/icon")
		arg_2_0.mask = arg_2_0._tf:Find("info/mask")
	end)(var_1_0)

	return var_1_0
end

function AttireFramePanel:getUIName()
	assert(false)
end

function AttireFramePanel:GetData()
	assert(false)
end

function AttireFramePanel:OnInit()
	self.listPanel = self._tf:Find("list_panel")
	self.scolrect = self.listPanel:Find("scrollrect"):GetComponent("LScrollRect")

	function self.scolrect.onInitItem(arg_16_0)
		self:OnInitItem(arg_16_0)
	end

	function self.scolrect.onUpdateItem(arg_17_0, arg_17_1)
		self:OnUpdateItem(arg_17_0, arg_17_1)
	end

	function self.scolrect.onReturnItem(arg_18_0, arg_18_1)
		self:OnReturnItem(arg_18_0, arg_18_1)
	end

	self.cards = {}
	self.descPanel = AttireDescPanel.New((self._tf:Find("desc_panel")))
	self.totalCount = self._tf:Find("total_count/Text"):GetComponent(typeof(Text))
end

function AttireFramePanel:OnInitItem(arg_19_1)
	assert(false)
end

function AttireFramePanel:OnUpdateItem(arg_20_1, arg_20_2)
	local var_20_0 = self.cards[arg_20_2]
	local var_20_2
	local var_20_1

	if not self.cards[arg_20_2] then
		self:OnInitItem(arg_20_2)

		var_20_0 = self.cards[arg_20_2]
		var_20_1 = self.scolrect.content:GetComponent(typeof(GridLayoutGroup))
		var_20_2 = arg_20_1 < var_20_1.constraintCount
	end

	var_20_0:Update(self.displayVOs[arg_20_1 + 1], self.playerVO, var_20_2, arg_20_1, var_20_1.constraintCount)
end

function AttireFramePanel:OnReturnItem(arg_21_1, arg_21_2)
	return
end

function AttireFramePanel:Update(arg_22_1, arg_22_2)
	self.playerVO = arg_22_2
	self.rawAttireVOs = arg_22_1

	local var_22_0, var_22_1 = self:GetDisplayVOs()

	self.displayVOs = var_22_0

	self:Filter()

	self.totalCount.text = var_22_1
end

function AttireFramePanel:GetDisplayVOs()
	local var_23_0 = {}
	local var_23_1 = 0

	for iter_23_0, iter_23_1 in pairs(self:GetData()) do
		table.insert(var_23_0, iter_23_1)

		if iter_23_1:getState() == AttireFrame.STATE_UNLOCK and iter_23_1.id > 0 then
			var_23_1 = var_23_1 + 1
		end
	end

	return var_23_0, var_23_1
end

function AttireFramePanel:Filter()
	if #self.displayVOs == 0 then
		return
	end

	local var_24_0 = self.playerVO:getAttireByType(self.displayVOs[1]:getType())

	table.sort(self.displayVOs, function(arg_25_0, arg_25_1)
		local var_25_0 = var_24_0 == arg_25_1.id and 1 or 0

		if (var_24_0 == arg_25_0.id and 1 or 0) == 1 then
			return true
		elseif var_25_0 == 1 then
			return false
		end

		local var_25_1 = arg_25_0:getState()
		local var_25_2 = arg_25_1:getState()

		if var_25_1 == var_25_2 then
			return arg_25_0.id < arg_25_1.id
		else
			return var_25_2 < var_25_1
		end
	end)

	local var_24_1 = self.scolrect.content:GetComponent(typeof(GridLayoutGroup)).constraintCount
	local var_24_2 = var_24_1 - #self.displayVOs % var_24_1

	if var_24_2 == var_24_1 then
		var_24_2 = 0
	end

	local var_24_3 = var_24_1 * self:GetColumn()

	if var_24_3 > #self.displayVOs then
		var_24_2 = var_24_3 - #self.displayVOs
	end

	for iter_24_0 = 1, var_24_2 do
		table.insert(self.displayVOs, {
			id = -1
		})
	end

	self.scolrect:SetTotalCount(#self.displayVOs, 0)
end

function AttireFramePanel:UpdateDesc(arg_26_1)
	if arg_26_1:isEmpty() then
		return
	end

	self.descPanel = self.descPanel or AttireDescPanel.New(self.descPanelTF)

	self.descPanel:Update(arg_26_1.attireFrame, self.playerVO)
	onButton(self, self.descPanel.applyBtn, function()
		self:emit(AttireMediator.ON_APPLY, arg_26_1.attireFrame:getType(), arg_26_1.attireFrame.id)
	end, SFX_PANEL)
end

function AttireFramePanel:OnDestroy()
	self.descPanel:Dispose()
end

return AttireFramePanel
