local SpineAnimChar = class("SpineAnimChar")
local var_0_1 = "normal"

SpineAnimChar.state_init = 1
SpineAnimChar.state_loading = 2
SpineAnimChar.state_complete = 3
SpineAnimChar.state_dispose = 4

function SpineAnimChar:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function SpineAnimChar:Ctor(arg_2_1)
	if arg_2_1 then
		self.config = pg.ship_skin_template[arg_2_1]
		self.prefab = self.config.prefab
	end

	self.state = SpineAnimChar.state_init
	self.normalAction = var_0_1
end

function SpineAnimChar:GetCharModel()
	return self._model
end

function SpineAnimChar:SetName(arg_4_1)
	if self:isComplete() then
		self._model.name = arg_4_1
	end
end

function SpineAnimChar:SetSiblingIndex(arg_5_1)
	if self:isComplete() then
		self._model.transform:SetSiblingIndex(arg_5_1)
	end
end

function SpineAnimChar:SetPaint(arg_6_1)
	self.prefab = arg_6_1
end

function SpineAnimChar:Load(arg_7_1, arg_7_2)
	if self.state == SpineAnimChar.state_init then
		self.state = SpineAnimChar.state_loading

		if self.requestChar then
			self:GetLoader():CancelRequest(self.requestChar)

			self.requestChar = nil
		end

		self.requestChar = self:GetLoader():GetSpineChar(self.prefab, arg_7_1, function(arg_8_0)
			self:start(arg_8_0)
			existCall(arg_7_2, self)
		end)
	end
end

function SpineAnimChar:SetPivot(arg_9_1)
	if self:isComplete() then
		tf(self._model).pivot = arg_9_1
	end
end

function SpineAnimChar:SetSizeDelta(arg_10_1)
	if self:isComplete() then
		tf(self._model).sizeDelta = arg_10_1
	end
end

function SpineAnimChar:SetParent(arg_11_1, arg_11_2)
	if not self:isComplete() then
		self.loadedParent = arg_11_1
		self.loadedParentFlag = arg_11_2

		return
	end

	SetParent(self._model, arg_11_1, arg_11_2 and true or false)
end

function SpineAnimChar:SetNormalAction(arg_12_1)
	self.normalAction = arg_12_1
end

function SpineAnimChar:SetAction(arg_13_1, arg_13_2)
	arg_13_2 = arg_13_2 or 0
	self.actionName = arg_13_1

	local var_13_0, var_13_1 = self:getDirectActonName(arg_13_1)

	self.modelScale = self.modelScale or tf(self._model).localScale

	if var_13_1 then
		tf(self._model).localScale = Vector3(math.abs(self.modelScale.x), self.modelScale.y, self.modelScale.z)
	else
		local var_13_3 = math.sign(self.modelScale.x)

		tf(self._model).localScale = self.modelScale
	end

	self._animUI:SetAction(var_13_0, arg_13_2)
end

function SpineAnimChar:SetActionOnce(arg_14_1, arg_14_2, arg_14_3, arg_14_4)
	self:SetActionCallBack(nil)
	self:SetActionCallBack(function(arg_15_0)
		if arg_15_0 == "action" then
			if arg_14_3 then
				arg_14_3()
			end
		elseif arg_15_0 == "finish" and arg_14_4 then
			arg_14_4()
		end
	end)
	self:SetAction(arg_14_1, arg_14_2)
end

function SpineAnimChar:SetActionCallBack(arg_16_1)
	self._animUI:SetActionCallBack(arg_16_1)
end

function SpineAnimChar:GetLocalScale()
	if self:isComplete() then
		return tf(self._model).localScale
	end
end

function SpineAnimChar:SetLocalScale(arg_18_1)
	if self:isComplete() then
		self.direct = math.sign(arg_18_1.x)
		tf(self._model).localScale = arg_18_1
		self.modelScale = arg_18_1

		self:updateCharDirect()
	end
end

function SpineAnimChar:SetLocalPosition(arg_19_1)
	if self:isComplete() then
		tf(self._model).localPosition = arg_19_1
	end
end

function SpineAnimChar:SetAnchoredPosition(arg_20_1)
	if self:isComplete() then
		tf(self._model).anchoredPosition = arg_20_1
	end
end

function SpineAnimChar:GetAnchoredPosition()
	if self:isComplete() then
		return tf(self._model).anchoredPosition
	end
end

function SpineAnimChar:SetLayer(arg_22_1)
	if self:isComplete() then
		pg.ViewUtils.SetLayer(tf(self._model), arg_22_1)
	end
end

function SpineAnimChar:SetAnchoredPosition3D(arg_23_1)
	if self:isComplete() then
		tf(self._model).anchoredPosition3D = arg_23_1
	end
end

function SpineAnimChar:GetPauseStatue()
	if self._animUI then
		return self._animUI.Pause
	end

	return nil
end

function SpineAnimChar:GetSkeletonGraphic()
	return self._skeletonGraphic
end

function SpineAnimChar:GetAnimationState()
	if self._animUI then
		return self._animUI:GetAnimationState()
	end

	return nil
end

function SpineAnimChar:GetModel()
	return self._model
end

function SpineAnimChar:Resume()
	if self._animUI then
		return self._animUI:Resume()
	end
end

function SpineAnimChar:Pause()
	if self._animUI then
		return self._animUI:Pause()
	end
end

function SpineAnimChar:Dispose()
	if self.state == SpineAnimChar.state_complete then
		self:SetActionCallBack(nil)
	end

	if self._model then
		self:SetLocalScale(Vector3.one)
	end

	if self.requestChar then
		self:GetLoader():CancelRequest(self.requestChar)

		self.requestChar = nil
	end

	self._animUI = nil
	self.prefab = nil
	self._model = nil
	self.state = SpineAnimChar.state_dispose
	self.parent = nil
end

function SpineAnimChar:start(arg_31_1)
	self.state = SpineAnimChar.state_complete
	self._model = arg_31_1
	self._animUI = arg_31_1:GetComponent(typeof(SpineAnimUI))
	self._skeletonGraphic = arg_31_1:GetComponent("SkeletonGraphic")
	self._skeletonAnimation = arg_31_1:GetComponent("SkeletonAnimation")

	if self.loadedParent then
		self.loadedParent = nil
		self.loadedParentFlag = nil

		self:SetParent(self.loadedParent, self.loadedParentFlag)
	end

	if self.loadedScale then
		self.loadedScale = nil

		self:SetLocalScale(self.loadedScale)
	end

	if self.loadedPosition then
		self.loadedPosition = nil

		self:SetLocalPosition(self.loadedPosition)
	end
end

function SpineAnimChar:updateCharDirect()
	if self.normalAction == self.actionName then
		self:SetAction(self.actionName, 0, -1)
	end
end

function SpineAnimChar:GetActionName()
	return self.actionName
end

function SpineAnimChar:getDirectActonName(arg_34_1)
	local var_34_0

	if not self.direct then
		self.direct = math.sign(tf(self._model).localScale.x)
		var_34_0 = arg_34_1
	end

	if self._skeletonGraphic.SkeletonData:FindAnimation(var_34_0 .. (self.direct == 1 and "_R" or "_L")) then
		return var_34_0 .. (self.direct == 1 and "_R" or "_L"), true
	end

	return arg_34_1, false
end

function SpineAnimChar:isComplete()
	return self.state == SpineAnimChar.state_complete
end

function SpineAnimChar:isDispose()
	return self.state == SpineAnimChar.state_dispose
end

return SpineAnimChar
