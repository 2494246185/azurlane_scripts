local CarRacingGameRunningData = class("CarRacingGameRunningData")

function CarRacingGameRunningData:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._tpl = arg_1_1
	self._sceneMaskTF = arg_1_2
	self._gameVo = arg_1_3

	self:Init()
end

function CarRacingGameRunningData:Init()
	self.sceneBgTF = self._sceneMaskTF:Find("sceneContainer/sceneBg_end")
	self.roadTF = self._sceneMaskTF:Find("sceneContainer/scene_background/content/road")
	self.roadBgTF = self._sceneMaskTF:Find("sceneContainer/scene_background/content/road_bg")
	self.endLinePos = self.sceneBgTF:Find("linePos")
	self.endStopPosTF = self.sceneBgTF:Find("stopPos")
	self.endPosTF = self.sceneBgTF:Find("endPos")
	self.endLine = self.roadTF:Find("end_line")
	self.roadList = {}
	self.carTpl = {}
	self.carList = {}
	self.itemTpl = {}
	self.itemList = {}
	self.bossPos = self.roadTF:Find("bossPos")
	self.bossTpl = self._tpl:Find("boss_tpl")
	self.kill_line = self._tpl:Find("kill_line")
	self._clearCnt = 0
	self._moveCnt = 0

	local var_2_0 = self._sceneMaskTF:Find("sceneContainer")
	local var_2_1 = var_2_0:Find("sceneBg_start")
	local var_2_2 = var_2_0:Find("sceneBg_end")
	local var_2_3 = {
		var_2_0:Find("sceneBg_racing_1"),
		var_2_0:Find("sceneBg_racing_2")
	}

	for iter_2_0, iter_2_1 in ipairs(var_2_3) do
		setActive(iter_2_1, false)
	end

	self._mapSegments = {}

	local var_2_4 = var_2_1.anchoredPosition.x + var_2_1.rect.width * (1 - var_2_1.pivot.x)

	self._roadLen = CarRacingGameConst.CAR_RACING_LEN[1] + CarRacingGameConst.CAR_RACING_REDUCE_LEN

	for iter_2_2, iter_2_3 in ipairs(CarRacingGameConst.CAR_RACING_MAP) do
		local var_2_5 = tf(instantiate(go(var_2_3[iter_2_3])))

		table.insert(self._mapSegments, var_2_5)

		var_2_5.name = "sceneBg_racing_" .. iter_2_3 .. "_" .. iter_2_2

		setParent(var_2_5, var_2_0)

		var_2_5.sizeDelta = Vector2(CarRacingGameConst.CAR_RACING_LEN[iter_2_3], var_2_3[iter_2_3].sizeDelta.y)

		setAnchoredPosition(var_2_5, {
			x = var_2_4 + CarRacingGameConst.CAR_RACING_LEN[iter_2_3] * var_2_5.pivot.x,
			y = var_2_1.anchoredPosition.y
		})
		var_2_5:SetSiblingIndex(var_2_2:GetSiblingIndex())
		setActive(var_2_5, true)

		var_2_4 = var_2_4 + CarRacingGameConst.CAR_RACING_LEN[iter_2_3]
		self._roadLen = self._roadLen + CarRacingGameConst.CAR_RACING_LEN[iter_2_3]
	end

	setAnchoredPosition(var_2_2, {
		x = var_2_4 + var_2_2.rect.width * var_2_2.pivot.x,
		y = var_2_1.anchoredPosition.y
	})

	local var_2_6 = self.roadTF:InverseTransformPoint(self.endLinePos.position)

	setAnchoredPosition(self.endLine, {
		x = var_2_6.x,
		y = var_2_6.y
	})

	for iter_2_4 = 1, #CarRacingGameConst.CAR_TPL do
		table.insert(self.roadList, CarRacingGameRoad.New(self.roadTF:Find(tostring(iter_2_4)), iter_2_4, self._roadLen, (self.roadBgTF:Find(tostring(iter_2_4)))))
		table.insert(self.carTpl, self._tpl:Find(CarRacingGameConst.CAR_TPL[iter_2_4]))

		self.itemList[iter_2_4] = {}
	end

	for iter_2_5 = 1, #CarRacingGameConst.ITEM_TPL do
		table.insert(self.itemTpl, self._tpl:Find(CarRacingGameConst.ITEM_TPL[iter_2_5]))
	end

	self.endPosX = self.roadTF:InverseTransformPoint(self.endPosTF.position).x
	self.stopPosX = self.roadTF:InverseTransformPoint(self.endStopPosTF.position).x
end

function CarRacingGameRunningData:GetBossKilLine()
	return self.kill_line
end

function CarRacingGameRunningData:GetSpeedUpCnt()
	return self._moveCnt
end

function CarRacingGameRunningData:AddSpeedUpCnt()
	self._moveCnt = self._moveCnt + 1
end

function CarRacingGameRunningData:GetClearItemCnt()
	return self._clearCnt
end

function CarRacingGameRunningData:AddClearItemCnt()
	self._clearCnt = self._clearCnt + 1
end

function CarRacingGameRunningData:GetCarTplList()
	return self.carTpl
end

function CarRacingGameRunningData:GetItemTpl(arg_9_1)
	return self.itemTpl[arg_9_1]
end

function CarRacingGameRunningData:GetItemList()
	return self.itemList
end

function CarRacingGameRunningData:GetBossTplAndPos()
	return self.bossTpl, self.bossPos
end

function CarRacingGameRunningData:GetRoadTF()
	return self.roadTF
end

function CarRacingGameRunningData:GetRoadLen()
	return self._roadLen
end

function CarRacingGameRunningData:GetEndPosX()
	return self.endPosX
end

function CarRacingGameRunningData:GetStopPosX()
	return self.stopPosX
end

function CarRacingGameRunningData:RemoveItem(arg_16_1, arg_16_2)
	if self.itemList[arg_16_1][1] == arg_16_2 then
		table.remove(self.itemList[arg_16_1], 1)

		return
	end

	for iter_16_0 = 2, #self.itemList[arg_16_1] do
		if self.itemList[arg_16_1][iter_16_0] == arg_16_2 then
			table.remove(self.itemList[arg_16_1], iter_16_0)

			return
		end
	end
end

function CarRacingGameRunningData:GetCollisionItem(arg_17_1)
	local var_17_0 = self.itemList[arg_17_1:GetID()][1]

	if var_17_0 and var_17_0:GetState() == CarRacingGameItem.State.normal then
		if self.roadList[arg_17_1:GetID()]:GetCarItemDistance() >= var_17_0:GetDistance() then
			return var_17_0
		end
	end
end

function CarRacingGameRunningData:GetRoadList()
	return self.roadList
end

function CarRacingGameRunningData:SetCarList(arg_19_1)
	self.carList = arg_19_1
end

function CarRacingGameRunningData:GetCarList()
	return self.carList
end

function CarRacingGameRunningData:GetCarPosx(arg_21_1)
	return arg_21_1:GetPosX() + self.roadList[arg_21_1:GetID()]:GetRoadPos().x + arg_21_1:GetWeiBuPos().x
end

function CarRacingGameRunningData:GetCarPosY(arg_22_1)
	return arg_22_1:GetPosY() + self.roadList[arg_22_1:GetID()]:GetRoadPos().y + arg_22_1:GetWeiBuPos().y
end

function CarRacingGameRunningData:IsPaused()
	return self._gameVo:IsPaused()
end

function CarRacingGameRunningData:IsSettlement()
	return self._gameVo:IsSettlement()
end

function CarRacingGameRunningData:AddItemList(arg_25_1, arg_25_2)
	table.insert(self.itemList[arg_25_1], arg_25_2)
	table.sort(self.itemList[arg_25_1], function(arg_26_0, arg_26_1)
		return arg_26_0.pos < arg_26_1.pos
	end)
end

function CarRacingGameRunningData:GetNearCar()
	local var_27_0 = self.carList[1]

	for iter_27_0, iter_27_1 in ipairs(self.carList) do
		if iter_27_1:GetDistance() < CarRacingGameConst.BIG_NUM then
			var_27_0 = iter_27_1
		end
	end

	return var_27_0
end

function CarRacingGameRunningData:GetFarCar()
	local var_28_0 = self.carList[1]

	for iter_28_0, iter_28_1 in ipairs(self.carList) do
		if -CarRacingGameConst.BIG_NUM < iter_28_1:GetDistance() then
			var_28_0 = iter_28_1
		end
	end

	return var_28_0
end

function CarRacingGameRunningData:Clear()
	for iter_29_0, iter_29_1 in ipairs(self.roadList) do
		iter_29_1:Clear()
	end

	for iter_29_2, iter_29_3 in ipairs(self.carTpl) do
		setParent(iter_29_3, self._tpl)
	end

	if self.bossTpl then
		setParent(self.bossTpl, self._tpl)
	end

	if self.kill_line then
		setParent(self.kill_line, self._tpl)
	end
end

function CarRacingGameRunningData:Dispose()
	self:Clear()

	self._mapSegments = {}
	self.carList = {}
	self.carTpl = {}
	self.roadList = {}
	self._gameVo = nil
	self._tpl = nil
	self._sceneMaskTF = nil
end

return CarRacingGameRunningData
