local DockyardShipItem = class("DockyardShipItem")

DockyardShipItem.DetailType0 = 0
DockyardShipItem.DetailType1 = 1
DockyardShipItem.DetailType2 = 2
DockyardShipItem.DetailType3 = 3
DockyardShipItem.SKILL_COLOR = {
	COLOR_RED,
	COLOR_BLUE,
	COLOR_YELLOW
}

local var_0_1 = 0.8

function DockyardShipItem:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.go = arg_1_1
	self.tr = arg_1_1.transform
	self.hideTagFlags = arg_1_2 or {}
	self.blockTagFlags = arg_1_3 or {}
	self.btn = GetOrAddComponent(arg_1_1, "Button")
	self.content = findTF(self.tr, "content").gameObject

	setActive(findTF(self.content, "dockyard"), true)
	setActive(findTF(self.content, "collection"), false)

	self.quit = findTF(self.tr, "quit_button").gameObject
	self.detail = findTF(self.tr, "content/dockyard/detail").gameObject
	self.detailLayoutTr = findTF(self.detail, "layout")
	self.imageQuit = self.quit:GetComponent("Image")
	self.imageFrame = findTF(self.tr, "content/front/frame"):GetComponent("Image")
	self.nameTF = findTF(self.tr, "content/info/name_mask/name")
	self.npc = findTF(self.tr, "content/dockyard/npc")

	setActive(self.npc, false)

	self.lock = findTF(self.tr, "content/dockyard/container/lock")
	self.maskStatusOb = findTF(self.tr, "content/front/status_mask")
	self.iconStatus = findTF(self.tr, "content/dockyard/status")
	self.iconStatusMask = self.iconStatus:GetComponent(typeof(RectMask2D))
	self.iconStatusTxt = findTF(self.tr, "content/dockyard/status/Text"):GetComponent("Text")
	self.selectedGo = findTF(self.tr, "content/front/selected").gameObject
	self.energyTF = findTF(self.tr, "content/dockyard/container/energy")
	self.proposeTF = findTF(self.tr, "content/dockyard/propose")

	self.selectedGo:SetActive(false)

	self.hpBar = findTF(self.tr, "content/dockyard/blood")
	self.expBuff = findTF(self.tr, "content/expbuff")
	self.intimacyTF = findTF(self.tr, "content/intimacy")
	self.detailType = DockyardShipItem.DetailType0
	self.proposeModel = self.proposeTF:Find("heartShipCard(Clone)")

	if self.proposeModel then
		self.sg = GetComponent(self.proposeModel, "SkeletonGraphic")
	end

	self.activityProxy = getProxy(ActivityProxy)
	self.userTF = findTF(self.tr, "content/user")

	if self.userTF then
		self.userIconTF = self.userTF:Find("icon"):GetComponent(typeof(Image))
		self.userIconFrame = self.userTF:Find("frame")
		self.userNameTF = findTF(self.tr, "content/user_name/Text"):GetComponent(typeof(Text))
		self.levelTF = findTF(self.tr, "content/dockyard/lv")
	end

	self.tagRecommand = findTF(self.tr, "content/recommand")
	self.palyerId = getProxy(PlayerProxy):getRawData().id

	ClearTweenItemAlphaAndWhite(self.go)

	self.isClear = true
end

function DockyardShipItem:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function DockyardShipItem:update(arg_3_1)
	self.isClear = false

	TweenItemAlphaAndWhite(self.go)

	if self.proposeModel then
		LeanTween.cancel(self.proposeModel)
		LeanTween.value(go(self.proposeModel), 0, 1, 0.4):setOnUpdate(System.Action_float(function(arg_4_0)
			self.sg.color = Color.New(1, 1, 1, arg_4_0)
		end))
	end

	if arg_3_1 then
		self.go.name = arg_3_1.configId
	end

	if self.shipVO ~= arg_3_1 then
		self.shipVO = arg_3_1

		self:flush()
		self:flushDetail()
	end

	setActive(self.nameTF, false)
	setActive(self.nameTF, true)

	if not IsNil(self.levelTF) then
		setActive(self.levelTF, false)
		setActive(self.levelTF, true)
	end
end

function DockyardShipItem:updateDetail(arg_5_1)
	self.detailType = arg_5_1

	self:flushDetail()
end

function DockyardShipItem:updateSelected(arg_6_1)
	self.selected = arg_6_1

	self.selectedGo:SetActive(self.selected)

	if self.selected then
		self.selectedTwId = self.selectedTwId or LeanTween.alpha(self.selectedGo.transform, 0.5, var_0_1):setFrom(0):setEase(LeanTweenType.easeInOutSine):setLoopPingPong().uniqueId
	elseif self.selectedTwId then
		LeanTween.cancel(self.selectedTwId)

		self.selectedTwId = nil
	end
end

function DockyardShipItem:flush()
	local var_7_0 = tobool(self.shipVO)

	if var_7_0 then
		if not self.shipVO:getConfigTable() then
			return
		end

		flushShipCard(self.tr, self.shipVO)
		setActive(self.npc, (self.shipVO:isActivityNpc()))

		if self.lock then
			self.lock.gameObject:SetActive(self.shipVO:GetLockState() == Ship.LOCK_STATE_LOCK)
		end

		local var_7_1 = self.shipVO.energy <= Ship.ENERGY_MID

		if self.shipVO.energy <= Ship.ENERGY_MID then
			local var_7_2 = LoadSprite("energy", self.shipVO:getEnergyPrint())

			if not var_7_2 then
				warning("找不到疲劳")
			end

			setImageSprite(self.energyTF, var_7_2)
		end

		setActive(self.energyTF, var_7_1)
		setText(self.nameTF, self.shipVO:GetColorName(shortenString(self.shipVO:getName(), PLATFORM_CODE == PLATFORM_US and 6 or 7)))

		local var_7_3

		if self.shipVO.user then
			local var_7_4 = Clone(self.shipVO)

			var_7_4.id = GuildAssaultFleet.GetRealId(var_7_4.id)
			var_7_3 = ShipStatus.ShipStatusToTag(var_7_4, self.hideTagFlags)
		else
			var_7_3 = ShipStatus.ShipStatusToTag(self.shipVO, self.hideTagFlags)
		end

		if var_7_3 then
			self.iconStatusTxt.text = var_7_3[3]

			LoadSpriteAsync(var_7_3[1], var_7_3[2], function(arg_8_0)
				setImageSprite(self.iconStatus, arg_8_0, true)
				setActive(self.iconStatus, true)

				if var_7_3[1] == "shipstatus" then
					self.iconStatus.sizeDelta = Vector2(195, 36)
					self.iconStatusTxt.fontSize = 30
				end

				self.iconStatusMask.enabled = false
			end)
		else
			setActive(self.iconStatus, false)
		end

		if not LOCK_PROPOSE then
			if self.proposeModel then
				self.sg.enabled = self:CheckHeartState()
			elseif self:CheckHeartState() then
				if not self:GetLoader():GetInstRequest(self.proposeTF) then
					self:GetLoader():RegisterInst(self.proposeTF, self:GetLoader():GetPrefab("ui/heartShipCard", "", false, function(arg_9_0)
						self.proposeModel = arg_9_0
						self.sg = GetComponent(self.proposeModel, "SkeletonGraphic")

						self.proposeModel.transform:SetParent(self.proposeTF, false)

						self.sg.enabled = self:CheckHeartState()
					end))
				end
			end
		end

		if self.hpBar then
			setActive(self.hpBar, false)
		end

		self:UpdateExpBuff()
		self:updateNpcTfPosY()
	end

	if self.userTF then
		self:UpdateUser(self.shipVO)
	end

	self.content:SetActive(var_7_0)
	self.quit:SetActive(not var_7_0)

	if var_7_0 then
		self.btn.targetGraphic = self.imageFrame or self.imageQuit
	end
end

function DockyardShipItem:CheckHeartState()
	if tobool(self.shipVO) then
		local var_10_0, var_10_1 = self.shipVO:getIntimacyIcon()

		return var_10_1 and not self.shipVO:isActivityNpc()
	end

	return false
end

local var_0_2 = {
	90,
	60,
	30
}

function DockyardShipItem:updateNpcTfPosY()
	if isActive(self.npc) then
		local var_11_0 = 1

		if isActive((findTF(self.tr, "content/energy"))) then
			var_11_0 = var_11_0 + 1
		end

		if isActive(self.intimacyTF) then
			var_11_0 = var_11_0 + 1
		end

		local var_11_1 = self.npc.anchoredPosition

		var_11_1.y = var_0_2[var_11_0]
		self.npc.anchoredPosition = var_11_1
	end
end

function DockyardShipItem:UpdateUser(arg_12_1)
	local var_12_0 = tobool(arg_12_1) and arg_12_1.user
	local var_12_1 = var_12_0 and var_12_0.id ~= self.palyerId

	setActive(self.userTF, var_12_0 and var_12_0.id ~= self.palyerId and self.detailType == DockyardShipItem.DetailType0)
	setActive(self.userNameTF.gameObject.transform.parent, var_12_1)

	if var_12_1 and var_12_0 ~= self.user then
		LoadSpriteAsync("qicon/" .. Ship.New({
			configId = var_12_0.icon
		}):getPrefab(), "", function(arg_13_0)
			self.userIconTF.sprite = arg_13_0
		end)

		local var_12_2 = AttireFrame.attireFrameRes(var_12_0, false, AttireConst.TYPE_ICON_FRAME, var_12_0.propose)

		self:GetLoader():RemoveInst(self.userIconFrame)
		self:GetLoader():RegisterInst(self.userIconFrame, self:GetLoader():GetPrefab("IconFrame/" .. var_12_2, "", true, function(arg_14_0)
			arg_14_0.name = var_12_2

			setParent(arg_14_0, self.userIconFrame, false)
		end))

		self.userNameTF.text = var_12_0.name
		self.user = var_12_0

		setAnchoredPosition(self.levelTF, {
			x = -108
		})
	else
		setAnchoredPosition(self.levelTF, {
			x = -16
		})
	end
end

function DockyardShipItem:flushDetail()
	local var_15_0 = tobool(self.shipVO)

	if var_15_0 and self.detailType > DockyardShipItem.DetailType0 then
		local var_15_1 = self.shipVO:getShipProperties()
		local var_15_2 = {
			{
				AttributeType.Durability,
				AttributeType.Cannon,
				AttributeType.Torpedo,
				AttributeType.Air,
				AttributeType.Reload,
				AttributeType.Intimacy
			},
			{
				AttributeType.ArmorType,
				AttributeType.AntiAircraft,
				AttributeType.Dodge,
				AttributeType.AntiSub,
				AttributeType.Expend
			},
			{}
		}
		local var_15_3 = self.shipVO:getShipCombatPower()
		local var_15_4
		local var_15_5

		if self.detailType == DockyardShipItem.DetailType3 then
			var_15_4 = self.shipVO:getDisplaySkillIds()
			var_15_5 = pg.skill_data_template
		end

		for iter_15_0 = 1, 6 do
			local var_15_6 = self.detailLayoutTr:GetChild(iter_15_0 - 1)
			local var_15_7 = true
			local var_15_8 = var_15_6:GetChild(0):GetComponent("Text")
			local var_15_9 = var_15_6:GetChild(1):GetComponent("Text")

			var_15_8.alignment = TextAnchor.MiddleLeft
			var_15_9.alignment = TextAnchor.MiddleRight

			if self.detailType == DockyardShipItem.DetailType1 then
				if iter_15_0 == 6 then
					local var_15_10, var_15_11 = self.shipVO:getIntimacyDetail()

					var_15_8.text = AttributeType.Type2Name(var_15_2[self.detailType][iter_15_0])
					var_15_9.text = setColorStr(var_15_11, (var_15_10 <= var_15_11 or nil) and (COLOR_GREEN or COLOR_WHITE))
				else
					local var_15_12 = tostring(math.floor(var_15_1[var_15_2[self.detailType][iter_15_0]]))

					var_15_8.text = AttributeType.Type2Name(var_15_2[self.detailType][iter_15_0])
					var_15_9.text = setColorStr(var_15_12, (self:canModAttr(self.shipVO, var_15_2[self.detailType][iter_15_0], var_15_1) or nil) and (COLOR_GREEN or COLOR_WHITE))
				end
			elseif self.detailType == DockyardShipItem.DetailType2 then
				if iter_15_0 == 1 then
					var_15_8.alignment = TextAnchor.MiddleCenter
					var_15_8.text = self.shipVO:getShipArmorName()
					var_15_9.text = ""
				elseif iter_15_0 == 5 then
					local var_15_15 = self.shipVO:getBattleTotalExpend()

					var_15_8.text = AttributeType.Type2Name(AttributeType.Expend)
					var_15_9.text = tostring(math.floor(var_15_15))
				elseif iter_15_0 == 6 then
					var_15_8.text = setColorStr(i18n("word_synthesize_power"), COLOR_GREEN)
					var_15_9.text = tostring(var_15_3)
				else
					var_15_8.text = AttributeType.Type2Name(var_15_2[self.detailType][iter_15_0])
					var_15_9.text = tostring(math.floor(var_15_1[var_15_2[self.detailType][iter_15_0]]))
				end
			elseif self.detailType == DockyardShipItem.DetailType3 then
				local var_15_16 = var_15_4[iter_15_0]

				if var_15_4[iter_15_0] and self.shipVO.skills[var_15_16] and var_15_5[var_15_16].max_level ~= 1 then
					local var_15_17 = self.shipVO.skills[var_15_16]
					local var_15_18 = DockyardShipItem.SKILL_COLOR[pg.skill_data_template[self.shipVO.skills[var_15_16].id].type] or COLOR_WHITE

					var_15_8.alignment = TextAnchor.MiddleLeft
					var_15_8.text = setColorStr(i18n("skill") .. iter_15_0, var_15_18)
					var_15_9.text = setColorStr(var_15_17.level == var_15_5[var_15_16].max_level and "Lv.Max" or "Lv." .. var_15_17.level, var_15_18)
				else
					var_15_7 = false
				end
			end

			setActive(var_15_6, var_15_7)
		end
	end

	self.detail:SetActive(var_15_0 and self.detailType > DockyardShipItem.DetailType0)

	if self.userTF then
		self:UpdateUser(self.shipVO)
	end

	self:UpdateRecommandTag(self.shipVO)
end

function DockyardShipItem:UpdateRecommandTag(arg_16_1)
	if arg_16_1 and self.tagRecommand then
		setActive(self.tagRecommand, (defaultValue(arg_16_1.guildRecommand, false)))
	end
end

function DockyardShipItem:canModAttr(arg_17_1, arg_17_2, arg_17_3)
	if arg_17_1:isBluePrintShip() then
		return arg_17_1:getBluePrint():isMaxIntensifyLevel()
	elseif arg_17_1:isMetaShip() then
		return arg_17_1:getMetaCharacter():isMaxRepairExp()
	elseif not ShipModAttr.ATTR_TO_INDEX[arg_17_2] then
		return true
	elseif arg_17_1:getModAttrTopLimit(arg_17_2) == 0 then
		return true
	else
		return (arg_17_1.level >= 100 or arg_17_1.level == arg_17_1:getMaxLevel()) and arg_17_1:getModAttrBaseMax(arg_17_2) <= arg_17_3[arg_17_2]
	end
end

function DockyardShipItem:updateBlackBlock(arg_18_1)
	local var_18_0 = false

	if self.shipVO then
		for iter_18_0, iter_18_1 in pairs(self.blockTagFlags) do
			if iter_18_1 and self.shipVO:getFlag(iter_18_0) then
				var_18_0 = true

				break
			end
		end

		if not var_18_0 and arg_18_1 then
			local var_18_1 = getProxy(BayProxy)

			for iter_18_2, iter_18_3 in ipairs(arg_18_1) do
				local var_18_2 = var_18_1:getShipById(iter_18_3)

				if var_18_2 and self.shipVO:isSameKind(var_18_2) then
					var_18_0 = var_18_2.id ~= self.shipVO.id

					break
				end
			end
		end
	end

	if self.maskStatusOb then
		setActive(self.maskStatusOb, var_18_0)
	end
end

function DockyardShipItem:updateWorld()
	if self.shipVO:getFlag("inWorld") then
		local var_19_0 = WorldConst.FetchWorldShip(self.shipVO.id)

		setActive(self.hpBar, true)

		local var_19_1 = self.hpBar:Find("fillarea/green")
		local var_19_2 = self.hpBar:Find("fillarea/red")

		setActive(var_19_1, var_19_0:IsHpSafe())
		setActive(var_19_2, not var_19_0:IsHpSafe())

		self.hpBar:GetComponent(typeof(Slider)).fillRect = var_19_0:IsHpSafe() and var_19_1 or var_19_2

		setSlider(self.hpBar, 0, 10000, var_19_0.hpRant)
		setActive(self.hpBar:Find("broken"), var_19_0:IsBroken())

		if self.maskStatusOb then
			setActive(self.maskStatusOb, not var_19_0:IsAlive())
		end
	end
end

function DockyardShipItem:UpdateExpBuff()
	local var_20_0 = self.activityProxy:getBuffShipList()[self.shipVO:getGroupId()]

	setActive(self.expBuff, false)
	setActive(self.expBuff, var_20_0 ~= nil)

	if var_20_0 then
		local var_20_1 = tostring(var_20_0 / 100)

		if var_20_0 % 100 > 0 then
			var_20_1 = var_20_1 .. "." .. tostring(var_20_0 % 100)
		end

		setText(self.expBuff:Find("text"), string.format("EXP +%s%%", var_20_1))
	end
end

function DockyardShipItem:clear()
	ClearTweenItemAlphaAndWhite(self.go)

	if self.selectedTwId then
		LeanTween.cancel(self.selectedTwId)

		self.selectedTwId = nil
	end

	self.isClear = true

	if self.userIconFrame then
		self:GetLoader():RemoveInst(self.userIconFrame)
	end

	if self.proposeTF then
		self:GetLoader():RemoveInst(self.proposeTF)

		self.proposeModel = nil
	end
end

function DockyardShipItem:updateIntimacy(arg_22_1)
	if not self.shipVO then
		return
	end

	if isActive((findTF(self.tr, "content/energy"))) then
		self.intimacyTF = findTF(self.tr, "content/intimacy_with_energy")

		setActive(findTF(self.tr, "content/intimacy"), false)
	else
		self.intimacyTF = findTF(self.tr, "content/intimacy")

		setActive(findTF(self.tr, "content/intimacy_with_energy"), false)
	end

	local var_22_0, var_22_1 = self.shipVO:getIntimacyDetail()

	setText(findTF(self.intimacyTF, "Text"), var_22_1)

	if var_22_1 == 100 or var_22_1 == 200 then
		setText(findTF(self.intimacyTF, "Text"), setColorStr(var_22_1, "#ff8d8d"))
	end

	setActive(self.intimacyTF, arg_22_1)
	self:updateNpcTfPosY()
end

function DockyardShipItem:updateIntimacyEnergy(arg_23_1)
	local var_23_0 = self.tr:Find("content/energy")

	setActive(self.tr:Find("content/energy"), self.shipVO and arg_23_1)

	if arg_23_1 and tobool(self.shipVO) then
		setImageSprite(var_23_0:Find("icon/img"), LoadSprite("energy", self.shipVO:getEnergyPrint()), true)
		setText(var_23_0:Find("Text"), self.shipVO:getEnergy())
		setActive(var_23_0:Find("Text"), false)
		setActive(var_23_0:Find("Text"), true)
	end
end

return DockyardShipItem
