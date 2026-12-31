local DreamlandSpinePlayer = class("DreamlandSpinePlayer")

function DreamlandSpinePlayer:Ctor()
	self.holdSpinePlayRecorder = {}
	self.effects = {}
	self.requestDic = {}
	self.timers = {}
	self.isPlayEffect = {}
end

function DreamlandSpinePlayer:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function DreamlandSpinePlayer:Play(arg_3_1, arg_3_2, arg_3_3, arg_3_4)
	self.root = arg_3_1
	self.spineAnimUIList = arg_3_3

	if arg_3_4.type == DreamlandData.EXPLORE_TYPE_HOLD then
		self:PlayInterActionAnimHold(arg_3_4.sub_type, arg_3_3[arg_3_2.name], self.holdSpinePlayRecorder[arg_3_2.name], arg_3_2)

		self.holdSpinePlayRecorder[arg_3_2.name] = not defaultValue(self.holdSpinePlayRecorder[arg_3_2.name], false)
	else
		self:PlayInterActionAnimOnce(arg_3_4.sub_type, arg_3_3[arg_3_2.name], arg_3_2)
	end
end

function DreamlandSpinePlayer:PlayInterActionAnimHold(arg_4_1, arg_4_2, arg_4_3, arg_4_4)
	if arg_4_3 then
		local var_4_0 = DreamlandUtil.GetSpineNormalAction(arg_4_1[1])

		arg_4_2:SetAction(var_4_0, 0)

		if arg_4_1[1] == DreamlandData.EXPLORE_SUBTYPE_EFFECT then
			self:RemoveEffect(arg_4_1[2])
		end

		if arg_4_1[1] == DreamlandData.EXPLORE_SUBTYPE_UNION then
			if self.spineAnimUIList[arg_4_1[2]] then
				self.spineAnimUIList[arg_4_1[2]]:SetAction(var_4_0, 0)
			end
		end
	elseif arg_4_1[1] == DreamlandData.EXPLORE_SUBTYPE_3SEC then
		self:PlayAction(arg_4_2, "action", "normal2")
	elseif arg_4_1[1] == DreamlandData.EXPLORE_SUBTYPE_EFFECT then
		self:PlayerEffect(-1, arg_4_1[2])
	else
		local var_4_1 = DreamlandUtil.GetSpineInterAction(arg_4_1[1])

		arg_4_2:SetAction(var_4_1, 0)

		if arg_4_1[1] == DreamlandData.EXPLORE_SUBTYPE_UNION then
			if self.spineAnimUIList[arg_4_1[2]] then
				self.spineAnimUIList[arg_4_1[2]]:SetAction(var_4_1, 0)
			end
		end
	end
end

function DreamlandSpinePlayer:PlayInterActionAnimOnce(arg_5_1, arg_5_2, arg_5_3)
	if arg_5_1[1] == DreamlandData.EXPLORE_SUBTYPE_EFFECT then
		self:PlayerEffect(arg_5_1[3], arg_5_1[2])
	else
		local var_5_0 = DreamlandUtil.GetSpineInterAction(arg_5_1[1])
		local var_5_1 = DreamlandUtil.GetSpineNormalAction(arg_5_1[1])

		self:PlayAction(arg_5_2, var_5_0, var_5_1)

		if arg_5_1[1] == DreamlandData.EXPLORE_SUBTYPE_UNION then
			if self.spineAnimUIList[arg_5_1[2]] then
				self:PlayAction(self.spineAnimUIList[arg_5_1[2]], var_5_0, var_5_1)
			end
		end
	end
end

function DreamlandSpinePlayer:PlayerEffect(arg_6_1, arg_6_2)
	if self.isPlayEffect[arg_6_2] then
		return
	end

	pg.UIMgr.GetInstance():LoadingOn()
	self:RemoveEffect(arg_6_2)

	self.requestDic[arg_6_2] = self:GetLoader():GetPrefab("ui/" .. arg_6_2, "", true, function(arg_7_0)
		self.effects[arg_6_2] = arg_7_0

		setParent(arg_7_0, self.root)
		setActive(arg_7_0, true)
		pg.UIMgr.GetInstance():LoadingOff()
	end)

	if arg_6_1 > 0 then
		self:AddTimer(arg_6_2, arg_6_1)
	end
end

function DreamlandSpinePlayer:AddTimer(arg_8_1, arg_8_2)
	self.isPlayEffect[arg_8_1] = true
	self.timers[arg_8_1] = Timer.New(function()
		self:RemoveEffect(arg_8_1)

		self.isPlayEffect[arg_8_1] = false
	end, arg_8_2, 1)

	self.timers[arg_8_1]:Start()
end

function DreamlandSpinePlayer:RemoveTimer(arg_10_1)
	if self.timers[arg_10_1] then
		self.timers[arg_10_1]:Stop()

		self.timers[arg_10_1] = nil
	end
end

function DreamlandSpinePlayer:RemoveEffect(arg_11_1)
	self:RemoveTimer()

	if self.effects[arg_11_1] then
		setActive(self.effects[arg_11_1], false)

		self.effects[arg_11_1] = nil
	end

	if self.requestDic[arg_11_1] then
		self:GetLoader():CancelRequest(self.requestDic[arg_11_1])

		self.requestDic[arg_11_1] = nil
	end
end

function DreamlandSpinePlayer:PlayAction(arg_12_1, arg_12_2, arg_12_3, arg_12_4)
	arg_12_1:SetActionCallBack(nil)
	arg_12_1:SetActionCallBack(function(arg_13_0)
		if arg_13_0 == "finish" then
			arg_12_1:SetActionCallBack(nil)
			arg_12_1:SetAction(arg_12_3, 0)

			if arg_12_4 then
				arg_12_4()
			end
		end
	end)
	arg_12_1:SetAction(arg_12_2, 0)
end

function DreamlandSpinePlayer:ClearEffects()
	for iter_14_0, iter_14_1 in pairs(self.effects) do
		self:RemoveEffect(iter_14_0)
	end
end

function DreamlandSpinePlayer:Clear()
	self.holdSpinePlayRecorder = {}

	for iter_15_0, iter_15_1 in pairs(self.timers) do
		iter_15_1:Stop()
	end

	self.timers = {}

	for iter_15_2, iter_15_3 in pairs(self.requestDic) do
		self:GetLoader():CancelRequest(iter_15_3)
	end

	self.effects = {}
	self.isPlayEffect = {}
end

function DreamlandSpinePlayer:Dispose()
	self:Clear()
end

return DreamlandSpinePlayer
