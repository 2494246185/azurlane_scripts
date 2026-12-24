local ActivityPageAnimationController = class("ActivityPageAnimationController")

function ActivityPageAnimationController:Ctor(arg_1_1)
	self.animator = arg_1_1:GetComponent(typeof(Animator))

	if self.animator == nil then
		warning("未添加活动动画却使用了管理方法")

		return
	end

	self.inName = "in"
	self.loopName = "loop"
	self.outName = "out"
end

function ActivityPageAnimationController:StopPlayback()
	self.playback = nil

	if self.playback then
		if self.playback.timer then
			self.playback.timer:Stop()

			self.playback.timer = nil
		end

		self.playback.onComplete = nil
	end
end

function ActivityPageAnimationController:UpdatePlayback(arg_3_1)
	if self.playback ~= arg_3_1 then
		return
	end

	local var_3_0 = self.animator:GetCurrentAnimatorStateInfo(0)

	if not var_3_0:IsName(arg_3_1.name) then
		self:OnHideFlush()
	elseif var_3_0.normalizedTime >= 1 then
		self:StopPlayback()
		arg_3_1.onComplete()
	end
end

function ActivityPageAnimationController:Play(arg_4_1, arg_4_2)
	self:StopPlayback()

	local var_4_0 = {
		name = arg_4_1,
		onComplete = arg_4_2
	}

	self.playback = var_4_0

	self.animator:Play(arg_4_1, 0, 0)
	self.animator:Update(0)

	if self.playback ~= var_4_0 then
		return
	end

	if not arg_4_2 then
		self:StopPlayback()

		return
	end

	var_4_0.timer = FrameTimer.New(function()
		self:UpdatePlayback(var_4_0)
	end, 1, -1)

	var_4_0.timer:Start()
	self:UpdatePlayback(var_4_0)
end

function ActivityPageAnimationController:OnShowFlush()
	if self.disposed then
		return
	end

	self:Play(self.inName, function()
		self:Play(self.loopName)
	end)
end

function ActivityPageAnimationController:SwitchOut(arg_8_1)
	if self.disposed then
		return
	end

	self:Play(self.outName, function()
		if arg_8_1 then
			arg_8_1()
		end
	end)
end

function ActivityPageAnimationController:OnHideFlush()
	if self.disposed then
		return
	end

	self:StopPlayback()
end

function ActivityPageAnimationController:Dispose()
	if self.disposed then
		return
	end

	self:StopPlayback()

	self.disposed = true
	self.animator = nil
end

return ActivityPageAnimationController
