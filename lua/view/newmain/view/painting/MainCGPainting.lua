local MainCGPainting = class("MainCGPainting", import(".MainBasePainting"))
local var_0_1 = 1
local var_0_2 = 2

function MainCGPainting:Ctor(arg_1_1, arg_1_2)
	MainCGPainting.super.Ctor(self, arg_1_1, arg_1_2)

	self.cgContainer = arg_1_1:Find("cg")
	self.effectContainer = arg_1_1:Find("effect")
	self.uiCamera = GameObject.Find("UICamera"):GetComponent(typeof(Camera))
end

function MainCGPainting:GetPaintingName()
	return self.paintingName
end

function MainCGPainting:OnLoad(arg_3_1)
	SplitPackConst.DownloadByLuaArr(self.ship:GetResource(), function()
		self:loadingPainting(arg_3_1)
	end)
end

function MainCGPainting:loadingPainting(arg_5_1)
	local var_5_0 = self:GetPaintingName()
	local var_5_1 = self.ship:getCgConfig("main_offset")
	local var_5_2 = tonumber(self.ship:getCgConfig("tag"))
	local var_5_3 = Vector3(var_5_1[3], var_5_1[3], var_5_1[3])

	if var_5_2 == var_0_1 then
		-- block empty
	elseif var_5_2 == var_0_2 then
		self:ClearScalePart()
		SpinePainting.New(SpinePainting.GenerateData({
			ship = self.ship,
			position = Vector3(var_5_1[1], var_5_1[2], 0),
			parent = self.cgContainer,
			effectParent = self.effectContainer
		}), function(arg_6_0)
			if self.loadPaintingName and self.loadPaintingName ~= var_5_0 then
				arg_6_0:Dispose()

				return
			end

			self.spinePainting = self.spinePainting or arg_6_0
			self.loadPaintingName = var_5_0
			self.loadPaintingTF = arg_6_0:GetSpineTransform()
			self.loadPaintingTF.localScale = var_5_3

			if arg_5_1 then
				arg_5_1(self)
			end
		end)
	end
end

function MainCGPainting:OnClick()
	self:TriggerEvent("main_" .. math.random(1, self.ship.mainVoiceCount))
end

function MainCGPainting:TriggerEventAtFirstTime()
	return
end

function MainCGPainting:DisplayWord(arg_9_1)
	self:OnStartChatting()

	local var_9_0, var_9_1, var_9_2 = self.ship:GetCvMainVoiceData()

	if not var_9_2 or var_9_2 == nil or var_9_2 == "" or var_9_2 == "nil" then
		self:OnEndChatting()
		self:OnDisplayWordEnd()

		return
	end

	self:emit(MainWordView.SET_CONTENT, arg_9_1, var_9_2)
	self:PlayCvAndAnimation(var_9_0, var_9_1, var_9_2)
end

function MainCGPainting:OnDisplayWorld(arg_10_1)
	local var_10_0 = pg.AssistantInfo.GetAssistantEvents(arg_10_1)

	if self.spinePainting then
		-- block empty
	end
end

function MainCGPainting:OnDisplayWordEnd()
	MainCGPainting.super.OnDisplayWordEnd(self)

	if self.spinePainting then
		self.spinePainting:SetEmptyAction(1)
		self.spinePainting:displayWord(false)
	end
end

function MainCGPainting:PlayCvAndAnimation(arg_12_1, arg_12_2, arg_12_3)
	if getProxy(ContextProxy):getContextByMediator(NewShipMediator) then
		self:OnEndChatting()

		return
	end

	local var_12_0 = -1

	seriesAsync({
		function(arg_13_0)
			pg.CriMgr.GetInstance():playCueSheetVoice(arg_12_1, arg_12_2, false, function(arg_14_0)
				if self:IsUnload() or self:IsExited() then
					if arg_14_0 then
						pg.CriMgr.GetInstance():StopPlaybackInfoForce(arg_14_0)
					end

					return
				end

				self.cvLoader._currentVoice = arg_14_0 and arg_14_0.playback
				var_12_0 = arg_14_0 and arg_14_0:GetLength() / 1000 or 5

				arg_13_0()
			end)
		end,
		function(arg_15_0)
			self:StartChatAnimtion(var_12_0, arg_15_0)
		end
	}, function()
		self:OnDisplayWordEnd()
	end)
end

function MainCGPainting:OnTimerTriggerEvent()
	if self:OnEnableTimerEvent() then
		self:TriggerEvent("main_" .. math.random(1, self.ship.mainVoiceCount))
	end
end

function MainCGPainting:GetPaintingTransform()
	return self.loadPaintingTF
end

function MainCGPainting:GetPartStateType()
	return MainPaintingView.STATE_CG
end

function MainCGPainting:Unload()
	MainCGPainting.super.Unload(self)
end

function MainCGPainting:OnUnload()
	if self.spinePainting then
		self.spinePainting:Dispose()

		self.spinePainting = nil
	end
end

function MainCGPainting:Dispose()
	MainCGPainting.super.Dispose(self)
end

return MainCGPainting
