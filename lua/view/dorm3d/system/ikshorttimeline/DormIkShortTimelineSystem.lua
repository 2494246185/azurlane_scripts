local DormIkShortTimelineSystem = class("DormIkShortTimelineSystem", import("view.dorm3d.Core.BaseSystem"))

DormIkShortTimelineSystem.PLAY = "DormIkShortTimelineSystem.PLAY"
DormIkShortTimelineSystem.STOP = "DormIkShortTimelineSystem.STOP"

function DormIkShortTimelineSystem:RegisterEvents()
	self:Bind(DormIkShortTimelineSystem.PLAY, function(arg_2_0, arg_2_1, arg_2_2)
		self:Play(arg_2_1, arg_2_2)
	end)
	self:Bind(DormIkShortTimelineSystem.STOP, function()
		self:Stop()
	end)
end

function DormIkShortTimelineSystem:Play(arg_4_1, arg_4_2)
	if self.playback then
		warning("[IKS] 短演出正在播放，跳过：" .. arg_4_1)

		return arg_4_2()
	end

	if not checkABExist(arg_4_1) then
		warning("[IKS] 找不到演出 AB：" .. arg_4_1)

		return arg_4_2()
	end

	local var_4_0 = {}

	self.playback = var_4_0

	local function var_4_1()
		if self.playback ~= var_4_0 then
			return
		end

		self:Stop()
		arg_4_2()
	end

	var_4_0.request = self:GetLoader():LoadPrefabWithResult(arg_4_1, function(arg_6_0, arg_6_1)
		var_4_0.request = arg_6_1

		self:MoveObjectToBaseScene(arg_6_0)
		arg_6_0.transform:SetPositionAndRotation(Vector3.zero, Quaternion.identity)

		arg_6_0.transform.localScale = Vector3.one

		local var_6_0 = arg_6_0:GetComponent(typeof(UnityEngine.Playables.PlayableDirector))
		local var_6_1 = self:GetCurrentLadyEnv()
		local var_6_2 = TimelineHelper.BindIkShortTimeline(var_6_0, var_6_1 and var_6_1.ladyAnimator, self:GetCamBrain())

		if var_6_2 ~= "" then
			warning("[IKS] " .. arg_4_1 .. "：" .. var_6_2)

			return var_4_1()
		end

		self:Emit(RoomTouchSystem.SUSPEND_TOUCH_PANEL, function()
			var_4_0.hidTouchPanel = true
		end)

		var_4_0.director = var_6_0
		var_4_0.onStopped = System.Action_UnityEngine_Playables_PlayableDirector(function()
			onNextTick(var_4_1)
		end)
		var_6_0.stopped = var_6_0.stopped + var_4_0.onStopped
		var_6_0.extrapolationMode = UnityEngine.Playables.DirectorWrapMode.None
		var_6_0.time = 0

		var_6_0:Play()
	end, function()
		warning("[IKS] 加载演出 Prefab 失败：" .. arg_4_1)
		var_4_1()
	end)
end

function DormIkShortTimelineSystem:Stop(arg_10_1)
	if not self.playback then
		return
	end

	self.playback = nil

	if self.playback.director then
		self.playback.director.stopped = self.playback.director.stopped - self.playback.onStopped

		self.playback.director:Stop()
	end

	self:GetLoader():CancelRequest(self.playback.request)

	if self.playback.hidTouchPanel and not arg_10_1 then
		self:Emit(RoomTouchSystem.RESUME_TOUCH_PANEL)
	end
end

function DormIkShortTimelineSystem:OnDispose()
	self:Stop(true)
end

return DormIkShortTimelineSystem
