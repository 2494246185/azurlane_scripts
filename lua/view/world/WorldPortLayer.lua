local WorldPortLayer = class("WorldPortLayer", import("..base.BaseUI"))

WorldPortLayer.Listeners = {
	onUpdateNGoods = "OnUpdateNGoods",
	onUpdateMoneyCount = "OnUpdateMoneyCount",
	onUpdateTasks = "OnUpdateTasks",
	onUpdateGoods = "OnUpdateGoods"
}
WorldPortLayer.TitleName = {
	"text_gangkou",
	"text_operation",
	"text_supply"
}
WorldPortLayer.PageMain = 0
WorldPortLayer.PageTask = 1
WorldPortLayer.PageShop = 2
WorldPortLayer.PageDockyard = 3
WorldPortLayer.PageNShop = 4
WorldPortLayer.BlurPages = {
	[WorldPortLayer.PageTask] = true,
	[WorldPortLayer.PageShop] = true,
	[WorldPortLayer.PageNShop] = true
}
WorldPortLayer.optionsPath = {
	"blur_panel/adapt/top/title/option"
}

function WorldPortLayer:getUIName()
	return "WorldPortUI"
end

function WorldPortLayer:init()
	for iter_2_0, iter_2_1 in pairs(WorldPortLayer.Listeners) do
		self[iter_2_0] = function(...)
			WorldPortLayer[iter_2_1](self, ...)
		end
	end

	self.rtBg = self._tf:Find("bg")
	self.rtEnterIcon = self.rtBg:Find("enter_icon")
	self.rtBgNShop = self._tf:Find("bg_2")
	self.rtBlurPanel = self._tf:Find("blur_panel")
	self.rtTasks = self.rtBlurPanel:Find("adapt/tasks")
	self.rtShop = self.rtBlurPanel:Find("adapt/shop")
	self.rtPainting = self.rtShop:Find("paint")
	self.btnPainting = self.rtShop:Find("paint_touch")

	setActive(self.btnPainting, false)

	self.rtChat = self.rtShop:Find("chat")

	setActive(self.rtChat, false)

	self.rtNShop = self.rtBlurPanel:Find("adapt/new_shop")
	self.containerPort = self.rtNShop:Find("frame/content/left")
	self.tplPort = self.containerPort:Find("port_tpl")
	self.poolTplPort = {
		self.tplPort
	}
	self.rtNGoodsContainer = self.rtNShop:Find("frame/content/right/page/view/content")
	self.rtNShopRes = self.rtNShop:Find("frame/content/right/page/title/res")

	local var_2_0 = Drop.New({
		type = DROP_TYPE_WORLD_ITEM,
		id = WorldItem.PortMoneyId
	})

	GetImageSpriteFromAtlasAsync(var_2_0:getIcon(), "", self.rtNShopRes:Find("icon/Image"), false)
	setText(self.rtNShopRes:Find("icon/name"), var_2_0:getName())

	self.btnPurchase = self.rtNShop:Find("frame/content/purchase/btnPurchase")
	self.btnCancel = self.rtNShop:Find("frame/content/purchase/mode/btnCancel")
	self.shopPurchase = WorldShopPurchase.New(self, self.rtNShop:Find("frame/content/purchase"))
	self.rtTop = self.rtBlurPanel:Find("adapt/top")
	self.btnBack = self.rtTop:Find("title/back_button")
	self.rtTopTitle = self.rtTop:Find("title")
	self.rtImageTitle = self.rtTopTitle:Find("print/title")
	self.rtImageTitleTask = self.rtTopTitle:Find("print/title_task")
	self.rtImageTitleShop = self.rtTopTitle:Find("print/title_shop")
	self.rtTopLeft = self.rtTop:Find("left_stage")
	self.rtTopRight = self.rtTop:Find("right_stage")
	self.wsWorldInfo = WSWorldInfo.New()
	self.wsWorldInfo.transform = self.rtTopRight:Find("display_panel/world_info")

	self.wsWorldInfo:Setup()
	setText(self.rtTopRight:Find("display_panel/title/title"), i18n("world_map_title_tips"))
	setText(self.rtTopRight:Find("display_panel/title/title_en"), i18n("world_map_title_tips_en"))
	setText(self.wsWorldInfo.transform:Find("power/bg/Word"), i18n("world_total_power"))
	setText(self.wsWorldInfo.transform:Find("explore/mileage/Text"), i18n("world_mileage"))
	setText(self.wsWorldInfo.transform:Find("explore/pressing/Text"), i18n("world_pressing"))

	self.rtTopBottom = self.rtTop:Find("bottom_stage")
	self.btnOperation = self.rtTopBottom:Find("btn/operation")
	self.btnSupply = self.rtTopBottom:Find("btn/supply")
	self.btnDockyard = self.rtTopBottom:Find("btn/dockyard")
	self.resPanel = WorldResource.New(self.rtTop:Find("title/resources"), self.event)

	self.resPanel:ExecuteAction("Show")

	self.rtTaskWindow = self._tf:Find("task_window")
	self.wsTasks = {}
	self.wsGoods = {}
	self.page = -1
	self.dirtyFlags = {}
	self.cdTF = self.rtShop:Find("timer_bg")
	self.emptyTF = self.rtShop:Find("frame/scrollview/empty")
	self.refreshBtn = self.rtShop:Find("refresh_btn")

	setActive(self.refreshBtn, false)

	self.glitchArtMaterial = self._tf:Find("resource/material1"):GetComponent(typeof(Image)).material
	self.singleWindow = OriginShopSingleWindow.New(self._tf, self.event)
	self.multiWindow = OriginShopMultiWindow.New(self._tf, self.event)
end

function WorldPortLayer:didEnter()
	self:BlurPanel(self._tf)
	onButton(self, self.btnBack, function()
		if self.isTweening then
			return
		end

		if self.port:IsTempPort() or self.page == WorldPortLayer.PageMain then
			self:EaseOutUI(function()
				self:closeView()
			end)
		else
			self:SetPage(WorldPortLayer.PageMain)
		end
	end, SFX_CANCEL)
	onButton(self, self.btnOperation, function()
		self:SetPage(WorldPortLayer.PageTask)
	end, SFX_PANEL)
	onButton(self, self.btnSupply, function()
		if nowWorld():UsePortNShop() then
			self:SetPage(WorldPortLayer.PageNShop)
		else
			self:SetPage(WorldPortLayer.PageShop)
		end
	end, SFX_PANEL)
	onButton(self, self.btnDockyard, function()
		self:emit(WorldPortMediator.OnOpenBay)
	end, SFX_PANEL)
	onButton(self, self.btnPurchase, function()
		self.shopPurchase:setShop(self.nGoodsPortDic[self.nShopPortId])
		self.shopPurchase:Switch()
	end)
	self:UpdatePainting(self:GetPaintingInfo())
	self:UpdateTaskTip()
	self:UpdateCDTip()
	self:UpdateNShopTip()

	if self.port:IsTempPort() then
		self.contextData.page = WorldPortLayer.PageShop
	elseif self.contextData.page == WorldPortLayer.PageDockyard then
		self.contextData.page = nil
	end

	self:SetPage(self.contextData.page or WorldPortLayer.PageMain)
	self:EaseInUI()
end

function WorldPortLayer:updateShopGoodList()
	self:UpdateNShopGoods(self.nShopPortId or self.port.id)
end

function WorldPortLayer:onBackPressed()
	triggerButton(self.btnBack)
end

function WorldPortLayer:willExit()
	self:UnOverlayPanel(self._tf)
	self:RecyclePainting(self.rtPainting)
	self.singleWindow:Destroy()
	self.multiWindow:Destroy()

	self.contextData.isEnter = true

	if WorldPortLayer.BlurPages[self.page] then
		pg.UIMgr.GetInstance():UnOverlayPanel(self.rtBlurPanel, self._tf)
	end

	self:CancelUITween()
	self:DisposeTopUI()
	self:DisposeTasks()
	self:DisposeGoods()
	self.atlas:RemoveListener(WorldAtlas.EventUpdateNGoodsCount, self.onUpdateNGoods)

	self.atlas = nil

	self.port:RemoveListener(WorldMapPort.EventUpdateTaskIds, self.onUpdateTasks)
	self.port:RemoveListener(WorldMapPort.EventUpdateGoods, self.onUpdateGoods)

	self.port = nil

	self.resPanel:Destroy()

	self.resPanel = nil

	self.refreshTimer:Stop()

	self.refreshTimer = nil

	self.inventory:RemoveListener(WorldInventoryProxy.EventUpdateItem, self.onUpdateMoneyCount)

	self.inventory = nil

	self.taskProxy:RemoveListener(WorldTaskProxy.EventUpdateTask, self.onUpdateTasks)

	self.taskProxy = nil

	self.wsWorldInfo:Dispose()

	self.wsWorldInfo = nil
end

function WorldPortLayer:GetPaintingInfo()
	if self.port:IsTempPort() then
		return "mingshi", false
	else
		return "tbniang", true
	end
end

function WorldPortLayer:UpdatePainting(arg_15_1, arg_15_2)
	self.paintingName = arg_15_1

	self._loader:GetPaintingPrefab({
		self.rtPainting,
		arg_15_1,
		"chuanwu"
	}, false, nil)

	if arg_15_2 then
		self:AddGlitchArtEffectForPating(self.rtPainting)
	end
end

function WorldPortLayer:AddGlitchArtEffectForPating(arg_16_1)
	for iter_16_0, iter_16_1 in ipairs((arg_16_1:GetComponentsInChildren(typeof(Image)):ToTable())) do
		iter_16_1.material = self.glitchArtMaterial
	end
end

function WorldPortLayer:RecyclePainting(arg_17_1)
	if arg_17_1:Find("fitter").childCount > 0 then
		for iter_17_0, iter_17_1 in ipairs((arg_17_1:GetComponentsInChildren(typeof(Image)):ToTable())) do
			if iter_17_1.material ~= iter_17_1.defaultGraphicMaterial then
				iter_17_1.material = iter_17_1.defaultGraphicMaterial

				iter_17_1.material:SetColor("_Color", Color.white)
			end
		end

		setGray(arg_17_1, false, true)
		self._loader:RemoveInst(arg_17_1)

		local var_17_0 = arg_17_1:Find("fitter"):GetChild(0):Find("temp_mask")

		if var_17_0 then
			Destroy(var_17_0)
		end
	end
end

function WorldPortLayer:DisplayTopUI(arg_18_1)
	setActive(self.rtImageTitle, arg_18_1 == WorldPortLayer.PageMain)
	setActive(self.rtImageTitleTask, arg_18_1 == WorldPortLayer.PageTask)
	setActive(self.rtImageTitleShop, arg_18_1 == WorldPortLayer.PageShop or arg_18_1 == WorldPortLayer.PageNShop)
	setActive(self.rtTopLeft, arg_18_1 ~= WorldPortLayer.PageNShop)
	setActive(self.rtTopRight, arg_18_1 == WorldPortLayer.PageMain)
	setActive(self.rtTopBottom, arg_18_1 == WorldPortLayer.PageMain)
	setActive(self.rtBg, arg_18_1 ~= WorldPortLayer.PageNShop)
	setActive(self.rtBgNShop, arg_18_1 == WorldPortLayer.PageNShop)
end

function WorldPortLayer:DisposeTopUI()
	self.wsPortLeft:Dispose()
end

function WorldPortLayer:NewPortLeft()
	local var_20_0 = WSPortLeft.New()

	var_20_0.transform = self.rtTopLeft

	var_20_0:Setup()
	var_20_0:UpdateMap(nowWorld():GetActiveMap())

	return var_20_0
end

function WorldPortLayer:EnterPortAnim(arg_21_1)
	local var_21_0 = self.rtEnterIcon:GetComponent(typeof(DftAniEvent))

	if var_21_0 then
		var_21_0:SetTriggerEvent(function(arg_22_0)
			arg_21_1()
		end)
		var_21_0:SetEndEvent(function(arg_23_0)
			setActive(self.rtEnterIcon, false)
		end)
	end

	setActive(self.rtEnterIcon, true)
end

function WorldPortLayer:EaseInUI(arg_24_1)
	self.isTweening = true

	local var_24_0 = {}

	self:CancelUITween()

	if #self.enterIcon > 0 and not self.contextData.isEnter then
		table.insert(var_24_0, function(arg_25_0)
			setActive(self.rtTop, false)
			self:EnterPortAnim(function()
				setActive(self.rtTop, true)

				return arg_25_0()
			end)
		end)
	else
		setActive(self.rtEnterIcon, false)
	end

	seriesAsync(var_24_0, function()
		setAnchoredPosition(self.rtTopLeft, {
			x = -self.rtTopLeft.rect.width
		})
		setAnchoredPosition(self.rtTopRight, {
			x = self.rtTopRight.rect.width
		})
		setAnchoredPosition(self.rtTopTitle, {
			y = self.rtTopTitle.rect.height
		})
		setAnchoredPosition(self.rtTopBottom, {
			y = -self.rtTopRight.rect.height
		})
		LeanTween.moveX(self.rtTopLeft, 0, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
		LeanTween.moveX(self.rtTopRight, 0, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
		LeanTween.moveY(self.rtTopTitle, 0, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
		LeanTween.moveY(self.rtTopBottom, 0, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine):setOnComplete(System.Action(function()
			self.isTweening = false

			return existCall(arg_24_1)
		end))
	end)
end

function WorldPortLayer:EaseOutUI(arg_29_1)
	self:CancelUITween()
	LeanTween.moveX(self.rtTopLeft, -self.rtTopLeft.rect.width, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
	LeanTween.moveX(self.rtTopRight, self.rtTopRight.rect.width, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
	LeanTween.moveY(self.rtTopTitle, self.rtTopTitle.rect.height, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine)
	LeanTween.moveY(self.rtTopBottom, -self.rtTopRight.rect.height, WorldConst.UIEaseDuration):setEase(LeanTweenType.easeOutSine):setOnComplete(System.Action(function()
		self.isTweening = false

		return existCall(arg_29_1)
	end))
end

function WorldPortLayer:CancelUITween()
	LeanTween.cancel(go(self.rtTopTitle))
	LeanTween.cancel(go(self.rtTopLeft))
	LeanTween.cancel(go(self.rtTopRight))
	LeanTween.cancel(go(self.rtTopBottom))
end

function WorldPortLayer:SetPlayer(arg_32_1)
	self.player = arg_32_1

	self.resPanel:ActionInvoke("setPlayer", arg_32_1)
end

function WorldPortLayer:SetAtlas(arg_33_1)
	self.atlas = arg_33_1

	self.atlas:AddListener(WorldAtlas.EventUpdateNGoodsCount, self.onUpdateNGoods)

	self.nGoodsDic = {}
	self.nGoodsPortDic = {}

	for iter_33_0, iter_33_1 in pairs(arg_33_1.nShopGoodsDic) do
		self.nGoodsDic[iter_33_0] = Goods.Create({
			id = iter_33_0,
			count = iter_33_1
		}, Goods.TYPE_WORLD_NSHOP)

		local var_33_0 = self.nGoodsDic[iter_33_0]:getConfig("port_id")

		self.nGoodsPortDic[var_33_0] = self.nGoodsPortDic[var_33_0] or {}

		table.insert(self.nGoodsPortDic[var_33_0], self.nGoodsDic[iter_33_0])
	end

	for iter_33_2, iter_33_3 in pairs(self.nGoodsPortDic) do
		table.sort(iter_33_3, CompareFuncs({
			function(arg_34_0)
				return -arg_34_0:getConfig("priority")
			end,
			function(arg_35_0)
				return arg_35_0.id
			end
		}))
	end
end

function WorldPortLayer:SetPort(arg_36_1)
	local var_36_0 = nowWorld()

	self.port = arg_36_1

	self.port:AddListener(WorldMapPort.EventUpdateTaskIds, self.onUpdateTasks)
	self.port:AddListener(WorldMapPort.EventUpdateGoods, self.onUpdateGoods)
	self:SetBg(self.port.id)

	self.refreshTimer = Timer.New(function()
		if self.port:IsValid() then
			self:UpdateRefreshTime(self.port.expiredTime - pg.TimeMgr.GetInstance():GetServerTime())
		else
			self:emit(WorldPortMediator.OnReqPort, var_36_0:GetActiveMap().id)
		end
	end, 1, -1)

	self.refreshTimer:Start()
	self.refreshTimer.func()

	local var_36_1 = var_36_0:GetActiveMap():GetFleet()

	self.wsPortLeft = self:NewPortLeft()

	local var_36_2 = self.port:GetRealm()

	setActive(self.btnOperation, var_36_2 == 0 or var_36_2 == var_36_0:GetRealm())
	setActive(self.btnDockyard, var_36_2 == 0 or var_36_2 == var_36_0:GetRealm())
	setActive(self.btnSupply, self.nGoodsPortDic[arg_36_1.id])
	setActive(self.resPanel._tf, var_36_0:IsSystemOpen(WorldConst.SystemResource))

	self.inventory = var_36_0:GetInventoryProxy()

	self.inventory:AddListener(WorldInventoryProxy.EventUpdateItem, self.onUpdateMoneyCount)
	self:OnUpdateMoneyCount()

	self.taskProxy = var_36_0:GetTaskProxy()

	self.taskProxy:AddListener(WorldTaskProxy.EventUpdateTask, self.onUpdateTasks)
end

function WorldPortLayer:SetBg(arg_38_1)
	self.portBg = pg.world_port_data[arg_38_1].port_bg

	setImageAlpha(self.rtBg, #self.portBg > 0 and 1 or 0)

	if #self.portBg > 0 then
		GetImageSpriteFromAtlasAsync("world/port/" .. self.portBg, "", self.rtBg)
	end

	self.enterIcon = pg.world_port_data[arg_38_1].port_entrance_icon

	setActive(self.rtEnterIcon, #self.enterIcon > 0)

	if #self.enterIcon > 0 then
		GetImageSpriteFromAtlasAsync("world/porttitle/" .. self.enterIcon, "", self.rtEnterIcon, false)
	end

	GetImageSpriteFromAtlasAsync("world/portword/" .. self.portBg, "", self.rtImageTitle, true)
	GetImageSpriteFromAtlasAsync("world/portword/" .. self.portBg .. "_en", "", self.rtImageTitle:Find("Image"), true)
end

function WorldPortLayer:OnUpdateTasks()
	self:UpdateTaskTip()
	self:SetPageDirty(WorldPortLayer.PageTask)

	if self.page == WorldPortLayer.PageTask then
		self:UpdateTasks()
	end
end

function WorldPortLayer:OnUpdateGoods()
	self:UpdateCDTip()
	self:SetPageDirty(WorldPortLayer.PageShop)

	if self.page == WorldPortLayer.PageShop then
		self:UpdateGoods()
	end
end

function WorldPortLayer:OnUpdateNGoods(arg_41_1, arg_41_2, arg_41_3, arg_41_4)
	if self.page == WorldPortLayer.PageNShop then
		self.nGoodsDic[arg_41_3].buyCount = arg_41_4

		setText(self.rtNGoodsDic[arg_41_3]:Find("count_contain/count"), self.nGoodsDic[arg_41_3]:GetPurchasableCnt() .. "/" .. self.nGoodsDic[arg_41_3]:GetLimitGoodCount())
		setActive(self.rtNGoodsDic[arg_41_3]:Find("mask"), not self.nGoodsDic[arg_41_3]:canPurchase())
		setActive(self.rtNGoodsDic[arg_41_3]:Find("new"), false)

		if self.shopPurchase:IsOn() then
			self.shopPurchase:Switch()
		end
	else
		self:SetPageDirty(WorldPortLayer.PageNShop)
	end
end

function WorldPortLayer:SetPage(arg_42_1)
	if self.page ~= arg_42_1 then
		if WorldPortLayer.BlurPages[self.page or 0] ~= WorldPortLayer.BlurPages[arg_42_1] then
			if WorldPortLayer.BlurPages[arg_42_1] then
				pg.UIMgr.GetInstance():BlurPanel(self.rtBlurPanel)
			else
				pg.UIMgr.GetInstance():UnOverlayPanel(self.rtBlurPanel, self._tf)
			end
		end

		if arg_42_1 == WorldPortLayer.PageShop and self.paintingName == "buzhihuo_shop" then
			self:showRandomShipWord(pg.navalacademy_shoppingstreet_template[1].words_enter, true, "enter")
		end

		self.page = arg_42_1

		self:UpdatePage()

		self.contextData.page = arg_42_1
	end
end

function WorldPortLayer:SetPageDirty(arg_43_1)
	self.dirtyFlags[arg_43_1] = true
end

function WorldPortLayer:IsPageDirty(arg_44_1)
	return self.dirtyFlags[arg_44_1] == true or self.dirtyFlags[arg_44_1] == nil
end

function WorldPortLayer:UpdatePage()
	if self.shopPurchase and self.shopPurchase:IsOn() and self.page ~= WorldPortLayer.PageNShop then
		self.shopPurchase:Switch()
	end

	self:DisplayTopUI(self.page)
	setActive(self.rtTasks, self.page == WorldPortLayer.PageTask)
	setActive(self.rtShop, self.page == WorldPortLayer.PageShop)
	setActive(self.rtNShop, self.page == WorldPortLayer.PageNShop)

	if self:IsPageDirty(self.page) then
		if self.page == WorldPortLayer.PageTask then
			self:UpdateTasks()
		elseif self.page == WorldPortLayer.PageShop then
			self:UpdateGoods()
		elseif self.page == WorldPortLayer.PageNShop then
			self:UpdateNShopPorts()
		end
	end
end

function WorldPortLayer:UpdateTasks()
	self.dirtyFlags[WorldPortLayer.PageTask] = false

	local var_46_0 = self.rtTasks:Find("frame/viewport/content")
	local var_46_1 = _.map(self.port.taskIds, function(arg_47_0)
		return WorldTask.New({
			id = arg_47_0
		})
	end)

	table.sort(var_46_1, CompareFuncs(WorldTask.sortDic))
	UIItemList.StaticAlign(var_46_0, var_46_0:GetChild(0), #var_46_1, function(arg_48_0, arg_48_1, arg_48_2)
		if arg_48_0 == UIItemList.EventUpdate then
			local var_48_0 = var_46_1[arg_48_1 + 1]

			self.wsTasks[arg_48_1 + 1] = self.wsTasks[arg_48_1 + 1] or WSPortTask.New(arg_48_2)

			self.wsTasks[arg_48_1 + 1]:Setup(var_46_1[arg_48_1 + 1])
			onButton(self, self.wsTasks[arg_48_1 + 1].btnInactive, function()
				self:emit(WorldPortMediator.OnAccepetTask, var_48_0, self.port.id)
			end, SFX_PANEL)
			onButton(self, self.wsTasks[arg_48_1 + 1].btnOnGoing, function()
				self:showTaskWindow(var_48_0)
			end, SFX_PANEL)
			onButton(self, self.wsTasks[arg_48_1 + 1].btnFinished, function()
				self:emit(WorldPortMediator.OnSubmitTask, var_48_0)
			end, SFX_PANEL)

			self.wsTasks[arg_48_1 + 1].onDrop = function(arg_52_0)
				self:emit(WorldPortLayer.ON_DROP, arg_52_0)
			end
		end
	end)
	setActive(self.rtTasks:Find("frame/empty"), #var_46_1 == 0)
end

function WorldPortLayer:DisposeTasks()
	_.each(self.wsTasks, function(arg_54_0)
		arg_54_0:Dispose()
	end)

	self.wsTasks = {}
end

function WorldPortLayer:UpdateGoods()
	self.dirtyFlags[WorldPortLayer.PageShop] = false

	local var_55_0 = self.rtShop:Find("frame/scrollview/view")
	local var_55_1 = underscore.to_array(self.port.goods)

	table.sort(var_55_1, CompareFuncs({
		function(arg_56_0)
			return -arg_56_0.config.priority
		end,
		function(arg_57_0)
			return arg_57_0.id
		end
	}))
	UIItemList.StaticAlign(var_55_0, var_55_0:GetChild(0), #var_55_1, function(arg_58_0, arg_58_1, arg_58_2)
		arg_58_1 = arg_58_1 + 1

		if arg_58_0 == UIItemList.EventUpdate then
			local var_58_0 = var_55_1[arg_58_1]

			self.wsGoods[arg_58_1] = self.wsGoods[arg_58_1] or WSPortGoods.New(arg_58_2)

			self.wsGoods[arg_58_1]:Setup(var_55_1[arg_58_1])
			onButton(self, self.wsGoods[arg_58_1].transform, function()
				if var_58_0.count > 0 then
					pg.MsgboxMgr.GetInstance():ShowMsgBox({
						yesText = "text_buy",
						type = MSGBOX_TYPE_SINGLE_ITEM,
						drop = var_58_0.item,
						onYes = function()
							self:emit(WorldPortMediator.OnBuyGoods, var_58_0)
						end
					})
				end
			end, SFX_PANEL)
		end
	end)
end

function WorldPortLayer:DisposeGoods()
	_.each(self.wsGoods, function(arg_62_0)
		arg_62_0:Dispose()
	end)

	self.wsGoods = {}
end

function WorldPortLayer:UpdateNShopPorts()
	self.dirtyFlags[WorldPortLayer.PageNShop] = false

	local var_63_0 = underscore.keys(self.nGoodsPortDic)

	table.sort(var_63_0)

	for iter_63_0, iter_63_1 in ipairs(var_63_0) do
		if not self.poolTplPort[iter_63_0] then
			table.insert(self.poolTplPort, cloneTplTo(self.tplPort, self.containerPort))
		end

		local var_63_1 = self.poolTplPort[iter_63_0]

		setText(self.poolTplPort[iter_63_0]:Find("Text"), pg.world_port_data[iter_63_1].name)
		setActive(var_63_1:Find("tip"), self.atlas.markPortDic.newGoods[iter_63_1])
		onToggle(self, var_63_1, function(arg_64_0)
			if arg_64_0 then
				if self.nShopPortId == iter_63_1 then
					return
				end

				setActive(var_63_1:Find("tip"), false)
				self.atlas:UpdatePortMarkNShop(iter_63_1, false)
				self:UpdateNShopTip()
				self:UpdateNShopGoods(iter_63_1)
				self.shopPurchase:setShop(self.nGoodsPortDic[self.nShopPortId])
				self.shopPurchase:Reset()
			end
		end, SFX_PANEL)
		triggerToggle(var_63_1, iter_63_1 == self.port.id)
	end
end

function WorldPortLayer:UpdateNShopGoods(arg_65_1)
	self.nShopPortId = arg_65_1

	local var_65_0 = self.atlas:GetPressingUnlockCount()
	local var_65_1 = self.atlas:GetPressingUnlockRecordCount(arg_65_1)
	local var_65_2 = {}

	for iter_65_0, iter_65_1 in ipairs(self.nGoodsPortDic[arg_65_1]) do
		local var_65_3 = iter_65_1:getConfig("unlock_num")

		var_65_2[var_65_3] = var_65_2[var_65_3] or {}

		table.insert(var_65_2[var_65_3], iter_65_1)
	end

	self.rtNGoodsDic = {}

	local var_65_4 = underscore.keys(var_65_2)

	table.sort(var_65_4)
	UIItemList.StaticAlign(self.rtNGoodsContainer, self.rtNGoodsContainer:Find("group"), #var_65_4, function(arg_66_0, arg_66_1, arg_66_2)
		arg_66_1 = arg_66_1 + 1

		if arg_66_0 == UIItemList.EventUpdate then
			local var_66_0 = var_65_4[arg_66_1]

			setActive(arg_66_2:Find("title"), arg_66_1 > 1)
			setText(arg_66_2:Find("title/other/Text"), i18n("world_instruction_port_goods_locked"))
			setText(arg_66_2:Find("title/other/progress"), math.min(var_65_0, var_66_0) .. "/" .. var_66_0)

			local var_66_1 = arg_66_2:Find("container")

			UIItemList.StaticAlign(var_66_1, var_66_1:Find("item_tpl"), #var_65_2[var_66_0], function(arg_67_0, arg_67_1, arg_67_2)
				arg_67_1 = arg_67_1 + 1

				if arg_67_0 == UIItemList.EventUpdate then
					local var_67_0 = var_65_2[var_66_0][arg_67_1]

					self.rtNGoodsDic[var_65_2[var_66_0][arg_67_1].id] = arg_67_2

					local var_67_1 = var_67_0:getDropInfo()

					updateDrop(arg_67_2:Find("IconTpl"), var_67_1)
					setText(arg_67_2:Find("name_mask/name"), shortenString(var_67_1:getConfig("name"), 6))

					local var_67_2 = var_67_0:GetPriceInfo()

					GetImageSpriteFromAtlasAsync(var_67_2:getIcon(), "", arg_67_2:Find("consume/contain/icon"), false)
					setText(arg_67_2:Find("consume/contain/Text"), var_67_2.count)
					setText(arg_67_2:Find("count_contain/count"), var_67_0:GetPurchasableCnt() .. "/" .. var_67_0:GetLimitGoodCount())
					setText(arg_67_2:Find("count_contain/label"), i18n("activity_shop_exchange_count"))
					setText(arg_67_2:Find("mask/tag/sellout_tag"), i18n("word_sell_out"))
					setActive(arg_67_2:Find("mask"), not var_67_0:canPurchase())
					setText(arg_67_2:Find("lock/Image/Text"), i18n("word_sell_lock"))
					setActive(arg_67_2:Find("lock"), var_65_0 < var_66_0)
					setActive(arg_67_2:Find("new"), var_67_0.buyCount == 0 and var_65_1 < var_66_0 and var_66_0 <= var_65_0)

					local var_67_3 = self.shopPurchase:isInShoppingCart(var_67_0.id)

					setActive(arg_67_2:Find("select"), var_65_0 >= var_66_0 and self.shopPurchase:IsOn())
					setActive(arg_67_2:Find("select/on"), var_67_3)
					onButton(self, arg_67_2, function()
						if self.shopPurchase:IsOn() then
							self.shopPurchase:updateShoppingCart(var_67_0, function()
								local var_69_0 = self.shopPurchase:isInShoppingCart(var_67_0.id)

								setActive(arg_67_2:Find("select/on"), var_69_0)

								if var_69_0 then
									setText(arg_67_2:Find("count_contain/count"), string.format("%d/%d", self.shopPurchase:getGoodBuyCount(var_67_0.id), var_67_0:GetPurchasableCnt()))
									setText(arg_67_2:Find("count_contain/label"), i18n("world_shop_purchase_count"))
								else
									setText(arg_67_2:Find("count_contain/count"), var_67_0:GetPurchasableCnt() .. "/" .. var_67_0:GetLimitGoodCount())
									setText(arg_67_2:Find("count_contain/label"), i18n("activity_shop_exchange_count"))
								end
							end)

							return
						end

						;((var_67_0:GetLimitGoodCount() > 1 or nil) and (self.multiWindow or self.singleWindow)):ExecuteAction("Open", var_67_0, function(arg_70_0, arg_70_1)
							self:emit(WorldPortMediator.OnBuyNShopGoods, {
								[arg_70_0.id] = {
									vo = arg_70_0,
									buyCount = arg_70_1
								}
							})
						end)
					end, SFX_PANEL)
				end
			end)
		end
	end)
	self.atlas:SetPressingUnlockRecordCount(arg_65_1, var_65_0)
end

function WorldPortLayer:OnUpdateMoneyCount(arg_71_1, arg_71_2, arg_71_3)
	if not arg_71_1 or arg_71_3.id == WorldItem.PortMoneyId then
		local var_71_0 = self.inventory:GetItemCount(WorldItem.PortMoneyId)

		setText(self.rtShop:Find("quick_count/value"), var_71_0)
		setText(self.rtNShopRes:Find("Text"), var_71_0)
	end
end

function WorldPortLayer:UpdateRefreshTime(arg_72_1)
	setText(self.cdTF:Find("Text"), pg.TimeMgr.GetInstance():DescCDTime(arg_72_1))
end

function WorldPortLayer:UpdateCDTip()
	setActive(self.cdTF, #self.port.goods > 0 and not self.port:IsTempPort())
	setActive(self.emptyTF, #self.port.goods == 0)

	if not nowWorld():UsePortNShop() then
		setActive(self.btnSupply:Find("new"), nowWorld():GetAtlas().markPortDic.goods[self.port.id])
	end
end

function WorldPortLayer:UpdateTaskTip()
	setActive(self.btnOperation:Find("new"), false)
end

function WorldPortLayer:UpdateNShopTip()
	if nowWorld():UsePortNShop() then
		setActive(self.btnSupply:Find("new"), self.atlas:GetAnyPortMarkNShop())
	end
end

function WorldPortLayer:showTaskWindow(arg_76_1)
	local var_76_0 = self.rtTaskWindow:Find("main_window/left_panel")

	setActive(var_76_0:Find("bg"), arg_76_1:IsSpecialType())

	if #arg_76_1.config.rare_task_icon > 0 then
		GetImageSpriteFromAtlasAsync("shipyardicon/" .. arg_76_1.config.rare_task_icon, "", var_76_0:Find("card"), true)
	else
		GetImageSpriteFromAtlasAsync("ui/worldportui_atlas", "nobody", var_76_0:Find("card"), true)
	end

	local var_76_1 = self.rtTaskWindow:Find("main_window/right_panel")

	setText(var_76_1:Find("title/Text"), arg_76_1.config.name)
	setText(var_76_1:Find("content/desc"), arg_76_1.config.rare_task_text)
	setText(var_76_1:Find("content/slider_progress/Text"), arg_76_1:getProgress() .. "/" .. arg_76_1:getMaxProgress())
	setSlider(var_76_1:Find("content/slider"), 0, arg_76_1:getMaxProgress(), arg_76_1:getProgress())

	local var_76_2 = var_76_1:Find("content/item_tpl")
	local var_76_3 = var_76_1:Find("content/award_bg/panel/content")
	local var_76_4 = arg_76_1.config.show

	removeAllChildren(var_76_3)

	for iter_76_0, iter_76_1 in ipairs(var_76_4) do
		local var_76_5 = cloneTplTo(var_76_2, var_76_3)
		local var_76_6 = {
			type = iter_76_1[1],
			id = iter_76_1[2],
			count = iter_76_1[3]
		}

		updateDrop(var_76_5, var_76_6)
		onButton(self, var_76_5, function()
			self:emit(WorldPortLayer.ON_DROP, var_76_6)
		end, SFX_PANEL)
		setActive(var_76_5, true)
	end

	setActive(var_76_2, false)
	setActive(var_76_1:Find("content/award_bg/arror"), #var_76_4 > 3)
	onButton(self, var_76_1:Find("btn_close"), function()
		self:hideTaskWindow()
	end, SFX_CANCEL)
	onButton(self, self.rtTaskWindow:Find("bg"), function()
		self:hideTaskWindow()
	end, SFX_CANCEL)
	onButton(self, var_76_1:Find("btn_go"), function()
		self:hideTaskWindow()
		self:emit(WorldPortMediator.OnTaskGoto, arg_76_1.id)
	end, SFX_PANEL)
	setButtonEnabled(var_76_1:Find("btn_go"), arg_76_1:GetFollowingAreaId() or arg_76_1:GetFollowingEntrance())
	setActive(self.rtTaskWindow, true)
	pg.UIMgr.GetInstance():BlurPanel(self.rtTaskWindow)
end

function WorldPortLayer:hideTaskWindow()
	setActive(self.rtTaskWindow, false)
	pg.UIMgr.GetInstance():UnOverlayPanel(self.rtTaskWindow, self._tf)
end

return WorldPortLayer
