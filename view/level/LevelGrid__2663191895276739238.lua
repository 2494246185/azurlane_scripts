local LevelGrid = class("LevelGrid", import("..base.BasePanel"))

LevelGrid.MapDefaultPos = Vector3(420, -1000, -1000)

function LevelGrid:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("level", AutoLoader)
end

function LevelGrid:init()
	LevelGrid.super.init(self)

	self.levelCam = GameObject.Find("LevelCamera"):GetComponent(typeof(Camera))
	GameObject.Find("LevelCamera/Canvas"):GetComponent(typeof(Canvas)).sortingOrder = ChapterConst.PriorityMin - 1
	self.quadTws = {}
	self.presentTws = {}
	self.markTws = {}
	self.tweens = {}
	self.markQuads = {}
	self.pools = {}
	self.edgePools = {}
	self.poolParent = GameObject.Find("__Pool__")
	self.opBtns = {}
	self.itemCells = {}
	self.attachmentCells = {}
	self.extraAttachmentCells = {}
	self.weatherCells = {}
	self.onShipStepChange = nil
	self.onShipArrived = nil
	self.lastSelectedId = -1
	self.quadState = -1
	self.subTeleportTargetLine = nil
	self.missileStrikeTargetLine = nil
	self.cellEdges = {}
	self.walls = {}
	self.material_Add = LoadAny("artresource/effect/common/material/add", "", typeof(Material))
end

function LevelGrid:ExtendItem(arg_3_1, arg_3_2)
	if IsNil(self[arg_3_1]) then
		self[arg_3_1] = arg_3_2
	end
end

function LevelGrid:getFleetPool(arg_4_1)
	local var_4_0 = self.pools["fleet_" .. arg_4_1]

	if not self.pools["fleet_" .. arg_4_1] then
		local var_4_1 = self.shipTpl

		if arg_4_1 == FleetType.Submarine then
			var_4_1 = self.subTpl
		elseif arg_4_1 == FleetType.Transport then
			var_4_1 = self.transportTpl
		end

		var_4_0 = PoolUtil.New(var_4_1.gameObject, 2)
		self.pools["fleet_" .. arg_4_1] = var_4_0
	end

	return var_4_0
end

function LevelGrid:getChampionPool(arg_5_1)
	local var_5_0 = self.pools["champion_" .. arg_5_1]

	if not self.pools["champion_" .. arg_5_1] then
		local var_5_1 = self.championTpl

		if arg_5_1 == ChapterConst.TemplateOni then
			var_5_1 = self.oniTpl
		elseif arg_5_1 == ChapterConst.TemplateEnemy then
			var_5_1 = self.enemyTpl
		end

		var_5_0 = PoolUtil.New(var_5_1.gameObject, 3)
		self.pools["champion_" .. arg_5_1] = var_5_0
	end

	return var_5_0
end

function LevelGrid:AddEdgePool(arg_6_1, arg_6_2, arg_6_3, arg_6_4, arg_6_5)
	if self.edgePools[arg_6_1] then
		return
	end

	local var_6_0 = GameObject.New(arg_6_1)

	var_6_0:AddComponent(typeof(Image)).enabled = false
	self.edgePools[arg_6_1] = PoolUtil.New(var_6_0, 32)

	local var_6_1

	parallelAsync({
		function(arg_7_0)
			if not arg_6_3 then
				arg_7_0()

				return
			end

			self:GetLoader():GetAsset(arg_6_2, arg_6_3, typeof(Sprite), true, function(arg_8_0)
				var_6_1 = arg_8_0

				arg_7_0()
			end)
		end
	}, function()
		if not self.edgePools then
			return
		end

		local function var_9_0(arg_10_0)
			local var_10_0 = go(arg_10_0):GetComponent(typeof(Image))

			var_10_0.enabled = true
			var_10_0.color = type(arg_6_4) == "table" and Color.New(unpack(arg_6_4)) or Color.white

			if arg_6_3 then
				var_10_0.sprite = var_6_1 or nil
			end

			var_10_0.material = arg_6_5 or nil
		end

		if self.edgePools[arg_6_1].prefab then
			var_9_0(self.edgePools[arg_6_1].prefab)
		end

		if self.edgePools[arg_6_1].items then
			for iter_9_0, iter_9_1 in pairs(self.edgePools[arg_6_1].items) do
				var_9_0(iter_9_1)
			end
		end

		if self.cellEdges[arg_6_1] and next(self.cellEdges[arg_6_1]) then
			for iter_9_2, iter_9_3 in pairs(self.cellEdges[arg_6_1]) do
				var_9_0(iter_9_3)
			end
		end
	end)
end

function LevelGrid:GetEdgePool(arg_11_1)
	assert(arg_11_1, "Missing Key")
	assert(self.edgePools[arg_11_1], "Must Create Pool before Using")

	return self.edgePools[arg_11_1]
end

function LevelGrid:initAll(arg_12_1)
	seriesAsync({
		function(arg_13_0)
			self:initPlane()
			self:initDrag()
			onNextTick(arg_13_0)
		end,
		function(arg_14_0)
			if self.exited then
				return
			end

			self:initTargetArrow()
			self:InitDestinationMark()
			onNextTick(arg_14_0)
		end,
		function(arg_15_0)
			if self.exited then
				return
			end

			for iter_15_0 = 0, ChapterConst.MaxRow - 1 do
				for iter_15_1 = 0, ChapterConst.MaxColumn - 1 do
					self:initCell(iter_15_0, iter_15_1)
				end
			end

			self:UpdateItemCells()
			self:updateQuadCells(ChapterConst.QuadStateFrozen)
			onNextTick(arg_15_0)
		end,
		function(arg_16_0)
			if self.exited then
				return
			end

			self:AddEdgePool("SubmarineHunting", "ui/commonUI_atlas", "white_dot", {
				1,
				0,
				0
			}, self.material_Add)
			self:updateAttachments()
			self:UpdateFloor()
			self:UpdateWeatherCells()
			self:InitWalls()
			self:InitIdolsAnim()
			onNextTick(arg_16_0)
		end,
		function(arg_17_0)
			if self.exited then
				return
			end

			parallelAsync({
				function(arg_18_0)
					self:initFleets(arg_18_0)
				end,
				function(arg_19_0)
					self:initChampions(arg_19_0)
				end
			}, arg_17_0)
		end,
		function()
			self:OnChangeSubAutoAttack()
			self:updateQuadCells(ChapterConst.QuadStateNormal)
			existCall(arg_12_1)
		end
	})
end

function LevelGrid:clearAll()
	for iter_21_0, iter_21_1 in pairs(self.tweens) do
		LeanTween.cancel(iter_21_0)
	end

	table.clear(self.tweens)

	if not IsNil(self.cellRoot) then
		self:clearFleets()
		self:clearChampions()
		self:clearTargetArrow()
		self:ClearDestinationMark()
		self:ClearIdolsAnim()

		for iter_21_2, iter_21_3 in pairs(self.itemCells) do
			iter_21_3:Clear()
		end

		table.clear(self.itemCells)

		for iter_21_4, iter_21_5 in pairs(self.attachmentCells) do
			iter_21_5:Clear()
		end

		table.clear(self.attachmentCells)

		for iter_21_6, iter_21_7 in pairs(self.extraAttachmentCells) do
			iter_21_7:Clear()
		end

		table.clear(self.extraAttachmentCells)

		for iter_21_8, iter_21_9 in pairs(self.weatherCells) do
			iter_21_9:Clear()
		end

		table.clear(self.weatherCells)

		for iter_21_10 = 0, ChapterConst.MaxRow - 1 do
			for iter_21_11 = 0, ChapterConst.MaxColumn - 1 do
				self:clearCell(iter_21_10, iter_21_11)
			end
		end

		for iter_21_12, iter_21_13 in pairs(self.walls) do
			iter_21_13:Clear()
		end

		table.clear(self.walls)
		self:GetLoader():RemoveInst(self.cellRoot)
		self:GetLoader():RemoveInst(self.quadRoot)
		self:clearPlane()
	end

	self.material_Add = nil

	for iter_21_14, iter_21_15 in pairs(self.edgePools) do
		iter_21_15:ClearItems()
	end

	self.edgePools = nil

	for iter_21_16, iter_21_17 in pairs(self.pools) do
		iter_21_17:ClearItems()
	end

	self.pools = nil
	GetOrAddComponent(self._tf, "EventTriggerListener").enabled = false

	if self.dragTrigger then
		ClearEventTrigger(self.dragTrigger)

		self.dragTrigger = nil
	end

	LeanTween.cancel(self._tf)
end

local var_0_1 = 640

function LevelGrid:initDrag()
	local var_22_0, var_22_1, var_22_2 = getSizeRate()
	local var_22_3 = var_22_2 * 0.5 / math.tan(math.deg2Rad * self.contextData.chapterVO.theme.fov * 0.5)
	local var_22_4 = math.deg2Rad * self.contextData.chapterVO.theme.angle
	local var_22_5 = Vector3(self.contextData.chapterVO.theme.offsetx, self.contextData.chapterVO.theme.offsety, self.contextData.chapterVO.theme.offsetz) + LevelGrid.MapDefaultPos
	local var_22_6 = var_22_0 * math.clamp((var_22_3 - Vector3.Dot(Vector3(0, -math.sin(math.deg2Rad * self.contextData.chapterVO.theme.angle), -math.cos(math.deg2Rad * self.contextData.chapterVO.theme.angle)), var_22_5)) / var_22_3, 0, 1)
	local var_22_7 = self.plane:Find("display").anchoredPosition
	local var_22_8, var_22_9, var_22_10, var_22_11 = self.contextData.chapterVO:getDragExtend()

	self.leftBound = var_0_1 - var_22_5.x - var_22_7.x - var_22_9
	self.rightBound = var_0_1 - var_22_5.x - var_22_7.x + var_22_8
	self.topBound = LevelGrid.MapDefaultPos.y - var_22_5.y - var_22_7.y + var_22_11
	self.bottomBound = LevelGrid.MapDefaultPos.y - var_22_5.y - var_22_7.y - var_22_10
	self._tf.sizeDelta = Vector2(var_22_1 * 2, var_22_2 * 2)
	self.dragTrigger = GetOrAddComponent(self._tf, "EventTriggerListener")
	self.dragTrigger.enabled = true

	self.dragTrigger:AddDragFunc(function(arg_23_0, arg_23_1)
		self._tf.anchoredPosition.x = math.clamp(self._tf.anchoredPosition.x + arg_23_1.delta.x * var_22_6.x, self.leftBound, self.rightBound)
		self._tf.anchoredPosition.y = math.clamp(self._tf.anchoredPosition.y + arg_23_1.delta.y * var_22_6.y / math.cos(var_22_4), self.bottomBound, self.topBound)
		self._tf.anchoredPosition = self._tf.anchoredPosition
	end)
end

function LevelGrid:initPlane()
	self.levelCam.fieldOfView = self.contextData.chapterVO.theme.fov

	assert(not self:GetLoader():GetInstRequest(self._tf))

	local var_24_0

	self:GetLoader():RegisterInst(self._tf, self:GetLoader():GetPrefab("chapter/plane", "", false, function(arg_25_0)
		var_24_0 = arg_25_0.transform
	end))

	self.plane = nil
	;(nil).name = ChapterConst.PlaneName

	;(nil):SetParent(self._tf, false)

	;(nil).anchoredPosition3D = Vector3(self.contextData.chapterVO.theme.offsetx, self.contextData.chapterVO.theme.offsety, self.contextData.chapterVO.theme.offsetz) + LevelGrid.MapDefaultPos
	self.cellRoot = (nil):Find("cells")
	self.quadRoot = (nil):Find("quads")
	self.bottomMarkRoot = (nil):Find("buttomMarks")
	self.topMarkRoot = (nil):Find("topMarks")
	self.restrictMap = (nil):Find("restrictMap")
	self.UIFXList = (nil):Find("UI_FX_list")

	for iter_24_0 = 1, self.UIFXList.childCount do
		setActive(self.UIFXList:GetChild(iter_24_0 - 1), false)
	end

	local var_24_1 = self.UIFXList:Find(self.contextData.chapterVO:getConfig("uifx"))

	if var_24_1 then
		setActive(var_24_1, true)
	end

	local var_24_2 = self.contextData.chapterVO:getConfig("chapter_fx")

	if type(var_24_2) == "table" then
		for iter_24_1, iter_24_2 in pairs(var_24_2) do
			if #iter_24_1 <= 0 then
				return
			end

			self:GetLoader():GetPrefab("effect/" .. iter_24_1, iter_24_1, true, function(arg_26_0)
				setParent(arg_26_0, self.UIFXList)

				if iter_24_2.offset then
					tf(arg_26_0).localPosition = Vector3(unpack(iter_24_2.offset))
				end

				if iter_24_2.rotation then
					tf(arg_26_0).localRotation = Quaternion.Euler(unpack(iter_24_2.rotation))
				end
			end)
		end
	end

	local var_24_3 = (nil):Find("display")

	GetImageSpriteFromAtlasAsync("chapter/pic/" .. self.contextData.chapterVO.theme.assetSea, self.contextData.chapterVO.theme.assetSea, (var_24_3:Find("mask/sea")))

	self.indexMin, self.indexMax = self.contextData.chapterVO.indexMin, self.contextData.chapterVO.indexMax

	local var_24_4 = Vector2.Scale(Vector2(self.indexMin.y, ChapterConst.MaxRow * 0.5 - self.indexMax.x - 1), self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace)
	local var_24_5 = Vector2.Scale(Vector2(self.indexMax.y - self.indexMin.y + 1, self.indexMax.x - self.indexMin.x + 1), self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace)

	var_24_3.anchoredPosition = var_24_4 + var_24_5 * 0.5
	var_24_3.sizeDelta = var_24_5
	self.restrictMap.anchoredPosition = var_24_4 + var_24_5 * 0.5
	self.restrictMap.sizeDelta = var_24_5

	local var_24_6 = Vector2(math.floor(var_24_3.sizeDelta.x / (self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace).x), math.floor(var_24_3.sizeDelta.y / (self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace).y))
	local var_24_7 = var_24_3:Find("ABC")
	local var_24_8 = var_24_7:GetChild(0)
	local var_24_9 = var_24_7:GetComponent(typeof(GridLayoutGroup))

	var_24_9.cellSize = Vector2(self.contextData.chapterVO.theme.cellSize.x, self.contextData.chapterVO.theme.cellSize.y)
	var_24_9.spacing = Vector2(self.contextData.chapterVO.theme.cellSpace.x, self.contextData.chapterVO.theme.cellSpace.y)
	var_24_9.padding.left = self.contextData.chapterVO.theme.cellSpace.x

	for iter_24_3 = var_24_7.childCount - 1, var_24_6.x, -1 do
		Destroy(var_24_7:GetChild(iter_24_3))
	end

	for iter_24_4 = var_24_7.childCount, var_24_6.x - 1 do
		Instantiate(var_24_8).transform:SetParent(var_24_7, false)
	end

	for iter_24_5 = 0, var_24_6.x - 1 do
		setText(var_24_7:GetChild(iter_24_5), string.char(string.byte("A") + iter_24_5))
	end

	local var_24_10 = var_24_3:Find("123")
	local var_24_11 = var_24_10:GetChild(0)
	local var_24_12 = var_24_10:GetComponent(typeof(GridLayoutGroup))

	var_24_12.cellSize = Vector2(self.contextData.chapterVO.theme.cellSize.x, self.contextData.chapterVO.theme.cellSize.y)
	var_24_12.spacing = Vector2(self.contextData.chapterVO.theme.cellSpace.x, self.contextData.chapterVO.theme.cellSpace.y)
	var_24_12.padding.top = self.contextData.chapterVO.theme.cellSpace.y

	for iter_24_6 = var_24_10.childCount - 1, var_24_6.y, -1 do
		Destroy(var_24_10:GetChild(iter_24_6))
	end

	for iter_24_7 = var_24_10.childCount, var_24_6.y - 1 do
		Instantiate(var_24_11).transform:SetParent(var_24_10, false)
	end

	for iter_24_8 = 0, var_24_6.y - 1 do
		setText(var_24_10:GetChild(iter_24_8), 1 + iter_24_8)
	end

	local var_24_13 = var_24_3:Find("linev")
	local var_24_14 = var_24_13:GetChild(0)
	local var_24_15 = var_24_13:GetComponent(typeof(GridLayoutGroup))

	var_24_15.cellSize = Vector2(ChapterConst.LineCross, var_24_3.sizeDelta.y)
	var_24_15.spacing = Vector2((self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace).x - ChapterConst.LineCross, 0)
	var_24_15.padding.left = math.floor(var_24_15.spacing.x)

	for iter_24_9 = var_24_13.childCount - 1, math.max(var_24_6.x - 1, 0), -1 do
		if iter_24_9 > 0 then
			Destroy(var_24_13:GetChild(iter_24_9))
		end
	end

	for iter_24_10 = var_24_13.childCount, var_24_6.x - 2 do
		Instantiate(var_24_14).transform:SetParent(var_24_13, false)
	end

	local var_24_16 = var_24_3:Find("lineh")
	local var_24_17 = var_24_16:GetChild(0)
	local var_24_18 = var_24_16:GetComponent(typeof(GridLayoutGroup))

	var_24_18.cellSize = Vector2(var_24_3.sizeDelta.x, ChapterConst.LineCross)
	var_24_18.spacing = Vector2(0, (self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace).y - ChapterConst.LineCross)
	var_24_18.padding.top = math.floor(var_24_18.spacing.y)

	for iter_24_11 = var_24_16.childCount - 1, math.max(var_24_6.y - 1, 0), -1 do
		if iter_24_11 > 0 then
			Destroy(var_24_16:GetChild(iter_24_11))
		end
	end

	for iter_24_12 = var_24_16.childCount, var_24_6.y - 2 do
		Instantiate(var_24_17).transform:SetParent(var_24_16, false)
	end

	local var_24_19 = GetOrAddComponent(var_24_3:Find("mask"), "RawImage")
	local var_24_20 = var_24_3:Find("seaBase/sea")

	if self.contextData.chapterVO.theme.seaBase and self.contextData.chapterVO.theme.seaBase ~= "" then
		setActive(var_24_20, true)
		GetImageSpriteFromAtlasAsync("chapter/pic/" .. self.contextData.chapterVO.theme.seaBase, self.contextData.chapterVO.theme.seaBase, var_24_20)

		var_24_19.enabled = true
		var_24_19.uvRect = UnityEngine.Rect.New(0, 0, 1, -1)
	else
		setActive(var_24_20, false)

		var_24_19.enabled = false
	end
end

function LevelGrid:updatePoisonArea()
	local var_27_0 = GetOrAddComponent(self._tf:Find("plane/display/mask"), "RawImage")

	if not var_27_0.enabled then
		return
	end

	var_27_0.texture = self:getPoisonTex()
end

function LevelGrid:getPoisonTex()
	local var_28_0 = self.contextData.chapterVO
	local var_28_1 = self._tf:Find("plane/display")
	local var_28_2 = 256
	local var_28_3

	if self.preChapterId ~= self.contextData.chapterVO.id then
		var_28_3 = UnityEngine.Texture2D.New(var_28_2, (math.floor(var_28_2 / (var_28_1.sizeDelta.x / var_28_1.sizeDelta.y))))
		self.maskTexture = var_28_3
		self.preChapterId = var_28_0.id
	else
		var_28_3 = self.maskTexture
	end

	local var_28_4 = {}
	local var_28_5 = var_28_0:getPoisonArea(var_28_2 / var_28_1.sizeDelta.x)

	if self.poisonRectDir == nil then
		var_28_4 = var_28_5
	else
		for iter_28_0, iter_28_1 in pairs(var_28_5) do
			if self.poisonRectDir[iter_28_0] == nil then
				var_28_4[iter_28_0] = iter_28_1
			end
		end
	end

	local function var_28_6(arg_29_0)
		for iter_29_0 = arg_29_0.x, arg_29_0.w + arg_29_0.x do
			for iter_29_1 = arg_29_0.y, arg_29_0.h + arg_29_0.y do
				var_28_3:SetPixel(iter_29_0, iter_29_1, Color.New(1, 1, 1, 0))
			end
		end
	end

	for iter_28_2, iter_28_3 in pairs(var_28_4) do
		var_28_6(iter_28_3)
	end

	var_28_3:Apply()

	self.poisonRectDir = var_28_5

	return var_28_3
end

function LevelGrid:showFleetPoisonDamage(arg_30_1, arg_30_2)
	if self.cellFleets[self.contextData.chapterVO.fleets[arg_30_1].id] then
		self.cellFleets[self.contextData.chapterVO.fleets[arg_30_1].id]:showPoisonDamage(arg_30_2)
	end
end

function LevelGrid:clearPlane()
	self:killQuadTws()
	self:killPresentTws()
	self:ClearEdges()
	self:hideQuadMark()

	self.cellRoot = nil
	self.quadRoot = nil
	self.bottomMarkRoot = nil
	self.topMarkRoot = nil
	self.restrictMap = nil

	clearImageSprite((self._tf:Find(ChapterConst.PlaneName):Find("display/seaBase/sea")))
	self:GetLoader():RemoveInst(self._tf)
end

function LevelGrid:initFleets(arg_32_1)
	if self.cellFleets then
		existCall(arg_32_1)

		return
	end

	self.cellFleets = {}

	table.ParallelIpairsAsync(self.contextData.chapterVO.fleets, function(arg_33_0, arg_33_1, arg_33_2)
		if arg_33_1:getFleetType() == FleetType.Support then
			return arg_33_2()
		end

		self:InitFleetCell(arg_33_1.id, arg_33_2)
	end, arg_32_1)
end

function LevelGrid:InitFleetCell(arg_34_1, arg_34_2)
	local var_34_0 = self.contextData.chapterVO
	local var_34_1 = self.contextData.chapterVO:getFleetById(arg_34_1)

	if not var_34_1:isValid() then
		existCall(arg_34_2)

		return
	end

	local var_34_3 = self:getFleetPool(var_34_1:getFleetType()):Dequeue()

	var_34_3.transform.localEulerAngles = Vector3(-var_34_0.theme.angle, 0, 0)

	setParent(var_34_3, self.cellRoot, false)
	setActive(var_34_3, true)

	local var_34_4 = var_34_1:getFleetType()
	local var_34_6 = (var_34_4 == FleetType.Transport and TransportCellView or var_34_4 == FleetType.Submarine and SubCellView or FleetCellView).New(var_34_3)

	var_34_6.fleetType = var_34_4

	if var_34_4 == FleetType.Normal or var_34_4 == FleetType.Submarine then
		var_34_6:SetAction(ChapterConst.ShipIdleAction)
	end

	var_34_6.tf.localPosition = var_34_0.theme:GetLinePosition(var_34_1.line.row, var_34_1.line.column)
	self.cellFleets[arg_34_1] = var_34_6

	self:RefreshFleetCell(arg_34_1, arg_34_2)
end

function LevelGrid:RefreshFleetCells(arg_35_1)
	if not self.cellFleets then
		self:initFleets(arg_35_1)

		return
	end

	local var_35_0 = self.contextData.chapterVO
	local var_35_1 = {}

	for iter_35_0, iter_35_1 in pairs(self.cellFleets) do
		if not var_35_0:getFleetById(iter_35_0) then
			table.insert(var_35_1, iter_35_0)
		end
	end

	for iter_35_2, iter_35_3 in pairs(var_35_1) do
		self:ClearFleetCell(iter_35_3)
	end

	table.ParallelIpairsAsync(var_35_0.fleets, function(arg_36_0, arg_36_1, arg_36_2)
		if arg_36_1:getFleetType() == FleetType.Support then
			return arg_36_2()
		end

		if not self.cellFleets[arg_36_1.id] then
			self:InitFleetCell(arg_36_1.id, arg_36_2)
		else
			self:RefreshFleetCell(arg_36_1.id, arg_36_2)
		end
	end, arg_35_1)
end

function LevelGrid:RefreshFleetCell(arg_37_1, arg_37_2)
	local var_37_0 = self.contextData.chapterVO:getFleetById(arg_37_1)
	local var_37_1 = self.cellFleets[arg_37_1]
	local var_37_2
	local var_37_3

	if var_37_0:isValid() then
		if var_37_0:getFleetType() == FleetType.Transport then
			var_37_2 = var_37_0:getPrefab()
		else
			local var_37_4 = self.contextData.chapterVO:getMapShip(var_37_0)

			if var_37_4 then
				var_37_2 = var_37_4:getPrefab()
				var_37_3 = var_37_4:getAttachmentPrefab()
			end
		end
	end

	if not var_37_2 then
		self:ClearFleetCell(arg_37_1)
		existCall(arg_37_2)

		return
	end

	self.cellFleets[arg_37_1].go.name = "cell_fleet_" .. var_37_2

	self.cellFleets[arg_37_1]:SetLine(var_37_0.line)

	if self.cellFleets[arg_37_1].fleetType == FleetType.Transport then
		self.cellFleets[arg_37_1]:LoadIcon(var_37_2, function()
			var_37_1:GetRotatePivot().transform.localRotation = var_37_0.rotation

			self:updateFleet(arg_37_1, arg_37_2)
		end)
	else
		self.cellFleets[arg_37_1]:LoadSpine(var_37_2, nil, var_37_3, function()
			var_37_1:GetRotatePivot().transform.localRotation = var_37_0.rotation

			self:updateFleet(arg_37_1, arg_37_2)
		end)
	end
end

function LevelGrid:clearFleets()
	if self.cellFleets then
		for iter_40_0, iter_40_1 in pairs(self.cellFleets) do
			self:ClearFleetCell(iter_40_0)
		end

		self.cellFleets = nil
	end
end

function LevelGrid:ClearFleetCell(arg_41_1)
	if not self.cellFleets[arg_41_1] then
		return
	end

	self.cellFleets[arg_41_1]:Clear()
	LeanTween.cancel(self.cellFleets[arg_41_1].go)
	setActive(self.cellFleets[arg_41_1].go, false)
	setParent(self.cellFleets[arg_41_1].go, self.poolParent, false)
	self:getFleetPool(self.cellFleets[arg_41_1].fleetType):Enqueue(self.cellFleets[arg_41_1].go, false)

	if self.opBtns[arg_41_1] then
		Destroy(self.opBtns[arg_41_1].gameObject)

		self.opBtns[arg_41_1] = nil
	end

	self.cellFleets[arg_41_1] = nil
end

function LevelGrid:UpdateFleets(arg_42_1)
	table.ParallelIpairsAsync(self.contextData.chapterVO.fleets, function(arg_43_0, arg_43_1, arg_43_2)
		if arg_43_1:getFleetType() == FleetType.Support then
			return arg_43_2()
		end

		self:updateFleet(arg_43_1.id, arg_43_2)
	end, arg_42_1)
end

function LevelGrid:updateFleet(arg_44_1, arg_44_2)
	local var_44_0 = self.contextData.chapterVO
	local var_44_1 = self.cellFleets[arg_44_1]
	local var_44_2 = self.contextData.chapterVO:getFleetById(arg_44_1)

	if self.cellFleets[arg_44_1] then
		local var_44_3 = var_44_2.line
		local var_44_4 = var_44_2:isValid()

		setActive(var_44_1.go, var_44_4)
		var_44_1:RefreshLinePosition(var_44_0, var_44_3)

		local var_44_5 = var_44_2:getFleetType()

		if var_44_5 == FleetType.Normal then
			local var_44_6 = var_44_0:GetEnemy(var_44_3.row, var_44_3.column)
			local var_44_7 = tobool(var_44_6)
			local var_44_8

			if var_44_6 then
				var_44_8 = var_44_6.attachment or nil
			end

			local var_44_9 = var_44_0:existFleet(FleetType.Transport, var_44_3.row, var_44_3.column)

			var_44_1:SetSpineVisible(not var_44_7 and not var_44_9)

			local var_44_10 = table.indexof(var_44_0.fleets, var_44_2) == var_44_0.findex

			setActive(var_44_1.tfArrow, var_44_10)
			setActive(var_44_1.tfOp, false)

			local var_44_11 = self.opBtns[arg_44_1]

			if not self.opBtns[arg_44_1] then
				var_44_11 = tf(Instantiate(var_44_1.tfOp))
				var_44_11.name = "op" .. arg_44_1

				var_44_11:SetParent(self._tf, false)

				var_44_11.localEulerAngles = Vector3(-var_44_0.theme.angle, 0, 0)

				local var_44_12 = GetOrAddComponent(var_44_11, typeof(Canvas))

				GetOrAddComponent(go(var_44_11), typeof(GraphicRaycaster))

				var_44_12.overrideSorting = true
				var_44_12.sortingOrder = ChapterConst.PriorityMax
				self.opBtns[arg_44_1] = var_44_11

				self:UpdateOpBtns()
			end

			var_44_11.position = var_44_1.tfOp.position

			local var_44_13 = var_44_6 and ChapterConst.IsBossCell(var_44_6)
			local var_44_14 = false

			if var_44_7 and var_44_8 == ChapterConst.AttachChampion then
				local var_44_15 = pg.expedition_data_template[var_44_0:getChampion(var_44_3.row, var_44_3.column):GetLastID()]

				if var_44_15 then
					var_44_14 = var_44_15.ai == ChapterConst.ExpeditionAILair
				end
			end

			var_44_13 = var_44_13 or var_44_14

			local var_44_16 = _.any(var_44_0.fleets, function(arg_45_0)
				return arg_45_0.id ~= var_44_2.id and arg_45_0:getFleetType() == FleetType.Normal and arg_45_0:isValid()
			end)
			local var_44_17 = var_44_10 and var_44_4 and var_44_7
			local var_44_18 = var_44_11:Find("retreat")

			setActive(var_44_18:Find("retreat"), var_44_10 and var_44_4 and var_44_7 and not var_44_13 and var_44_16)
			setActive(var_44_18:Find("escape"), var_44_17 and var_44_13)
			setActive(var_44_18, var_44_18:Find("retreat").gameObject.activeSelf or var_44_18:Find("escape").gameObject.activeSelf)

			if var_44_18.gameObject.activeSelf then
				onButton(self, var_44_18, function()
					if self.parent:isfrozen() then
						return
					end

					if var_44_13 then
						(function()
							for iter_47_0, iter_47_1 in ipairs({
								{
									1,
									0
								},
								{
									-1,
									0
								},
								{
									0,
									1
								},
								{
									0,
									-1
								}
							}) do
								if var_44_0:considerAsStayPoint(ChapterConst.SubjectPlayer, var_44_3.row + iter_47_1[1], var_44_3.column + iter_47_1[2]) and not var_44_0:existEnemy(ChapterConst.SubjectPlayer, var_44_3.row + iter_47_1[1], var_44_3.column + iter_47_1[2]) then
									self:emit(LevelMediator2.ON_OP, {
										type = ChapterConst.OpMove,
										id = var_44_2.id,
										arg1 = var_44_3.row + iter_47_1[1],
										arg2 = var_44_3.column + iter_47_1[2],
										ordLine = var_44_2.line
									})

									return false
								end
							end

							pg.TipsMgr.GetInstance():ShowTips(i18n("no_way_to_escape"))

							return true
						end)()
					else
						pg.MsgboxMgr.GetInstance():ShowMsgBox({
							content = i18n("levelScene_who_to_retreat", var_44_2.name),
							onYes = function()
								self:emit(LevelMediator2.ON_OP, {
									type = ChapterConst.OpRetreat,
									id = var_44_2.id
								})
							end
						})
					end
				end, SFX_UI_WEIGHANCHOR_WITHDRAW)
			end

			setActive(var_44_11:Find("exchange"), false)
			setActive(var_44_1.tfAmmo, not var_44_9)

			local var_44_19, var_44_20 = var_44_0:getFleetAmmo(var_44_2)
			local var_44_21 = var_44_20 .. "/" .. var_44_19

			if var_44_20 == 0 then
				var_44_21 = setColorStr(var_44_21, COLOR_RED)
			end

			setText(var_44_1.tfAmmoText, var_44_21)

			if var_44_7 or var_44_9 then
				if var_44_7 and var_44_8 == ChapterConst.AttachChampion and var_44_0:getChampion(var_44_3.row, var_44_3.column):getPoolType() == ChapterConst.TemplateChampion then
					var_44_1.tfArrow.anchoredPosition = Vector2(0, 180)
					var_44_1.tfAmmo.anchoredPosition = Vector2(60, 100)
				else
					var_44_1.tfArrow.anchoredPosition = Vector2(0, 100)
					var_44_1.tfAmmo.anchoredPosition = Vector2(22, 56)
				end

				var_44_1.tfAmmo:SetAsLastSibling()
			else
				var_44_1.tfArrow.anchoredPosition = Vector2(0, 175)
				var_44_1.tfAmmo.anchoredPosition = Vector2(-60, 85)
			end

			if var_44_1:GetSpineRole() and var_44_10 and self.lastSelectedId ~= var_44_2.id then
				if not var_44_7 and not var_44_9 and self.lastSelectedId ~= -1 then
					var_44_1:TweenShining()
				end

				self.lastSelectedId = var_44_2.id
			end

			var_44_1:SetActiveNoPassIcon((var_44_0:existBarrier(var_44_3.row, var_44_3.column)))
			var_44_1:UpdateIconRecordedFlag((table.contains(var_44_2:GetStatusStrategy(), ChapterConst.StrategyIntelligenceRecorded)))
		elseif var_44_5 == FleetType.Submarine then
			local var_44_22 = var_44_0:existEnemy(ChapterConst.SubjectPlayer, var_44_3.row, var_44_3.column) or var_44_0:existAlly(var_44_2)

			var_44_1:SetActiveModel(not var_44_22 and var_44_0.subAutoAttack == 1)
			setActive(var_44_1.tfAmmo, not var_44_22)

			local var_44_23, var_44_24 = var_44_0:getFleetAmmo(var_44_2)
			local var_44_25 = var_44_24 .. "/" .. var_44_23

			if var_44_24 == 0 then
				var_44_25 = setColorStr(var_44_25, COLOR_RED)
			end

			setText(var_44_1.tfAmmoText, var_44_25)
		elseif var_44_5 == FleetType.Transport then
			setText(var_44_1.tfHpText, var_44_2:getRestHp() .. "/" .. var_44_2:getTotalHp())
			GetImageSpriteFromAtlasAsync("enemies/" .. var_44_2:getPrefab(), "", var_44_1.tfIcon, true)
			setActive(var_44_1.tfFighting, (var_44_0:existEnemy(ChapterConst.SubjectPlayer, var_44_3.row, var_44_3.column)))
		end
	end

	existCall(arg_44_2)
end

function LevelGrid:UpdateOpBtns()
	table.Foreach(self.opBtns, function(arg_50_0, arg_50_1)
		setActive(arg_50_1, self.quadState == ChapterConst.QuadStateNormal)
	end)
end

function LevelGrid:GetCellFleet(arg_51_1)
	return self.cellFleets[arg_51_1]
end

function LevelGrid:initTargetArrow()
	self.arrowTarget = cloneTplTo(self.arrowTpl, self._tf)

	pg.ViewUtils.SetLayer(tf(self.arrowTarget), Layer.UI)

	GetOrAddComponent(self.arrowTarget, typeof(Canvas)).overrideSorting = true
	self.arrowTarget.localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)

	setActive(self.arrowTarget, false)
end

function LevelGrid:updateTargetArrow(arg_53_1)
	local var_53_0 = self.contextData.chapterVO

	self.arrowTarget:SetParent((self.cellRoot:Find((ChapterCell.Line2Name(arg_53_1.row, arg_53_1.column)))))

	local var_53_1, var_53_2 = (function()
		local var_54_0, var_54_1 = var_53_0:existEnemy(ChapterConst.SubjectPlayer, arg_53_1.row, arg_53_1.column)

		if not var_54_0 then
			return false
		end

		if var_54_1 == ChapterConst.AttachChampion then
			local var_54_2 = var_53_0:getChampion(arg_53_1.row, arg_53_1.column)

			if not var_54_2 then
				return false
			end

			return var_54_2:getPoolType() == "common", var_54_2:getScale() / 100
		elseif ChapterConst.IsEnemyAttach(var_54_1) then
			local var_54_3 = var_53_0:getChapterCell(arg_53_1.row, arg_53_1.column)
			local var_54_4

			if not var_54_3 or var_54_3.flag ~= ChapterConst.CellFlagActive then
				do return false end

				var_54_4 = pg.expedition_data_template[var_54_3.attachmentId].icon_type == 2
			end

			return var_54_4, pg.expedition_data_template[var_54_3.attachmentId].scale / 100
		end
	end)()

	self.arrowTarget.localPosition = var_53_1 and Vector3(0, 20 + 80 * var_53_2, -80 * var_53_2) or Vector3(0, 20, 0)

	local var_53_3 = self.arrowTarget:GetComponent(typeof(Canvas))

	if var_53_3 then
		var_53_3.sortingOrder = arg_53_1.row * ChapterConst.PriorityPerRow + ChapterConst.CellPriorityTopMark
	end
end

function LevelGrid:clearTargetArrow()
	if not IsNil(self.arrowTarget) then
		Destroy(self.arrowTarget)

		self.arrowTarget = nil
	end
end

function LevelGrid:InitDestinationMark()
	local var_56_0 = cloneTplTo(self.destinationMarkTpl, self._tf)

	pg.ViewUtils.SetLayer(tf(var_56_0), Layer.UI)

	GetOrAddComponent(var_56_0, typeof(Canvas)).overrideSorting = true

	setActive(var_56_0, false)

	tf(var_56_0).localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)
	self.destinationMark = tf(var_56_0)
end

function LevelGrid:UpdateDestinationMark(arg_57_1)
	if not arg_57_1 then
		self.destinationMark:SetParent(self._tf)
		setActive(go(self.destinationMark), false)

		return
	end

	setActive(go(self.destinationMark), true)
	self.destinationMark:SetParent((self.cellRoot:Find((ChapterCell.Line2Name(arg_57_1.row, arg_57_1.column)))))

	self.destinationMark.localPosition = Vector3(0, 40, -40)

	local var_57_0 = self.destinationMark:GetComponent(typeof(Canvas))

	if var_57_0 then
		var_57_0.sortingOrder = arg_57_1.row * ChapterConst.PriorityPerRow + ChapterConst.CellPriorityTopMark
	end
end

function LevelGrid:ClearDestinationMark()
	if not IsNil(self.destinationMark) then
		Destroy(self.destinationMark)

		self.destinationMark = nil
	end
end

function LevelGrid:initChampions(arg_59_1)
	if self.cellChampions then
		existCall(arg_59_1)

		return
	end

	self.cellChampions = {}

	table.ParallelIpairsAsync(self.contextData.chapterVO.champions, function(arg_60_0, arg_60_1, arg_60_2)
		self.cellChampions[arg_60_0] = false

		if arg_60_1.flag ~= ChapterConst.CellFlagDisabled then
			self:InitChampion(arg_60_0, arg_60_2)
		else
			arg_60_2()
		end
	end, arg_59_1)
end

function LevelGrid:InitChampion(arg_61_1, arg_61_2)
	local var_61_0 = self.contextData.chapterVO.champions[arg_61_1]
	local var_61_1 = self.contextData.chapterVO.champions[arg_61_1]:getPoolType()
	local var_61_2 = self:getChampionPool(var_61_1):Dequeue()

	var_61_2.name = "cell_champion_" .. self.contextData.chapterVO.champions[arg_61_1]:getPrefab()
	var_61_2.transform.localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)

	setParent(var_61_2, self.cellRoot, false)
	setActive(var_61_2, true)

	local var_61_3

	if var_61_1 == ChapterConst.TemplateChampion then
		var_61_3 = DynamicChampionCellView
	elseif var_61_1 == ChapterConst.TemplateEnemy then
		var_61_3 = DynamicEggCellView
	elseif var_61_1 == ChapterConst.TemplateOni then
		var_61_3 = OniCellView
	end

	local var_61_4 = var_61_3.New(var_61_2)

	self.cellChampions[arg_61_1] = var_61_4

	var_61_4:SetLine({
		row = var_61_0.row,
		column = var_61_0.column
	})
	var_61_4:SetPoolType(var_61_1)

	if var_61_4.GetRotatePivot then
		tf(var_61_4:GetRotatePivot()).localRotation = var_61_0.rotation
	end

	if var_61_1 == ChapterConst.TemplateChampion then
		var_61_4:SetAction(ChapterConst.ShipIdleAction)

		if var_61_0.flag == ChapterConst.CellFlagDiving then
			var_61_4:SetAction(ChapterConst.ShipSwimAction)
		end

		var_61_4:LoadSpine(var_61_0:getPrefab(), var_61_0:getScale(), var_61_0:getConfig("effect_prefab"), function()
			self:updateChampion(arg_61_1, arg_61_2)
		end)
	elseif var_61_1 == ChapterConst.TemplateEnemy then
		var_61_4:LoadIcon(var_61_0:getPrefab(), var_61_0:getConfigTable(), function()
			self:updateChampion(arg_61_1, arg_61_2)
		end)
	elseif var_61_1 == ChapterConst.TemplateOni then
		self:updateChampion(arg_61_1, arg_61_2)
	end
end

function LevelGrid:updateChampions(arg_64_1)
	table.ParallelIpairsAsync(self.cellChampions, function(arg_65_0, arg_65_1, arg_65_2)
		self:updateChampion(arg_65_0, arg_65_2)
	end, arg_64_1)
end

function LevelGrid:updateChampion(arg_66_1, arg_66_2)
	if self.cellChampions[arg_66_1] and self.contextData.chapterVO.champions[arg_66_1] then
		self.cellChampions[arg_66_1]:UpdateChampionCell(self.contextData.chapterVO, self.contextData.chapterVO.champions[arg_66_1], arg_66_2)
	end
end

function LevelGrid:updateOni()
	local var_67_0

	for iter_67_0, iter_67_1 in ipairs(self.contextData.chapterVO.champions) do
		if iter_67_1.attachment == ChapterConst.AttachOni then
			var_67_0 = iter_67_0

			break
		end
	end

	if var_67_0 then
		self:updateChampion(var_67_0)
	end
end

function LevelGrid:clearChampions()
	if self.cellChampions then
		for iter_68_0, iter_68_1 in ipairs(self.cellChampions) do
			if iter_68_1 then
				iter_68_1:Clear()
				LeanTween.cancel(iter_68_1.go)
				setActive(iter_68_1.go, false)
				setParent(iter_68_1.go, self.poolParent, false)
				self:getChampionPool(iter_68_1:GetPoolType()):Enqueue(iter_68_1.go, false)
			end
		end

		self.cellChampions = nil
	end
end

function LevelGrid:initCell(arg_69_1, arg_69_2)
	local var_69_0 = self.contextData.chapterVO:getChapterCell(arg_69_1, arg_69_2)

	if var_69_0 then
		local var_69_1

		if var_69_0:IsWalkable() then
			self:GetLoader():RegisterInst(self.quadRoot, self:GetLoader():GetPrefab("chapter/cell_quad", "", false, function(arg_70_0)
				var_69_1 = arg_70_0.transform
			end))

			;(nil).name = ChapterCell.Line2QuadName(arg_69_1, arg_69_2)

			;(nil):SetParent(self.quadRoot, false)

			;(nil).sizeDelta = self.contextData.chapterVO.theme.cellSize
			;(nil).anchoredPosition = self.contextData.chapterVO.theme:GetLinePosition(arg_69_1, arg_69_2)

			;(nil):SetAsLastSibling()
			onButton(self, nil, function()
				if self:isfrozen() then
					return
				end

				self:ClickGridCell(var_69_0)
			end, SFX_CONFIRM)
		end

		local var_69_2 = ChapterCell.Line2Name(arg_69_1, arg_69_2)
		local var_69_3

		self:GetLoader():RegisterInst(self.cellRoot, self:GetLoader():GetPrefab("chapter/cell", "", false, function(arg_72_0)
			var_69_3 = arg_72_0.transform
		end))

		;(nil).name = var_69_2

		;(nil):SetParent(self.cellRoot, false)

		;(nil).sizeDelta = self.contextData.chapterVO.theme.cellSize
		;(nil).anchoredPosition = self.contextData.chapterVO.theme:GetLinePosition(arg_69_1, arg_69_2)

		;(nil):SetAsLastSibling()

		local var_69_4 = (nil):Find(ChapterConst.ChildItem)

		var_69_4.localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)

		setActive(var_69_4, var_69_0.item)

		local var_69_5 = ItemCell.New(var_69_4, arg_69_1, arg_69_2)

		self.itemCells[ChapterCell.Line2Name(arg_69_1, arg_69_2)] = var_69_5

		var_69_5:Init(var_69_0)

		;(nil):Find(ChapterConst.ChildAttachment).localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)
	end
end

function LevelGrid:clearCell(arg_73_1, arg_73_2)
	local var_73_0 = ChapterCell.Line2QuadName(arg_73_1, arg_73_2)
	local var_73_1 = self.cellRoot:Find((ChapterCell.Line2Name(arg_73_1, arg_73_2)))
	local var_73_2 = self.quadRoot:Find(var_73_0)

	if not IsNil(var_73_2) then
		if self.quadTws[var_73_0] then
			LeanTween.cancel(self.quadTws[var_73_0].uniqueId)

			self.quadTws[var_73_0] = nil
		end

		local var_73_3 = var_73_2:Find("grid"):GetComponent(typeof(Image))

		var_73_3.sprite = LoadSprite("chapter/pic/cellgrid", "cell_grid")
		var_73_3.material = nil
	end
end

function LevelGrid:UpdateItemCells()
	if not self.contextData.chapterVO then
		return
	end

	for iter_74_0, iter_74_1 in pairs(self.itemCells) do
		local var_74_0 = iter_74_1:GetOriginalInfo()

		iter_74_1:UpdateAsset((ItemCell.TransformItemAsset(self.contextData.chapterVO, var_74_0 and var_74_0.item)))
	end
end

function LevelGrid:updateAttachments()
	for iter_75_0 = 0, ChapterConst.MaxRow - 1 do
		for iter_75_1 = 0, ChapterConst.MaxColumn - 1 do
			self:updateAttachment(iter_75_0, iter_75_1)
		end
	end

	self:updateExtraAttachments()
	self:updateCoastalGunAttachArea()
	self:displayEscapeGrid()
end

function LevelGrid:UpdateFloor()
	local var_76_0 = {}

	for iter_76_0, iter_76_1 in pairs(self.contextData.chapterVO.cells) do
		for iter_76_2, iter_76_3 in pairs((iter_76_1:GetFlagList())) do
			var_76_0[iter_76_3] = var_76_0[iter_76_3] or {}

			table.insert(var_76_0[iter_76_3], iter_76_1)
		end
	end

	if var_76_0[ChapterConst.FlagBanaiAirStrike] and next(var_76_0[ChapterConst.FlagBanaiAirStrike]) then
		self:hideQuadMark(ChapterConst.MarkBanaiAirStrike)
		self:showQuadMark(var_76_0[ChapterConst.FlagBanaiAirStrike], ChapterConst.MarkBanaiAirStrike, "cell_coastal_gun", Vector2(110, 110), nil, true)
	end

	self:updatePoisonArea()

	if var_76_0[ChapterConst.FlagLava] and next(var_76_0[ChapterConst.FlagLava]) then
		self:hideQuadMark(ChapterConst.MarkLava)
		self:showQuadMark(var_76_0[ChapterConst.FlagLava], ChapterConst.MarkLava, "cell_lava", Vector2(110, 110), nil, true)
	end

	if var_76_0[ChapterConst.FlagNightmare] and next(var_76_0[ChapterConst.FlagNightmare]) then
		self:hideQuadMark(ChapterConst.MarkNightMare)
		self:hideQuadMark(ChapterConst.MarkHideNight)

		local var_76_1 = self.contextData.chapterVO:getExtraFlags()

		if table.contains(var_76_1, ChapterConst.StatusDay) then
			self:showQuadMark(var_76_0[ChapterConst.FlagNightmare], ChapterConst.MarkHideNight, "cell_hidden_nightmare", Vector2(110, 110), nil, true)
		elseif table.contains(var_76_1, ChapterConst.StatusNight) then
			self:showQuadMark(var_76_0[ChapterConst.FlagNightmare], ChapterConst.MarkNightMare, "cell_nightmare", Vector2(110, 110), nil, true)
		end
	end

	local var_76_2 = {}

	for iter_76_4, iter_76_5 in pairs(self.contextData.chapterVO:GetChapterCellAttachemnts()) do
		if iter_76_5.data == ChapterConst.StoryTrigger then
			assert(pg.map_event_template[iter_76_5.attachmentId], "map_event_template not exists " .. iter_76_5.attachmentId)

			if pg.map_event_template[iter_76_5.attachmentId] and pg.map_event_template[iter_76_5.attachmentId].c_type == ChapterConst.EvtType_AdditionalFloor then
				var_76_2[pg.map_event_template[iter_76_5.attachmentId].icon] = var_76_2[pg.map_event_template[iter_76_5.attachmentId].icon] or {}

				table.insert(var_76_2[pg.map_event_template[iter_76_5.attachmentId].icon], iter_76_5)
			end
		end
	end

	for iter_76_6, iter_76_7 in pairs(var_76_2) do
		self:hideQuadMark(iter_76_6)
		self:showQuadMark(iter_76_7, iter_76_6, iter_76_6, Vector2(110, 110), nil, true)
	end

	local var_76_3 = self.contextData.chapterVO:getConfig("alarm_cell")

	if var_76_3 and #var_76_3 > 0 then
		self:ClearEdges(var_76_3[3])
		self:ClearEdges(var_76_3[3] .. "corner")
		self:AddEdgePool(var_76_3[3], "chapter/celltexture/" .. var_76_3[3], "")
		self:AddEdgePool(var_76_3[3] .. "_corner", "chapter/celltexture/" .. var_76_3[3] .. "_corner", "")

		local var_76_4 = _.map(var_76_3[1], function(arg_77_0)
			return {
				row = arg_77_0[1],
				column = arg_77_0[2]
			}
		end)

		self:AddOutlines(var_76_4, nil, var_76_3[5], var_76_3[4], var_76_3[3])
		self:hideQuadMark(var_76_3[2])
		self:showQuadMark(var_76_4, var_76_3[2], var_76_3[2], Vector2(104, 104), nil, true)
	end

	self:HideMissileAimingMarks()

	if var_76_0[ChapterConst.FlagMissleAiming] and next(var_76_0[ChapterConst.FlagMissleAiming]) then
		self:ShowMissileAimingMarks(var_76_0[ChapterConst.FlagMissleAiming])
	end

	local var_76_5 = self.contextData.chapterVO.fleet

	if self.contextData.chapterVO:isPlayingWithBombEnemy() then
		self:showQuadMark(_.map({
			{
				-1,
				0
			},
			{
				1,
				0
			},
			{
				0,
				-1
			},
			{
				0,
				1
			}
		}, function(arg_78_0)
			return {
				row = arg_78_0[1] + var_76_5.line.row,
				column = arg_78_0[2] + var_76_5.line.column
			}
		end), ChapterConst.MarkBomb, "cell_bomb", Vector2(100, 100), nil, true)
	end
end

function LevelGrid:updateExtraAttachments()
	for iter_79_0, iter_79_1 in pairs((self.contextData.chapterVO:GetChapterCellAttachemnts())) do
		local var_79_0 = self.cellRoot:Find(iter_79_0):Find(ChapterConst.ChildAttachment)
		local var_79_1

		if iter_79_1.data == ChapterConst.StoryTrigger and pg.map_event_template[iter_79_1.attachmentId].c_type ~= ChapterConst.EvtType_AdditionalFloor then
			var_79_1 = MapEventStoryTriggerCellView
		end

		local var_79_2 = self.extraAttachmentCells[iter_79_0]

		if self.extraAttachmentCells[iter_79_0] and var_79_2.class ~= var_79_1 then
			var_79_2:Clear()

			var_79_2 = nil
			self.extraAttachmentCells[iter_79_0] = nil
		end

		if var_79_1 then
			if not var_79_2 then
				var_79_2 = var_79_1.New(var_79_0)
				self.extraAttachmentCells[iter_79_0] = var_79_2
			end

			var_79_2.info = iter_79_1
			var_79_2.chapter = self.contextData.chapterVO

			var_79_2:SetLine({
				row = iter_79_1.row,
				column = iter_79_1.column
			})
			var_79_2:Update()
		end
	end
end

function LevelGrid:updateAttachment(arg_80_1, arg_80_2)
	local var_80_0 = self.contextData.chapterVO
	local var_80_1 = self.contextData.chapterVO:getChapterCell(arg_80_1, arg_80_2)

	if not var_80_1 then
		return
	end

	local var_80_2 = ChapterCell.Line2Name(arg_80_1, arg_80_2)
	local var_80_3 = self.cellRoot:Find(var_80_2):Find(ChapterConst.ChildAttachment)
	local var_80_4
	local var_80_5 = {}

	if ChapterConst.IsEnemyAttach(var_80_1.attachment) then
		local var_80_6 = pg.expedition_data_template[var_80_1.attachmentId]

		assert(pg.expedition_data_template[var_80_1.attachmentId], "expedition_data_template not exist: " .. var_80_1.attachmentId)

		if var_80_1.flag == ChapterConst.CellFlagDisabled then
			if var_80_1.attachment ~= ChapterConst.AttachAmbush then
				var_80_4 = EnemyDeadCellView
				var_80_5.chapter = var_80_0
				var_80_5.config = var_80_6
			end
		elseif var_80_1.flag == ChapterConst.CellFlagActive then
			var_80_4 = var_80_6.icon_type == 1 and StaticEggCellView or StaticChampionCellView
			var_80_5.config = var_80_6
			var_80_5.chapter = var_80_0
			var_80_5.viewParent = self
		end
	elseif var_80_1.attachment == ChapterConst.AttachBox then
		var_80_4 = AttachmentBoxCell
	elseif var_80_1.attachment == ChapterConst.AttachSupply then
		var_80_4 = AttachmentSupplyCell
	elseif var_80_1.attachment == ChapterConst.AttachTransport_Target then
		var_80_4 = AttachmentTransportTargetCell
	elseif var_80_1.attachment == ChapterConst.AttachStory then
		if var_80_1.data == ChapterConst.Story then
			var_80_4 = MapEventStoryCellView
		elseif var_80_1.data == ChapterConst.StoryObstacle then
			var_80_4 = MapEventStoryObstacleCellView
			var_80_5.chapter = var_80_0
		end
	elseif var_80_1.attachment == ChapterConst.AttachBomb_Enemy then
		var_80_4 = AttachmentBombEnemyCell
	elseif var_80_1.attachment == ChapterConst.AttachLandbase then
		assert(pg.land_based_template[var_80_1.attachmentId], "land_based_template not exist: " .. var_80_1.attachmentId)

		if pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBCoastalGun then
			var_80_4 = AttachmentLBCoastalGunCell
		elseif pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBHarbor then
			var_80_4 = AttachmentLBHarborCell
		elseif pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBDock then
			var_80_4 = AttachmentLBDockCell
			var_80_5.chapter = var_80_0
		elseif pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBAntiAir then
			var_80_4 = AttachmentLBAntiAirCell
			var_80_5.info = var_80_1
			var_80_5.chapter = var_80_0
			var_80_5.grid = self
		elseif pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBFogLightBase then
			var_80_4 = AttachmentLBFogLightBase
		elseif pg.land_based_template[var_80_1.attachmentId].type == ChapterConst.LBIdle and var_80_1.attachmentId == ChapterConst.LBIDAirport then
			var_80_4 = AttachmentLBAirport
			var_80_5.extraFlagList = var_80_0:getExtraFlags()
		end
	elseif var_80_1.attachment == ChapterConst.AttachBarrier then
		var_80_4 = AttachmentBarrierCell
	elseif var_80_1.attachment == ChapterConst.AttachNone then
		var_80_5.fadeAnim = (function()
			if not self.attachmentCells[var_80_2] then
				return
			end

			if self.attachmentCells[var_80_2].class ~= StaticEggCellView and self.attachmentCells[var_80_2].class ~= StaticChampionCellView then
				return
			end

			local var_81_0 = self.attachmentCells[var_80_2].info

			if not self.attachmentCells[var_80_2].info then
				return
			end

			return pg.expedition_data_template[var_81_0.attachmentId].dungeon_id == 0
		end)()
	end

	if var_80_5.fadeAnim then
		self:PlayAttachmentEffect(arg_80_1, arg_80_2, "miwuxiaosan")
	end

	local var_80_7 = self.attachmentCells[var_80_2]

	if self.attachmentCells[var_80_2] and var_80_7.class ~= var_80_4 then
		var_80_7:Clear()

		var_80_7 = nil
		self.attachmentCells[var_80_2] = nil
	end

	if var_80_4 then
		if not var_80_7 then
			var_80_7 = var_80_4.New(var_80_3)

			var_80_7:SetLine({
				row = arg_80_1,
				column = arg_80_2
			})

			self.attachmentCells[var_80_2] = var_80_7
		end

		var_80_7.info = var_80_1

		for iter_80_0, iter_80_1 in pairs(var_80_5) do
			var_80_7[iter_80_0] = iter_80_1
		end

		var_80_7:Update()
	end
end

function LevelGrid:InitWalls()
	for iter_82_0 = self.indexMin.x, self.indexMax.x do
		for iter_82_1 = self.indexMin.y, self.indexMax.y do
			local var_82_0 = self.contextData.chapterVO:GetRawChapterCell(iter_82_0, iter_82_1)

			if var_82_0 then
				while ChapterConst.ForbiddenUp > 0 do
					self:InitWallDirection(var_82_0, ChapterConst.ForbiddenUp)
				end
			end
		end
	end

	for iter_82_2, iter_82_3 in pairs(self.walls) do
		if iter_82_3.WallPrefabs then
			iter_82_3:SetAsset(iter_82_3.WallPrefabs[5 - iter_82_3.BanCount])
		end
	end
end

local var_0_2 = {
	[ChapterConst.ForbiddenUp] = {
		-1,
		0
	},
	[ChapterConst.ForbiddenDown] = {
		1,
		0
	},
	[ChapterConst.ForbiddenLeft] = {
		0,
		-1
	},
	[ChapterConst.ForbiddenRight] = {
		0,
		1
	}
}

function LevelGrid:InitWallDirection(arg_83_1, arg_83_2)
	local var_83_0 = self.contextData.chapterVO

	if bit.band(arg_83_1.forbiddenDirections, arg_83_2) == 0 then
		return
	end

	if arg_83_1.walkable == false then
		return
	end

	local var_83_1 = var_0_2[arg_83_2]
	local var_83_2 = 2 * arg_83_1.row + var_0_2[arg_83_2][1]
	local var_83_3 = 2 * arg_83_1.column + var_0_2[arg_83_2][2]
	local var_83_4 = var_83_0:GetRawChapterCell(arg_83_1.row + var_0_2[arg_83_2][1], arg_83_1.column + var_0_2[arg_83_2][2])
	local var_83_5 = not var_83_4 or var_83_4.walkable == false
	local var_83_6 = 2 * arg_83_1.row + var_0_2[arg_83_2][1] .. "_" .. 2 * arg_83_1.column + var_0_2[arg_83_2][2]
	local var_83_7 = self.walls[var_83_6]

	if not self.walls[var_83_6] then
		local var_83_8 = var_83_0.theme:GetLinePosition(arg_83_1.row, arg_83_1.column)

		var_83_8.x = var_83_8.x + var_83_1[2] * (var_83_0.theme.cellSize.x + var_83_0.theme.cellSpace.x) * 0.5
		var_83_8.y = var_83_8.y - var_83_1[1] * (var_83_0.theme.cellSize.y + var_83_0.theme.cellSpace.y) * 0.5

		local var_83_9 = WallCell.New(var_83_2, var_83_3, bit.band(arg_83_2, ChapterConst.ForbiddenRow) > 0, var_83_8)

		var_83_9.girdParent = self
		self.walls[var_83_6] = var_83_9
		var_83_7 = var_83_9

		if var_83_0.wallAssets[arg_83_1.row .. "_" .. arg_83_1.column] then
			var_83_7.WallPrefabs = var_83_0.wallAssets[arg_83_1.row .. "_" .. arg_83_1.column]
		end
	end

	var_83_7.BanCount = var_83_7.BanCount + (var_83_5 and 2 or 1)
end

function LevelGrid:UpdateWeatherCells(arg_84_1)
	arg_84_1 = arg_84_1 or underscore.keys(self.contextData.chapterVO.cells)

	local var_84_0 = self.contextData.chapterVO:IsFogStage()

	for iter_84_0, iter_84_1 in ipairs(arg_84_1) do
		local var_84_1
		local var_84_2 = self.contextData.chapterVO.cells[iter_84_1]:GetWeatherFlagList()

		if #var_84_2 > 0 then
			var_84_1 = MapWeatherCellView
		end

		local var_84_3 = self.weatherCells[iter_84_1]

		if self.weatherCells[iter_84_1] and var_84_3.class ~= var_84_1 then
			var_84_3:Clear()

			var_84_3 = nil
			self.weatherCells[iter_84_1] = nil
		end

		if var_84_1 then
			if not var_84_3 then
				var_84_3 = var_84_1.New((self.cellRoot:Find(iter_84_1):Find(ChapterConst.ChildAttachment)))

				var_84_3:SetLine({
					row = self.contextData.chapterVO.cells[iter_84_1].row,
					column = self.contextData.chapterVO.cells[iter_84_1].column
				})

				self.weatherCells[iter_84_1] = var_84_3
			end

			var_84_3.info = self.contextData.chapterVO.cells[iter_84_1]

			var_84_3:Update(var_84_2)
		end

		if var_84_0 and tobool((self.contextData.chapterVO:GetEnemy(self.contextData.chapterVO.cells[iter_84_1].row, self.contextData.chapterVO.cells[iter_84_1].column))) then
			self:updateAttachment(self.contextData.chapterVO.cells[iter_84_1].row, self.contextData.chapterVO.cells[iter_84_1].column)
		end
	end
end

function LevelGrid:updateFogCells()
	for iter_85_0, iter_85_1 in pairs(self.contextData.chapterVO.cells) do
		setImageAlpha(self.cellRoot:Find((ChapterCell.Line2Name(iter_85_1.row, iter_85_1.column))):Find(ChapterConst.ChildVisible .. "/mask"), iter_85_1:IsVisible() and 0 or 0.4)
	end
end

function LevelGrid:updateQuadCells(arg_86_1)
	arg_86_1 = arg_86_1 or ChapterConst.QuadStateNormal
	self.quadState = arg_86_1

	self:updateQuadBase()

	if arg_86_1 == ChapterConst.QuadStateNormal then
		self:UpdateQuadStateNormal()
	elseif arg_86_1 == ChapterConst.QuadStateBarrierSetting then
		self:UpdateQuadStateBarrierSetting()
	elseif arg_86_1 == ChapterConst.QuadStateTeleportSub then
		self:UpdateQuadStateTeleportSub()
	elseif arg_86_1 == ChapterConst.QuadStateMissileStrike or arg_86_1 == ChapterConst.QuadStateAirSuport then
		self:UpdateQuadStateMissileStrike()
	elseif arg_86_1 == ChapterConst.QuadStateExpel then
		self:UpdateQuadStateAirExpel()
	end

	self:UpdateOpBtns()
end

function LevelGrid:PlayQuadsParallelAnim(arg_87_1)
	self:frozen()
	table.ParallelIpairsAsync(arg_87_1, function(arg_88_0, arg_88_1, arg_88_2)
		local var_88_0 = ChapterCell.Line2QuadName(arg_88_1.row, arg_88_1.column)
		local var_88_1 = self.quadRoot:Find(var_88_0)

		self:cancelQuadTween(var_88_0, var_88_1)
		setImageAlpha(var_88_1, 0.4)

		local var_88_2 = {}

		var_88_2.uniqueId = LeanTween.scale(var_88_1, Vector3.one, 0.2):setFrom(Vector3.zero):setEase(LeanTweenType.easeInOutSine):setOnComplete(System.Action(arg_88_2)).uniqueId
		self.presentTws[var_88_0] = var_88_2
	end, function()
		self:unfrozen()
	end)
end

function LevelGrid:updateQuadBase()
	local var_90_0 = self.contextData.chapterVO

	if self.contextData.chapterVO.fleet == nil then
		return
	end

	self:killPresentTws()

	local function var_90_1(arg_91_0)
		if not arg_91_0 or not arg_91_0:IsWalkable() then
			return
		end

		local var_91_0 = arg_91_0.row
		local var_91_1 = ChapterCell.Line2QuadName(arg_91_0.row, arg_91_0.column)
		local var_91_2 = self.quadRoot:Find(var_91_1)

		var_91_2.localScale = Vector3.one

		local var_91_3 = var_91_2:Find("grid"):GetComponent(typeof(Image))
		local var_91_4 = var_90_0:getChampion(var_91_0, arg_91_0.column)

		if var_91_4 and var_91_4.flag == ChapterConst.CellFlagActive and var_91_4.trait ~= ChapterConst.TraitLurk and var_90_0:getChampionVisibility(var_91_4) and not var_90_0:existFleet(FleetType.Transport, var_91_0, arg_91_0.column) then
			self:startQuadTween(var_91_1, var_91_2)
			setImageSprite(var_91_2, LoadSprite("chapter/pic/cellgrid", "cell_enemy"))
			setImageSprite(var_91_2:Find("grid"), LoadSprite("chapter/pic/cellgrid", "cell_enemy_grid"))

			var_91_3.material = self.material_Add

			return
		end

		local var_91_5 = var_90_0:GetRawChapterAttachemnt(var_91_0, arg_91_0.column)

		if var_91_5 then
			local var_91_6 = var_90_0:getQuadCellPic(var_91_5)

			if var_91_6 then
				self:startQuadTween(var_91_1, var_91_2)
				setImageSprite(var_91_2, LoadSprite("chapter/pic/cellgrid", var_91_6))

				return
			end
		end

		if var_90_0:getChapterCell(var_91_0, arg_91_0.column) then
			local var_91_7 = var_90_0:getQuadCellPic(arg_91_0)

			if var_91_7 then
				self:startQuadTween(var_91_1, var_91_2)

				if var_91_7 == "cell_enemy" then
					setImageSprite(var_91_2:Find("grid"), LoadSprite("chapter/pic/cellgrid", "cell_enemy_grid"))

					var_91_3.material = self.material_Add
				else
					setImageSprite(var_91_2:Find("grid"), LoadSprite("chapter/pic/cellgrid", "cell_grid"))

					var_91_3.material = nil
				end

				setImageSprite(var_91_2, LoadSprite("chapter/pic/cellgrid", var_91_7))

				return
			end
		end

		self:cancelQuadTween(var_91_1, var_91_2)
		setImageAlpha(var_91_2, ChapterConst.CellEaseOutAlpha)
		setImageSprite(var_91_2, LoadSprite("chapter/pic/cellgrid", "cell_normal"))
		setImageSprite(var_91_2:Find("grid"), LoadSprite("chapter/pic/cellgrid", "cell_grid"))

		var_91_3.material = nil
	end

	for iter_90_0, iter_90_1 in pairs(self.contextData.chapterVO.cells) do
		var_90_1(iter_90_1)
	end

	if self.contextData.chapterVO:isPlayingWithBombEnemy() then
		self:hideQuadMark(ChapterConst.MarkBomb)
	end
end

function LevelGrid:UpdateQuadStateNormal()
	local var_92_0 = self.contextData.chapterVO
	local var_92_1 = self.contextData.chapterVO.fleet
	local var_92_2

	if self.contextData.chapterVO:existMoveLimit() and not self.contextData.chapterVO:checkAnyInteractive() then
		var_92_2 = self.contextData.chapterVO:calcWalkableCells(ChapterConst.SubjectPlayer, self.contextData.chapterVO.fleet.line.row, self.contextData.chapterVO.fleet.line.column, self.contextData.chapterVO.fleet:getSpeed())
	end

	if not var_92_2 or #var_92_2 == 0 then
		return
	end

	local var_92_3 = ManhattonDist(_.min(var_92_2, function(arg_93_0)
		return ManhattonDist(arg_93_0, var_92_1.line)
	end), self.contextData.chapterVO.fleet.line)

	_.each(var_92_2, function(arg_94_0)
		local var_94_0 = ChapterCell.Line2QuadName(arg_94_0.row, arg_94_0.column)
		local var_94_1 = self.quadRoot:Find(var_94_0)

		self:cancelQuadTween(var_94_0, var_94_1)
		setImageSprite(var_94_1, LoadSprite("chapter/pic/cellgrid", "cell_normal"))

		local var_94_2 = var_94_1:Find("grid"):GetComponent(typeof(Image))

		var_94_2.sprite = LoadSprite("chapter/pic/cellgrid", "cell_grid")
		var_94_2.material = nil

		setImageAlpha(var_94_1, var_92_0:getRound() == ChapterConst.RoundPlayer and 1 or ChapterConst.CellEaseOutAlpha)

		var_94_1.localScale = Vector3.zero

		local var_94_3 = {}

		var_94_3.uniqueId = LeanTween.scale(var_94_1, Vector3.one, 0.2):setFrom(Vector3.zero):setEase(LeanTweenType.easeInOutSine):setDelay((ManhattonDist(arg_94_0, var_92_1.line) - var_92_3) * 0.1).uniqueId
		self.presentTws[var_94_0] = var_94_3
	end)
end

function LevelGrid:UpdateQuadStateBarrierSetting()
	local var_95_0 = self.contextData.chapterVO.fleet
	local var_95_1 = self.contextData.chapterVO:calcSquareBarrierCells(self.contextData.chapterVO.fleet.line.row, self.contextData.chapterVO.fleet.line.column, 1)

	if not var_95_1 or #var_95_1 == 0 then
		return
	end

	local var_95_2 = ManhattonDist(_.min(var_95_1, function(arg_96_0)
		return ManhattonDist(arg_96_0, var_95_0.line)
	end), self.contextData.chapterVO.fleet.line)

	_.each(var_95_1, function(arg_97_0)
		local var_97_0 = ChapterCell.Line2QuadName(arg_97_0.row, arg_97_0.column)
		local var_97_1 = self.quadRoot:Find(var_97_0)

		self:cancelQuadTween(var_97_0, var_97_1)
		setImageSprite(var_97_1, LoadSprite("chapter/pic/cellgrid", "cell_barrier_select"))

		local var_97_2 = var_97_1:Find("grid"):GetComponent(typeof(Image))

		var_97_2.sprite = LoadSprite("chapter/pic/cellgrid", "cell_grid")
		var_97_2.material = nil

		setImageAlpha(var_97_1, 1)

		var_97_1.localScale = Vector3.zero

		local var_97_3 = {}

		var_97_3.uniqueId = LeanTween.scale(var_97_1, Vector3.one, 0.2):setFrom(Vector3.zero):setEase(LeanTweenType.easeInOutSine):setDelay((ManhattonDist(arg_97_0, var_95_0.line) - var_95_2) * 0.1).uniqueId
		self.presentTws[var_97_0] = var_97_3
	end)
end

function LevelGrid:UpdateQuadStateTeleportSub()
	local var_98_0 = self.contextData.chapterVO
	local var_98_1 = _.detect(self.contextData.chapterVO.fleets, function(arg_99_0)
		return arg_99_0:getFleetType() == FleetType.Submarine
	end)

	if not var_98_1 then
		return
	end

	self:PlayQuadsParallelAnim((_.filter(self.contextData.chapterVO:calcWalkableCells(nil, var_98_1.line.row, var_98_1.line.column, ChapterConst.MaxStep), function(arg_100_0)
		return not var_98_0:getQuadCellPic(var_98_0:getChapterCell(arg_100_0.row, arg_100_0.column))
	end)))
end

function LevelGrid:UpdateQuadStateMissileStrike()
	local var_101_0 = self.contextData.chapterVO

	self:PlayQuadsParallelAnim((_.filter(_.values(self.contextData.chapterVO.cells), function(arg_102_0)
		return arg_102_0:IsWalkable() and not var_101_0:getQuadCellPic(arg_102_0)
	end)))
end

function LevelGrid:UpdateQuadStateAirExpel()
	local var_103_0 = self.contextData.chapterVO

	if not self.airSupportTarget or not self.airSupportTarget.source then
		self:PlayQuadsParallelAnim((_.filter(_.values(self.contextData.chapterVO.cells), function(arg_104_0)
			return arg_104_0:IsWalkable() and not var_103_0:getQuadCellPic(arg_104_0)
		end)))

		return
	end

	self:PlayQuadsParallelAnim((self.contextData.chapterVO:calcWalkableCells(ChapterConst.SubjectChampion, self.airSupportTarget.source.row, self.airSupportTarget.source.column, 1)))
end

function LevelGrid:ClickGridCell(arg_105_1)
	if self.quadState == ChapterConst.QuadStateBarrierSetting then
		self:OnBarrierSetting(arg_105_1)
	elseif self.quadState == ChapterConst.QuadStateTeleportSub then
		self:OnTeleportConfirm(arg_105_1)
	elseif self.quadState == ChapterConst.QuadStateMissileStrike then
		self:OnMissileAiming(arg_105_1)
	elseif self.quadState == ChapterConst.QuadStateAirSuport then
		self:OnAirSupportAiming(arg_105_1)
	elseif self.quadState == ChapterConst.QuadStateExpel then
		self:OnAirExpelSelect(arg_105_1)
	else
		self:emit(LevelUIConst.ON_CLICK_GRID_QUAD, arg_105_1)
	end
end

function LevelGrid:OnBarrierSetting(arg_106_1)
	if not _.any(self.contextData.chapterVO:calcSquareBarrierCells(self.contextData.chapterVO.fleet.line.row, self.contextData.chapterVO.fleet.line.column, 1), function(arg_107_0)
		return arg_107_0.row == arg_106_1.row and arg_107_0.column == arg_106_1.column
	end) then
		return
	end

	;(function(arg_108_0, arg_108_1)
		newChapterVO = self.contextData.chapterVO

		if not newChapterVO:existBarrier(arg_108_0, arg_108_1) and newChapterVO.modelCount <= 0 then
			return
		end

		self:emit(LevelMediator2.ON_OP, {
			type = ChapterConst.OpBarrier,
			id = newChapterVO.fleet.id,
			arg1 = arg_108_0,
			arg2 = arg_108_1
		})
	end)(arg_106_1.row, arg_106_1.column)
end

function LevelGrid:PrepareSubTeleport()
	local var_109_0 = self.contextData.chapterVO
	local var_109_1 = self.contextData.chapterVO:GetSubmarineFleet()
	local var_109_2 = self.cellFleets[var_109_1.id]
	local var_109_3 = var_109_1.startPos

	for iter_109_0, iter_109_1 in pairs(self.contextData.chapterVO.fleets) do
		if iter_109_1:getFleetType() == FleetType.Normal then
			self:updateFleet(iter_109_1.id)
		end
	end

	local var_109_4 = var_109_0:existEnemy(ChapterConst.SubjectPlayer, var_109_3.row, var_109_3.column) or var_109_0:existFleet(FleetType.Normal, var_109_3.row, var_109_3.column)

	setActive(var_109_2.tfAmmo, not var_109_4)
	var_109_2:SetActiveModel(true)

	if var_109_0.subAutoAttack ~= 1 then
		self:PlaySubAnimation(var_109_2, false, function()
			var_109_2:SetActiveModel(not var_109_4)
		end)
	else
		var_109_2:SetActiveModel(not var_109_4)
	end

	var_109_2.tf.localPosition = var_109_0.theme:GetLinePosition(var_109_3.row, var_109_3.column)

	var_109_2:ResetCanvasOrder()
end

function LevelGrid:TurnOffSubTeleport()
	self.subTeleportTargetLine = nil

	local var_111_0 = self.contextData.chapterVO

	self:hideQuadMark(ChapterConst.MarkMovePathArrow)
	self:hideQuadMark(ChapterConst.MarkHuntingRange)
	self:ClearEdges("SubmarineHunting")
	self:UpdateDestinationMark()

	local var_111_1 = var_111_0:GetSubmarineFleet()
	local var_111_2 = self.cellFleets[var_111_1.id]
	local var_111_3 = var_111_0.subAutoAttack == 1

	self.cellFleets[var_111_1.id]:SetActiveModel(var_111_0.subAutoAttack == 1)

	if not var_111_3 then
		self:PlaySubAnimation(var_111_2, true, function()
			self:updateFleet(var_111_1.id)
		end)
	else
		self:updateFleet(var_111_1.id)
	end

	self:ShowHuntingRange()
end

function LevelGrid:OnTeleportConfirm(arg_113_1)
	local var_113_0 = self.contextData.chapterVO:getChapterCell(arg_113_1.row, arg_113_1.column)

	if var_113_0 and var_113_0:IsWalkable() and not self.contextData.chapterVO:existBarrier(arg_113_1.row, arg_113_1.column) then
		local var_113_1 = self.contextData.chapterVO:GetSubmarineFleet()

		if var_113_1.startPos.row == arg_113_1.row and var_113_1.startPos.column == arg_113_1.column then
			return
		end

		local var_113_2, var_113_3 = self.contextData.chapterVO:findPath(nil, var_113_1.startPos, arg_113_1)

		if var_113_2 >= PathFinding.PrioObstacle or arg_113_1.row ~= var_113_3[#var_113_3].row or arg_113_1.column ~= var_113_3[#var_113_3].column then
			return
		end

		self:ShowTargetHuntingRange(arg_113_1)
		self:UpdateDestinationMark(arg_113_1)

		if var_113_2 > 0 then
			self:ShowPathInArrows(var_113_3)

			self.subTeleportTargetLine = arg_113_1
		end
	end
end

function LevelGrid:ShowPathInArrows(arg_114_1)
	local var_114_0 = Clone(arg_114_1)

	table.remove(var_114_0, #var_114_0)

	for iter_114_0 = #var_114_0, 1, -1 do
		if self.contextData.chapterVO:existEnemy(ChapterConst.SubjectPlayer, var_114_0[iter_114_0].row, var_114_0[iter_114_0].column) or self.contextData.chapterVO:getFleet(FleetType.Normal, var_114_0[iter_114_0].row, var_114_0[iter_114_0].column) then
			table.remove(var_114_0, iter_114_0)
		end
	end

	self:hideQuadMark(ChapterConst.MarkMovePathArrow)
	self:showQuadMark(var_114_0, ChapterConst.MarkMovePathArrow, "cell_path_arrow", Vector2(100, 100), nil, true)

	for iter_114_1 = #arg_114_1, 1, -1 do
		if self.markQuads[ChapterConst.MarkMovePathArrow] and self.markQuads[ChapterConst.MarkMovePathArrow][ChapterCell.Line2MarkName(arg_114_1[iter_114_1].row, arg_114_1[iter_114_1].column, ChapterConst.MarkMovePathArrow)] then
			local var_114_2 = Vector3.Normalize(Vector3(arg_114_1[iter_114_1 + 1].column - arg_114_1[iter_114_1].column, arg_114_1[iter_114_1].row - arg_114_1[iter_114_1 + 1].row, 0))

			;(self.markQuads[ChapterConst.MarkMovePathArrow] and self.markQuads[ChapterConst.MarkMovePathArrow][ChapterCell.Line2MarkName(arg_114_1[iter_114_1].row, arg_114_1[iter_114_1].column, ChapterConst.MarkMovePathArrow)]).localEulerAngles = Vector3(0, 0, Mathf.Acos((Vector3.Dot(var_114_2, Vector3.up))) * Mathf.Rad2Deg * (Vector3.Cross(Vector3.up, var_114_2).z > 0 and 1 or -1))
		end
	end
end

function LevelGrid:ShowMissileAimingMarks(arg_115_1)
	self.groupRequest = self.groupRequest or {}

	_.each(arg_115_1, function(arg_116_0)
		table.insert(self.groupRequest, self:GetLoader():GetPrefab("ui/miaozhun02", "miaozhun02", true, function(arg_117_0)
			setParent(arg_117_0, self.restrictMap)

			local var_117_0 = self.contextData.chapterVO.theme:GetLinePosition(arg_116_0.row, arg_116_0.column)

			tf(arg_117_0).anchoredPosition = Vector2(var_117_0.x - self.restrictMap.anchoredPosition.x, var_117_0.y - self.restrictMap.anchoredPosition.y)
		end))
	end)
end

function LevelGrid:HideMissileAimingMarks()
	for iter_118_0, iter_118_1 in ipairs(self.groupRequest or {}) do
		self:GetLoader():CancelRequest(iter_118_1)
	end

	self.groupRequest = {}
end

function LevelGrid:ShowMissileAimingMark(arg_119_1)
	if self.MissileAimingMark then
		self:GetLoader():CancelRequest(self.MissileAimingMark)

		self.MissileAimingMark = nil
	end

	self.MissileAimingMark = self:GetLoader():GetPrefab("ui/miaozhun02", "miaozhun02", true, function(arg_120_0)
		setParent(arg_120_0, self.restrictMap)

		local var_120_0 = self.contextData.chapterVO.theme:GetLinePosition(arg_119_1.row, arg_119_1.column)

		tf(arg_120_0).anchoredPosition = Vector2(var_120_0.x - self.restrictMap.anchoredPosition.x, var_120_0.y - self.restrictMap.anchoredPosition.y)
	end)
end

function LevelGrid:HideMissileAimingMark()
	if self.MissileAimingMark then
		self:GetLoader():CancelRequest(self.MissileAimingMark)

		self.MissileAimingMark = nil
	end
end

function LevelGrid:OnMissileAiming(arg_122_1)
	self:HideMissileAimingMark()
	self:ShowMissileAimingMark(arg_122_1)

	self.missileStrikeTargetLine = arg_122_1
end

function LevelGrid:ShowAirSupportAimingMark(arg_123_1)
	if self.AirSupportAimingMark then
		self:GetLoader():CancelRequest(self.AirSupportAimingMark)

		self.AirSupportAimingMark = nil
	end

	self.AirSupportAimingMark = self:GetLoader():GetPrefab("ui/miaozhun03", "miaozhun03", true, function(arg_124_0)
		setParent(arg_124_0, self.restrictMap)

		local var_124_0 = self.contextData.chapterVO.theme:GetLinePosition(arg_123_1.row - 0.5, arg_123_1.column)

		tf(arg_124_0).anchoredPosition = Vector2(var_124_0.x - self.restrictMap.anchoredPosition.x, var_124_0.y - self.restrictMap.anchoredPosition.y)
	end)
end

function LevelGrid:HideAirSupportAimingMark()
	if self.AirSupportAimingMark then
		self:GetLoader():CancelRequest(self.AirSupportAimingMark)

		self.AirSupportAimingMark = nil
	end
end

function LevelGrid:OnAirSupportAiming(arg_126_1)
	self:HideAirSupportAimingMark()
	self:ShowAirSupportAimingMark(arg_126_1)

	self.missileStrikeTargetLine = arg_126_1
end

function LevelGrid:ShowAirExpelAimingMark()
	local var_127_0 = self.airSupportTarget

	if not self.airSupportTarget or not self.airSupportTarget.source then
		return
	end

	local var_127_1 = self.airSupportTarget.source
	local var_127_2 = self.cellRoot:Find((ChapterCell.Line2Name(self.airSupportTarget.source.row, self.airSupportTarget.source.column)))

	local function var_127_3(arg_128_0, arg_128_1)
		setParent(arg_128_0, var_127_2)

		GetOrAddComponent(arg_128_0, typeof(Canvas)).overrideSorting = true

		if not arg_128_1 then
			return
		end

		tf(arg_128_0).localEulerAngles = Vector3(-self.contextData.chapterVO.theme.angle, 0, 0)
	end

	self.AirExpelAimingMark = self.AirExpelAimingMark or {}

	table.insert(self.AirExpelAimingMark, self:GetLoader():GetPrefab("leveluiview/tpl_airsupportmark", "tpl_airsupportmark", true, function(arg_129_0)
		var_127_3(arg_129_0, true)
	end))
	table.insert(self.AirExpelAimingMark, self:GetLoader():GetPrefab("leveluiview/tpl_airsupportdirection", "tpl_airsupportdirection", true, function(arg_130_0)
		var_127_3(arg_130_0)

		local var_130_0 = {
			{
				-1,
				0
			},
			{
				0,
				1
			},
			{
				1,
				0
			},
			{
				0,
				-1
			}
		}

		for iter_130_0 = 1, 4 do
			setActive(tf(arg_130_0):Find(iter_130_0), var_127_0 and self.contextData.chapterVO:considerAsStayPoint(ChapterConst.SubjectChampion, var_127_1.row + var_130_0[iter_130_0][1], var_127_1.column + var_130_0[iter_130_0][2]))
		end
	end))
end

function LevelGrid:HideAirExpelAimingMark()
	for iter_131_0, iter_131_1 in ipairs(self.AirExpelAimingMark or {}) do
		self:GetLoader():CancelRequest(iter_131_1)
	end

	self.AirExpelAimingMark = {}
end

function LevelGrid:OnAirExpelSelect(arg_132_1)
	local var_132_0 = self.contextData.chapterVO

	self.airSupportTarget = self.airSupportTarget or {}

	local var_132_1 = var_132_0:GetEnemy(arg_132_1.row, arg_132_1.column)

	if var_132_1 then
		if ChapterConst.IsBossCell(var_132_1) then
			pg.TipsMgr.GetInstance():ShowTips(i18n("levelscene_airexpel_select_boss"))

			return
		end

		if var_132_0:existFleet(FleetType.Normal, arg_132_1.row, arg_132_1.column) then
			pg.TipsMgr.GetInstance():ShowTips(i18n("levelscene_airexpel_select_battle"))

			return
		end

		if self.airSupportTarget.source and table.equal(self.airSupportTarget.source:GetLine(), var_132_1:GetLine()) then
			var_132_1 = nil
		end

		self.airSupportTarget.source = var_132_1

		;(function()
			self:HideAirExpelAimingMark()
			self:ShowAirExpelAimingMark()
			self:updateQuadBase()
			self:UpdateQuadStateAirExpel()
		end)()
	elseif not self.airSupportTarget.source then
		pg.TipsMgr.GetInstance():ShowTips(i18n("levelscene_airexpel_select_enemy"))
	elseif ManhattonDist(self.airSupportTarget.source, arg_132_1) > 1 then
		pg.TipsMgr.GetInstance():ShowTips(i18n("levelscene_airexpel_outrange"))
	elseif not var_132_0:considerAsStayPoint(ChapterConst.SubjectChampion, arg_132_1.row, arg_132_1.column) then
		pg.TipsMgr.GetInstance():ShowTips(i18n("levelscene_airexpel_outrange"))
	else
		local var_132_2 = self.airSupportTarget.source
		local var_132_3 = arg_132_1

		if not self.airSupportTarget.source or not arg_132_1 then
			return
		end

		local var_132_4 = {
			arg_132_1.row - var_132_2.row,
			arg_132_1.column - var_132_2.column
		}
		local var_132_5 = {
			"up",
			"right",
			"down",
			"left"
		}
		local var_132_6

		if var_132_4[1] ~= 0 then
			var_132_6 = var_132_4[1] + 2
		end

		local var_132_8

		do
			var_132_6 = 3 - var_132_4[2]

			local var_132_7 = var_132_0:getChapterSupportFleet()

			var_132_8 = {}
		end

		var_132_8.content = i18n("levelscene_airexpel_select_confirm_" .. var_132_5[var_132_6], pg.expedition_data_template[var_132_2.attachmentId].name)

		function var_132_8.onYes()
			self:emit(LevelMediator2.ON_OP, {
				type = ChapterConst.OpStrategy,
				id = var_132_7.id,
				arg1 = ChapterConst.StrategyExpel,
				arg2 = var_132_2.row,
				arg3 = var_132_2.column,
				arg4 = var_132_3.row,
				arg5 = var_132_3.column
			})
		end

		pg.MsgboxMgr.GetInstance():ShowMsgBox(var_132_8)
	end
end

function LevelGrid:CleanAirSupport()
	self.airSupportTarget = nil
end

function LevelGrid:startQuadTween(arg_136_1, arg_136_2, arg_136_3, arg_136_4)
	if self.presentTws[arg_136_1] then
		LeanTween.cancel(self.presentTws[arg_136_1].uniqueId)

		self.presentTws[arg_136_1] = nil
	end

	if not self.quadTws[arg_136_1] then
		arg_136_3 = arg_136_3 or 1
		arg_136_4 = arg_136_4 or ChapterConst.CellEaseOutAlpha

		setImageAlpha(arg_136_2, arg_136_3)

		local var_136_0 = LeanTween.alpha(arg_136_2, arg_136_4, 1):setLoopPingPong()

		self.quadTws[arg_136_1] = {
			tw = var_136_0,
			uniqueId = var_136_0.uniqueId
		}
	end
end

function LevelGrid:cancelQuadTween(arg_137_1, arg_137_2)
	if self.quadTws[arg_137_1] then
		LeanTween.cancel(self.quadTws[arg_137_1].uniqueId)

		self.quadTws[arg_137_1] = nil
	end

	setImageAlpha(arg_137_2, ChapterConst.CellEaseOutAlpha)
end

function LevelGrid:killQuadTws()
	for iter_138_0, iter_138_1 in pairs(self.quadTws) do
		LeanTween.cancel(iter_138_1.uniqueId)
	end

	self.quadTws = {}
end

function LevelGrid:killPresentTws()
	for iter_139_0, iter_139_1 in pairs(self.presentTws) do
		LeanTween.cancel(iter_139_1.uniqueId)
	end

	self.presentTws = {}
end

function LevelGrid:startMarkTween(arg_140_1, arg_140_2, arg_140_3, arg_140_4)
	if not self.markTws[arg_140_1] then
		arg_140_3 = arg_140_3 or 1
		arg_140_4 = arg_140_4 or 0.2

		setImageAlpha(arg_140_2, arg_140_3)

		local var_140_0 = LeanTween.alpha(arg_140_2, arg_140_4, 0.7):setLoopPingPong():setEase(LeanTweenType.easeInOutSine):setDelay(1)

		self.markTws[arg_140_1] = {
			tw = var_140_0,
			uniqueId = var_140_0.uniqueId
		}
	end
end

function LevelGrid:cancelMarkTween(arg_141_1, arg_141_2, arg_141_3)
	if self.markTws[arg_141_1] then
		LeanTween.cancel(self.markTws[arg_141_1].uniqueId)

		self.markTws[arg_141_1] = nil
	end

	setImageAlpha(arg_141_2, arg_141_3 or ChapterConst.CellEaseOutAlpha)
end

function LevelGrid:moveFleet(arg_142_1, arg_142_2, arg_142_3, arg_142_4)
	local var_142_0 = self.contextData.chapterVO
	local var_142_1 = self.contextData.chapterVO:IsFogStage()
	local var_142_2 = self.contextData.chapterVO.fleet
	local var_142_3 = self.contextData.chapterVO.fleet.id
	local var_142_4 = self.cellFleets[self.contextData.chapterVO.fleet.id]

	self.cellFleets[self.contextData.chapterVO.fleet.id]:SetSpineVisible(true)
	setActive(self.cellFleets[self.contextData.chapterVO.fleet.id].tfShadow, true)
	setActive(self.arrowTarget, true)
	self:updateTargetArrow(arg_142_2[#arg_142_2])

	if arg_142_3 then
		self:updateAttachment(arg_142_3.row, arg_142_3.column)
	end

	local function var_142_5(arg_143_0)
		if var_142_1 then
			self:UpdateWeatherCells((var_142_0:UpdateCellsVisible(var_142_2, arg_143_0)))
		end
	end

	self:updateQuadCells(ChapterConst.QuadStateFrozen)
	var_142_5(self.cellFleets[self.contextData.chapterVO.fleet.id]:GetLine())
	self:moveCellView(self.cellFleets[self.contextData.chapterVO.fleet.id], arg_142_1, arg_142_2, function(arg_144_0)
		var_142_2.step = var_142_2.step + 1

		var_142_5(arg_144_0)
		existCall(self.onShipStepChange, arg_144_0)
	end, function(arg_145_0)
		return
	end, function()
		setActive(self.arrowTarget, false)

		if ChapterConst.NeedClearStep((var_142_0:getChapterCell(var_142_0.fleet.line.row, var_142_0.fleet.line.column))) then
			var_142_2.step = 0
		end

		var_142_2.rotation = var_142_4:GetRotatePivot().transform.localRotation

		self:updateAttachment(var_142_0.fleet.line.row, var_142_0.fleet.line.column)
		self:updateFleet(var_142_3)
		self:updateOni()

		local var_146_0 = var_142_0:getChampionIndex(var_142_0.fleet.line.row, var_142_0.fleet.line.column)

		if var_146_0 then
			self:updateChampion(var_146_0)
		end

		if self.onShipArrived then
			self.onShipArrived()
		end

		if arg_142_4 then
			arg_142_4()
		end
	end)
end

function LevelGrid:moveSub(arg_147_1, arg_147_2, arg_147_3, arg_147_4)
	local var_147_0 = self.contextData.chapterVO
	local var_147_1 = self.contextData.chapterVO.fleets[arg_147_1]
	local var_147_2 = self.cellFleets[self.contextData.chapterVO.fleets[arg_147_1].id]
	local var_147_3 = arg_147_2[#arg_147_2]

	self:updateQuadCells(ChapterConst.QuadStateFrozen)
	self:teleportSubView(self.cellFleets[self.contextData.chapterVO.fleets[arg_147_1].id], self.cellFleets[self.contextData.chapterVO.fleets[arg_147_1].id]:GetLine(), arg_147_2[#arg_147_2], function(arg_148_0)
		return
	end, function(arg_149_0)
		return
	end, function()
		var_147_2:SetActiveModel(not (var_147_0:existEnemy(ChapterConst.SubjectPlayer, var_147_3.row, var_147_3.column) or var_147_0:existAlly(var_147_1)) and var_147_0.subAutoAttack == 1)

		var_147_1.rotation = var_147_2:GetRotatePivot().transform.localRotation

		if arg_147_4 then
			arg_147_4()
		end
	end)
end

function LevelGrid:moveChampion(arg_151_1, arg_151_2, arg_151_3, arg_151_4)
	local var_151_0 = self.contextData.chapterVO.champions[arg_151_1]
	local var_151_1 = self.cellChampions[arg_151_1]

	local function var_151_2()
		if var_151_1.GetRotatePivot then
			var_151_0.rotation = var_151_1:GetRotatePivot().transform.localRotation
		end

		if arg_151_4 then
			arg_151_4()
		end
	end

	if self.contextData.chapterVO:getChampionVisibility(self.contextData.chapterVO.champions[arg_151_1]) then
		self:moveCellView(self.cellChampions[arg_151_1], arg_151_2, arg_151_3, function(arg_152_0)
			return
		end, function(arg_153_0)
			return
		end, var_151_2)
	else
		self.cellChampions[arg_151_1]:RefreshLinePosition(self.contextData.chapterVO, arg_151_2[#arg_151_2])
		var_151_2()
	end
end

function LevelGrid:moveTransport(arg_155_1, arg_155_2, arg_155_3, arg_155_4)
	local var_155_0 = self.contextData.chapterVO.fleets[arg_155_1]
	local var_155_1 = self.cellFleets[self.contextData.chapterVO.fleets[arg_155_1].id]

	self:updateQuadCells(ChapterConst.QuadStateFrozen)
	self:moveCellView(self.cellFleets[self.contextData.chapterVO.fleets[arg_155_1].id], arg_155_2, arg_155_3, function(arg_156_0)
		return
	end, function(arg_157_0)
		return
	end, function()
		var_155_0.rotation = var_155_1:GetRotatePivot().transform.localRotation

		self:updateFleet(var_155_0.id)
		existCall(arg_155_4)
	end)
end

function LevelGrid:moveCellView(arg_159_1, arg_159_2, arg_159_3, arg_159_4, arg_159_5, arg_159_6)
	local var_159_0 = self.contextData.chapterVO
	local var_159_1

	local function var_159_2()
		if var_159_1 and coroutine.status(var_159_1) == "suspended" then
			local var_160_0, var_160_1 = coroutine.resume(var_159_1)

			assert(var_160_0, debug.traceback(var_159_1, var_160_1))
		end
	end

	var_159_1 = coroutine.create(function()
		self:frozen()

		local var_161_0

		if var_159_0:GetQuickPlayFlag() then
			var_161_0 = ChapterConst.ShipStepQuickPlayScale or 1
		end

		local var_161_1 = 0.3 * var_161_0
		local var_161_2 = ChapterConst.ShipStepDuration * ChapterConst.ShipMoveTailLength * var_161_0
		local var_161_3 = 0.1 * var_161_0
		local var_161_4 = 0

		table.insert(arg_159_3, 1, arg_159_1:GetLine())
		_.each(arg_159_3, function(arg_162_0)
			local var_162_0 = var_159_0:getChapterCell(arg_162_0.row, arg_162_0.column)

			if ChapterConst.NeedEasePathCell(var_162_0) then
				local var_162_1 = ChapterCell.Line2QuadName(var_162_0.row, var_162_0.column)
				local var_162_2 = self.quadRoot:Find(var_162_1)

				self:cancelQuadTween(var_162_1, var_162_2)
				LeanTween.alpha(var_162_2, 1, var_161_1):setDelay(var_161_4)

				var_161_4 = var_161_4 + var_161_3
			end
		end)
		_.each(arg_159_2, function(arg_163_0)
			self:moveStep(arg_159_1, arg_163_0, arg_159_3[#arg_159_3], function()
				local var_164_0 = arg_159_1:GetLine()
				local var_164_1 = var_159_0:getChapterCell(var_164_0.row, var_164_0.column)

				if ChapterConst.NeedEasePathCell(var_164_1) then
					LeanTween.scale(self.quadRoot:Find((ChapterCell.Line2QuadName(var_164_1.row, var_164_1.column))), Vector3.zero, var_161_2)
				end

				arg_159_4(arg_163_0)
				arg_159_1:SetLine(arg_163_0)
				arg_159_1:ResetCanvasOrder()
			end, function()
				arg_159_5(arg_163_0)
				var_159_2()
			end)
			coroutine.yield()
		end)
		_.each(arg_159_3, function(arg_166_0)
			local var_166_0 = var_159_0:getChapterCell(arg_166_0.row, arg_166_0.column)

			if ChapterConst.NeedEasePathCell(var_166_0) then
				local var_166_1 = self.quadRoot:Find((ChapterCell.Line2QuadName(var_166_0.row, var_166_0.column)))

				LeanTween.cancel(var_166_1.gameObject)
				setImageAlpha(var_166_1, ChapterConst.CellEaseOutAlpha)

				var_166_1.localScale = Vector3.one
			end
		end)

		if self.exited then
			return
		end

		if arg_159_1.GetAction then
			arg_159_1:SetAction(ChapterConst.ShipIdleAction)
		end

		arg_159_6()
		self:unfrozen()
	end)

	var_159_2()
end

function LevelGrid:moveStep(arg_167_1, arg_167_2, arg_167_3, arg_167_4, arg_167_5)
	local var_167_0 = self.contextData.chapterVO
	local var_167_1

	if self.contextData.chapterVO:GetQuickPlayFlag() then
		var_167_1 = ChapterConst.ShipStepQuickPlayScale or 1
	end

	local var_167_2

	if arg_167_1.GetRotatePivot then
		var_167_2 = arg_167_1:GetRotatePivot()
	end

	local var_167_3 = arg_167_1:GetLine()

	if arg_167_1.GetAction then
		arg_167_1:SetAction(ChapterConst.ShipMoveAction)
	end

	if not IsNil(var_167_2) and (arg_167_2.column ~= var_167_3.column or arg_167_3.column ~= var_167_3.column) then
		tf(var_167_2).localRotation = Quaternion.identity

		if arg_167_2.column < var_167_3.column or arg_167_2.column == var_167_3.column and arg_167_3.column < var_167_3.column then
			tf(var_167_2).localRotation = Quaternion.Euler(0, 180, 0)
		end
	end

	local var_167_4 = arg_167_1.tf.localPosition
	local var_167_5 = var_167_0.theme:GetLinePosition(arg_167_2.row, arg_167_2.column)
	local var_167_6 = 0

	LeanTween.value(arg_167_1.go, 0, 1, ChapterConst.ShipStepDuration * var_167_1):setOnComplete(System.Action(arg_167_5)):setOnUpdate(System.Action_float(function(arg_168_0)
		arg_167_1.tf.localPosition = Vector3.Lerp(var_167_4, var_167_5, arg_168_0)

		if var_167_6 <= 0.5 and arg_168_0 > 0.5 then
			arg_167_4()
		end

		var_167_6 = arg_168_0
	end))
end

function LevelGrid:teleportSubView(arg_169_1, arg_169_2, arg_169_3, arg_169_4, arg_169_5, arg_169_6)
	local var_169_0 = self.contextData.chapterVO

	self:PlaySubAnimation(arg_169_1, true, function()
		arg_169_4(arg_169_3)
		arg_169_1:RefreshLinePosition(var_169_0, arg_169_3)
		arg_169_5(arg_169_3)
		self:PlaySubAnimation(arg_169_1, false, arg_169_6)
	end)
end

function LevelGrid:CellToScreen(arg_171_1, arg_171_2)
	local var_171_0 = self._tf:Find(ChapterConst.PlaneName .. "/cells")

	assert(var_171_0, "plane not exist.")

	local var_171_1 = self.contextData.chapterVO.theme:GetLinePosition(arg_171_1, arg_171_2)

	var_171_1.y = var_171_1.y * math.cos(math.pi / 180 * self.contextData.chapterVO.theme.angle)
	var_171_1.z = var_171_1.y * math.sin(math.pi / 180 * self.contextData.chapterVO.theme.angle)

	local var_171_2 = self.levelCam.transform:GetChild(0)
	local var_171_3 = self.levelCam:WorldToViewportPoint(var_171_0.position + var_171_1 * var_171_0.transform.lossyScale.x)

	return Vector3(var_171_2.rect.width * (var_171_3.x - 0.5), var_171_2.rect.height * (var_171_3.y - 0.5))
end

local var_0_3 = {
	{
		1,
		0
	},
	{
		0,
		-1
	},
	{
		-1,
		0
	},
	{
		0,
		1
	}
}
local var_0_4 = {
	{
		1,
		1
	},
	{
		1,
		-1
	},
	{
		-1,
		-1
	},
	{
		-1,
		1
	}
}

function LevelGrid:AddCellEdge(arg_172_1, arg_172_2, ...)
	local var_172_0 = 0

	for iter_172_0 = 1, 4 do
		if not _.any(arg_172_1, function(arg_173_0)
			return arg_173_0.row == arg_172_2.row + var_0_3[iter_172_0][1] and arg_173_0.column == arg_172_2.column + var_0_3[iter_172_0][2]
		end) then
			var_172_0 = bit.bor(var_172_0, 1)
		end
	end

	if var_172_0 == 0 then
		return
	end

	self:CreateEdge(var_172_0, arg_172_2, ...)
end

function LevelGrid:AddOutlines(arg_174_1, arg_174_2, arg_174_3, arg_174_4, arg_174_5)
	local var_174_0 = {}
	local var_174_1 = {}

	for iter_174_0, iter_174_1 in ipairs(arg_174_1) do
		for iter_174_2 = 1, 4 do
			if not underscore.any(arg_174_1, function(arg_175_0)
				return arg_175_0.row == iter_174_1.row + var_0_3[iter_174_2][1] and arg_175_0.column == iter_174_1.column + var_0_3[iter_174_2][2]
			end) then
				assert(not var_174_0[2 * iter_174_1.row + var_0_3[iter_174_2][1] .. "_" .. 2 * iter_174_1.column + var_0_3[iter_174_2][2]], "Multiple outline")

				var_174_0[2 * iter_174_1.row + var_0_3[iter_174_2][1] .. "_" .. 2 * iter_174_1.column + var_0_3[iter_174_2][2]] = {
					row = 2 * iter_174_1.row + var_0_3[iter_174_2][1],
					column = 2 * iter_174_1.column + var_0_3[iter_174_2][2],
					normal = iter_174_2
				}
			end

			if not underscore.any(arg_174_1, function(arg_176_0)
				return arg_176_0.row == iter_174_1.row + var_0_4[iter_174_2][1] and arg_176_0.column == iter_174_1.column + var_0_4[iter_174_2][2]
			end) and underscore.any(arg_174_1, function(arg_177_0)
				return arg_177_0.row == iter_174_1.row and arg_177_0.column == iter_174_1.column + var_0_4[iter_174_2][2]
			end) and underscore.any(arg_174_1, function(arg_178_0)
				return arg_178_0.row == iter_174_1.row + var_0_4[iter_174_2][1] and arg_178_0.column == iter_174_1.column
			end) then
				var_174_1[iter_174_1.row .. "_" .. iter_174_1.column .. "_" .. iter_174_2] = {
					row = iter_174_1.row,
					column = iter_174_1.column,
					corner = iter_174_2
				}
			end
		end
	end

	self:CreateOutlines(var_174_0, arg_174_2, arg_174_3, arg_174_4, arg_174_5)
	self:CreateOutlineCorners(var_174_1, arg_174_2, arg_174_3, arg_174_4, arg_174_5 .. "_corner")
end

function LevelGrid:isHuntingRangeVisible()
	return self.contextData.huntingRangeVisibility % 2 == 0
end

function LevelGrid:toggleHuntingRange()
	self:hideQuadMark(ChapterConst.MarkHuntingRange)
	self:ClearEdges("SubmarineHunting")

	if not self:isHuntingRangeVisible() then
		self:ShowHuntingRange()
	end

	self.contextData.huntingRangeVisibility = 1 - self.contextData.huntingRangeVisibility

	self:updateAttachments()
	self:updateChampions()
end

function LevelGrid:ShowHuntingRange()
	local var_181_0 = self.contextData.chapterVO
	local var_181_1 = self.contextData.chapterVO:GetSubmarineFleet()

	if not var_181_1 then
		return
	end

	self:RefreshHuntingRange(_.filter(var_181_1:getHuntingRange(), function(arg_182_0)
		local var_182_0 = var_181_0:getChapterCell(arg_182_0.row, arg_182_0.column)

		return var_182_0 and var_182_0:IsWalkable()
	end), false)
end

function LevelGrid:RefreshHuntingRange(arg_183_1, arg_183_2)
	self:showQuadMark(arg_183_1, ChapterConst.MarkHuntingRange, "cell_hunting_range", Vector2(100, 100), self.material_Add, arg_183_2)
	_.each(arg_183_1, function(arg_184_0)
		self:AddCellEdge(arg_183_1, arg_184_0, not arg_183_2, nil, nil, "SubmarineHunting")
	end)
end

function LevelGrid:ShowStaticHuntingRange()
	self:hideQuadMark(ChapterConst.MarkHuntingRange)
	self:ClearEdges("SubmarineHunting")

	local var_185_0 = self.contextData.chapterVO

	if not self:isHuntingRangeVisible() then
		self.contextData.huntingRangeVisibility = self.contextData.huntingRangeVisibility + 1
	end

	self:RefreshHuntingRange(_.filter(self.contextData.chapterVO:GetSubmarineFleet():getHuntingRange(), function(arg_186_0)
		local var_186_0 = var_185_0:getChapterCell(arg_186_0.row, arg_186_0.column)

		return var_186_0 and var_186_0:IsWalkable()
	end), true)
end

function LevelGrid:ShowTargetHuntingRange(arg_187_1)
	self:hideQuadMark(ChapterConst.MarkHuntingRange)
	self:ClearEdges("SubmarineHunting")

	local var_187_0 = self.contextData.chapterVO
	local var_187_1 = self.contextData.chapterVO:GetSubmarineFleet()
	local var_187_2 = _.filter(var_187_1:getHuntingRange(arg_187_1), function(arg_188_0)
		local var_188_0 = var_187_0:getChapterCell(arg_188_0.row, arg_188_0.column)

		return var_188_0 and var_188_0:IsWalkable()
	end)
	local var_187_3 = {}

	for iter_187_0, iter_187_1 in pairs((_.filter(var_187_1:getHuntingRange(), function(arg_189_0)
		local var_189_0 = var_187_0:getChapterCell(arg_189_0.row, arg_189_0.column)

		return var_189_0 and var_189_0:IsWalkable()
	end))) do
		if not table.containsData(var_187_2, iter_187_1) then
			table.insert(var_187_3, iter_187_1)
		end
	end

	self:RefreshHuntingRange(var_187_3, true)
	self:RefreshHuntingRange(var_187_2, false)
	self:updateAttachments()
	self:updateChampions()
end

function LevelGrid:OnChangeSubAutoAttack()
	local var_190_0 = self.contextData.chapterVO
	local var_190_1 = self.contextData.chapterVO:GetSubmarineFleet()

	if not var_190_1 then
		return
	end

	local var_190_2 = self.cellFleets[var_190_1.id]

	if not self.cellFleets[var_190_1.id] then
		return
	end

	local var_190_3 = var_190_0.subAutoAttack == 1

	var_190_2:SetActiveModel(not (var_190_0.subAutoAttack == 1))
	self:PlaySubAnimation(var_190_2, not var_190_3, function()
		self:updateFleet(var_190_1.id)
	end)
end

function LevelGrid:displayEscapeGrid()
	if not self.contextData.chapterVO:existOni() then
		return
	end

	local var_192_0 = self.contextData.chapterVO:getOniChapterInfo()

	self:hideQuadMark(ChapterConst.MarkEscapeGrid)
	self:showQuadMark(_.map(var_192_0.escape_grids, function(arg_193_0)
		return {
			row = arg_193_0[1],
			column = arg_193_0[2]
		}
	end), ChapterConst.MarkEscapeGrid, "cell_escape_grid", Vector2(105, 105))
end

function LevelGrid:showQuadMark(arg_194_1, arg_194_2, arg_194_3, arg_194_4, arg_194_5, arg_194_6)
	self:ShowAnyQuadMark(arg_194_1, arg_194_2, arg_194_3, arg_194_4, arg_194_5, false, arg_194_6)
end

function LevelGrid:ShowTopQuadMark(arg_195_1, arg_195_2, arg_195_3, arg_195_4, arg_195_5, arg_195_6)
	self:ShowAnyQuadMark(arg_195_1, arg_195_2, arg_195_3, arg_195_4, arg_195_5, true, arg_195_6)
end

function LevelGrid:ShowAnyQuadMark(arg_196_1, arg_196_2, arg_196_3, arg_196_4, arg_196_5, arg_196_6, arg_196_7)
	local var_196_0 = self.contextData.chapterVO

	for iter_196_0, iter_196_1 in pairs(arg_196_1) do
		local var_196_1 = var_196_0:getChapterCell(iter_196_1.row, iter_196_1.column)

		if var_196_1 and var_196_1:IsWalkable() then
			local var_196_2 = ChapterCell.Line2MarkName(iter_196_1.row, iter_196_1.column, arg_196_2)

			self.markQuads[arg_196_2] = self.markQuads[arg_196_2] or {}

			local var_196_3 = self.markQuads[arg_196_2][var_196_2]

			if not self.markQuads[arg_196_2][var_196_2] then
				self:GetLoader():RegisterInst(self.markQuads[arg_196_2], self:GetLoader():GetPrefab("chapter/cell_quad_mark", "", false, function(arg_197_0)
					var_196_3 = arg_197_0.transform
					self.markQuads[arg_196_2][var_196_2] = var_196_3
				end))
			else
				self:cancelMarkTween(var_196_2, var_196_3, 1)
			end

			var_196_3.name = var_196_2

			var_196_3:SetParent((arg_196_6 or nil) and (self.topMarkRoot or self.bottomMarkRoot), false)

			var_196_3.sizeDelta = var_196_0.theme.cellSize
			var_196_3.anchoredPosition = var_196_0.theme:GetLinePosition(iter_196_1.row, iter_196_1.column)
			var_196_3.localScale = Vector3.one

			var_196_3:SetAsLastSibling()

			local var_196_5 = var_196_3:GetComponent(typeof(Image))

			var_196_5.sprite = LoadSprite("chapter/pic/cellgrid", arg_196_3)
			var_196_5.material = arg_196_5
			var_196_3.sizeDelta = arg_196_4

			if not arg_196_7 then
				self:startMarkTween(var_196_2, var_196_3)
			else
				self:cancelMarkTween(var_196_2, var_196_3, 1)
			end
		end
	end
end

function LevelGrid:hideQuadMark(arg_198_1)
	if arg_198_1 and not self.markQuads[arg_198_1] then
		return
	end

	for iter_198_0, iter_198_1 in pairs(self.markQuads) do
		if not arg_198_1 or iter_198_0 == arg_198_1 then
			for iter_198_2, iter_198_3 in pairs(iter_198_1) do
				self:cancelMarkTween(iter_198_2, iter_198_3)

				iter_198_1[iter_198_2]:GetComponent(typeof(Image)).material = nil
				iter_198_1[iter_198_2] = nil
			end

			self:GetLoader():RemoveInst(iter_198_1)

			self.markQuads[iter_198_0] = nil
		end
	end
end

function LevelGrid:CreateEdgeIndex(arg_199_1, arg_199_2, arg_199_3)
	return ChapterCell.Line2Name(self, arg_199_1) .. ((arg_199_3 or nil) and ("_" .. arg_199_3 or "")) .. "_" .. arg_199_2
end

function LevelGrid:CreateEdge(arg_200_1, arg_200_2, arg_200_3, arg_200_4, arg_200_5, arg_200_6)
	if arg_200_1 <= 0 or arg_200_1 >= 16 then
		return
	end

	local var_200_0 = self:GetEdgePool(arg_200_6)
	local var_200_1 = self.contextData.chapterVO.theme:GetLinePosition(arg_200_2.row, arg_200_2.column)
	local var_200_2 = self.contextData.chapterVO.theme.cellSize

	assert(arg_200_6, "Missing key, Please PM Programmer")

	local var_200_3 = 0

	while var_200_3 < 4 do
		var_200_3 = var_200_3 + 1

		if bit.band(arg_200_1, 1) > 0 then
			local var_200_4 = self.CreateEdgeIndex(arg_200_2.row, arg_200_2.column, var_200_3, arg_200_6)

			self.cellEdges[arg_200_6] = self.cellEdges[arg_200_6] or {}
			self.cellEdges[arg_200_6][var_200_4] = self.cellEdges[arg_200_6][var_200_4] or tf(var_200_0:Dequeue())

			local var_200_5 = self.cellEdges[arg_200_6][var_200_4]

			var_200_5.name = var_200_4

			var_200_5:SetParent(self.bottomMarkRoot, false)

			arg_200_4 = arg_200_4 or 0
			arg_200_5 = arg_200_5 or 3

			local var_200_6

			if bit.band(var_200_3, 1) == 1 then
				var_200_6 = var_200_2.x - arg_200_4 * 2

				if not (var_200_2.x - arg_200_4 * 2) then
					-- block empty
				end
			end

			var_200_5.sizeDelta = Vector2.New(var_200_6, arg_200_5)
			var_200_5.pivot = Vector2.New(0.5, 0)
			var_200_5.anchoredPosition = Vector2.New(math.cos(math.pi * 0.5 * -var_200_3) * (var_200_2.x * 0.5 - arg_200_4) + var_200_1.x, math.sin(math.pi * 0.5 * -var_200_3) * (var_200_2.y * 0.5 - arg_200_4) + var_200_1.y)
			var_200_5.localRotation = Quaternion.Euler(0, 0, (5 - var_200_3) * 90)

			if arg_200_3 then
				self:startMarkTween(var_200_4, var_200_5)
			else
				self:cancelMarkTween(var_200_4, var_200_5, 1)
			end
		end
	end
end

function LevelGrid:ClearEdge(arg_201_1)
	for iter_201_0, iter_201_1 in pairs(self.cellEdges) do
		for iter_201_2 = 1, 4 do
			local var_201_0 = self.CreateEdgeIndex(arg_201_1.row, arg_201_1.column, iter_201_2, iter_201_0)

			if iter_201_1[var_201_0] then
				local var_201_1 = self:GetEdgePool(iter_201_0)
				local var_201_2 = tf(iter_201_1[var_201_0])

				self:cancelMarkTween(var_201_0, var_201_2)
				var_201_1:Enqueue(var_201_2, false)

				iter_201_1[var_201_0] = nil
			end
		end
	end
end

function LevelGrid:ClearEdges(arg_202_1)
	if not next(self.cellEdges) then
		return
	end

	for iter_202_0, iter_202_1 in pairs(self.cellEdges) do
		if not arg_202_1 or arg_202_1 == iter_202_0 then
			local var_202_0 = self:GetEdgePool(iter_202_0)

			for iter_202_2, iter_202_3 in pairs(iter_202_1) do
				self:cancelMarkTween(iter_202_2, iter_202_3)
				var_202_0:Enqueue(go(iter_202_3), false)
			end

			self.cellEdges[iter_202_0] = nil
		end
	end
end

function LevelGrid:CreateOutlines(arg_203_1, arg_203_2, arg_203_3, arg_203_4, arg_203_5)
	local var_203_0 = self.contextData.chapterVO.theme.cellSize + self.contextData.chapterVO.theme.cellSpace

	for iter_203_0, iter_203_1 in pairs(arg_203_1) do
		local var_203_1 = self:GetEdgePool(arg_203_5)
		local var_203_2 = self.contextData.chapterVO.theme:GetLinePosition(iter_203_1.row / 2, iter_203_1.column / 2)

		assert(arg_203_5, "Missing key, Please PM Programmer")

		local var_203_3 = self.CreateEdgeIndex(iter_203_1.row, iter_203_1.column, 0, arg_203_5)

		self.cellEdges[arg_203_5] = self.cellEdges[arg_203_5] or {}
		self.cellEdges[arg_203_5][var_203_3] = self.cellEdges[arg_203_5][var_203_3] or tf(var_203_1:Dequeue())

		local var_203_4 = self.cellEdges[arg_203_5][var_203_3]

		var_203_4.name = var_203_3

		var_203_4:SetParent(self.bottomMarkRoot, false)

		arg_203_3 = arg_203_3 or 0
		arg_203_4 = arg_203_4 or 3

		local var_203_5

		if var_0_3[iter_203_1.normal][1] ~= 0 then
			var_203_5 = var_203_0.x or var_203_0.y
		end

		local var_203_6 = var_203_5 * 0.5
		local var_203_7 = {
			iter_203_1.row + var_0_3[iter_203_1.normal % 4 + 1][1],
			iter_203_1.column + var_0_3[iter_203_1.normal % 4 + 1][2]
		}
		local var_203_8 = arg_203_1[var_203_7[1] + var_0_3[iter_203_1.normal][1] .. "_" .. var_203_7[2] + var_0_3[iter_203_1.normal][2]] or arg_203_1[var_203_7[1] - var_0_3[iter_203_1.normal][1] .. "_" .. var_203_7[2] - var_0_3[iter_203_1.normal][2]]
		local var_203_9 = {
			iter_203_1.row + var_0_3[(iter_203_1.normal + 2) % 4 + 1][1],
			iter_203_1.column + var_0_3[(iter_203_1.normal + 2) % 4 + 1][2]
		}
		local var_203_10 = arg_203_1[var_203_9[1] + var_0_3[iter_203_1.normal][1] .. "_" .. var_203_9[2] + var_0_3[iter_203_1.normal][2]] or arg_203_1[var_203_9[1] - var_0_3[iter_203_1.normal][1] .. "_" .. var_203_9[2] - var_0_3[iter_203_1.normal][2]]

		if var_203_8 then
			var_203_5 = (iter_203_1.row + var_0_3[iter_203_1.normal][1] == var_203_8.row + var_0_3[var_203_8.normal][1] or iter_203_1.column + var_0_3[iter_203_1.normal][2] == var_203_8.column + var_0_3[var_203_8.normal][2]) and var_203_5 + arg_203_3 or var_203_5 - arg_203_3
			var_203_6 = (iter_203_1.row + var_0_3[iter_203_1.normal][1] == var_203_8.row + var_0_3[var_203_8.normal][1] or iter_203_1.column + var_0_3[iter_203_1.normal][2] == var_203_8.column + var_0_3[var_203_8.normal][2]) and var_203_6 + arg_203_3 or var_203_6 - arg_203_3
		end

		if var_203_10 then
			var_203_5 = (iter_203_1.row + var_0_3[iter_203_1.normal][1] == var_203_10.row + var_0_3[var_203_10.normal][1] or iter_203_1.column + var_0_3[iter_203_1.normal][2] == var_203_10.column + var_0_3[var_203_10.normal][2]) and var_203_5 + arg_203_3 or var_203_5 - arg_203_3
		end

		var_203_4.sizeDelta = Vector2.New(var_203_5, arg_203_4)
		var_203_4.pivot = Vector2.New(var_203_6 / var_203_5, 0)
		var_203_4.anchoredPosition = Vector2.New(var_0_3[iter_203_1.normal][2] * -arg_203_3 + var_203_2.x, var_0_3[iter_203_1.normal][1] * arg_203_3 + var_203_2.y)
		var_203_4.localRotation = Quaternion.Euler(0, 0, (5 - iter_203_1.normal) * 90)

		if arg_203_2 then
			self:startMarkTween(var_203_3, var_203_4)
		else
			self:cancelMarkTween(var_203_3, var_203_4, 1)
		end
	end
end

function LevelGrid:CreateOutlineCorners(arg_204_1, arg_204_2, arg_204_3, arg_204_4, arg_204_5)
	for iter_204_0, iter_204_1 in pairs(arg_204_1) do
		local var_204_0 = self:GetEdgePool(arg_204_5)
		local var_204_1 = self.contextData.chapterVO.theme:GetLinePosition(iter_204_1.row + var_0_4[iter_204_1.corner][1] * 0.5, iter_204_1.column + var_0_4[iter_204_1.corner][2] * 0.5)

		assert(arg_204_5, "Missing key, Please PM Programmer")

		local var_204_2 = self.CreateEdgeIndex(iter_204_1.row, iter_204_1.column, iter_204_1.corner, arg_204_5)

		self.cellEdges[arg_204_5] = self.cellEdges[arg_204_5] or {}
		self.cellEdges[arg_204_5][var_204_2] = self.cellEdges[arg_204_5][var_204_2] or tf(var_204_0:Dequeue())
		self.cellEdges[arg_204_5][var_204_2].name = var_204_2

		self.cellEdges[arg_204_5][var_204_2]:SetParent(self.bottomMarkRoot, false)

		arg_204_3 = arg_204_3 or 0
		arg_204_4 = arg_204_4 or 3
		self.cellEdges[arg_204_5][var_204_2].sizeDelta = Vector2.New(arg_204_4, arg_204_4)
		self.cellEdges[arg_204_5][var_204_2].pivot = Vector2.New(1, 0)
		self.cellEdges[arg_204_5][var_204_2].anchoredPosition = Vector2.New(var_0_4[iter_204_1.corner][2] * -arg_204_3 + var_204_1.x, var_0_4[iter_204_1.corner][1] * arg_204_3 + var_204_1.y)
		self.cellEdges[arg_204_5][var_204_2].localRotation = Quaternion.Euler(0, 0, (5 - iter_204_1.corner) * 90)

		if arg_204_2 then
			self:startMarkTween(var_204_2, self.cellEdges[arg_204_5][var_204_2])
		else
			self:cancelMarkTween(var_204_2, self.cellEdges[arg_204_5][var_204_2], 1)
		end
	end
end

function LevelGrid:updateCoastalGunAttachArea()
	self:hideQuadMark(ChapterConst.MarkCoastalGun)
	self:showQuadMark(self.contextData.chapterVO:getCoastalGunArea(), ChapterConst.MarkCoastalGun, "cell_coastal_gun", Vector2(110, 110), nil, false)
end

function LevelGrid:InitIdolsAnim()
	if not pg.chapter_pop_template[self.contextData.chapterVO.id] then
		return
	end

	for iter_206_0, iter_206_1 in ipairs(pg.chapter_pop_template[self.contextData.chapterVO.id].sd_location) do
		self.idols = self.idols or {}

		local var_206_0 = self.cellRoot:Find(ChapterCell.Line2Name(iter_206_1[1][1], iter_206_1[1][2]) .. "/" .. ChapterConst.ChildAttachment)

		assert(var_206_0, "cant find attachment")

		local var_206_1 = AttachmentSpineAnimationCell.New(var_206_0)

		var_206_1:SetLine({
			row = iter_206_1[1][1],
			column = iter_206_1[1][2]
		})
		table.insert(self.idols, var_206_1)
		var_206_1:Set(iter_206_1[2])
		var_206_1:SetRoutine(pg.chapter_pop_template[self.contextData.chapterVO.id].sd_act[iter_206_0])
	end
end

function LevelGrid:ClearIdolsAnim()
	if self.idols then
		for iter_207_0, iter_207_1 in ipairs(self.idols) do
			iter_207_1:Clear()
		end

		table.clear(self.idols)

		self.idols = nil
	end
end

function LevelGrid:GetEnemyCellView(arg_208_1)
	return _.detect(self.cellChampions, function(arg_209_0)
		local var_209_0 = arg_209_0:GetLine()

		return var_209_0.row == arg_208_1.row and var_209_0.column == arg_208_1.column
	end) or self.attachmentCells[ChapterCell.Line2Name(arg_208_1.row, arg_208_1.column)]
end

function LevelGrid:TransformLine2PlanePos(arg_210_1)
	return string.char(string.byte("A") + arg_210_1.column - self.indexMin.y) .. string.char(string.byte("1") + arg_210_1.row - self.indexMin.x)
end

function LevelGrid:AlignListContainer(arg_211_1)
	for iter_211_0 = arg_211_1, self.childCount - 1 do
		setActive(self:GetChild(iter_211_0), false)
	end

	for iter_211_1 = self.childCount, arg_211_1 - 1 do
		cloneTplTo(self:GetChild(0), self)
	end

	for iter_211_2 = 0, arg_211_1 - 1 do
		setActive(self:GetChild(iter_211_2), true)
	end
end

function LevelGrid:frozen()
	self.forzenCount = (self.forzenCount or 0) + 1

	self.parent:frozen()
end

function LevelGrid:unfrozen()
	if self.exited then
		return
	end

	self.forzenCount = (self.forzenCount or 0) - 1

	self.parent:unfrozen()
end

function LevelGrid:isfrozen()
	return self.parent.frozenCount > 0
end

function LevelGrid:clear()
	self:clearAll()

	if (self.forzenCount or 0) > 0 then
		self.parent:unfrozen(self.forzenCount)
	end
end

return LevelGrid
