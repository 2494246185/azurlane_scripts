local WorldStaminaManager = class("WorldStaminaManager", import("...BaseEntity"))

WorldStaminaManager.Fields = {
	staminaExchangeTimes = "number",
	stamina = "number",
	staminaExtra = "number",
	transform = "userdata",
	staminaLastRecoverTime = "number",
	preSelectIndex = "number",
	updateTimer = "table",
	requestUI = "table",
	UIMain = "userdata"
}
WorldStaminaManager.EventUpdateStamina = "WorldStaminaManager.EventUpdateStamina"

function WorldStaminaManager:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("worldStamina", AutoLoader)
end

function WorldStaminaManager:Build()
	pg.DelegateInfo.New(self)

	self.UIMain = pg.UIMgr.GetInstance().OverlayMain
	self.requestUI = self:GetLoader():GetPrefab("ui/WorldStaminaRecoverUI", "", true, function(arg_3_0)
		self.transform = tf(arg_3_0)

		setParent(self.transform, self.UIMain, false)
		setActive(self.transform, false)
		onButton(self, self.transform:Find("bg"), function()
			self:Hide()
		end, SFX_CANCEL)
		onButton(self, self.transform:Find("window/top/btnBack"), function()
			self:Hide()
		end, SFX_CANCEL)
		onButton(self, self.transform:Find("window/button_container/custom_button_2"), function()
			self:Hide()
		end, SFX_CANCEL)
	end)
end

function WorldStaminaManager:Setup(arg_7_1)
	self.stamina = arg_7_1[1]
	self.staminaExtra = arg_7_1[2]
	self.staminaLastRecoverTime = arg_7_1[3]
	self.staminaExchangeTimes = arg_7_1[4]

	if not self.updateTimer then
		self.updateTimer = Timer.New(function()
			self:UpdateStamina()
		end, 1, -1)

		self.updateTimer:Start()
		self.updateTimer.func()
	end
end

function WorldStaminaManager:Dispose()
	pg.DelegateInfo.Dispose(self)

	if self.updateTimer then
		self.updateTimer:Stop()
	end

	if self.requestUI then
		self:GetLoader():CancelRequest(self.requestUI)

		self.requestUI = nil
	end

	self:Clear()
end

function WorldStaminaManager:Reset()
	self.stamina = self:GetMaxStamina()
end

function WorldStaminaManager:ChangeStamina(arg_11_1, arg_11_2)
	self.stamina = arg_11_1
	self.staminaExtra = arg_11_2

	self:DispatchEvent(WorldStaminaManager.EventUpdateStamina)
end

function WorldStaminaManager:UpdateStamina(arg_12_1)
	local var_12_0 = math.floor((pg.TimeMgr.GetInstance():GetServerTime() - self.staminaLastRecoverTime) / pg.gameset.world_movepower_recovery_interval.key_value)

	if var_12_0 > 0 then
		self.staminaLastRecoverTime = self.staminaLastRecoverTime + var_12_0 * pg.gameset.world_movepower_recovery_interval.key_value

		if self.stamina < self:GetMaxStamina() then
			self.stamina = math.min(self.stamina + var_12_0, self:GetMaxStamina())

			self:DispatchEvent(WorldStaminaManager.EventUpdateStamina)
		end
	end
end

function WorldStaminaManager:CheckUpdateShow()
	if self:IsShowing() then
		self:Show()
	end
end

function WorldStaminaManager:Show()
	local var_14_0 = self.transform:Find("window/world_stamina_panel")

	setText(var_14_0:Find("content/tip_bg/tip"), i18n("world_stamina_recover", (string.format("%.2d:%.2d:%.2d", math.floor(pg.gameset.world_movepower_recovery_interval.key_value / 3600), math.floor(pg.gameset.world_movepower_recovery_interval.key_value % 3600 / 60), pg.gameset.world_movepower_recovery_interval.key_value % 60))))
	setText(var_14_0:Find("content/tip_bg/stamina/value"), self:GetTotalStamina())

	local var_14_1 = var_14_0:Find("content/item_list")
	local var_14_2 = var_14_0:Find("item")

	setActive(var_14_2, false)

	local var_14_3 = self.transform:Find("window/button_container/custom_button_1")

	removeAllChildren(var_14_1)

	local var_14_4 = self:GetExchangeItems()

	for iter_14_0, iter_14_1 in ipairs(var_14_4) do
		local var_14_5 = cloneTplTo(var_14_2, var_14_1)

		updateDrop(var_14_5:Find("IconTpl"), iter_14_1.drop)
		setText(var_14_5:Find("IconTpl/icon_bg/count"), (iter_14_1.drop.count or nil) and (iter_14_1.drop.count or ""))
		setText(var_14_5:Find("name/Text"), shortenString(getText(var_14_5:Find("IconTpl/name")), 5))
		onToggle(self, var_14_5, function(arg_15_0)
			if arg_15_0 then
				self.preSelectIndex = iter_14_0

				if iter_14_0 > 1 then
					setText(var_14_0:Find("content/Text"), i18n("world_stamina_text2", iter_14_1.name, iter_14_1.stamina))
					onButton(self, var_14_3, function()
						if iter_14_1.drop.count == 0 then
							pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_item_1"))
						else
							local var_16_0 = nowWorld()
							local var_16_1 = {}
							local var_16_2 = pg.TimeMgr.GetInstance():CurrentSTimeDesc("%Y/%m/%d")

							if var_16_0:CheckResetProgress() and PlayerPrefs.GetString("world_stamina_reset_tip", "") ~= var_16_2 and var_16_0:GetResetWaitingTime() < 259200 and self:GetTotalStamina() + iter_14_1.stamina > self:GetMaxStamina() then
								PlayerPrefs.SetString("world_stamina_reset_tip", var_16_2)
								table.insert(var_16_1, function(arg_17_0)
									pg.MsgboxMgr.GetInstance():ShowMsgBox({
										content = i18n("world_stamina_resetwarning", self:GetMaxStamina()),
										onYes = arg_17_0
									})
								end)
							end

							seriesAsync(var_16_1, function()
								pg.m02:sendNotification(GAME.WORLD_ITEM_USE, {
									count = 1,
									itemID = iter_14_1.drop.id,
									args = {}
								})
							end)
						end
					end, SFX_CONFIRM)
				elseif iter_14_0 == 1 then
					setText(var_14_0:Find("content/Text"), i18n("world_stamina_text", iter_14_1.cost, iter_14_1.stamina, iter_14_1.times, iter_14_1.limit))
					onButton(self, var_14_3, function()
						if iter_14_1.drop.count < iter_14_1.cost then
							pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_oil"))
						elseif iter_14_1.times == 0 then
							pg.TipsMgr.GetInstance():ShowTips(i18n("buy_countLimit"))
						else
							local var_19_0 = nowWorld()
							local var_19_1 = {}
							local var_19_2 = pg.TimeMgr.GetInstance():CurrentSTimeDesc("%Y/%m/%d")

							if var_19_0:CheckResetProgress() and PlayerPrefs.GetString("world_stamina_reset_tip", "") ~= var_19_2 and var_19_0:GetResetWaitingTime() < 259200 and self:GetTotalStamina() + iter_14_1.stamina > self:GetMaxStamina() then
								PlayerPrefs.SetString("world_stamina_reset_tip", var_19_2)
								table.insert(var_19_1, function(arg_20_0)
									pg.MsgboxMgr.GetInstance():ShowMsgBox({
										content = i18n("world_stamina_resetwarning", self:GetMaxStamina()),
										onYes = arg_20_0
									})
								end)
							end

							seriesAsync(var_19_1, function()
								pg.m02:sendNotification(GAME.WORLD_STAMINA_EXCHANGE)
							end)
						end
					end, SFX_CONFIRM)
				end
			end
		end, SFX_PANEL)
	end

	if self.preSelectIndex then
		triggerToggle(var_14_1:GetChild(self.preSelectIndex - 1), true)
	else
		local var_14_7 = 1

		for iter_14_2 = 2, #var_14_4 do
			if var_14_4[iter_14_2].drop.count > 0 then
				var_14_7 = iter_14_2

				break
			end
		end

		triggerToggle(var_14_1:GetChild(var_14_7 - 1), true)
	end

	setActive(self.transform, true)
	pg.UIMgr.GetInstance():BlurPanel(self.transform)
end

function WorldStaminaManager:Hide()
	self.preSelectIndex = nil

	setActive(self.transform, false)
	pg.UIMgr.GetInstance():UnOverlayPanel(self.transform, self.UIMain)
end

function WorldStaminaManager:IsShowing()
	if IsNil(self.transform) then
		return false
	end

	return isActive(self.transform)
end

function WorldStaminaManager:GetStamina()
	return self.stamina
end

function WorldStaminaManager:GetMaxStamina()
	return pg.gameset.world_movepower_maxvalue.key_value
end

function WorldStaminaManager:GetExtraStamina()
	return self.staminaExtra
end

function WorldStaminaManager:GetTotalStamina()
	return self:GetStamina() + self:GetExtraStamina()
end

function WorldStaminaManager:GetStepStaminaCost()
	return pg.gameset.world_cell_cost_movepower.key_value
end

function WorldStaminaManager:GetMaxMoveStep()
	return math.floor(self:GetTotalStamina() / self:GetStepStaminaCost())
end

function WorldStaminaManager:ConsumeStamina(arg_30_1)
	self.staminaExtra = self.staminaExtra - arg_30_1

	if self.staminaExtra < 0 then
		self.stamina = self.stamina + self.staminaExtra
		self.staminaExtra = 0
	end

	assert(self.stamina >= 0, "out of stamina.")
	self:DispatchEvent(WorldStaminaManager.EventUpdateStamina)
end

function WorldStaminaManager:PlusStamina(arg_31_1)
	self.stamina = self.stamina + self.staminaExtra + arg_31_1
	self.staminaExtra = math.max(self.stamina - self:GetMaxStamina(), 0)
	self.stamina = math.min(self.stamina, self:GetMaxStamina())

	self:DispatchEvent(WorldStaminaManager.EventUpdateStamina)
end

function WorldStaminaManager:GetExchangeData()
	return pg.gameset.world_supply_value.description[math.min(#pg.gameset.world_supply_value.description, self.staminaExchangeTimes + 1)][1], pg.gameset.world_supply_price.description[math.min(#pg.gameset.world_supply_price.description, self.staminaExchangeTimes + 1)][3], #pg.gameset.world_supply_price.description - self.staminaExchangeTimes, #pg.gameset.world_supply_price.description
end

function WorldStaminaManager:GetExchangeItems()
	local var_33_0 = nowWorld():GetInventoryProxy()
	local var_33_1, var_33_2, var_33_3, var_33_4 = self:GetExchangeData()
	local var_33_5 = {}
	local var_33_6 = {}
	local var_33_7 = {
		id = PlayerConst.ResOil,
		type = DROP_TYPE_RESOURCE
	}

	var_33_7.count = getProxy(PlayerProxy):getRawData().oil
	var_33_6.drop = Drop.New(var_33_7)
	var_33_6.cost = var_33_2
	var_33_6.stamina = var_33_1
	var_33_6.times = var_33_3
	var_33_6.limit = var_33_4
	var_33_5[1] = var_33_6

	for iter_33_0, iter_33_1 in ipairs(pg.gameset.world_supply_itemlist.description) do
		local var_33_8 = Drop.New({
			type = DROP_TYPE_WORLD_ITEM,
			id = iter_33_1,
			count = var_33_0:GetItemCount(iter_33_1)
		})
		local var_33_10 = {
			cost = 1,
			drop = var_33_8,
			name = var_33_8:getConfig("name")
		}

		var_33_10.stamina = var_33_8:getSubClass():getItemStaminaRecover()

		table.insert(var_33_5, var_33_10)
	end

	return var_33_5
end

function WorldStaminaManager:ExchangeStamina(arg_34_1, arg_34_2)
	self.stamina = self.stamina + arg_34_1

	if arg_34_2 then
		self.staminaExchangeTimes = self.staminaExchangeTimes + 1
	end

	self:DispatchEvent(WorldStaminaManager.EventUpdateStamina)
	self:CheckUpdateShow()
end

function WorldStaminaManager:GetDisplayStanima()
	return self:GetTotalStamina()
end

return WorldStaminaManager
