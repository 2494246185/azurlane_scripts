pg = pg or {}

local var_0_0 = singletonClass("PerformMgr")

pg.PerformMgr = var_0_0

local var_0_1 = 1
local var_0_2 = 2
local var_0_3 = 3
local var_0_4 = 4
local var_0_5 = 5
local var_0_6 = 6
local var_0_7 = 7
local var_0_10 = 2

require("Mgr/Perform/Include")

local var_0_11 = true

local function var_0_12(...)
	if var_0_11 and IsUnityEditor then
		originalPrint(...)
	end
end

function var_0_0.Init(arg_2_0, arg_2_1)
	arg_2_0.status = var_0_1
	arg_2_0.playedList = {}
	arg_2_0.playQueue = {}

	if arg_2_1 then
		arg_2_1()
	end
end

function var_0_0:CheckLoad(arg_3_1)
	local var_3_0 = {}

	self.callbacks = self.callbacks or {}

	table.insert(self.callbacks, arg_3_1)

	if not self.request then
		table.insert(var_3_0, function(arg_4_0)
			self.request = pg.AutoLoaderMgr.GetInstance():GetBaseLoader():GetPrefab("ui/PerformUI", "", true, function(arg_5_0)
				self._go = arg_5_0
				self._tf = tf(self._go)
				self.UIOverlay = GameObject.Find("Overlay/UIOverlay")

				self._go.transform:SetParent(self.UIOverlay.transform, false)

				self.cpkPlayer = CpkPerformPlayer.New(findTF(self._tf, "window_cpk"))
				self.dialoguePlayer = DialoguePerformPlayer.New(findTF(self._tf, "window_dialogue"))
				self.picturePlayer = PictruePerformPlayer.New(findTF(self._tf, "window_picture"))
				self.storyPlayer = StoryPerformPlayer.New(findTF(self._tf, "window_story"))

				setActive(self._go, false)

				self.status = var_0_2

				arg_4_0()
			end)
		end)
	end

	seriesAsync(var_3_0, function()
		for iter_6_0, iter_6_1 in ipairs(self.callbacks) do
			existCall(iter_6_1)
		end

		self.callbacks = {}
	end)
end

function var_0_0:PlayOne(arg_7_1, arg_7_2, arg_7_3, arg_7_4)
	assert(pg.child_performance[arg_7_1], "child_performance not exist id: " .. arg_7_1)

	if not self:CheckState() then
		var_0_12("perform state error" .. self.status)

		return nil
	end

	var_0_12("OnlyOne Play")
	self:Show()
	self:play(arg_7_1, function()
		self:Hide()

		if arg_7_2 then
			arg_7_2()
		end
	end, arg_7_3, arg_7_4)
end

function var_0_0:PlayGroup(arg_9_1, arg_9_2, arg_9_3, arg_9_4)
	local var_9_0 = {}

	for iter_9_0, iter_9_1 in ipairs(arg_9_1) do
		table.insert(var_9_0, function(arg_10_0)
			self:play(iter_9_1, arg_10_0, arg_9_3, arg_9_4)
		end)
	end

	self:Show()
	seriesAsync(var_9_0, function(arg_11_0)
		self:Hide()

		if arg_9_2 then
			arg_9_2()
		end
	end)
end

function var_0_0:play(arg_12_1, arg_12_2, arg_12_3, arg_12_4)
	assert(pg.child_performance[arg_12_1], "child_performance not exist id: " .. arg_12_1)

	if not self:CheckState() then
		var_0_12("perform state error" .. self.status)

		return nil
	end

	var_0_12("Play Perform:", arg_12_1)
	self:addTaskProgress(arg_12_1)

	self.status = var_0_4

	local function var_12_0()
		self.status = var_0_5

		if arg_12_2 then
			arg_12_2()
		end
	end

	local var_12_1 = pg.child_performance[arg_12_1]

	self:setWindowStatus(pg.child_performance[arg_12_1])
	switch(pg.child_performance[arg_12_1].type, {
		[EducateConst.PERFORM_TYPE_ANIM] = function()
			self.cpkPlayer:Play(var_12_1, var_12_0, arg_12_4)
		end,
		[EducateConst.PERFORM_TYPE_WORD] = function()
			local var_15_0 = {}

			var_15_0.drops = arg_12_3 or {}

			self.dialoguePlayer:Play(setmetatable(var_15_0, {
				__index = var_12_1
			}), var_12_0)
		end,
		[EducateConst.PERFORM_TYPE_STORY] = function()
			self.storyPlayer:Play(var_12_1, var_12_0)
		end,
		[EducateConst.PERFORM_TYPE_PICTURE] = function()
			self.picturePlayer:Play(var_12_1, var_12_0, arg_12_4)
		end
	})
end

function var_0_0.addTaskProgress(arg_18_0, arg_18_1)
	local var_18_0 = {}
	local var_18_1 = {}
	local var_18_2 = {}

	for iter_18_0, iter_18_1 in ipairs((getProxy(EducateProxy):GetTaskProxy():GetPerformAddTasks(arg_18_1))) do
		if iter_18_1:IsMind() then
			table.insert(var_18_0, {
				progress = 1,
				task_id = iter_18_1.id
			})
		end

		if iter_18_1:IsTarget() then
			table.insert(var_18_1, {
				progress = 1,
				task_id = iter_18_1.id
			})
		end

		if iter_18_1:IsMain() then
			table.insert(var_18_2, {
				progress = 1,
				task_id = iter_18_1.id
			})
		end
	end

	if #var_18_0 > 0 then
		pg.m02:sendNotification(GAME.EDUCATE_ADD_TASK_PROGRESS, {
			system = EducateTask.SYSTEM_TYPE_MIND,
			progresses = var_18_0
		})
	end

	if #var_18_1 > 0 then
		pg.m02:sendNotification(GAME.EDUCATE_ADD_TASK_PROGRESS, {
			system = EducateTask.SYSTEM_TYPE_TARGET,
			progresses = var_18_1
		})
	end

	if #var_18_2 > 0 then
		pg.m02:sendNotification(GAME.EDUCATE_ADD_TASK_PROGRESS, {
			system = EducateTask.STSTEM_TYPE_MAIN,
			progresses = var_18_2
		})
	end
end

function var_0_0.PlayGroupNoHide(arg_19_0, arg_19_1, arg_19_2, arg_19_3, arg_19_4)
	local var_19_0 = {}

	for iter_19_0, iter_19_1 in ipairs(arg_19_1) do
		table.insert(var_19_0, function(arg_20_0)
			arg_19_0:play(iter_19_1, arg_20_0, arg_19_3, arg_19_4)
		end)
	end

	seriesAsync(var_19_0, arg_19_2)
end

function var_0_0:setWindowStatus(arg_21_1)
	setActive(self.cpkPlayer._tf, arg_21_1.cpk_status == var_0_10)
	setActive(self.dialoguePlayer._tf, arg_21_1.dialogue_status == var_0_10)
	setActive(self.picturePlayer._tf, arg_21_1.picture_status == var_0_10)
	setActive(self.storyPlayer._tf, arg_21_1.story_status == var_0_10)
end

function var_0_0:CheckState()
	if self.status == var_0_1 then
		return false
	end

	return true
end

function var_0_0:IsRunning()
	return self.status == var_0_3 or self.status == var_0_4 or self.status == var_0_5
end

function var_0_0:Show()
	self:CheckLoad(function()
		self:_Show()
	end)
end

function var_0_0:_Show()
	self.status = var_0_3

	setActive(self._go, true)
	self._tf:SetAsLastSibling()
end

function var_0_0:Clear()
	self.cpkPlayer:Clear()
	self.dialoguePlayer:Clear()
	self.picturePlayer:Clear()
	self.storyPlayer:Clear()
end

function var_0_0:Show()
	self:CheckLoad(function()
		self:_Show()
	end)
end

function var_0_0:Hide()
	self:Clear()
	setActive(self._go, false)

	self.status = var_0_6
end

function var_0_0:ClearRequest()
	if self.request then
		pg.AutoLoaderMgr.GetInstance():GetBaseLoader():CancelRequest(self.request)

		self.request = nil
	end
end

function var_0_0:Quit()
	self:ClearRequest()

	self._go = nil
	self._tf = nil
	self.status = var_0_7

	if self.cpkPlayer then
		self.cpkPlayer:Dispose()

		self.cpkPlayer = nil
	end

	if self.dialoguePlayer then
		self.dialoguePlayer:Dispose()

		self.dialoguePlayer = nil
	end

	if self.picturePlayer then
		self.picturePlayer:Dispose()

		self.picturePlayer = nil
	end

	if self.storyPlayer then
		self.storyPlayer:Dispose()

		self.storyPlayer = nil
	end
end

function var_0_0:SetParamForUI(arg_33_1)
	self:CheckLoad(function()
		self:_SetParamForUI(arg_33_1)
	end)
end

function var_0_0:_SetParamForUI(arg_35_1)
	self.cpkPlayer:SetUIParam(var_0_0.UI_PARAM[arg_35_1] or var_0_0.UI_PARAM.Default)
end

var_0_0.UI_PARAM = {
	Default = {
		showCpkBg = true,
		sliderPos = {
			x = 0,
			y = 358
		},
		cpkPos = {
			x = 0,
			y = -25
		},
		cpkCoverPos = {
			x = 0,
			y = -380
		}
	},
	EducateSchedulePerformLayer = {
		showCpkBg = false,
		sliderPos = {
			x = 144,
			y = 344
		},
		cpkPos = {
			x = 144,
			y = -25
		},
		cpkCoverPos = {
			x = 144,
			y = -383
		}
	}
}
