local WorldResource = class("WorldResource", import("view.base.BaseSubView"))

WorldResource.Listeners = {
	onUpdateInventory = "OnUpdateInventory",
	onUpdateActivate = "OnUpdateActivate",
	onUpdateStamina = "OnUpdateStamina",
	onBossProgressUpdate = "OnBossProgressUpdate"
}

function WorldResource:getUIName()
	return "WorldResPanel"
end

function WorldResource:OnInit()
	for iter_2_0, iter_2_1 in pairs(WorldResource.Listeners) do
		self[iter_2_0] = function(...)
			WorldResource[iter_2_1](self, ...)
		end
	end

	local var_2_0 = nowWorld()

	self.stamina = self._tf:Find("res/stamina")

	onButton(self, self.stamina, function()
		var_2_0.staminaMgr:Show()
	end, SFX_PANEL)

	self.oil = self._tf:Find("res/oil")

	onButton(self, self.oil, function()
		local var_5_0 = ShoppingStreet.getRiseShopId(ShopArgs.BuyOil, self.player.buyOilCount)

		if not var_5_0 then
			pg.TipsMgr.GetInstance():ShowTips(i18n("common_today_buy_limit"))

			return
		end

		local var_5_1 = ShopConst.GetShopConfig(var_5_0)
		local var_5_2 = var_5_1.num

		if var_5_1.num == -1 and var_5_1.genre == ShopArgs.BuyOil then
			var_5_2 = ShopArgs.getOilByLevel(self.player.level)
		end

		if pg.gameset.buy_oil_limit.key_value > self.player.buyOilCount then
			pg.MsgboxMgr.GetInstance():ShowMsgBox({
				type = MSGBOX_TYPE_SINGLE_ITEM,
				content = i18n("oil_buy_tip", var_5_1.resource_num, var_5_2, self.player.buyOilCount),
				drop = {
					id = 2,
					type = DROP_TYPE_RESOURCE,
					count = var_5_2
				},
				onYes = function()
					pg.m02:sendNotification(GAME.SHOPPING, {
						isQuickShopping = true,
						count = 1,
						id = var_5_0
					})
				end
			})
		else
			pg.MsgboxMgr.GetInstance():ShowMsgBox({
				type = MSGBOX_TYPE_HELP,
				helps = i18n("help_oil_buy_limit"),
				custom = {
					{
						text = "text_iknow",
						sound = SFX_CANCEL
					}
				}
			})
		end
	end, SFX_PANEL)

	self.Whuobi = self._tf:Find("res/Whuobi")

	onButton(self, self.Whuobi, function()
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_SINGLE_ITEM,
			drop = Drop.New({
				type = DROP_TYPE_WORLD_ITEM,
				id = WorldItem.MoneyId
			})
		})
	end, SFX_PANEL)

	self.bossProgress = self._tf:Find("res/boss_progress")

	onButton(self, self.bossProgress, function()
		local var_8_0 = WorldBossConst.GetCurrBossItemInfo()
		local var_8_1 = WorldBossConst.CanUnlockCurrBoss()

		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			hideNo = true,
			type = MSGBOX_TYPE_DROP_ITEM,
			name = var_8_0.name,
			content = var_8_0.display,
			iconPath = var_8_0.icon,
			frame = var_8_0.rarity,
			yesText = i18n("common_go_to_analyze"),
			yesGray = not var_8_1,
			onYes = function()
				if var_8_1 then
					if var_2_0:GetBossProxy():IsOpen() then
						pg.m02:sendNotification(GAME.GO_SCENE, SCENE.WORLDBOSS)

						goto label_9_0
					end
				end

				pg.TipsMgr.GetInstance():ShowTips(i18n("world_boss_progress_no_enough"))
				pg.MsgboxMgr.GetInstance():hide()

				::label_9_0::
			end
		})
	end, SFX_PANEL)

	if var_2_0:GetActiveMap() then
		self:setStaminaMgr(var_2_0.staminaMgr)
	else
		self.atlas = var_2_0:GetAtlas()

		self.atlas:AddListener(WorldAtlas.EventUpdateActiveMap, self.onUpdateActivate)
		setActive(self.stamina, false)
	end

	self:setWorldInventory(var_2_0:GetInventoryProxy())
	self:SetWorldBossRes(var_2_0:GetBossProxy())
end

function WorldResource:setPlayer(arg_10_1)
	assert(isa(arg_10_1, Player), "should be an instance of Player")

	self.player = arg_10_1

	setText(self.oil:Find("max_value"), "MAX:" .. pg.user_level[arg_10_1.level].max_oil)
	setText(self.oil:Find("value"), arg_10_1.oil)
end

function WorldResource:OnUpdateActivate()
	self:setStaminaMgr(nowWorld().staminaMgr)
	self.atlas:RemoveListener(WorldAtlas.EventUpdateActiveMap, self.onUpdateActivate)
end

function WorldResource:setStaminaMgr(arg_12_1)
	self.staminaMgr = arg_12_1

	setText(self.stamina:Find("max_value"), "MAX:" .. arg_12_1:GetMaxStamina())
	self.staminaMgr:AddListener(WorldStaminaManager.EventUpdateStamina, self.onUpdateStamina)
	self:OnUpdateStamina()
	setActive(self.stamina, true)
end

function WorldResource:setWorldInventory(arg_13_1)
	self.inventoryProxy = arg_13_1

	self.inventoryProxy:AddListener(WorldInventoryProxy.EventUpdateItem, self.onUpdateInventory)
	self:OnUpdateInventory()
end

function WorldResource:OnUpdateStamina()
	setText(self.stamina:Find("value"), self.staminaMgr:GetDisplayStanima())
end

function WorldResource:OnUpdateInventory(arg_15_1, arg_15_2, arg_15_3)
	if not arg_15_1 or arg_15_1 == WorldInventoryProxy.EventUpdateItem and arg_15_3.id == WorldItem.MoneyId then
		setText(self.Whuobi:Find("value"), self.inventoryProxy:GetItemCount(WorldItem.MoneyId))
	end
end

function WorldResource:SetWorldBossRes(arg_16_1)
	self.worldBossProxy = arg_16_1

	self.worldBossProxy:AddListener(WorldBossProxy.EventUnlockProgressUpdated, self.onBossProgressUpdate)
	self:OnBossProgressUpdate()
end

function WorldResource:OnBossProgressUpdate()
	local var_17_0 = WorldBossConst.GetCurrBossItemProgress()
	local var_17_1, var_17_2, var_17_3 = WorldBossConst.GetCurrBossItemCapacity()
	local var_17_4, var_17_5 = WorldBossConst.GetCurrBossConsume()
	local var_17_6 = self.bossProgress:Find("value")
	local var_17_7 = self.bossProgress:Find("max_value")
	local var_17_8

	if var_17_3 <= var_17_2 then
		var_17_8 = COLOR_GREY or COLOR_WHITE
	end

	setText(var_17_6, "<color=" .. var_17_8 .. ">" .. var_17_0 .. "/" .. var_17_5 .. "</color>")
	setText(var_17_7, "<color=" .. var_17_8 .. ">DAILY:" .. var_17_2 .. "/" .. var_17_3 .. "</color>")
	setActive(self.bossProgress, nowWorld():IsSystemOpen(WorldConst.SystemWorldBoss))
end

function WorldResource:OnDestroy()
	if self.staminaMgr then
		self.staminaMgr:RemoveListener(WorldStaminaManager.EventUpdateStamina, self.onUpdateStamina)
	else
		self.atlas:RemoveListener(WorldAtlas.EventUpdateActiveMap, self.onUpdateActivate)
	end

	self.inventoryProxy:RemoveListener(WorldInventoryProxy.EventUpdateItem, self.onUpdateInventory)
	self.worldBossProxy:RemoveListener(WorldBossProxy.EventUnlockProgressUpdated, self.onBossProgressUpdate)

	if self.requestUI then
		self._loader:Cancel(self.requestUI)

		self.requestUI = nil
	end
end

return WorldResource
