pg = pg or {}
pg.ChangeSkinMgr = singletonClass("ChangeSkinMgr")

local var_0_0 = 1
local var_0_1 = 2
local var_0_2 = 3
local var_0_3 = 4

function pg.ChangeSkinMgr.GetLoader(arg_1_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.ChangeSkinMgr:Init(arg_2_1)
	self._go = nil
	self._spineContent = nil
	self._mvContent = nil
	self._live2dContent = nil
	self._spineUI = nil
	self._loadObject = nil
	self._loadObjectName = nil

	self:initUI(arg_2_1)
end

function pg.ChangeSkinMgr:initUI(arg_3_1)
	if self._go == nil then
		LoadAnyAsync("ui/ChangeSkinUI", "", typeof(GameObject), function(arg_4_0)
			self._go = arg_4_0

			self._go:SetActive(false)
			self._go.transform:SetParent(GameObject.Find("OverlayCamera/Overlay/UITop").transform, false)

			self._spineContent = findTF(self._go, "ad/spine")
			self._mvContent = findTF(self._go, "ad/mv")
			self._live2dContent = findTF(self._go, "ad/live2d")
			self._animatorContent = findTF(self._go, "ad/animator")

			arg_3_1()
		end)
	end
end

function pg.ChangeSkinMgr.preloadChangeAction(arg_5_0, arg_5_1, arg_5_2)
	local var_5_0 = ShipSkin.GetChangeSkinAction(arg_5_1)

	if var_5_0 and var_5_0 ~= "" then
		arg_5_0._isloading = true

		pg.PoolMgr.GetInstance():PreloadAsset("changeskin/" .. var_5_0, "", nil, true, function()
			if arg_5_2 then
				arg_5_2()
			end

			arg_5_0._isloading = false
		end)
	elseif arg_5_2 then
		arg_5_2()
	end
end

function pg.ChangeSkinMgr:isAble()
	return not self._isloading and not self._inPlaying
end

function pg.ChangeSkinMgr:play(arg_8_1, arg_8_2, arg_8_3, arg_8_4)
	if self._inPlaying then
		return
	end

	self._inPlaying = true
	self.changeIndex = ShipSkin.GetChangeSkinIndex(arg_8_1)
	self.changeState = ShipSkin.GetChangeSkinState(arg_8_1)
	self.changAction = ShipSkin.GetChangeSkinAction(arg_8_1)
	self.delayIn = ShipSkin.GetChangeSkinCustomDataId(arg_8_1, "delay_in")
	self.finishDelay = ShipSkin.GetChangeSkinCustomDataId(arg_8_1, "finish_delay")

	if not self.finishDelay or self.finishDelay == "" or self.finishDelay <= 0 then
		self.finishDelay = 0.5
	end

	if self.changeState == var_0_0 then
		self._loadObjectName = "changeskin/" .. self.changAction

		self:GetLoader():RemoveInst(self._spineContent)
		self:GetLoader():RegisterInst(self._spineContent, self:GetLoader():GetPrefab(self._loadObjectName, "", true, function(arg_9_0)
			self._go:SetActive(true)

			self._loadObject = arg_9_0
			self._spineUI = tf(arg_9_0)

			self._spineUI:SetParent(self._spineContent, false)
			setActive(self._spineUI, true)

			self._spineAnimUI = GetComponent(findTF(self._spineUI, "ad/spine"), typeof(SpineAnimUI))

			self._spineAnimUI:SetAction("change_" .. self.changeIndex, 0)
			self._spineAnimUI:SetActionCallBack(function(arg_10_0)
				if arg_10_0 == "action" then
					if arg_8_2 then
						arg_8_2()
					end
				elseif arg_10_0 == "finish" then
					if arg_8_3 then
						arg_8_3()
					end

					self:finish(arg_8_4)
				else
					print("触发音效" .. arg_10_0)
					pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/ui/" .. arg_10_0)
				end
			end)
		end))
	elseif self.changeState == var_0_1 then
		-- block empty
	elseif self.changeState == var_0_2 then
		-- block empty
	elseif self.changeState == var_0_3 then
		self._loadObjectName = self.changAction and #self.changAction > 0 and "changeskin/" .. self.changAction or "changeskin/changeempty"

		self:GetLoader():RemoveInst(self._spineContent)
		self:GetLoader():RegisterInst(self._spineContent, self:GetLoader():GetPrefab(self._loadObjectName, "", true, function(arg_11_0)
			self._go:SetActive(true)

			self._loadObject = arg_11_0
			self._aniamtorTf = tf(arg_11_0)

			self._aniamtorTf:SetParent(self._spineContent, false)
			setActive(self._aniamtorTf, true)

			self._animatorCom = GetComponent(findTF(self._aniamtorTf, "ad/animator"), typeof(Animator))
			self._dftEventCom = GetComponent(findTF(self._aniamtorTf, "ad/animator"), typeof(DftAniEvent))

			self._animatorCom:SetTrigger("change_" .. self.changeIndex)
			self._dftEventCom:SetTriggerEvent(function(arg_12_0)
				if arg_8_2 then
					arg_8_2()
				end
			end)
			self._dftEventCom:SetEndEvent(function(arg_13_0)
				if arg_8_3 then
					arg_8_3()
				end

				if self.delayIn then
					self:finish(nil)
					onDelayTick(function()
						if arg_8_4 then
							arg_8_4()
						end
					end, self.delayIn)
				else
					self:finish(arg_8_4)
				end
			end)
			self:localizationUI(self._aniamtorTf, self.changAction, self.changeIndex)
		end))
	end
end

function pg.ChangeSkinMgr.localizationUI(arg_15_0, arg_15_1, arg_15_2, arg_15_3)
	if arg_15_2 == "changeAsmr" then
		setText(findTF(arg_15_1, "ad/animator/desc"), i18n("change_skin_asmr_desc_" .. arg_15_3))
	end
end

function pg.ChangeSkinMgr:finish(arg_16_1)
	if LeanTween.isTweening(self._go) then
		LeanTween.cancel(self._go)
	end

	LeanTween.delayedCall(self.finishDelay, System.Action(function()
		if self._spineAnimUI then
			self._spineAnimUI:SetActionCallBack(nil)

			self._spineAnimUI = nil
		end

		self:GetLoader():RemoveInst(self._spineContent)

		self._inPlaying = false

		if self._go then
			self._go:SetActive(false)
		end

		if arg_16_1 then
			arg_16_1()
		end
	end))
end
