local AttireDescPanel = class("AttireDescPanel")

function AttireDescPanel:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function AttireDescPanel:Ctor(arg_2_1)
	self._go = arg_2_1
	self._tf = tf(arg_2_1)
	self.icon = findTF(self._tf, "icon")
	self.frame = findTF(self._tf, "frame")
	self.chatContainer = findTF(self._tf, "chatContainer")
	self.conditionTF = findTF(self._tf, "condition")
	self.nameTxt = findTF(self._tf, "name/Text"):GetComponent(typeof(Text))
	self.stateTxt = findTF(self._tf, "get_info/lock"):GetComponent(typeof(Text))
	self.timeTxt = findTF(self._tf, "get_info/time"):GetComponent(typeof(Text))
	self.conditionTxt = findTF(self._tf, "condition/Text"):GetComponent(typeof(Text))
	self.applyBtn = findTF(self._tf, "apply_btn")
	self.applyingBtn = findTF(self._tf, "applying_btn")
	self.getBtn = findTF(self._tf, "get_btn")
end

function AttireDescPanel:Update(arg_3_1, arg_3_2)
	self:UpdateIconDesc(arg_3_1, arg_3_2)

	self.nameTxt.text = HXSet.hxLan(arg_3_1:getConfig("name"))

	local var_3_0 = arg_3_1:isOwned()

	self.stateTxt.text = setColorStr(var_3_0 and i18n("word_got") or i18n("word_not_get"), var_3_0 and "#3DC6FFFF" or "#a5afdf")

	local var_3_1 = arg_3_1:expiredType()

	self:RemoveTimer()

	if var_3_0 and var_3_1 then
		self:AddTimer(arg_3_1, arg_3_2)
	elseif var_3_0 and not var_3_1 then
		self.timeTxt.text = ""
	elseif not var_3_0 then
		self.timeTxt.text = ""
	end

	self.conditionTxt.text = HXSet.hxLan(arg_3_1:getConfig("desc"))

	local var_3_2 = arg_3_1:getState()
	local var_3_3 = arg_3_2:getAttireByType(arg_3_1:getType()) == arg_3_1.id

	setActive(self.applyBtn, var_3_2 == AttireFrame.STATE_UNLOCK and not var_3_3)
	setActive(self.applyingBtn, var_3_2 == AttireFrame.STATE_UNLOCK and var_3_3)
	setActive(self.getBtn, var_3_2 == AttireFrame.STATE_LOCK)
end

function AttireDescPanel:UpdateIconDesc(arg_4_1, arg_4_2)
	local var_4_0 = arg_4_1:getType() == AttireConst.TYPE_ICON_FRAME
	local var_4_1 = arg_4_1:getType() == AttireConst.TYPE_CHAT_FRAME

	if self.loadedIcon and self.loadedIconTF then
		local var_4_2 = self.loadedIcon:getIcon()

		if var_4_1 then
			self.loadedIconTF.transform:Find("Text"):GetComponent(typeof(Text)).supportRichText = false
		end
	end

	if self.prefabRequest then
		self:GetLoader():CancelRequest(self.prefabRequest)

		self.prefabRequest = nil
	end

	if var_4_0 then
		self.startList = self.startList or UIItemList.New(findTF(self._tf, "stars"), findTF(self._tf, "stars/tpl"))
		self.prefabRequest = self:GetLoader():GetPrefab(arg_4_1:getIcon(), arg_4_1:getConfig("id"), true, function(arg_5_0)
			self.loadedIcon = arg_4_1
			self.loadedIconTF = arg_5_0

			setParent(arg_5_0, self.frame, false)
		end)

		local var_4_3 = arg_4_2:GetSecretaryShip()

		LoadSpriteAsync("qicon/" .. var_4_3:getPrefab(), "", function(arg_6_0)
			self.icon:GetComponent(typeof(Image)).sprite = arg_6_0
		end)
		self.startList:align(var_4_3:getStar())
	elseif var_4_1 then
		LoadSpriteAsync("ChatFrame4Display/" .. arg_4_1:getConfig("id"), "", function(arg_7_0)
			local var_7_0 = self.icon:GetComponent(typeof(Image))

			var_7_0.sprite = arg_7_0

			var_7_0:SetNativeSize()
		end)
	end
end

function AttireDescPanel:AddTimer(arg_8_1, arg_8_2)
	local var_8_0 = arg_8_1:getExpiredTime()

	self.timer = Timer.New(function()
		local var_9_0 = var_8_0 - pg.TimeMgr.GetInstance():GetServerTime()

		if var_9_0 > 0 then
			self.timeTxt.text = "/ " .. attireTimeStamp(var_9_0)
		else
			self:Update(arg_8_1, arg_8_2)
			self:RemoveTimer()
		end
	end, 1, -1)

	self.timer:Start()
	self.timer.func()
end

function AttireDescPanel:RemoveTimer()
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function AttireDescPanel:Dispose()
	self:RemoveTimer()
end

return AttireDescPanel
