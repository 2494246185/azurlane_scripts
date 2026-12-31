local PlayerVitaeMediator = class("PlayerVitaeMediator", import("..base.ContextMediator"))

PlayerVitaeMediator.CHANGE_SKIN = "PlayerVitaeMediator:CHANGE_SKIN"
PlayerVitaeMediator.ON_ATTIRE = "PlayerVitaeMediator:ON_ATTIRE"
PlayerVitaeMediator.CHANGE_MANIFESTO = "PlayerVitaeMediator:CHANGE_MANIFESTO"
PlayerVitaeMediator.ON_CHANGE_PLAYER_NAME = "PlayerVitaeMediator:ON_CHANGE_PLAYER_NAME"
PlayerVitaeMediator.CHANGE_PAINTS = "PlayerVitaeMediator:CHANGE_PAINTS"
PlayerVitaeMediator.CHANGE_PAINT = "PlayerVitaeMediator:CHANGE_PAINT"
PlayerVitaeMediator.CHANGE_RANDOM_SETTING = "PlayerVitaeMediator:CHANGE_RANDOM_SETTING"
PlayerVitaeMediator.GO_SCENE = "PlayerVitaeMediator:GO_SCENE"
PlayerVitaeMediator.ON_SWITCH_RANDOM_FLAG_SHIP_BTN = "PlayerVitaeMediator:ON_SWITCH_RANDOM_FLAG_SHIP_BTN"
PlayerVitaeMediator.OPEN_CRYPTOLALIA = "PlayerVitaeMediator:OPEN_CRYPTOLALIA"
PlayerVitaeMediator.ON_SEL_EDUCATE_CHAR = "PlayerVitaeMediator:ON_SEL_EDUCATE_CHAR"
PlayerVitaeMediator.ON_SEL_CG_CHAR = "PlayerVitaeMediator:ON_SEL_CG_CHAR"
PlayerVitaeMediator.ON_GET_LOVE_LETTER_MAIL = "PlayerVitaeMediator.ON_GET_LOVE_LETTER_MAIL"

function PlayerVitaeMediator:register()
	self:bind(PlayerVitaeMediator.ON_SEL_EDUCATE_CHAR, function(arg_2_0)
		self:addSubLayers(Context.New({
			mediator = EducateCharDockMediator,
			viewComponent = EducateCharDockScene,
			data = {
				OnSelected = function(arg_3_0)
					self:sendNotification(GAME.CHANGE_EDUCATE, {
						id = arg_3_0
					})
				end
			}
		}))
	end)
	self:bind(PlayerVitaeMediator.ON_SEL_CG_CHAR, function(arg_4_0)
		self:addSubLayers(Context.New({
			mediator = CGPaintingCollectionMediator,
			viewComponent = CGPaintingCollectionScene,
			data = {
				OnSelected = function(arg_5_0)
					return
				end
			}
		}))
	end)
	self:bind(PlayerVitaeMediator.ON_GET_LOVE_LETTER_MAIL, function(arg_6_0, arg_6_1)
		self:sendNotification(GAME.ACCEPT_LOVE_LETTER_MAIL, {
			activity_id = arg_6_1
		})
	end)
	self:bind(PlayerVitaeMediator.OPEN_CRYPTOLALIA, function(arg_7_0, arg_7_1)
		self:sendNotification(GAME.GO_SCENE, SCENE.CRYPTOLALIA, {
			groupId = arg_7_1
		})
	end)
	self:bind(PlayerVitaeMediator.ON_SWITCH_RANDOM_FLAG_SHIP_BTN, function(arg_8_0, arg_8_1)
		self:sendNotification(GAME.RANDOM_FLAG_SHIP, {
			isOn = arg_8_1
		})
	end)
	self:bind(PlayerVitaeMediator.GO_SCENE, function(arg_9_0, arg_9_1, arg_9_2)
		self:sendNotification(GAME.GO_SCENE, arg_9_1, arg_9_2)
	end)
	self:bind(PlayerVitaeMediator.CHANGE_RANDOM_SETTING, function(arg_10_0, arg_10_1)
		self:sendNotification(GAME.CHANGE_RANDOM_SHIP_AND_SKIN_SETTING, arg_10_1)
	end)
	self:bind(PlayerVitaeMediator.CHANGE_SKIN, function(arg_11_0, arg_11_1)
		self:addSubLayers(Context.New({
			mediator = SwitchSkinMediator,
			viewComponent = SwitchSkinLayer,
			data = {
				shipVO = arg_11_1
			}
		}))
	end)
	self:bind(PlayerVitaeMediator.CHANGE_PAINTS, function(arg_12_0, arg_12_1, arg_12_2)
		self:sendNotification(GAME.CHANGE_PLAYER_ICON, {
			after = arg_12_1,
			callback = arg_12_2
		})
	end)
	self:bind(PlayerVitaeMediator.ON_CHANGE_PLAYER_NAME, function(arg_13_0, arg_13_1)
		self:sendNotification(GAME.CHANGE_PLAYER_NAME, {
			name = arg_13_1
		})
	end)
	self:bind(PlayerVitaeMediator.ON_ATTIRE, function()
		self:sendNotification(GAME.GO_SCENE, SCENE.ATTIRE)
	end)
	self:bind(PlayerVitaeMediator.CHANGE_MANIFESTO, function(arg_15_0, arg_15_1)
		self:sendNotification(GAME.CHANGE_PLAYER_MANIFESTO, {
			manifesto = arg_15_1
		})
	end)
	self:bind(PlayerVitaeMediator.CHANGE_PAINT, function(arg_16_0, arg_16_1)
		local var_16_0 = getProxy(PlayerProxy):getRawData()
		local var_16_1 = var_16_0:GetShipPhantomMarks()

		if arg_16_1 then
			table.removebyvalue(var_16_1, arg_16_1:GetShipPhantomMark())
		end

		self.contextData.showSelectCharacters = true

		local var_16_2, var_16_3 = PlayerVitaeShipsPage.GetSlotMaxCnt()

		self:addSubLayers(Context.New({
			viewComponent = PlayerVitaeDockyardScene,
			mediator = DockyardMediator,
			data = {
				callbackQuit = true,
				selectedMax = var_16_3,
				hideTagFlags = ShipStatus.TAG_HIDE_ADMIRAL,
				selectedIds = {},
				selectedMarks = var_16_1,
				ignoredIds = {},
				onSelected = function(arg_17_0, arg_17_1)
					self.contextData.showSelectCharacters = false

					self:sendNotification(GAME.CHANGE_PLAYER_ICON, {
						after = self:ReSortShipIds(var_16_0:GetShipPhantomMarks(), arg_17_0),
						callback = arg_17_1
					})
				end
			}
		}))
	end)
end

function PlayerVitaeMediator:ReSortShipIds(arg_18_1, arg_18_2)
	local var_18_0 = {}

	for iter_18_0, iter_18_1 in ipairs({
		{
			arg_18_1,
			-1
		},
		{
			arg_18_2,
			1
		}
	}) do
		local var_18_1, var_18_2 = unpack(iter_18_1)

		for iter_18_2, iter_18_3 in ipairs(var_18_1) do
			var_18_0[iter_18_3] = defaultValue(var_18_0[iter_18_3], 0) + var_18_2
		end
	end

	local var_18_3 = {}
	local var_18_4 = 1
	local var_18_5 = 1

	while #var_18_3 < #arg_18_2 do
		while var_18_4 <= #arg_18_1 and var_18_0[arg_18_1[var_18_4]] == 0 do
			table.insert(var_18_3, arg_18_1[var_18_4])

			var_18_4 = var_18_4 + 1
		end

		var_18_4 = var_18_4 + 1

		while var_18_5 <= #arg_18_2 and var_18_0[arg_18_2[var_18_5]] == 0 do
			var_18_5 = var_18_5 + 1
		end

		if arg_18_2[var_18_5] then
			table.insert(var_18_3, arg_18_2[var_18_5])

			var_18_5 = var_18_5 + 1
		end
	end

	return var_18_3
end

function PlayerVitaeMediator:listNotificationInterests()
	return {
		GAME.CHANGE_PLAYER_NAME_DONE,
		SetShipSkinCommand.SKIN_UPDATED,
		GAME.UPDATE_SKINCONFIG,
		GAME.CHANGE_PLAYER_ICON_DONE,
		PaintingGroupConst.NotifyPaintingDownloadFinish,
		GAME.CHANGE_EDUCATE_DONE,
		GAME.CLEAR_EDUCATE_TIP,
		GAME.CHANGE_SKIN_UPDATE,
		GAME.ACCEPT_LOVE_LETTER_MAIL_DONE,
		PlayerProxy.UPDATED
	}
end

function PlayerVitaeMediator:handleNotification(arg_20_1)
	local var_20_0 = arg_20_1:getName()
	local var_20_1 = arg_20_1:getBody()

	if var_20_0 == GAME.CHANGE_PLAYER_NAME_DONE then
		self.viewComponent:OnPlayerNameChange()
	elseif var_20_0 == SetShipSkinCommand.SKIN_UPDATED then
		self.viewComponent:OnShipSkinChanged(var_20_1.ship:GetShipPhantomMark())
	elseif var_20_0 == GAME.UPDATE_SKINCONFIG then
		self.viewComponent:ReloadPanting(var_20_1.skinId)
	elseif var_20_0 == GAME.CHANGE_PLAYER_ICON_DONE then
		self.viewComponent:RefreshShips()
	elseif var_20_0 == PaintingGroupConst.NotifyPaintingDownloadFinish then
		self.viewComponent:updateSwitchSkinBtnTag()

		if self.viewComponent.shipsPage and self.viewComponent.shipsPage:GetLoaded() then
			self.viewComponent.shipsPage:UpdateCardPaintingTag()
		end
	elseif var_20_0 == GAME.CHANGE_EDUCATE_DONE then
		self.viewComponent:UpdatePainting(true)

		if self.viewComponent.shipsPage and self.viewComponent.shipsPage:GetLoaded() then
			self.viewComponent.shipsPage:UpdateEducateChar()
		end
	elseif var_20_0 == GAME.CLEAR_EDUCATE_TIP then
		if self.viewComponent.shipsPage and self.viewComponent.shipsPage:GetLoaded() then
			self.viewComponent.shipsPage:UpdateEducateCharTrTip()
		end
	elseif var_20_0 == GAME.CHANGE_SKIN_UPDATE then
		self.viewComponent:OnShipSkinChanged(var_20_1)
		self.viewComponent:RefreshShips()
		self.viewComponent:UpdatePainting(true)
	elseif var_20_0 == GAME.ACCEPT_LOVE_LETTER_MAIL_DONE then
		if self.viewComponent.shipsPage and self.viewComponent.shipsPage:GetLoaded() then
			self.viewComponent.shipsPage:UpdateGetMailBtn()
		end
	elseif var_20_0 == PlayerProxy.UPDATED then
		self.viewComponent:RefreshShips()
	end
end

return PlayerVitaeMediator
