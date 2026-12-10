local AtelierCompositeScene = class("AtelierCompositeScene", import("view.base.BaseUI"))

function AtelierCompositeScene:getUIName()
	return "AtelierCompositeUI"
end

local AtelierFormula = import("model.vo.AtelierFormula")
local AtelierFormulaCircle = import("model.vo.AtelierFormulaCircle")

AtelierCompositeScene.FilterAll = bit.bor(1, 2, 4)

function AtelierCompositeScene:init()
	self.layerEmpty = self._tf:Find("Empty")
	self.layerFormula = self._tf:Find("FormulaList")
	self.painting = self._tf:Find("Painting")
	self.chat = self.painting:Find("Chat")
	self.layerFormulaDetail = self._tf:Find("FormulaDetail")
	self.layerFormulaOverlay = self.layerFormulaDetail:Find("Overlay")
	self.layerMaterialSelect = self.layerFormulaOverlay:Find("AvaliableMaterials")
	self.layerCompositeConfirm = self._tf:Find("CompositeConfirmWindow")
	self.layerCompositeResult = self._tf:Find("CompositeResultWindow")
	self.layerStoreHouse = self._tf:Find("StoreHouseWindow")
	self.layerMaterialsPreview = self._tf:Find("FormulaMaterialsPreview")
	self.top = self._tf:Find("Top")
	self.formulaRect = self.layerFormula:Find("Frame/ScrollView"):GetComponent("LScrollRect")

	setActive(self.layerFormula:Find("Frame/Item"), false)

	function self.formulaRect.onUpdateItem(arg_3_0, arg_3_1)
		self:UpdateFormulaItem(arg_3_0 + 1, arg_3_1)
	end

	self.formulaFilterButtons = _.map({
		1,
		2,
		3
	}, function(arg_4_0)
		return self.layerFormula:Find("Frame/Tabs"):GetChild(arg_4_0 - 1)
	end)
	self.candicatesRect = self.layerMaterialSelect:Find("Frame/List"):GetComponent("LScrollRect")

	local var_2_0 = self.layerMaterialSelect:Find("Frame/Item")

	setActive(var_2_0, false)

	function self.candicatesRect.onUpdateItem(arg_5_0, arg_5_1)
		self:UpdateCandicateItem(arg_5_0 + 1, arg_5_1)
	end

	self.storehouseRect = self.layerStoreHouse:Find("Window/ScrollView"):GetComponent("LScrollRect")

	setActive(self.layerStoreHouse:Find("Window/ScrollView/Item"), false)
	setActive(self.layerFormula, false)
	setActive(self.layerFormulaDetail, false)
	setActive(self.layerMaterialSelect, false)
	setActive(self.layerEmpty, false)
	setActive(self.layerStoreHouse, false)
	setActive(self.chat, false)
	pg.ViewUtils.SetSortingOrder(self._tf:Find("Mask/BG"):GetChild(0), -1)
	setText(self._tf:Find("Empty/Bar/Text"), i18n("ryza_tip_composite_unlock"))
	setText(self.layerFormula:Find("Frame/Filter/Text"), i18n("ryza_toggle_only_composite"))
	setText(self.layerFormula:Find("Frame/Empty"), i18n("ryza_tip_no_recipe"))
	setText(self.layerFormula:Find("Frame/Item/Lock/Text"), i18n("ryza_tip_unlock_all_tools"))
	setText(self.layerFormula:Find("Bar/Text"), i18n("ryza_tip_select_recipe"))
	setText(self.layerStoreHouse:Find("Window/Empty"), i18n("ryza_tip_no_item"))
	setText(self.layerCompositeResult:Find("Window/CountBG/Tip"), i18n("ryza_composite_count"))
	setText(self.layerMaterialsPreview:Find("Frame/Text"), i18n("ryza_tip_item_access"))
	setText(var_2_0:Find("IconBG/Lack/Text"), i18n("ryza_ui_show_acess"))
end

function AtelierCompositeScene:SetEnabled(arg_6_1)
	self.unlockSystem = arg_6_1
end

function AtelierCompositeScene:SetActivity(arg_7_1)
	self.activity = arg_7_1
end

local var_0_3 = "ui/AtelierCompositeUI_atlas"
local var_0_4 = "ui/AtelierCommonUI_atlas"

function AtelierCompositeScene:preload(arg_8_1)
	table.ParallelIpairsAsync({
		var_0_3,
		var_0_4
	}, function(arg_9_0, arg_9_1, arg_9_2)
		self._loader:StoreBundle(arg_9_1, arg_9_2)
	end, arg_8_1)
end

function AtelierCompositeScene:getResource()
	local var_10_0 = AtelierCompositeScene.super.getResource(self)

	for iter_10_0, iter_10_1 in ipairs({
		var_0_3,
		var_0_4,
		"ui/laisha_ui_huo_o",
		"ui/laisha_ui_huo_6",
		"ui/laisha_ui_bing_o",
		"ui/laisha_ui_bing_6",
		"ui/laisha_ui_lei_o",
		"ui/laisha_ui_lei_6",
		"ui/laisha_ui_feng_o",
		"ui/laisha_ui_feng_6",
		"ui/laisha_ui_sairen_o",
		"ui/laisha_ui_sairen_6",
		"ui/laisha_ui_wupinshanguang",
		"ui/laisha_ui_jiesuo",
		"ui/laisha_ui_lianjie01",
		"ui/laisha_ui_lianjie02",
		"ui/laisha_ui_lianjie_qiehuan",
		"ui/laisha_ui_wupinzhiru",
		"ui/laisha_ui_baoshi"
	}) do
		if noEmptyStr(iter_10_1) and not table.contains(var_10_0, iter_10_1) then
			table.insert(var_10_0, iter_10_1)
		end
	end

	return var_10_0
end

function AtelierCompositeScene:didEnter()
	self.contextData.filterType = AtelierCompositeScene.FilterAll

	table.Foreach(self.formulaFilterButtons, function(arg_12_0, arg_12_1)
		onButton(self, arg_12_1, function()
			if self.contextData.filterType == AtelierCompositeScene.FilterAll then
				self.contextData.filterType = bit.lshift(1, arg_12_0 - 1)
			else
				self.contextData.filterType = bit.bxor(self.contextData.filterType, bit.lshift(1, arg_12_0 - 1))

				if self.contextData.filterType == 0 then
					self.contextData.filterType = AtelierCompositeScene.FilterAll
				end
			end

			self:UpdateFilterButtons()
			self:FilterFormulas()
			self:UpdateFormulaList()
		end, SFX_PANEL)
	end)
	onToggle(self, self.layerFormula:Find("Frame/Filter/Toggle"), function(arg_14_0)
		self.showOnlyComposite = arg_14_0

		self:FilterFormulas()
		self:UpdateFormulaList()
	end)
	onButton(self, self.layerFormulaOverlay:Find("Description/List"), function()
		self:HideFormulaDetail()

		self.contextData.formulaId = nil

		self:ShowFormulaList()
	end)
	onButton(self, self._tf:Find("Top/Back"), function()
		self:onBackPressed()
	end, SFX_CANCEL)
	onButton(self, self._tf:Find("Top/Home"), function()
		self:quickExitFunc()
	end, SFX_CANCEL)
	onButton(self, self._tf:Find("Top/Help"), function()
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_HELP,
			helps = i18n("ryza_composite_help_tip")
		})
	end, SFX_PANEL)
	onButton(self, self.layerMaterialSelect:Find("BG"), function()
		self:CloseCandicatePanel()
	end, SFX_CANCEL)
	onButton(self, self.layerCompositeConfirm:Find("BG"), function()
		self:HideCompositeConfirmWindow()
	end, SFX_CANCEL)
	onButton(self, self.layerCompositeConfirm:Find("Window/Cancel"), function()
		self:HideCompositeConfirmWindow()
	end, SFX_CANCEL)
	onButton(self, self.layerCompositeResult:Find("BG"), function()
		self:HideCompositeResult()
	end, SFX_CANCEL)
	onButton(self, self._tf:Find("Top/StoreHouse"), function()
		self.contextData.showStoreHouse = true

		self:ShowStoreHouseWindow()
	end, SFX_PANEL)
	onButton(self, self.layerStoreHouse:Find("Window/Close"), function()
		self:CloseStoreHouseWindow()
	end, SFX_CANCEL)
	onButton(self, self.layerStoreHouse:Find("BG"), function()
		self:CloseStoreHouseWindow()
	end, SFX_CANCEL)
	onButton(self, self.layerMaterialsPreview:Find("BG"), function()
		self:HideMaterialsPreview()
	end, SFX_CANCEL)
	pg.UIMgr.GetInstance():OverlayPanel(self.top)

	if not self.unlockSystem then
		setActive(self.layerEmpty, true)
		setActive(self.painting, false)
	else
		if self.contextData.formulaId then
			self:ShowFormulaDetail(self.activity:GetFormulas()[self.contextData.formulaId])
		else
			self:DispalyChat({
				"ryza_atellier1"
			})
			self:ShowFormulaList()
		end

		if self.contextData.showStoreHouse then
			self:ShowStoreHouseWindow()
		end
	end

	if self.unlockSystem then
		if PlayerPrefs.GetInt("first_enter_ryza_atelier_" .. getProxy(PlayerProxy):getRawData().id, 0) == 0 then
			triggerButton(self._tf:Find("Top/Help"))
			PlayerPrefs.SetInt("first_enter_ryza_atelier_" .. getProxy(PlayerProxy):getRawData().id, 1)
		end
	end
end

function AtelierCompositeScene:onBackPressed()
	if self.animating then
		return true
	end

	if self:CloseStoreHouseWindow() then
		return true
	end

	if self:HideMaterialsPreview() then
		return true
	end

	if self:HideCompositeResult() then
		return true
	end

	if self:HideCompositeConfirmWindow() then
		return true
	end

	if self:HideCandicatePanel() then
		return true
	end

	if self:HideFormulaDetail() then
		self.contextData.formulaId = nil

		self:ShowFormulaList()

		return true
	end

	self:emit(AtelierCompositeScene.ON_BACK_PRESSED)
end

function AtelierCompositeScene:UpdateFilterButtons()
	table.Foreach(self.formulaFilterButtons, function(arg_29_0, arg_29_1)
		setActive(arg_29_1:Find("Selected"), self.contextData.filterType ~= AtelierCompositeScene.FilterAll and bit.band(self.contextData.filterType, bit.lshift(1, arg_29_0 - 1)) > 0)
	end)
end

function AtelierCompositeScene:AddIdleTimer()
	self:RemoveIdleTimer()

	self.idleTimer = Timer.New(function()
		self:DispalyChat({
			"ryza_atellier1"
		})
		self:AddIdleTimer()
	end, 8 + math.random() * 4)

	self.idleTimer:Start()
end

function AtelierCompositeScene:RemoveIdleTimer()
	if not self.idleTimer then
		return
	end

	self.idleTimer:Stop()

	self.idleTimer = nil
end

function AtelierCompositeScene:ShowFormulaList()
	self:AddIdleTimer()
	setActive(self.layerFormula, true)
	setParent(self.layerFormula, self.top)
	self.layerFormula:SetSiblingIndex(0)
	self:UpdateFilterButtons()
	self:FilterFormulas()
	self:UpdateFormulaList()
end

function AtelierCompositeScene:HideFormulaList()
	if not self.layerFormula then
		return
	end

	self:RemoveIdleTimer()
	setParent(self.layerFormula, self._tf)
	setActive(self.layerFormula, false)

	return true
end

function AtelierCompositeScene:FilterFormulas()
	self.filterFormulas = {}

	local var_35_0 = self.contextData.filterType

	local function var_35_1(arg_36_0)
		if var_35_0 == AtelierCompositeScene.FilterAll then
			return true
		end

		return switch(arg_36_0:GetType(), {
			[AtelierFormula.TYPE.EQUIP] = function()
				return bit.band(var_35_0, 1) > 0
			end,
			[AtelierFormula.TYPE.ITEM] = function()
				return bit.band(var_35_0, 2) > 0
			end,
			[AtelierFormula.TYPE.TOOL] = function()
				return bit.band(var_35_0, 4) > 0
			end,
			[AtelierFormula.TYPE.OTHER] = function()
				return bit.band(var_35_0, 4) > 0
			end
		})
	end

	for iter_35_0, iter_35_1 in ipairs(_.values(self.activity:GetFormulas())) do
		if var_35_1(iter_35_1) and (not self.showOnlyComposite or iter_35_1:IsAvaliable() and AtelierFormula.IsFormualCanComposite(iter_35_1, self.activity)) then
			table.insert(self.filterFormulas, iter_35_1)
		end
	end

	table.sort(self.filterFormulas, function(arg_41_0, arg_41_1)
		for iter_41_0, iter_41_1 in ipairs({
			function(arg_42_0)
				return arg_42_0:IsAvaliable() and 0 or 1
			end,
			function(arg_43_0)
				if arg_43_0:GetType() ~= AtelierFormula.TYPE.TOOL and not self.activity:IsCompleteAllTools() then
					return 1
				else
					return 0
				end
			end,
			function(arg_44_0)
				return arg_44_0:GetConfigID()
			end
		}) do
			local var_41_0 = iter_41_1(arg_41_0)
			local var_41_1 = iter_41_1(arg_41_1)

			if var_41_0 ~= var_41_1 then
				return var_41_0 < var_41_1
			end
		end

		return false
	end)
end

function AtelierCompositeScene:UpdateFormulaList()
	local var_45_0 = #self.filterFormulas == 0

	setActive(self.layerFormula:Find("Frame/Empty"), #self.filterFormulas == 0)
	setActive(self.layerFormula:Find("Frame/ScrollView"), not var_45_0)
	self.formulaRect:SetTotalCount(#self.filterFormulas)
end

local var_0_5 = {
	[AtelierFormula.TYPE.EQUIP] = "ryza_word_equip",
	[AtelierFormula.TYPE.ITEM] = "word_item",
	[AtelierFormula.TYPE.TOOL] = "word_tool",
	[AtelierFormula.TYPE.OTHER] = "word_other"
}

function AtelierCompositeScene:UpdateFormulaItem(arg_46_1, arg_46_2)
	local var_46_0 = tf(arg_46_2)
	local var_46_1 = self.filterFormulas[arg_46_1]
	local var_46_2 = self.filterFormulas[arg_46_1]:GetProduction()

	self:UpdateRyzaDrop(var_46_0:Find("BG/Icon"), {
		type = var_46_2[1],
		id = var_46_2[2]
	}, true)

	local var_46_3 = var_0_5[var_46_1:GetType()]
	local var_46_4 = var_46_1:GetType() ~= AtelierFormula.TYPE.TOOL and not self.activity:IsCompleteAllTools()

	setActive(var_46_0:Find("Lock"), var_46_4)
	setActive(var_46_0:Find("BG"), not var_46_4)
	setText(var_46_0:Find("BG/Type"), i18n(var_46_3))
	setScrollText(var_46_0:Find("BG/Name/Text"), var_46_1:GetName())

	local var_46_5 = var_46_1:GetMaxLimit() > 0 and var_46_1:GetMaxLimit() - var_46_1:GetUsedCount() .. "/" .. var_46_1:GetMaxLimit() or "∞"
	local var_46_6 = var_46_1:IsAvaliable()

	setActive(var_46_0:Find("BG/Count"), var_46_6)
	setActive(var_46_0:Find("Completed"), not var_46_6)

	if var_46_6 then
		setTextColor(var_46_0:Find("BG/Count"), (SummerFeastScene.TransformColor(AtelierFormula.IsFormualCanComposite(var_46_1, self.activity) and "4fb3a3" or "d55a54")))
	end

	setText(var_46_0:Find("BG/Count"), var_46_5)
	onButton(self, var_46_0, function()
		if not var_46_6 then
			pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_composite_invalid"))

			return
		end

		if var_46_4 then
			pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_unlock_all_tools"))

			return
		end

		self:HideFormulaList()
		self:ShowFormulaDetail(var_46_1)
		self:DispalyChat({
			"ryza_atellier2",
			"ryza_atellier3",
			"ryza_atellier4"
		})
		pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_1")
	end, SFX_PANEL)
end

function AtelierCompositeScene:UpdateRyzaDrop(arg_48_1, arg_48_2, arg_48_3)
	updateDrop(arg_48_1, arg_48_2)
	SetCompomentEnabled(arg_48_1:Find("icon_bg"), typeof(Image), false)
	setActive(arg_48_1:Find("bg"), false)
	setActive(arg_48_1:Find("icon_bg/frame"), false)
	setActive(arg_48_1:Find("icon_bg/stars"), false)

	local var_48_0 = arg_48_2:getConfig("rarity")

	if arg_48_2.type == DROP_TYPE_EQUIP or arg_48_2.type == DROP_TYPE_EQUIPMENT_SKIN then
		var_48_0 = var_48_0 - 1
	end

	local var_48_1 = "icon_frame_" .. var_48_0

	if arg_48_3 then
		var_48_1 = var_48_1 .. "_small"
	end

	self._loader:GetImageSprite(var_0_4, var_48_1, arg_48_1)

	if arg_48_2.type == DROP_TYPE_EQUIP or arg_48_2.type == DROP_TYPE_SPWEAPON then
		onButton(self, arg_48_1, function()
			self:emit(AtelierCompositeScene.ON_DROP, arg_48_2)
		end, SFX_PANEL)
	else
		removeOnButton(arg_48_1)
	end
end

local var_0_6 = {
	[AtelierFormulaCircle.TYPE.BASE] = "circle",
	[AtelierFormulaCircle.TYPE.NORMAL] = "hexagon",
	[AtelierFormulaCircle.TYPE.SAIREN] = "doubleHexagon",
	[AtelierFormulaCircle.TYPE.ANY] = "anyHexagon"
}

function AtelierCompositeScene:ShowFormulaDetail(arg_50_1)
	setActive(self.layerFormulaDetail, true)
	setParent(self.layerFormulaOverlay, self.top)
	self.layerFormulaOverlay:SetSiblingIndex(0)
	setParent(self.painting, self.layerFormulaOverlay)
	self.painting:SetSiblingIndex(0)

	if not self.nodePools then
		self.nodePools = {
			circle = PoolUtil.New(self.layerFormulaDetail:Find("CircleNode").gameObject, 100),
			hexagon = PoolUtil.New(self.layerFormulaDetail:Find("HexagonNode").gameObject, 100),
			anyHexagon = PoolUtil.New(self.layerFormulaDetail:Find("AnyHexagonNode").gameObject, 100),
			doubleHexagon = PoolUtil.New(self.layerFormulaDetail:Find("DoubleHexagonNode").gameObject, 100)
		}

		table.Foreach(self.nodePools, function(arg_51_0, arg_51_1)
			setActive(arg_51_1.prefab, false)
		end)
	end

	self.pluralRoot = self.pluralRoot or pg.PoolMgr.GetInstance().root
	self.nodeList = self.nodeList or {}

	_.each(self.nodeList, function(arg_52_0)
		SetCompomentEnabled(tf(arg_52_0.GO):Find("Item"), typeof(Image), false)

		if not self.nodePools[var_0_6[arg_52_0.Data:GetType()]]:Enqueue(go(arg_52_0.GO)) then
			setParent(go(arg_52_0.GO), self.pluralRoot)
			setActive(go(arg_52_0.GO), false)
		end
	end)
	table.clean(self.nodeList)
	self:InitFormula(arg_50_1)
end

function AtelierCompositeScene:HideFormulaDetail()
	if not isActive(self.layerFormulaDetail) then
		return
	end

	self:HideCandicatePanel()
	setParent(self.painting, self._tf)
	self.painting:SetSiblingIndex(1)
	setParent(self.layerFormulaOverlay, self.layerFormulaDetail)
	setActive(self.layerFormulaDetail, false)

	return true
end

local var_0_7 = {
	{
		0,
		1
	},
	{
		-1,
		1
	},
	{
		-1,
		0
	},
	{
		0,
		-1
	},
	{
		1,
		-1
	},
	{
		1,
		0
	}
}
local var_0_8 = {
	[AtelierFormula.TYPE.EQUIP] = "text_equip",
	[AtelierFormula.TYPE.ITEM] = "text_item",
	[AtelierFormula.TYPE.TOOL] = "text_other",
	[AtelierFormula.TYPE.OTHER] = "text_other"
}

function AtelierCompositeScene:InitFormula(arg_54_1)
	self.contextData.formulaId = arg_54_1:GetConfigID()

	local var_54_0 = self.layerFormulaOverlay:Find("Description")

	self._loader:GetImageSprite(var_0_3, var_0_8[arg_54_1:GetType()], var_54_0:Find("Type"))
	self:UpdateRyzaDrop(var_54_0:Find("Icon"), {
		type = arg_54_1:GetProduction()[1],
		id = arg_54_1:GetProduction()[2]
	})
	setText(var_54_0:Find("Name"), arg_54_1:GetName())
	setText(var_54_0:Find("Description/Text"), arg_54_1:GetDesc())

	local var_54_1 = tostring(arg_54_1:GetMaxLimit() - arg_54_1:GetUsedCount())

	setText(var_54_0:Find("RestCount/Text"), i18n("ryza_rest_produce_count", (arg_54_1:GetMaxLimit() < 0 or nil) and "∞"))
	setActive(self.layerMaterialSelect, false)

	local var_54_2 = self.layerFormulaDetail:Find("ScrollView/Content")

	setAnchoredPosition(var_54_2, Vector2.zero)
	_.each(arg_54_1:GetCircleList(), function(arg_55_0)
		local var_55_0 = AtelierFormulaCircle.New({
			configId = arg_55_0
		})
		local var_55_1 = self.nodePools[var_0_6[var_55_0:GetType()]]:Dequeue()

		var_55_1.name = arg_55_0

		setActive(var_55_1, true)
		setParent(tf(var_55_1), var_54_2)
		table.insert(self.nodeList, {
			Change = true,
			Data = var_55_0,
			GO = var_55_1
		})
	end)

	local var_54_3 = 280 * Vector2.New(math.cos(math.deg2Rad * 30), math.sin(math.deg2Rad * 30))
	local var_54_4 = 280 * Vector2(0, 1)
	local var_54_5 = Vector2.zero

	local function var_54_6(arg_56_0, arg_56_1)
		setAnchoredPosition(arg_56_0.GO, arg_56_1)

		arg_56_0.links = {}

		_.each(arg_56_0.Data:GetNeighbors(), function(arg_57_0)
			local var_57_0 = arg_57_0[2]
			local var_57_1 = var_0_7[arg_57_0[1]][1] * var_54_3 + var_0_7[arg_57_0[1]][2] * var_54_4
			local var_57_2 = _.detect(self.nodeList, function(arg_58_0)
				return arg_58_0.Data:GetConfigID() == var_57_0
			end)

			var_57_2.prevLink = {
				(arg_57_0[1] + 2) % 5 + 1,
				arg_56_0
			}
			arg_56_0.links[arg_57_0[1]] = var_57_2

			var_54_6(var_57_2, arg_56_1 + var_57_1)

			var_54_5 = Vector2.Max(var_54_5, -(arg_56_1 + var_57_1))
			var_54_5 = Vector2.Max(var_54_5, arg_56_1 + var_57_1)
		end)
	end

	var_54_6(self.nodeList[1], Vector2.zero)
	setSizeDelta(var_54_2, (Vector2.zero + Vector2.New(280, 280)) * 2)
	onButton(self, self.layerFormulaDetail:Find("Composite"), function()
		if not _.all(self.nodeList, function(arg_60_0)
			return arg_60_0.Instance
		end) then
			self:ShowMaterialsPreview()

			return
		end

		if not self.activity:GetFormulas()[self.contextData.formulaId]:IsAvaliable() then
			pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_composite_invalid"))

			return
		end

		self:ShowCompositeConfirmWindow()
	end, SFX_PANEL)
	onButton(self, self.layerFormulaDetail:Find("AutoFill"), function()
		local var_61_0 = {}
		local var_61_1 = self.activity:GetItems()

		local function var_61_2(arg_62_0)
			local var_62_0 = var_61_0[arg_62_0:GetConfigID()] or Clone(var_61_1[arg_62_0:GetConfigID()])

			assert(var_62_0, "Using Unexist material")

			var_62_0.count = var_62_0.count - 1
			var_61_0[arg_62_0:GetConfigID()] = var_62_0
		end

		local var_61_3 = {}

		_.each(self.nodeList, function(arg_63_0)
			if arg_63_0.Instance then
				var_61_2(arg_63_0.Instance)
			else
				table.insert(var_61_3, arg_63_0)
			end
		end)

		if #var_61_3 <= 0 then
			return
		end

		local var_61_4 = true

		local function var_61_5()
			if not var_61_4 then
				return
			end

			self:DispalyChat({
				"ryza_atellier5",
				"ryza_atellier6",
				"ryza_atellier7"
			})

			var_61_4 = false
		end

		local var_61_6 = false
		local var_61_7

		local function var_61_8()
			if var_61_7 and coroutine.status(var_61_7) == "suspended" then
				local var_65_0, var_65_1 = coroutine.resume(var_61_7)

				assert(var_65_0, debug.traceback(var_61_7, var_65_1))
			end
		end

		var_61_7 = coroutine.create(function()
			_.each(var_61_3, function(arg_67_0)
				if arg_67_0.Data:GetType() == AtelierFormulaCircle.TYPE.BASE or arg_67_0.Data:GetType() == AtelierFormulaCircle.TYPE.SAIREN then
					local var_67_0 = arg_67_0.Data:GetLimitItemID()
					local var_67_1 = var_61_0[var_67_0] or var_61_1[var_67_0]

					if var_67_1 and var_67_1.count > 0 then
						var_61_2(var_67_1)
						var_61_5()
						self:FillNodeAndPlayAnim(arg_67_0, AtelierMaterial.New({
							count = 1,
							configId = var_67_0
						}), var_61_8, true)
						coroutine.yield()
					else
						var_61_6 = true
					end
				end
			end)

			if not var_61_6 then
				local var_66_0 = false
				local var_66_1 = false

				self:DisPlayUnlockEffect(function()
					var_66_0 = true

					if var_66_1 then
						var_61_8()
					end
				end)

				if not false then
					var_66_1 = true

					coroutine.yield()
				end

				local var_66_2 = true

				local function var_66_3()
					if not var_66_2 then
						return
					end

					pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_5")

					var_66_2 = false
				end

				local var_66_4 = AtelierMaterial.bindConfigTable()

				local function var_66_5(arg_70_0)
					for iter_70_0, iter_70_1 in ipairs(var_66_4.all) do
						local var_70_0 = var_61_0[iter_70_1] or var_61_1[iter_70_1]

						if var_70_0 and var_70_0.count > 0 and var_70_0:IsNormal() and arg_70_0.Data:CanUseMaterial(var_70_0, arg_54_1) then
							var_61_2(var_70_0)
							var_61_5()
							var_66_3()
							self:FillNodeAndPlayAnim(arg_70_0, AtelierMaterial.New({
								count = 1,
								configId = var_70_0:GetConfigID()
							}), true)

							return
						end
					end

					var_61_6 = true
				end

				_.each(var_61_3, function(arg_71_0)
					if arg_71_0.Data:GetType() == AtelierFormulaCircle.TYPE.NORMAL then
						var_66_5(arg_71_0)
					end
				end)
				_.each(var_61_3, function(arg_72_0)
					if arg_72_0.Data:GetType() == AtelierFormulaCircle.TYPE.ANY then
						var_66_5(arg_72_0)
					end
				end)
			end

			if var_61_6 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_material_not_enough"))
			end

			self:UpdateFormulaDetail()
		end)

		var_61_8()
	end, SFX_PANEL)
	self:UpdateFormulaDetail()
end

function AtelierCompositeScene:CleanNodeInstance()
	local var_73_0 = self.activity:GetFormulas()[self.contextData.formulaId]

	if not var_73_0:IsAvaliable() then
		self:HideFormulaDetail()

		self.contextData.formulaId = nil

		self:ShowFormulaList()

		return
	end

	_.each(self.nodeList, function(arg_74_0)
		arg_74_0.Instance = nil
		arg_74_0.Change = true
	end)
	self:ShowFormulaDetail(var_73_0)
end

function AtelierCompositeScene:UpdateFormulaDetail()
	local var_75_0 = 0
	local var_75_1 = 0

	self.unlockAllBase = true

	_.each(self.nodeList, function(arg_76_0)
		var_75_0 = var_75_0 + 1
		var_75_1 = var_75_1 + (arg_76_0.Instance and 1 or 0)
		self.unlockAllBase = self.unlockAllBase and (arg_76_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.BASE and arg_76_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.SAIREN or arg_76_0.Instance)
	end)
	_.each(self.nodeList, function(arg_77_0)
		local var_77_0 = not self.unlockAllBase and arg_77_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.BASE and arg_77_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.SAIREN
		local var_77_1 = arg_77_0.ChangeLock

		if not arg_77_0.ChangeLock then
			var_77_1 = tobool(arg_77_0.Lock)
			var_77_1 = var_77_1 and not var_77_0
		end

		arg_77_0.ChangeLock = var_77_1
		arg_77_0.Lock = var_77_0
	end)

	local var_75_2 = self.unlockAllBase ~= tobool(self.unlockAllBase)

	_.each(self.nodeList, function(arg_78_0)
		if var_75_2 then
			arg_78_0.Change = true
		end

		self:UpdateNodeView(arg_78_0)
	end)
	setText(self.layerFormulaDetail:Find("Bar/Text"), i18n("ryza_tip_put_materials", var_75_1, 0))
	setGray(self.layerFormulaDetail:Find("AutoFill"), not self.activity:GetFormulas()[self.contextData.formulaId]:IsAvaliable())
	setActive(self.layerFormulaDetail:Find("Composite/Disabled"), var_75_1 < 0)
end

local var_0_9 = {
	[AtelierFormulaCircle.ELEMENT_TYPE.PYRO] = "laisha_ui_huo",
	[AtelierFormulaCircle.ELEMENT_TYPE.CRYO] = "laisha_ui_bing",
	[AtelierFormulaCircle.ELEMENT_TYPE.ELECTRO] = "laisha_ui_lei",
	[AtelierFormulaCircle.ELEMENT_TYPE.ANEMO] = "laisha_ui_feng",
	[AtelierFormulaCircle.ELEMENT_TYPE.SAIREN] = "laisha_ui_sairen"
}
local var_0_10 = "laisha_ui_wupinshanguang"
local var_0_11 = "laisha_ui_jiesuo"
local var_0_12 = {
	"laisha_ui_lianjie01",
	"laisha_ui_lianjie02",
	"laisha_ui_lianjie_qiehuan"
}

function AtelierCompositeScene:UpdateNodeView(arg_79_1)
	local var_79_0 = tf(arg_79_1.GO)

	for iter_79_0 = 1, 6 do
		setActive(var_79_0:Find("Links"):GetChild(iter_79_0 - 1), false)
	end

	local var_79_1 = arg_79_1.Data

	_.each(arg_79_1.Data:GetNeighbors(), function(arg_80_0)
		setActive(var_79_0:Find("Links"):GetChild(arg_80_0[1] - 1), true)
	end)

	local var_79_2 = var_79_1:GetElementName()
	local var_79_3 = arg_79_1.Lock

	setActive(var_79_0:Find("Lock"), arg_79_1.Lock)

	if var_79_3 then
		if var_79_1:GetType() ~= AtelierFormulaCircle.TYPE.ANY then
			self._loader:GetImageSprite(var_0_4, "element_" .. var_79_2, var_79_0:Find("Lock/Require/Icon"))
		end

		setText(var_79_0:Find("Lock/Require/Text"), "X" .. var_79_1:GetLevel())
	end

	for iter_79_1 = 3, var_79_1:GetLevel() + 1, -1 do
		self._loader:GetImageSprite(var_0_3, "slot_BLOCKED", var_79_0:Find("Slots"):GetChild(iter_79_1 - 1):Find("Image"))
	end

	local var_79_4 = arg_79_1.Instance

	if not arg_79_1.Instance then
		if var_79_1:GetType() == AtelierFormulaCircle.TYPE.ANY then
			setActive(var_79_0:Find("All"), true)
		else
			setActive(var_79_0:Find("Icon"), true)
			self._loader:GetImageSprite(var_0_3, "icon_" .. var_79_2, var_79_0:Find("Icon"), true)
		end

		setActive(var_79_0:Find("Item"), false)

		if var_79_1:GetType() == AtelierFormulaCircle.TYPE.BASE or var_79_1:GetType() == AtelierFormulaCircle.TYPE.SAIREN then
			local var_79_5 = AtelierMaterial.New({
				configId = var_79_1:GetLimitItemID()
			})

			setActive(var_79_0:Find("Name"), true)
			setScrollText(var_79_0:Find("Name/Rect/Text"), var_79_5:GetName())
		else
			setActive(var_79_0:Find("Name"), false)
		end

		for iter_79_2 = 1, var_79_1:GetLevel() do
			self._loader:GetImageSprite(var_0_3, "slot_NULL", var_79_0:Find("Slots"):GetChild(iter_79_2 - 1):Find("Image"))
		end
	else
		local var_79_6 = AtelierFormulaCircle.ELEMENT_NAME[var_79_1:GetRingElement(var_79_4)]

		if var_79_1:GetType() == AtelierFormulaCircle.TYPE.ANY then
			setActive(var_79_0:Find("All"), false)
		else
			setActive(var_79_0:Find("Icon"), false)
		end

		setActive(var_79_0:Find("Item"), true)

		local var_79_7 = (var_79_1:GetType() == AtelierFormulaCircle.TYPE.BASE or var_79_1:GetType() == AtelierFormulaCircle.TYPE.SAIREN) and var_79_4:GetBaseCircleTransform() or var_79_4:GetNormalCircleTransform()

		setLocalScale(var_79_0:Find("Item"), Vector3.New(unpack(var_79_7, 1, 3)))
		setAnchoredPosition(var_79_0:Find("Item"), Vector2.New(unpack(var_79_7, 4, 5)))
		self._loader:GetImageSprite(var_79_4:GetIconPath(), "", var_79_0:Find("Item"), true)
		setActive(var_79_0:Find("Name"), true)
		setScrollText(var_79_0:Find("Name/Rect/Text"), var_79_4:GetName())

		for iter_79_3 = 1, var_79_1:GetLevel() do
			self._loader:GetImageSprite(var_0_3, "slot_" .. var_79_6, var_79_0:Find("Slots"):GetChild(iter_79_3 - 1):Find("Image"))
		end
	end

	local var_79_8 = var_79_0:Find("Ring")

	setImageColor(var_79_8, var_79_1:GetElementRingColor(var_79_4))

	if arg_79_1.Change then
		local var_79_9 = arg_79_1.Data:GetRingElement(var_79_4)

		if var_79_3 then
			var_79_9 = nil
		end

		self._loader:RemoveInst(var_79_8)

		if var_0_9[var_79_9] then
			self._loader:RegisterInst(var_79_8, self._loader:GetPrefab("ui/" .. var_0_9[var_79_9] .. (arg_79_1.Data:GetType() == AtelierFormulaCircle.TYPE.BASE and "_o" or "_6"), "", true, function(arg_81_0)
				setParent(arg_81_0, var_79_8)
				setAnchoredPosition(arg_81_0, Vector2.zero)
			end))
		end

		table.Foreach(arg_79_1.links, function(arg_82_0, arg_82_1)
			local var_82_0 = var_79_0:Find("Links/" .. arg_82_0)
			local var_82_1 = var_0_12[3]

			if arg_82_1.Lock and var_79_3 then
				var_82_1 = var_0_12[1]
			elseif not arg_82_1.Lock and not var_79_3 then
				var_82_1 = var_0_12[2]
			end

			self._loader:RemoveInst(var_79_8)
			self._loader:RegisterInst(var_79_8, self._loader:GetPrefab("ui/" .. var_82_1, "", true, function(arg_83_0)
				setParent(arg_83_0, var_82_0:Find("Link"))
				setAnchoredPosition(arg_83_0, Vector2.New(0, -15))
			end))
		end)

		arg_79_1.Change = nil
	end

	if arg_79_1.ChangeInstance then
		local var_79_10 = var_79_0:Find("Item")

		self._loader:RemoveInst(var_79_0)

		if var_79_4 then
			self._loader:RegisterInst(var_79_0, self._loader:GetPrefab("ui/" .. var_0_10, "", true, function(arg_84_0)
				setParent(arg_84_0, var_79_10)
				setAnchoredPosition(arg_84_0, Vector2.zero)
			end))
		end

		arg_79_1.ChangeInstance = nil
	end

	onButton(self, var_79_0, function()
		if var_79_3 then
			return
		end

		local var_85_0 = self.layerMaterialSelect:Find("TargetBG")

		var_85_0.localRotation = Quaternion.identity

		local var_85_1 = var_79_1:GetType() == AtelierFormulaCircle.TYPE.BASE and 300 or 245

		setSizeDelta(var_85_0, {
			x = var_85_1,
			y = var_85_1
		})

		local var_85_2 = self.layerMaterialSelect:Find("Target")

		self:ShowCandicatePanel()

		local var_85_3 = tf(Instantiate(var_79_0))

		SetCompomentEnabled(var_85_3, typeof(Button), false)
		setParent(var_85_3, var_85_2)
		setAnchoredPosition(var_85_3, Vector2.zero)

		for iter_85_0 = 1, 6 do
			setActive(var_85_3:Find("Links"):GetChild(iter_85_0 - 1), false)
		end

		setAnchoredPosition(self.layerFormulaDetail:Find("ScrollView/Content"), var_85_2.anchoredPosition - (var_79_0.anchoredPosition + self.layerFormulaDetail:Find("ScrollView").anchoredPosition))

		self.candicateTarget = arg_79_1

		GetComponent(var_85_0, typeof(Animator)):SetBool("Selecting", true)
		self:UpdateCandicatePanel()
	end, SFX_PANEL)
end

function AtelierCompositeScene:FillNodeAndPlayAnim(arg_86_1, arg_86_2, arg_86_3, arg_86_4)
	self:LoadingOn()

	arg_86_1.ChangeInstance = arg_86_1.ChangeInstance or tobool(arg_86_1.Instance) ~= tobool(arg_86_2)
	arg_86_1.Instance = arg_86_2
	arg_86_1.Change = true

	local var_86_0 = {}
	local var_86_1 = {}

	seriesAsync({
		function(arg_87_0)
			table.ParallelIpairsAsync({
				"ui/laisha_ui_wupinzhiru",
				"ui/laisha_ui_baoshi"
			}, function(arg_88_0, arg_88_1, arg_88_2)
				var_86_0[arg_88_0] = self._loader:GetPrefab(arg_88_1, "", true, function(arg_89_0)
					setParent(arg_89_0, tf(arg_86_1.GO))
					setAnchoredPosition(arg_89_0, Vector2.zero)

					var_86_1[arg_88_0] = arg_89_0

					setActive(arg_89_0, false)
					arg_88_2()
				end)
			end, arg_87_0)
		end,
		function(arg_90_0)
			setActive(var_86_1[1], true)
			self:managedTween(LeanTween.delayedCall, function()
				if not arg_86_4 then
					self:UpdateFormulaDetail()
				else
					self:UpdateNodeView(arg_86_1)
				end

				pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_4")
				arg_90_0()
			end, 0.2, nil)
		end,
		function(arg_92_0)
			setActive(var_86_1[2], true)
			self:managedTween(LeanTween.delayedCall, function()
				arg_92_0()
			end, 0.5, nil)
		end,
		function(arg_94_0)
			self._loader:CancelRequest(var_86_0[1])
			self._loader:CancelRequest(var_86_0[2])
			self:LoadingOff()
			existCall(arg_86_3)
		end
	})
end

function AtelierCompositeScene:DisPlayUnlockEffect(arg_95_1)
	self.unlockAllBase = true

	_.each(self.nodeList, function(arg_96_0)
		self.unlockAllBase = self.unlockAllBase and (arg_96_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.BASE and arg_96_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.SAIREN or arg_96_0.Instance)
	end)
	_.each(self.nodeList, function(arg_97_0)
		local var_97_0 = not self.unlockAllBase and arg_97_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.BASE and arg_97_0.Data:GetType() ~= AtelierFormulaCircle.TYPE.SAIREN
		local var_97_1 = arg_97_0.ChangeLock

		if not arg_97_0.ChangeLock then
			var_97_1 = tobool(arg_97_0.Lock)
			var_97_1 = var_97_1 and not var_97_0
		end

		arg_97_0.ChangeLock = var_97_1
		arg_97_0.Lock = var_97_0
	end)

	if not _.any(self.nodeList, function(arg_98_0)
		return arg_98_0.ChangeLock
	end) then
		existCall(arg_95_1)

		return
	end

	self:LoadingOn()

	local var_95_0 = {}

	_.each(self.nodeList, function(arg_99_0)
		local var_99_0 = tf(arg_99_0.GO)

		if arg_99_0.ChangeLock then
			if arg_99_0.prevLink then
				arg_99_0.prevLink[2].Change = true
			end

			table.insert(var_95_0, (self._loader:GetPrefab("ui/" .. var_0_11, "", true, function(arg_100_0)
				setParent(arg_100_0, var_99_0)
				setAnchoredPosition(arg_100_0, Vector2.zero)
			end)))

			arg_99_0.ChangeLock = nil
		end
	end)
	self:managedTween(LeanTween.delayedCall, function()
		pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_3")
	end, 0.7, nil)
	self:managedTween(LeanTween.delayedCall, function()
		_.each(var_95_0, function(arg_103_0)
			self._loader:CancelRequest(arg_103_0)
		end)
		self:LoadingOff()
		existCall(arg_95_1)
	end, 1.7, nil)
end

function AtelierCompositeScene:ShowCandicatePanel()
	self:DispalyChat({
		"ryza_atellier2",
		"ryza_atellier3",
		"ryza_atellier4"
	})
	pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_1")
	pg.UIMgr.GetInstance():BlurPanel(self.top)
	setActive(self.layerMaterialSelect, true)
	SetCompomentEnabled(self.layerFormulaDetail:Find("ScrollView"), typeof(ScrollRect), false)
	removeAllChildren(self.layerMaterialSelect:Find("Target"))
end

function AtelierCompositeScene:CloseCandicatePanel()
	self:LoadingOn()

	local var_105_0 = GetComponent(self.layerMaterialSelect:Find("TargetBG"), typeof(DftAniEvent))

	var_105_0:SetEndEvent(function()
		self:LoadingOff()
		self:HideCandicatePanel()
		var_105_0:SetEndEvent(nil)
	end)
	GetComponent(self.layerMaterialSelect:Find("TargetBG"), typeof(Animator)):SetBool("Selecting", false)
end

function AtelierCompositeScene:HideCandicatePanel()
	if not isActive(self.layerMaterialSelect) then
		return
	end

	pg.UIMgr.GetInstance():OverlayPanel(self.top)
	self.painting:SetSiblingIndex(1)
	setActive(self.layerMaterialSelect, false)
	removeAllChildren(self.layerMaterialSelect:Find("Target"))
	SetCompomentEnabled(self.layerFormulaDetail:Find("ScrollView"), typeof(ScrollRect), true)

	self.candicateTarget = nil

	return true
end

function AtelierCompositeScene:UpdateCandicatePanel()
	self.candicates = {}

	local var_108_0 = self.activity:GetItems()
	local var_108_1 = self.activity:GetFormulas()[self.contextData.formulaId]
	local var_108_2 = _.map(AtelierMaterial.bindConfigTable().all, function(arg_109_0)
		local var_109_0 = var_108_0[arg_109_0] or AtelierMaterial.New({
			configId = arg_109_0
		})

		if self.candicateTarget.Data:CanUseMaterial(var_109_0, var_108_1) then
			if var_108_0[arg_109_0] then
				var_109_0 = AtelierMaterial.New({
					configId = arg_109_0,
					count = var_108_0[arg_109_0].count
				})
				var_109_0.count = _.reduce(self.nodeList, var_109_0.count, function(arg_110_0, arg_110_1)
					if arg_110_1.Instance and arg_110_1.Instance:GetConfigID() == arg_109_0 then
						arg_110_0 = arg_110_0 - 1
					end

					return arg_110_0
				end)
			end

			return var_109_0
		end
	end)

	table.sort(var_108_2, function(arg_111_0, arg_111_1)
		if arg_111_0.count * arg_111_1.count == 0 and arg_111_0.count - arg_111_1.count ~= 0 then
			return arg_111_0.count < arg_111_1.count
		else
			return arg_111_0:GetConfigID() < arg_111_1:GetConfigID()
		end
	end)
	_.each(var_108_2, function(arg_112_0)
		for iter_112_0 = 1, math.max(arg_112_0.count, 1) do
			table.insert(self.candicates, arg_112_0)
		end
	end)
	self.candicatesRect:SetTotalCount(#self.candicates, 0)
end

function AtelierCompositeScene:UpdateCandicateItem(arg_113_1, arg_113_2)
	local var_113_0 = tf(arg_113_2)
	local var_113_1 = self.candicates[arg_113_1]

	self:UpdateRyzaItem(var_113_0:Find("IconBG"), self.candicates[arg_113_1], true)

	local var_113_2 = var_113_1.count <= 0

	setActive(var_113_0:Find("IconBG/Lack"), var_113_1.count <= 0)
	onButton(self, var_113_0, function()
		if var_113_2 then
			var_113_1 = CreateShell(var_113_1)
			var_113_1.count = false

			self:ShowItemDetail(var_113_1)
		else
			self:DispalyChat({
				"ryza_atellier5",
				"ryza_atellier6",
				"ryza_atellier7"
			})
			pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_2")

			local var_114_0 = self.candicateTarget

			self:HideCandicatePanel()
			seriesAsync({
				function(arg_115_0)
					self:FillNodeAndPlayAnim(var_114_0, AtelierMaterial.New({
						count = 1,
						configId = var_113_1:GetConfigID()
					}), arg_115_0, true)
				end,
				function(arg_116_0)
					self:DisPlayUnlockEffect(arg_116_0)
				end,
				function(arg_117_0)
					self:UpdateFormulaDetail()
				end
			})
		end
	end, SFX_PANEL)
end

function AtelierCompositeScene:UpdateRyzaItem(arg_118_1, arg_118_2, arg_118_3)
	local var_118_0 = "icon_frame_" .. arg_118_2:GetRarity()

	if arg_118_3 then
		var_118_0 = var_118_0 .. "_small"
	end

	self._loader:GetImageSprite(var_0_4, var_118_0, arg_118_1)
	self._loader:GetImageSprite(arg_118_2:GetIconPath(), "", arg_118_1:Find("Icon"))

	if not IsNil(arg_118_1:Find("Lv")) then
		setText(arg_118_1:Find("Lv/Text"), arg_118_2:GetLevel())
	end

	local var_118_1 = arg_118_2:GetProps()

	for iter_118_0, iter_118_1 in ipairs((CustomIndexLayer.Clone2Full(arg_118_1:Find("List"), #var_118_1))) do
		self._loader:GetImageSprite(var_0_4, "element_" .. AtelierFormulaCircle.ELEMENT_NAME[var_118_1[iter_118_0]], iter_118_1)
	end

	if not IsNil(arg_118_1:Find("Text")) then
		setText(arg_118_1:Find("Text"), arg_118_2.count)
	end
end

function AtelierCompositeScene:ShowItemDetail(arg_119_1)
	self:emit(AtelierMaterialDetailMediator.SHOW_DETAIL, arg_119_1)
end

local var_0_13 = 41
local var_0_14 = 5

function AtelierCompositeScene:ShowCompositeConfirmWindow()
	setActive(self.layerCompositeConfirm, true)
	pg.UIMgr.GetInstance():BlurPanel(self.layerCompositeConfirm)

	local var_120_0 = 1
	local var_120_1 = {}
	local var_120_2 = {}

	_.each(self.nodeList, function(arg_121_0)
		local var_121_0 = arg_121_0.Instance:GetConfigID()

		table.insert(var_120_1, {
			key = arg_121_0.Data:GetConfigID(),
			value = var_121_0
		})

		var_120_2[var_121_0] = (var_120_2[var_121_0] or 0) + 1
	end)
	onButton(self, self.layerCompositeConfirm:Find("Window/Confirm"), function()
		self:emit(GAME.COMPOSITE_ATELIER_RECIPE, var_120_1, var_120_0)
		pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/ryza_atellier_ui_6")
	end, SFX_PANEL)

	local var_120_3 = self.activity:GetFormulas()[self.contextData.formulaId]
	local var_120_4 = var_120_3:GetMaxLimit() ~= 1
	local var_120_5 = var_120_3:GetMaxLimit() > 0 and var_120_3:GetMaxLimit() - var_120_3:GetUsedCount() or 10000
	local var_120_6 = self.activity:GetItems()

	for iter_120_0, iter_120_1 in pairs(var_120_2) do
		var_120_5 = math.min(var_120_5, math.floor(((var_120_6[iter_120_0] or nil) and (var_120_6[iter_120_0].count or 0)) / iter_120_1))
	end

	local var_120_7 = {
		1,
		var_120_4 and var_120_5 or 1
	}
	local var_120_8 = Drop.New({
		type = var_120_3:GetProduction()[1],
		id = var_120_3:GetProduction()[2]
	})

	self:UpdateRyzaDrop(self.layerCompositeConfirm:Find("Window/Icon"), var_120_8)

	local var_120_9 = self.layerCompositeConfirm:Find("Window/Counters")
	local var_120_10 = var_120_8:getConfig("name")

	setActive(var_120_9, var_120_4)

	if var_120_4 then
		setAnchoredPosition(self.layerCompositeConfirm:Find("Window/Icon"), {
			y = var_0_13
		})

		local function var_120_11()
			setText(var_120_9:Find("Number"), var_120_0)
			setText(self.layerCompositeConfirm:Find("Window/Text"), i18n("ryza_composite_confirm", var_120_10, var_120_0))
		end

		var_120_11()
		onButton(self, var_120_9:Find("Plus"), function()
			var_120_0 = var_120_0 + 1
			var_120_0 = math.clamp(var_120_0, var_120_7[1], var_120_7[2])

			if var_120_0 == var_120_0 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_max_composite_count"))

				return
			end

			var_120_11()
		end)
		onButton(self, var_120_9:Find("Minus"), function()
			var_120_0 = var_120_0 - 1
			var_120_0 = math.clamp(var_120_0, var_120_7[1], var_120_7[2])

			var_120_11()
		end)
		onButton(self, var_120_9:Find("Plus10"), function()
			var_120_0 = var_120_0 + 10
			var_120_0 = math.clamp(var_120_0, var_120_7[1], var_120_7[2])

			if var_120_0 == var_120_0 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_max_composite_count"))

				return
			end

			var_120_11()
		end)
		onButton(self, var_120_9:Find("Minus10"), function()
			var_120_0 = var_120_0 - 10
			var_120_0 = math.clamp(var_120_0, var_120_7[1], var_120_7[2])

			var_120_11()
		end)
	else
		setAnchoredPosition(self.layerCompositeConfirm:Find("Window/Icon"), {
			y = var_0_14
		})
		setText(self.layerCompositeConfirm:Find("Window/Text"), i18n("ryza_composite_confirm_single", var_120_10, var_120_0))
	end
end

function AtelierCompositeScene:HideCompositeConfirmWindow()
	if not isActive(self.layerCompositeConfirm) then
		return
	end

	pg.UIMgr.GetInstance():UnOverlayPanel(self.layerCompositeConfirm, self._tf)
	setActive(self.layerCompositeConfirm, false)

	return true
end

local var_0_15 = "laisha_lianjin"

function AtelierCompositeScene:OnCompositeResult(arg_129_1)
	self:LoadingOn()
	self:DispalyChat({
		"ryza_atellier8",
		"ryza_atellier9"
	})

	local var_129_0 = 1.5
	local var_129_1 = 0.5

	if self.CompositeResult then
		self._loader:CancelRequest(self.CompositeResult)

		self.CompositeResult = nil
	end

	self.CompositeResult = self._loader:GetPrefab("ui/" .. var_0_15, "", true, function(arg_130_0)
		pg.UIMgr.GetInstance():OverlayPanel(tf(arg_130_0))
		setAnchoredPosition(arg_130_0, Vector2.zero)
		self:managedTween(LeanTween.alphaCanvas, nil, GetComponent(self._tf, typeof(CanvasGroup)), 0, var_129_0):setFrom(1)
		self:managedTween(LeanTween.alphaCanvas, nil, GetComponent(self.top, typeof(CanvasGroup)), 0, var_129_0):setFrom(1)
		self:managedTween(LeanTween.alphaCanvas, nil, GetComponent(self.layerCompositeConfirm, typeof(CanvasGroup)), 0, var_129_0):setFrom(1)
		self:managedTween(LeanTween.delayedCall, function()
			self:HideCompositeConfirmWindow()
			setCanvasGroupAlpha(self.layerCompositeConfirm, 1)
			self:CleanNodeInstance()
			self:ShowCompositeResult(arg_129_1)
			self:DispalyChat({
				"ryza_atellier10",
				"ryza_atellier11"
			})
			self:managedTween(LeanTween.alphaCanvas, nil, GetComponent(self._tf, typeof(CanvasGroup)), 1, var_129_1):setFrom(0)
			self:managedTween(LeanTween.alphaCanvas, nil, GetComponent(self.top, typeof(CanvasGroup)), 1, var_129_1):setFrom(0)
			self:managedTween(LeanTween.alphaCanvas, nil, GetOrAddComponent(self.layerCompositeResult, typeof(CanvasGroup)), 1, var_129_1):setFrom(0)
			self:managedTween(LeanTween.delayedCall, function()
				self:LoadingOff()
				pg.UIMgr.GetInstance():UnOverlayPanel(tf(arg_130_0), self._tf)

				if self.CompositeResult then
					self._loader:CancelRequest(self.CompositeResult)

					self.CompositeResult = nil
				end
			end, go(self.layerCompositeResult), var_129_1, nil)
		end, go(self.layerCompositeResult), var_129_0, nil)
	end)
end

function AtelierCompositeScene:ShowCompositeResult(arg_133_1)
	setActive(self.layerCompositeResult, true)
	pg.UIMgr.GetInstance():BlurPanel(self.layerCompositeResult)

	if arg_133_1[1] == nil then
		return
	end

	self:UpdateRyzaDrop(self.layerCompositeResult:Find("Window/Icon"), arg_133_1[1])
	setScrollText(self.layerCompositeResult:Find("Window/NameBG/Rect/Name"), arg_133_1[1]:getName())
	setText(self.layerCompositeResult:Find("Window/CountBG/Text"), arg_133_1[1].count)
end

function AtelierCompositeScene:HideCompositeResult()
	if not isActive(self.layerCompositeResult) then
		return
	end

	pg.UIMgr.GetInstance():UnOverlayPanel(self.layerCompositeResult, self._tf)
	setActive(self.layerCompositeResult, false)

	if pg.NewStoryMgr.GetInstance():IsPlayed("NG0032") then
		pg.SystemGuideMgr.GetInstance():PlayByGuideId("NG0033", {
			2
		})
	end

	return true
end

function AtelierCompositeScene:ShowStoreHouseWindow()
	setActive(self.layerStoreHouse, true)
	pg.UIMgr.GetInstance():BlurPanel(self.layerStoreHouse)

	local var_135_0 = _.filter(_.values(self.activity:GetItems()), function(arg_136_0)
		return arg_136_0.count > 0
	end)

	table.sort(var_135_0, function(arg_137_0, arg_137_1)
		return arg_137_0:GetConfigID() < arg_137_1:GetConfigID()
	end)
	setActive(self.layerStoreHouse:Find("Window/Empty"), #var_135_0 == 0)
	setActive(self.layerStoreHouse:Find("Window/ScrollView"), #var_135_0 > 0)

	if #var_135_0 == 0 then
		return
	end

	function self.storehouseRect.onUpdateItem(arg_138_0, arg_138_1)
		arg_138_0 = arg_138_0 + 1

		local var_138_0 = tf(arg_138_1)
		local var_138_1 = var_135_0[arg_138_0]

		self:UpdateRyzaItem(var_138_0:Find("IconBG"), var_135_0[arg_138_0])
		setScrollText(var_138_0:Find("NameBG/Rect/Name"), var_135_0[arg_138_0]:GetName())
		onButton(self, var_138_0, function()
			self:ShowItemDetail(var_138_1)
		end, SFX_PANEL)
	end

	self.storehouseRect:SetTotalCount(#var_135_0)
end

function AtelierCompositeScene:CloseStoreHouseWindow()
	self.contextData.showStoreHouse = nil

	return self:HideStoreHouseWindow()
end

function AtelierCompositeScene:HideStoreHouseWindow()
	if not isActive(self.layerStoreHouse) then
		return
	end

	pg.UIMgr.GetInstance():UnOverlayPanel(self.layerStoreHouse, self._tf)
	setActive(self.layerStoreHouse, false)

	return true
end

function AtelierCompositeScene:ShowMaterialsPreview()
	setActive(self.layerMaterialsPreview, true)
	pg.UIMgr.GetInstance():BlurPanel(self.layerMaterialsPreview)

	local var_142_0 = self.activity:GetItems()
	local var_142_1 = self.activity:GetFormulas()[self.contextData.formulaId]
	local var_142_2 = AtelierMaterial.bindConfigTable()
	local var_142_3 = {}
	local var_142_4 = {}
	local var_142_5 = {}

	local function var_142_6(arg_143_0)
		local var_143_0 = var_142_5[arg_143_0:GetConfigID()] or Clone(var_142_0[arg_143_0:GetConfigID()])

		assert(var_143_0, "Using Unexist material")

		var_143_0.count = var_143_0.count - 1
		var_142_5[arg_143_0:GetConfigID()] = var_143_0
	end

	_.each(self.nodeList, function(arg_144_0)
		if arg_144_0.Data:GetType() == AtelierFormulaCircle.TYPE.BASE or arg_144_0.Data:GetType() == AtelierFormulaCircle.TYPE.SAIREN then
			local var_144_0 = arg_144_0.Data:GetLimitItemID()
			local var_144_1 = var_142_5[var_144_0] or var_142_0[var_144_0]

			if var_144_1 and var_144_1.count > 0 then
				local var_144_2 = AtelierMaterial.New({
					configId = var_144_0
				})

				var_144_2.count = false

				table.insert(var_142_3, var_144_2)
				var_142_6(var_144_1)
			else
				local var_144_3 = AtelierMaterial.New({
					configId = var_144_0
				})

				var_144_3.count = false

				table.insert(var_142_4, var_144_3)
			end
		end
	end)

	local function var_142_7(arg_145_0)
		if arg_145_0.Instance then
			local var_145_0 = AtelierMaterial.New({
				configId = arg_145_0.Instance:GetConfigID()
			})

			var_145_0.count = false

			table.insert(var_142_3, var_145_0)
			var_142_6(arg_145_0.Instance)

			return
		end

		local var_145_1 = arg_145_0.Data
		local var_145_2

		for iter_145_0, iter_145_1 in ipairs(var_142_2.all) do
			local var_145_3 = var_142_5[iter_145_1] or var_142_0[iter_145_1] or AtelierMaterial.New({
				configId = iter_145_1
			})

			if var_145_3:IsNormal() and var_145_1:CanUseMaterial(var_145_3, var_142_1) then
				var_145_2 = var_145_2 or iter_145_1

				if var_145_3.count > 0 then
					local var_145_4 = AtelierMaterial.New({
						configId = iter_145_1
					})

					var_145_4.count = false

					table.insert(var_142_3, var_145_4)
					var_142_6(var_145_3)

					return
				end
			end
		end

		local var_145_5 = AtelierMaterial.New({
			configId = var_145_2
		})

		var_145_5.count = false

		table.insert(var_142_4, var_145_5)
	end

	_.each(self.nodeList, function(arg_146_0)
		if arg_146_0.Data:GetType() == AtelierFormulaCircle.TYPE.NORMAL then
			var_142_7(arg_146_0)
		end
	end)
	_.each(self.nodeList, function(arg_147_0)
		if arg_147_0.Data:GetType() == AtelierFormulaCircle.TYPE.ANY then
			var_142_7(arg_147_0)
		end
	end)

	local function var_142_8(arg_148_0, arg_148_1)
		return arg_148_0:GetConfigID() < arg_148_1:GetConfigID()
	end

	table.sort(var_142_3, var_142_8)
	table.sort(var_142_4, var_142_8)
	;(function()
		local var_149_0 = self.layerMaterialsPreview:Find("Frame/Scroll/Content/Owned/List")

		setActive(var_149_0.parent, #var_142_3 > 0)

		if #var_142_3 == 0 then
			return
		end

		table.Foreach(CustomIndexLayer.Clone2Full(var_149_0, #var_142_3), function(arg_150_0, arg_150_1)
			local var_150_0 = var_142_3[arg_150_0]

			self:UpdateRyzaItem(arg_150_1:Find("IconBG"), var_142_3[arg_150_0], true)
			onButton(self, arg_150_1, function()
				self:ShowItemDetail(var_150_0)
			end, SFX_PANEL)
		end)
	end)()
	;(function()
		local var_152_0 = self.layerMaterialsPreview:Find("Frame/Scroll/Content/Lack/List")

		setActive(var_152_0.parent, #var_142_4 > 0)

		if #var_142_4 == 0 then
			return
		end

		table.Foreach(CustomIndexLayer.Clone2Full(var_152_0, #var_142_4), function(arg_153_0, arg_153_1)
			local var_153_0 = var_142_4[arg_153_0]

			self:UpdateRyzaItem(arg_153_1:Find("IconBG"), var_142_4[arg_153_0], true)
			onButton(self, arg_153_1, function()
				self:ShowItemDetail(var_153_0)
			end, SFX_PANEL)
		end)
	end)()
end

function AtelierCompositeScene:HideMaterialsPreview()
	if not isActive(self.layerMaterialsPreview) then
		return
	end

	pg.UIMgr.GetInstance():UnOverlayPanel(self.layerMaterialsPreview, self._tf)
	setActive(self.layerMaterialsPreview, false)

	return true
end

function AtelierCompositeScene:OnReceiveFormualRequest(arg_156_1)
	self:HideCandicatePanel()
	self:HideCompositeConfirmWindow()
	self:HideCompositeResult()
	self:HideMaterialsPreview()
	self:CloseStoreHouseWindow()
	self:HideFormulaList()
	self:ShowFormulaDetail(self.activity:GetFormulas()[arg_156_1])
end

function AtelierCompositeScene:DispalyChat(arg_157_1)
	self:HideChat()
	setActive(self.chat, true)

	self.chatTween = LeanTween.delayedCall(go(self.chat), 4, System.Action(function()
		self:HideChat()
	end)).uniqueId

	local var_157_0 = arg_157_1[math.random(#arg_157_1)]
	local var_157_1 = _.detect(pg.gametip.ryza_composite_words.tip, function(arg_159_0)
		return arg_159_0[1] == var_157_0
	end)

	setText(self.chat:Find("Text"), var_157_1 and var_157_1[2])
	self:PlaySound("event:/cv/" .. 1090001 .. "/" .. var_157_0)
end

function AtelierCompositeScene:HideChat()
	if self.chatTween then
		LeanTween.cancel(self.chatTween)

		self.chatTween = nil
	end

	setActive(self.chat, false)
end

function AtelierCompositeScene:PlaySound(arg_161_1, arg_161_2)
	if not self.playbackInfo or arg_161_1 ~= self.prevCvPath or self.playbackInfo.channelPlayer == nil then
		self:StopSound()
		pg.CriMgr.GetInstance():PlaySoundEffect_V3(arg_161_1, function(arg_162_0)
			if arg_162_0 then
				self.playbackInfo = arg_162_0

				self.playbackInfo:SetIgnoreAutoUnload(true)

				if arg_161_2 then
					arg_161_2(self.playbackInfo.cueInfo)
				end
			elseif arg_161_2 then
				arg_161_2()
			end
		end)

		self.prevCvPath = arg_161_1

		if self.playbackInfo == nil then
			return nil
		end

		return self.playbackInfo.cueInfo
	elseif self.playbackInfo then
		self.playbackInfo:PlaybackStop()
		self.playbackInfo:SetStartTimeAndPlay()

		if arg_161_2 then
			arg_161_2(self.playbackInfo.cueInfo)
		end

		return self.playbackInfo.cueInfo
	elseif arg_161_2 then
		arg_161_2()
	end

	return nil
end

function AtelierCompositeScene:StopSound()
	if self.playbackInfo then
		pg.CriMgr.GetInstance():StopPlaybackInfoForce(self.playbackInfo)
		self.playbackInfo:SetIgnoreAutoUnload(false)
	end
end

function AtelierCompositeScene:ClearSound()
	self:StopSound()

	if self.playbackInfo then
		self.playbackInfo:Dispose()

		self.playbackInfo = nil
	end
end

function AtelierCompositeScene:LoadingOn()
	if self.animating then
		return
	end

	self.animating = true

	pg.UIMgr.GetInstance():LoadingOn(false)
end

function AtelierCompositeScene:LoadingOff()
	if not self.animating then
		return
	end

	pg.UIMgr.GetInstance():LoadingOff()

	self.animating = false
end

function AtelierCompositeScene:willExit()
	self:LoadingOff()
	self:HideChat()
	self:ClearSound()
	self:HideStoreHouseWindow()
	self:HideMaterialsPreview()
	self:HideCompositeResult()
	self:HideCompositeConfirmWindow()
	self:HideCandicatePanel()
	self:HideFormulaDetail()
	self:HideFormulaList()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.top, self._tf)

	if self.nodePools then
		for iter_167_0, iter_167_1 in pairs(self.nodePools) do
			iter_167_1:ClearItems()
		end
	end
end

return AtelierCompositeScene
