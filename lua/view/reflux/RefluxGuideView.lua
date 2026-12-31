local RefluxGuideView = class("RefluxGuideView", import("..base.BaseSubView"))

RefluxGuideView.MODE = {
	EXERCISE = "exercise",
	MINIGAME = "minigame",
	TECHNOLOGY = "technology",
	BUILD_LIMIT = "build_limit",
	CRUISE = "cruise",
	BUILD = "build",
	EQUIPMENT = "equipment",
	MAIN = "main",
	DAILY_BATTLE = "daily_battle",
	WORLD = "world",
	SKIN_SHOP = "skin_shop",
	TRADE = "trade",
	NAVAL_ACADEMY = "naval_academy"
}

function RefluxGuideView:getUIName()
	return "RefluxGuideUI"
end

function RefluxGuideView:OnLoaded()
	return
end

function RefluxGuideView:OnInit()
	self:BindMode(RefluxGuideView.MODE.DAILY_BATTLE, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.DAILYLEVEL)
	end)
	self:BindMode(RefluxGuideView.MODE.BUILD_LIMIT, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.GETBOAT, {
			page = BuildShipScene.PAGE_BUILD
		})
	end)
	self:BindMode(RefluxGuideView.MODE.BUILD, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.GETBOAT, {
			page = BuildShipScene.PAGE_BUILD
		})
	end)

	local var_3_0 = getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_BUILDSHIP_1)
	local var_3_1 = #var_3_0 > 0

	setActive(self:GetModeTF(RefluxGuideView.MODE.BUILD_LIMIT), #var_3_0 > 0)
	setActive(self:GetModeTF(RefluxGuideView.MODE.BUILD), not var_3_1)

	if var_3_1 then
		local var_3_2 = var_3_0[1]:getConfig("config_client").buildship_tip

		setText(self:GetModeTF(RefluxGuideView.MODE.BUILD_LIMIT):Find("desc/Text"), var_3_2 and HXSet.hxLan(var_3_2) or "")
	end

	self:BindMode(RefluxGuideView.MODE.TRADE, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.NEW_SHOP, {
			type = ShopConst.SHOP_TYPE.CHARGE,
			warp = ChargeScene.TYPE_DIAMOND
		})
	end)
	self:BindMode(RefluxGuideView.MODE.SKIN_SHOP, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.SKINSHOP)
	end)

	local var_3_3 = getProxy(PlayerProxy)
	local var_3_4 = var_3_3:getRawData()
	local var_3_5 = var_3_4:getCardById(VipCard.MONTH)
	local var_3_6 = var_3_5 and not var_3_5:isExpire()

	setActive(self:GetModeTF(RefluxGuideView.MODE.TRADE), not var_3_3)
	setActive(self:GetModeTF(RefluxGuideView.MODE.SKIN_SHOP), var_3_6)
	self:BindMode(RefluxGuideView.MODE.EXERCISE, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.MILITARYEXERCISE)
	end)
	self:BindMode(RefluxGuideView.MODE.TECHNOLOGY, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.TECHNOLOGY)
	end)

	local var_3_7 = var_3_4.level >= 60

	setActive(self:GetModeTF(RefluxGuideView.MODE.EXERCISE), not (var_3_4.level >= 60))
	setActive(self:GetModeTF(RefluxGuideView.MODE.TECHNOLOGY), var_3_7)
	self:BindMode(RefluxGuideView.MODE.MINIGAME, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.GAME_HALL)
	end)
	self:BindMode(RefluxGuideView.MODE.EQUIPMENT, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.EQUIPMENT_TRANSFORM)
	end)
	setActive(self:GetModeTF(RefluxGuideView.MODE.MINIGAME), not var_3_7)
	setActive(self:GetModeTF(RefluxGuideView.MODE.EQUIPMENT), var_3_7)
	self:BindMode(RefluxGuideView.MODE.CRUISE, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.CRUSING)
	end)
	self:BindMode(RefluxGuideView.MODE.NAVAL_ACADEMY, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.NAVALTACTICS)
	end)
	self:BindMode(RefluxGuideView.MODE.MAIN, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.LEVEL)
	end)
	self:BindMode(RefluxGuideView.MODE.WORLD, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.WORLD)
	end)
	setActive(self:GetModeTF(RefluxGuideView.MODE.MAIN), not var_3_7)
	setActive(self:GetModeTF(RefluxGuideView.MODE.WORLD), var_3_7)
end

function RefluxGuideView:GetModeTF(arg_17_1)
	return self.uiModeContainer:Find(tostring(arg_17_1))
end

function RefluxGuideView:BindMode(arg_18_1, arg_18_2)
	local var_18_0 = arg_18_1 == RefluxGuideView.MODE.DAILY_BATTLE
	local var_18_1 = self:GetModeTF(arg_18_1)

	setActive(var_18_1:Find("title"), arg_18_1 == RefluxGuideView.MODE.DAILY_BATTLE)

	if var_18_0 then
		setText(var_18_1:Find("title/Text"), i18n("guide_" .. arg_18_1 .. "_subtitle"))
	end

	setText(var_18_1:Find("desc/Text"), i18n("guide_" .. arg_18_1 .. "_tips"))
	onButton(self, var_18_1:Find("go"), arg_18_2, SFX_PANEL)
end

function RefluxGuideView:OnDestroy()
	return
end

function RefluxGuideView:updateOutline()
	return
end

return RefluxGuideView
