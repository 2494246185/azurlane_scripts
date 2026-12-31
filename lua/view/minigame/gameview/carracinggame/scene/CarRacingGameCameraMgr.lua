local CarRacingGameCameraMgr = class("CarRacingGameCameraMgr")
local var_0_1
local var_0_2
local var_0_3 = 1

function CarRacingGameCameraMgr:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._tf = arg_1_1:Find("sceneContainer")
	self._data = arg_1_2
	self._event = arg_1_3
	self.content_width = arg_1_2:GetRoadLen() + arg_1_2:GetRoadList()[1]:GetRoadPos().x + CarRacingGameConst.CAMERA_PIANYI_WIDTH
end

function CarRacingGameCameraMgr:Prepare()
	local var_2_0 = pg.UIMgr.GetInstance().uiCamera.transform:Find("Canvas"):GetComponent(typeof(RectTransform)).rect.width / 2

	var_0_1 = {
		var_2_0 - self.content_width,
		(math.max(CarRacingGameConst.NORMAL_WIDTH - var_2_0, 0))
	}
	var_0_2 = {
		0,
		0
	}
	self.listener = GetOrAddComponent(self._tf, typeof(EventTriggerListener))
	self.velocityXSmoothing = Vector2(0, 0)
	self.offsetPosition = self._tf.anchoredPosition
	self.viewportWidth = var_2_0 * 2
	self._wasAuto = false
	self._autoTransitionStart = nil
	self._autoTransitionElapsed = 0
	self._followScreenX = nil

	self.listener:AddBeginDragFunc(function(arg_3_0, arg_3_1)
		if PlayerPrefs.GetInt(CarRacingGameConst.SET_CAMERA_AUTO) == 1 then
			return
		end

		self.prevPosition = arg_3_1.position
		self.scenePosition = self._tf.anchoredPosition
		self.velocityXSmoothing = Vector2(0, 0)
		self.offsetPosition = self._tf.anchoredPosition
	end)
	self.listener:AddDragFunc(function(arg_4_0, arg_4_1)
		if PlayerPrefs.GetInt(CarRacingGameConst.SET_CAMERA_AUTO) == 1 then
			return
		end

		self.offsetPosition.x = arg_4_1.position.x - self.prevPosition.x + self.scenePosition.x
		self.offsetPosition.y = arg_4_1.position.y - self.prevPosition.y + self.scenePosition.y

		if self.offsetPosition.x > var_0_1[2] then
			self.offsetPosition.x = var_0_1[2] or self.offsetPosition.x
		end

		if self.offsetPosition.x < var_0_1[1] then
			self.offsetPosition.x = var_0_1[1] or self.offsetPosition.x
		end

		if self.offsetPosition.y > var_0_2[2] then
			self.offsetPosition.y = var_0_2[2] or self.offsetPosition.y
		end

		if self.offsetPosition.y < var_0_2[1] then
			self.offsetPosition.y = var_0_2[1] or self.offsetPosition.y
		end
	end)
end

function CarRacingGameCameraMgr:Step()
	local var_5_0 = PlayerPrefs.GetInt(CarRacingGameConst.SET_CAMERA_AUTO) == 1
	local var_5_1 = var_5_0 and not self._wasAuto
	local var_5_2 = self._tf.anchoredPosition

	if var_5_0 then
		local var_5_3 = self._data:GetCarPosx((self._data:GetFarCar()))
		local var_5_4 = self._data:GetCarPosx((self._data:GetNearCar()))
		local var_5_5 = math.max(0, math.min(CarRacingGameConst.CAMERA_AUTO_MAX_DISTANCE, self.viewportWidth - CarRacingGameConst.CAMERA_AUTO_EDGE_PADDING * 2))
		local var_5_6

		if var_5_5 >= var_5_3 - var_5_4 then
			self._followScreenX = nil
			var_5_6 = self.viewportWidth * (CarRacingGameConst.CAMERA_AUTO_FOCUS_RATIO - 0.5) - (var_5_4 + var_5_3) / 2
		else
			self._followScreenX = var_5_1 and self.viewportWidth * (CarRacingGameConst.CAMERA_AUTO_FOCUS_RATIO - 0.5) - var_5_5 / 2 or self._followScreenX or var_5_4 + var_5_2.x
			var_5_6 = self._followScreenX - var_5_4
		end

		self.offsetPosition = Vector2(math.clamp(var_5_6, var_0_1[1], var_0_1[2]), 0)
	else
		self._autoTransitionStart = nil
		self._followScreenX = nil

		if self._wasAuto then
			self.offsetPosition = Vector2(var_5_2.x, var_5_2.y)
			self.velocityXSmoothing = Vector2(0, 0)
		end

		self.offsetPosition.x = math.clamp(self.offsetPosition.x, var_0_1[1], var_0_1[2])
		self.offsetPosition.y = math.clamp(self.offsetPosition.y, var_0_2[1], var_0_2[2])
	end

	self._wasAuto = var_5_0

	if var_5_1 then
		self.velocityXSmoothing = Vector2(0, 0)
		self._autoTransitionStart = Vector2(var_5_2.x, var_5_2.y)
		self._autoTransitionElapsed = 0
	end

	if self._autoTransitionStart then
		self._autoTransitionElapsed = math.min(self._autoTransitionElapsed + Time.deltaTime, var_0_3)
		self._tf.anchoredPosition = Vector2(math.clamp(self._autoTransitionStart.x + (self.offsetPosition.x - self._autoTransitionStart.x) * (self._autoTransitionElapsed / var_0_3 * (self._autoTransitionElapsed / var_0_3) * (3 - 2 * (self._autoTransitionElapsed / var_0_3))), var_0_1[1], var_0_1[2]), math.clamp(self._autoTransitionStart.y + (self.offsetPosition.y - self._autoTransitionStart.y) * (self._autoTransitionElapsed / var_0_3 * (self._autoTransitionElapsed / var_0_3) * (3 - 2 * (self._autoTransitionElapsed / var_0_3))), var_0_2[1], var_0_2[2]))

		if self._autoTransitionElapsed / var_0_3 >= 1 then
			self._autoTransitionStart = nil
		end

		return
	end

	local var_5_8

	var_5_8, self.velocityXSmoothing = Vector2.SmoothDamp(var_5_2, self.offsetPosition, self.velocityXSmoothing, CarRacingGameConst.CAMERA_SMOOTH_TIME)
	var_5_8.x = math.clamp(var_5_8.x, var_0_1[1], var_0_1[2])
	var_5_8.y = math.clamp(var_5_8.y, var_0_2[1], var_0_2[2])
	self._tf.anchoredPosition = var_5_8
end

return CarRacingGameCameraMgr
