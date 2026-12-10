local AttireAchievementPanel = class("AttireAchievementPanel", import("...base.BaseSubView"))

local function var_0_1(arg_1_0)
	local var_1_0 = {}

	function var_1_0.GetLoader(arg_3_0)
		return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
	end

	function var_1_0:Update(arg_4_1, arg_4_2, arg_4_3)
		self.trophy = arg_4_1

		if self.trophy then
			local var_4_0 = self.trophy:isLoverLetter()

			setActive(self.icon, not var_4_0)
			setActive(self.now, var_4_0)

			if var_4_0 then
				self.GetLoader():GetLoveLetterMedal(self.now:Find("medal"), self.trophy, {
					hideMark = true
				})
				setText(self.nameTxt, arg_4_1:getName())
			else
				self.GetLoader():GetImageSprite("medal/" .. arg_4_1:getConfig("icon"), "", self.icon, true)
				setText(self.nameTxt, arg_4_1:getConfig("name"))
			end

			setActive(self.tags[1], arg_4_1:isNew())
			self:UpdateSelected(arg_4_2)
		end

		setActive(self.print5, not arg_4_3)
		setActive(self.print6, not arg_4_3)
		setActive(self.info, self.trophy)
		setActive(self.empty, not self.trophy)
	end

	function var_1_0:UpdateSelected(arg_5_1)
		setActive(self.selected, arg_5_1)
		setActive(self.tags[2], arg_5_1)
	end

	function var_1_0:Dispose()
		if self.now:Find("medal").childCount > 0 then
			self.GetLoader():RemoveInst(self.now:Find("medal"))
			self.GetLoader():RemoveInst(self.icon)
		end
	end

	;(function(arg_2_0)
		arg_2_0._go = arg_1_0
		arg_2_0._tf = arg_2_0._go.transform
		arg_2_0.info = arg_2_0._tf:Find("info")
		arg_2_0.empty = arg_2_0._tf:Find("empty")
		arg_2_0.icon = arg_2_0._tf:Find("info/icon")
		arg_2_0.now = arg_2_0._tf:Find("info/now")
		arg_2_0.selected = arg_2_0._tf:Find("info/selected")
		arg_2_0.nameTxt = arg_2_0._tf:Find("info/label/Text")
		arg_2_0.tags = {
			arg_2_0._tf:Find("info/tags/new"),
			arg_2_0._tf:Find("info/tags/e")
		}
		arg_2_0.print5 = arg_2_0._tf:Find("prints/line5")
		arg_2_0.print6 = arg_2_0._tf:Find("prints/line6")
	end)(var_1_0)

	return var_1_0
end

local function var_0_2(arg_7_0)
	local var_7_0 = {}

	function var_7_0.GetLoader(arg_9_0)
		return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
	end

	function var_7_0:Update(arg_10_1)
		self.uiList:make(function(arg_11_0, arg_11_1, arg_11_2)
			if arg_11_0 == UIItemList.EventUpdate then
				local var_11_0 = arg_10_1[arg_11_1 + 1] > 1000000000 and LoveLetterTrophy.New({
					id = arg_10_1[arg_11_1 + 1]
				}) or Trophy.New({
					id = arg_10_1[arg_11_1 + 1]
				})
				local var_11_1 = arg_11_2:Find("icon")
				local var_11_2 = arg_11_2:Find("now")
				local var_11_3 = var_11_0:isLoverLetter()

				setActive(var_11_1, not var_11_3)
				setActive(var_11_2, var_11_3)

				if var_11_3 then
					self.GetLoader():GetLoveLetterMedal(var_11_2:Find("medal"), var_11_0, {
						hideMark = true
					})
				else
					self.GetLoader():GetImageSprite("medal/s_" .. var_11_0:getConfig("icon"), "", var_11_1, true)
				end
			end
		end)
		self.uiList:align(#arg_10_1)
	end

	function var_7_0:Dispose()
		self.uiList:each(function(arg_13_0, arg_13_1)
			self.GetLoader():RemoveInst(arg_13_1:Find("now/medal"))
			self.GetLoader():RemoveInst(arg_13_1:Find("icon"))
		end)
	end

	;(function(arg_8_0)
		arg_8_0._tf = arg_7_0
		arg_8_0.uiList = UIItemList.New(arg_8_0._tf:Find("list"), arg_8_0._tf:Find("list/tpl"))
	end)(var_7_0)

	return var_7_0
end

function AttireAchievementPanel:getUIName()
	return "AttireAchievementUI"
end

function AttireAchievementPanel:OnInit()
	self.listPanel = self._tf:Find("list_panel")
	self.scolrect = self.listPanel:Find("scrollrect/content"):GetComponent("LScrollRect")
	self.totalCount = self._tf:Find("total_count/Text"):GetComponent(typeof(Text))
	self.selectedTxt = self.listPanel:Find("selected_bg/Text"):GetComponent(typeof(Text))
	self.toggle = self.listPanel:Find("toggle")

	function self.scolrect.onInitItem(arg_16_0)
		self:OnInitItem(arg_16_0)
	end

	function self.scolrect.onUpdateItem(arg_17_0, arg_17_1)
		self:OnUpdateItem(arg_17_0, arg_17_1)
	end

	self.confirmBtn = self._tf:Find("list_panel/confirm")

	onButton(self, self.confirmBtn, function()
		if #self.contextData.selectedMedalList == #self.playerVO.displayTrophyList and underscore.all(underscore.keys(self.contextData.selectedMedalList), function(arg_19_0)
			return self.contextData.selectedMedalList[arg_19_0] == self.playerVO.displayTrophyList[arg_19_0]
		end) then
			return
		end

		self.event:emit(AttireMediator.ON_CHANGE_MEDAL_DISPLAY, self.contextData.selectedMedalList)
	end, SFX_PANEL)

	self.descPanel = var_0_2(self._tf:Find("desc_panel"))
	self.selectMaxLevel = true

	onToggle(self, self.toggle, function(arg_20_0)
		self.selectMaxLevel = arg_20_0

		self:Filter()
	end)

	self.cards = {}
	self.emptyPage = BaseEmptyListPage.New(self.listPanel, self.event)
end

function AttireAchievementPanel:UpdateselectedTxt()
	self.selectedTxt.text = #(self.contextData.selectedMedalList or {}) .. "/5"
end

function AttireAchievementPanel:OnInitItem(arg_22_1)
	local var_22_0 = var_0_1(arg_22_1)

	self.cards[arg_22_1] = var_22_0

	onButton(self, var_22_0._go, function()
		if not var_22_0.trophy then
			return
		end

		local var_23_0 = self.contextData.selectedMedalList or {}
		local var_23_1 = var_22_0.trophy.id

		if table.contains(var_23_0, var_22_0.trophy.id) then
			table.removebyvalue(var_23_0, var_23_1)
			var_22_0:UpdateSelected(false)
		elseif #var_23_0 >= 5 then
			return
		else
			table.insert(var_23_0, var_23_1)
			var_22_0:UpdateSelected(true)
		end

		self.contextData.selectedMedalList = var_23_0

		self.descPanel:Update(self.contextData.selectedMedalList)
		self:UpdateselectedTxt()
	end, SFX_PANEL)
end

function AttireAchievementPanel:OnUpdateItem(arg_24_1, arg_24_2)
	local var_24_0 = self.cards[arg_24_2]

	if not self.cards[arg_24_2] then
		self:OnInitItem(arg_24_2)

		var_24_0 = self.cards[arg_24_2]
	end

	local var_24_1 = self.displayVOs[arg_24_1 + 1]
	local var_24_2 = arg_24_1 < self.scolrect.content:GetComponent(typeof(GridLayoutGroup)).constraintCount

	if self.displayVOs[arg_24_1 + 1] then
		var_24_0:Update(var_24_1, table.contains(self.contextData.selectedMedalList, var_24_1.id), var_24_2)
	else
		var_24_0:Update(var_24_1, false, var_24_2)
	end
end

function AttireAchievementPanel:Update(arg_25_1, arg_25_2)
	self.playerVO = arg_25_2
	self.trophys = arg_25_1.trophys

	for iter_25_0, iter_25_1 in ipairs(arg_25_1.loveTrophys) do
		self.trophys[iter_25_1.id] = iter_25_1
	end

	self.contextData.selectedMedalList = Clone(self.playerVO.displayTrophyList) or {}

	self.descPanel:Update(self.contextData.selectedMedalList)
	self:UpdateselectedTxt()
	self:Filter()

	self.totalCount.text = self:getTotalCnt()

	local var_25_0 = self:getTotalCnt()

	if var_25_0 <= 0 then
		self.emptyPage:ExecuteAction("ShowOrHide", true)
		self.emptyPage:ExecuteAction("SetEmptyText", i18n("decoration_medal_placeholder"))
		self.emptyPage:ExecuteAction("SetPosY", {
			x = 0,
			y = 22
		})
		setActive(self.listPanel:Find("scrollrect"), false)
	elseif var_25_0 > 0 and self.emptyPage:GetLoaded() then
		self.emptyPage:ExecuteAction("ShowOrHide", false)
		setActive(self.listPanel:Find("scrollrect"), true)
	end
end

function AttireAchievementPanel:getTotalCnt()
	local var_26_0 = 0

	for iter_26_0, iter_26_1 in pairs(self.trophys) do
		if iter_26_1:isClaimed() and not iter_26_1:isHide() then
			var_26_0 = var_26_0 + 1
		end
	end

	return var_26_0
end

function AttireAchievementPanel:Filter()
	self.displayVOs = {}

	local function var_27_0(arg_28_0)
		local var_28_0 = self.trophys[arg_28_0:getConfig("next")]

		return var_28_0 and var_28_0:isClaimed() and not var_28_0:isHide()
	end

	for iter_27_0, iter_27_1 in pairs(self.trophys) do
		if iter_27_1:isClaimed() and not iter_27_1:isHide() and (not self.selectMaxLevel or not var_27_0(iter_27_1)) then
			table.insert(self.displayVOs, iter_27_1)
		end
	end

	table.sort(self.displayVOs, CompareFuncs({
		function(arg_29_0)
			return arg_29_0.id
		end
	}))

	local var_27_1 = self.scolrect.content:GetComponent(typeof(GridLayoutGroup)).constraintCount
	local var_27_2 = var_27_1 - #self.displayVOs % var_27_1

	if var_27_2 == var_27_1 then
		var_27_2 = 0
	end

	local var_27_3 = var_27_1 * self:GetColumn()

	if var_27_3 > #self.displayVOs then
		var_27_2 = var_27_3 - #self.displayVOs
	end

	for iter_27_2 = 1, var_27_2 do
		table.insert(self.displayVOs, false)
	end

	self.scolrect:SetTotalCount(#self.displayVOs, -1)
end

function AttireAchievementPanel:GetColumn()
	return 2
end

function AttireAchievementPanel:OnDestroy()
	self.descPanel:Dispose()

	if self.emptyPage then
		self.emptyPage:Destroy()

		self.emptyPage = nil
	end

	if self.cards then
		for iter_31_0, iter_31_1 in pairs(self.cards) do
			iter_31_1:Dispose()
		end

		self.cards = nil
	end
end

return AttireAchievementPanel
