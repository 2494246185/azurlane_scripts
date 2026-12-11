local FormationSuggestionShipItem = class("FormationSuggestionShipItem", import("view.base.BasePanel"))

function FormationSuggestionShipItem:Ctor(arg_1_1, arg_1_2)
	self._go = arg_1_1.gameObject

	FormationSuggestionShipItem.super.Ctor(self, self._go)

	self._parentClass = arg_1_2

	self:attach(arg_1_2)
	self:Init()
end

function FormationSuggestionShipItem:Init()
	self.paintingDefaultAngle = self.uiPaintingTf.localEulerAngles
	self.UIlist = UIItemList.New(self.uiStartsTf, self.uiStartItem)

	setText(self.uiUnownedText, i18n("word_not_get"))
end

function FormationSuggestionShipItem:didEnter()
	return
end

function FormationSuggestionShipItem:SetData(arg_4_1, arg_4_2, arg_4_3)
	self.id = arg_4_1

	local var_4_0 = Ship.New({
		id = self.id,
		configId = pg.chapter_suggestion_char[self.id].char_id,
		level = pg.chapter_suggestion_char[self.id].char_lv
	})

	if pg.chapter_suggestion_char[self.id].remoulded == 1 then
		var_4_0.remoulded = true

		var_4_0:updateSkinId(var_4_0:getRemouldSkinId(), 0)
	end

	setScrollText(self.uiNameText, var_4_0:GetColorName())
	setText(self.uiLevelText, string.format("Lv.%s", var_4_0.level))

	local var_4_1 = pg.chapter_suggestion_char[self.id].star

	self.UIlist:make(function(arg_5_0, arg_5_1, arg_5_2)
		if arg_5_0 == UIItemList.EventUpdate then
			setActive(arg_5_2:Find("star"), arg_5_1 < var_4_1)
		end
	end)
	self.UIlist:align((var_4_0:getMaxStar()))
	self:GetLoader():GetPaintingPrefab({
		self.uiPaintingTf,
		var_4_0:getPainting(),
		"biandui",
		[6] = {
			skinID = var_4_0:getSkinId(),
			rotateZ = self.paintingDefaultAngle.z
		}
	}, true)

	local var_4_2 = var_4_0:rarity2bgPrint()

	GetImageSpriteFromAtlasAsync("bg/star_level_card_" .. var_4_2, "", self.uiRaryImage)

	local var_4_3, var_4_4 = var_4_0:GetFrameAndEffect(true)

	setRectShipCardFrame(self.uiFrameImage, var_4_2, var_4_3)
	setFrameEffect(self.uiEffectTf, var_4_4)
	setProposeMarkIcon(self.uiProposeTf, var_4_0)
	setImageSprite(self.uiTypeImage, LoadSprite("shiptype", shipType2print((var_4_0:getShipType()))))
	setActive(self.uiFlagGo, arg_4_2)

	if arg_4_2 then
		setImageSprite(self.uiFlagGo, LoadSprite("ui/formationsuggestionui_atlas", arg_4_3 and "main_ship_leading" or "main_ship_main"))
	end

	local var_4_5 = getProxy(BayProxy):findShipsByGroup(pg.ship_data_template[pg.chapter_suggestion_char[self.id].char_id].group_type)

	for iter_4_0 = #var_4_5, 1, -1 do
		if pg.chapter_suggestion_char[self.id].remoulded == 1 and not var_4_5[iter_4_0]:isRemoulded() then
			table.remove(var_4_5, iter_4_0)
		end
	end

	setActive(self.uiUnownedGo, not (#var_4_5 > 0))
end

function FormationSuggestionShipItem:willExit()
	self:GetLoader():RemoveInst(self.uiPaintingTf)
	self:detach()
end

return FormationSuggestionShipItem
