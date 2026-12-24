pg = pg or {}
pg.CameraFixMgr = singletonClass("CameraFixMgr", import("view.base.BaseEventLogic"))

local var_0_0 = pg.CameraFixMgr

pg.CameraFixMgr.ASPECT_RATIO_UPDATE = "aspect_ratio_update"

function pg.CameraFixMgr:Init(arg_1_1)
	self.targetRatio = 1.7777777777777777

	self:AddListener()
	self:Adapt()
	arg_1_1()
end

function pg.CameraFixMgr:AddListener()
	self:Clear()

	function self.adaptCall(arg_3_0)
		self:AfterCall(arg_3_0)
	end

	CameraMgr.instance:AddListener(self.adaptCall)
end

function pg.CameraFixMgr.Adapt(arg_4_0)
	CameraMgr.instance:Adapt()
end

function pg.CameraFixMgr:AfterCall(arg_5_1)
	self.targetRatio = arg_5_1
	self.currentWidth = Screen.width
	self.currentHeight = Screen.height

	local var_5_0 = self.currentWidth / self.currentHeight

	if self.currentWidth / self.currentHeight < self.targetRatio then
		self.actualWidth = self.currentWidth
		self.actualHeight = self.currentWidth / self.targetRatio
		self.leftBottomVector = Vector3(0, (self.currentHeight - self.actualHeight) * 0.5, 0)
		self.rightTopVector = Vector3(self.currentWidth, self.currentHeight - (self.currentHeight - self.actualHeight) * 0.5, 0)
	else
		self.actualWidth = self.currentHeight * self.targetRatio
		self.actualHeight = self.currentHeight
		self.leftBottomVector = Vector3((self.currentWidth - self.actualWidth) * 0.5, 0, 0)
		self.rightTopVector = Vector3(self.currentWidth - (self.currentWidth - self.actualWidth) * 0.5, self.currentHeight, 0)
	end

	local var_5_1 = NotchAdapt.CheckNotchRatio

	if var_5_0 > ADAPT_NOTICE and var_5_1 < self.targetRatio then
		self.notchAdaptWidth = self.currentHeight * var_5_1
		self.notchAdaptHeight = self.currentHeight
		self.notchAdaptLBVector = Vector3((self.currentWidth - self.notchAdaptWidth) * 0.5, 0, 0)
		self.notchAdaptRTVector = Vector3(self.currentWidth - (self.currentWidth - self.notchAdaptWidth) * 0.5, self.currentHeight, 0)
	else
		self.notchAdaptWidth = self.actualWidth
		self.notchAdaptHeight = self.actualHeight
		self.notchAdaptLBVector = self.leftBottomVector
		self.notchAdaptRTVector = self.rightTopVector
	end

	self:emit(var_0_0.ASPECT_RATIO_UPDATE, self.targetRatio)
end

function pg.CameraFixMgr:GetBattleUIRatio()
	return self.targetRatio
end

function pg.CameraFixMgr:GetCurrentWidth()
	return self.currentWidth
end

function pg.CameraFixMgr:GetCurrentHeight()
	return self.currentHeight
end

function pg.CameraFixMgr.SetForceRatio(arg_9_0, arg_9_1)
	if not arg_9_1 then
		CameraMgr.instance:SetForceRatio(-1)
	else
		CameraMgr.instance:SetForceRatio(arg_9_1)
	end
end

function pg.CameraFixMgr:BlockCameraRatioControll(arg_10_1)
	if arg_10_1 then
		local var_10_0 = System.Array.CreateInstance(typeof("System.Single"), 2)

		var_10_0[0] = 0
		var_10_0[1] = 100

		ReflectionHelp.RefSetField(CameraMgr.instance:GetType(), "AspectRatioRange", CameraMgr.instance, var_10_0)
	else
		local var_10_1 = System.Array.CreateInstance(typeof("System.Single"), 2)

		var_10_1[0] = 1.3333333333333333
		var_10_1[1] = 2.3333333333333335

		ReflectionHelp.RefSetField(CameraMgr.instance:GetType(), "AspectRatioRange", CameraMgr.instance, var_10_1)
	end

	self:Adapt()
end

function pg.CameraFixMgr:Clear()
	if self.adaptCall then
		CameraMgr.instance:RemoveListener(self.adaptCall)

		self.adaptCall = nil
	end
end

function pg.CameraFixMgr:Dispose()
	self:Clear()
end
