local CoreScenarioTemplatePage = class("CoreScenarioTemplatePage", import("view.base.BaseSubView"))

CoreScenarioTemplatePage.LINE_COLOR = {
	"43536c",
	"dbe7ea",
	"db6587"
}
CoreScenarioTemplatePage.TITLE_COLOR = nil
CoreScenarioTemplatePage.TITLE_ALPHA = {
	0.5,
	1,
	1
}

function CoreScenarioTemplatePage:getUIName()
	return "AEBCSScenarioPage"
end

function CoreScenarioTemplatePage:OnInit()
	self.storyLayer = self._tf:Find("Story")
	self.top = self._tf:Find("TopPage")
	self.bg = self._tf:Find("bg")
	self.storyHolder = self._tf:Find("Story/Nodes")
	self.storyContainer = self.storyHolder:Find("Viewport/Content")
	self.nodes = {}
	self.progressText = self._tf:Find("TopPage/Desc/Text")
	self.storyAward = self._tf:Find("TopPage/Award")
	self.storyNodeTpl = self._tf:Find("Story/NodeTemplate")
	self.oneLineTpl = self._tf:Find("Story/OneLine")
	self.branchHeadTpl = self._tf:Find("Story/BranchHead")
	self.branchCenterTpl = self._tf:Find("Story/BranchCenter")
	self.branchUpTpl = self._tf:Find("Story/BranchUp")
	self.branchDownTpl = self._tf:Find("Story/BranchDown")
	self.unionTailTpl = self._tf:Find("Story/UnionTail")
	self.unionCenterTpl = self._tf:Find("Story/UnionCenter")
	self.unionUpTpl = self._tf:Find("Story/UnionUp")
	self.unionDownTpl = self._tf:Find("Story/UnionDown")
	self.unreleasedNodeTpl = self._tf:Find("Story/UnreleasedNode")

	setActive(self.storyNodeTpl, false)
	setActive(self.oneLineTpl, false)
	setActive(self.branchHeadTpl, false)
	setActive(self.branchCenterTpl, false)
	setActive(self.branchUpTpl, false)
	setActive(self.branchDownTpl, false)
	setActive(self.unionTailTpl, false)
	setActive(self.unionCenterTpl, false)
	setActive(self.unionUpTpl, false)
	setActive(self.unionDownTpl, false)
	setActive(self.unreleasedNodeTpl, false)

	self.pools = {
		[self.storyNodeTpl] = PoolUtil.New(go(self.storyNodeTpl), 0),
		[self.oneLineTpl] = PoolUtil.New(go(self.oneLineTpl), 0),
		[self.branchHeadTpl] = PoolUtil.New(go(self.branchHeadTpl), 0),
		[self.branchCenterTpl] = PoolUtil.New(go(self.branchCenterTpl), 0),
		[self.branchUpTpl] = PoolUtil.New(go(self.branchUpTpl), 0),
		[self.branchDownTpl] = PoolUtil.New(go(self.branchDownTpl), 0),
		[self.unionTailTpl] = PoolUtil.New(go(self.unionTailTpl), 0),
		[self.unionCenterTpl] = PoolUtil.New(go(self.unionCenterTpl), 0),
		[self.unionUpTpl] = PoolUtil.New(go(self.unionUpTpl), 0),
		[self.unionDownTpl] = PoolUtil.New(go(self.unionDownTpl), 0),
		[self.unreleasedNodeTpl] = PoolUtil.New(go(self.unreleasedNodeTpl), 0)
	}
	self.nodeTplWidth = self.storyNodeTpl.rect.width
	self.oneLineWidth = self.oneLineTpl.rect.width
	self.oneLineHeight = self.oneLineTpl.rect.height
	self.branchHeadWidth = self.branchHeadTpl.rect.width
	self.branchUpWidth = self.branchUpTpl.rect.width
	self.branchUpHeight = self.branchUpTpl.rect.height
	self.UnionTailWidth = self.unionTailTpl.rect.width
	self.activeItems = {}
	self.displayChapterIDs = {}
	self.chapterTFsById = {}
	self.storyNodeTFsById = {}
	self.topPage = self._tf:Find("TopPage")
	self.backBtn = self._tf:Find("TopPage/top/btn_back")
	self.homeBtn = self._tf:Find("TopPage/top/btn_home")

	onButton(self, self.backBtn, function()
		self:Hide()
	end, SFX_PANEL)
	onButton(self, self.homeBtn, function()
		self.event:emit(BaseUI.ON_HOME)
	end, SFX_PANEL)
	setText(self._tf:Find("TopPage/Desc/Desc"), i18n("series_enemy_storyreward"))

	self.currentBG = nil
end

function CoreScenarioTemplatePage:SetCoreStoryPage(arg_5_1)
	self.coreStoryPage = arg_5_1
end

function CoreScenarioTemplatePage:SetActivity(arg_6_1)
	self.activity = arg_6_1

	self:BuildStoryTree()
end

function CoreScenarioTemplatePage:BuildStoryTree()
	self.spStoryIDs = self.activity:getConfig("config_client").storys
	self.spStoryNodes = {}

	_.each(self.spStoryIDs, function(arg_8_0)
		table.insert(self.spStoryNodes, ActivitySpStoryNode.New({
			configId = arg_8_0
		}))
	end)

	self.nodeRootList, self.nodeChildDict = {}, {}

	_.each(self.spStoryNodes, function(arg_9_0)
		local var_9_0 = arg_9_0:GetPreNodes()

		if #var_9_0 == 0 then
			table.insert(self.nodeRootList, arg_9_0)
		else
			_.each(var_9_0, function(arg_10_0)
				self.nodeChildDict[arg_10_0] = self.nodeChildDict[arg_10_0] or {}

				table.insert(self.nodeChildDict[arg_10_0], arg_9_0)
			end)
		end
	end)
end

function CoreScenarioTemplatePage:IsShowRed(arg_11_1)
	self:SetActivity(arg_11_1)
	self:UpdateStoryNodeStatus()

	local var_11_0 = false

	for iter_11_0 = 1, #self.spStoryNodes do
		self:checkRequireBlock(self.spStoryNodes[iter_11_0])

		if self.spStoryUnlockNode then
			var_11_0 = true

			break
		end
	end

	self.spStoryUnlockNode = nil
	self.spStoryUnreleasedNode = nil

	return var_11_0
end

function CoreScenarioTemplatePage:UpdateView(arg_12_1)
	self:UpdateStoryNodeStatus()
	self:UpdateStory(arg_12_1)
	self:Move2UnlockStory()
	self:SwitchStoryMapAndBGM()
	setActive(self.storyLayer, true)
	self:TrySubmitTask()
end

function CoreScenarioTemplatePage:RecyclePools()
	for iter_13_0 = #self.activeItems, 1, -1 do
		if self.activeItems[iter_13_0].template == self.oneLineTpl then
			setSizeDelta(self.activeItems[iter_13_0].active, {
				x = self.oneLineWidth,
				y = self.oneLineHeight
			})
		end

		self.pools[self.activeItems[iter_13_0].template]:Enqueue(self.activeItems[iter_13_0].active)
	end

	table.clean(self.activeItems)

	self.storyNodeTFsById = {}
end

local var_0_1 = 1
local var_0_2 = 2
local var_0_3 = 3

function CoreScenarioTemplatePage:UpdateStoryNodeStatus()
	self.storyNodeStatus, self.storyReadCount, self.storyReadMax = ActivitySpStoryNode.CalcNodesStatus(self.spStoryNodes)
end

function CoreScenarioTemplatePage:checkRequireBlock(arg_15_1)
	local var_15_0 = arg_15_1:GetConfigID()

	if self.storyNodeStatus[var_15_0].reuqire and self.storyNodeStatus[var_15_0].status ~= var_0_3 and arg_15_1:GetCleanAnimator() then
		if self.storyNodeStatus[var_15_0].status == var_0_1 then
			self.spStoryUnreleasedNode = arg_15_1

			return false
		elseif self.storyNodeStatus[var_15_0].status == var_0_2 then
			if PlayerPrefs.GetInt("player_" .. getProxy(PlayerProxy):getRawData().id .. "_activity_spStoryNodeID_" .. var_15_0 .. "_unlock", 0) == 0 then
				self.spStoryUnlockNode = arg_15_1

				return false
			end
		end
	end

	return true
end

function CoreScenarioTemplatePage:UpdateStory(arg_16_1)
	self:RecyclePools()

	local var_16_0 = self.LINE_COLOR
	local var_16_1 = 0
	local var_16_2 = 150
	local var_16_3 = self.nodeTplWidth
	local var_16_4 = self.oneLineWidth
	local var_16_5 = self.branchHeadWidth
	local var_16_6 = self.branchUpWidth
	local var_16_7 = self.branchUpHeight
	local var_16_8 = self.UnionTailWidth
	local var_16_9 = self.NODE_SPACING or 95
	local var_16_10 = self.TAIL_SPACING or 82
	local var_16_11 = 20
	local var_16_12 = 0
	local var_16_13 = pg.NewStoryMgr.GetInstance()

	for iter_16_0, iter_16_1 in ipairs(self.nodeRootList) do
		local var_16_14 = {
			{
				node = iter_16_1,
				nodePos = Vector2.New(150, (iter_16_0 - 1) * 400)
			}
		}

		while (function()
			local var_17_0 = table.remove(var_16_14, 1)

			if not self:checkRequireBlock(var_17_0.node) then
				var_16_12 = var_17_0.nodePos.x + var_16_2

				return false
			end

			local var_17_1 = var_17_0.node:GetConfigID()

			;(function()
				local var_18_0 = self:DequeItem(self.storyNodeTpl, arg_16_1)

				var_18_0.name = var_17_1

				setAnchoredPosition(var_18_0, var_17_0.nodePos)

				self.storyNodeTFsById[var_17_1] = {
					nodeTF = tf(var_18_0)
				}
			end)()

			local var_17_2 = self.nodeChildDict[var_17_1] or {}

			if #var_17_2 == 0 then
				var_16_12 = var_17_0.nodePos.x + var_16_3 + var_16_2
			elseif #var_17_2 == 1 then
				local var_17_3 = var_17_2[1]:GetConfigID()
				local var_17_4 = self:DequeItem(self.oneLineTpl, arg_16_1)

				var_17_4.name = string.format("Line%s_%s", var_17_1, var_17_3)

				setAnchoredPosition(var_17_4, var_17_0.nodePos + Vector2.New(var_16_3 + var_16_11, 0))

				nextPos = tf(var_17_4).anchoredPosition + Vector2.New(var_16_4 + var_16_9, 0)

				local var_17_5 = self.storyNodeStatus[var_17_3].status

				eachChild(tf(var_17_4):Find("mask/Lines"), function(arg_19_0)
					setImageColor(arg_19_0, Color.NewHex(var_16_0[var_17_5]))
				end)
				table.insert(var_16_14, {
					node = var_17_2[1],
					nodePos = nextPos
				})
			elseif #var_17_2 > 1 then
				local var_17_6 = {}
				local var_17_7

				table.Ipairs(var_17_2, function(arg_20_0, arg_20_1)
					local var_20_0 = 0
					local var_20_1 = arg_20_1

					while (function()
						var_20_0 = var_20_0 + 1

						local var_21_0 = self.nodeChildDict[var_20_1:GetConfigID()]

						assert(#var_21_0 <= 1)

						if var_21_0[1] and #var_21_0[1]:GetPreNodes() == 1 then
							var_20_1 = var_21_0[1]

							return true
						else
							var_17_7 = var_21_0[1]
						end
					end)() do
						-- block empty
					end

					var_17_6[arg_20_0] = 0
				end)

				local var_17_8 = _.max(var_17_6)
				local var_17_9 = var_17_8 * (var_16_3 + var_16_9 + var_16_11) + (var_17_8 - 1) * var_16_4
				local var_17_10 = var_17_0.nodePos + Vector2.New(var_16_3 + var_16_11, 0)

				;(function()
					local var_22_0 = self:DequeItem(self.branchHeadTpl, arg_16_1)

					setAnchoredPosition(var_22_0, var_17_10)

					var_17_10 = var_17_10 + Vector2.New(var_16_5, 0)

					local var_22_1 = self.storyNodeStatus[var_17_2[1]:GetConfigID()].status

					eachChild(tf(var_22_0):Find("mask/Lines"), function(arg_23_0)
						setImageColor(arg_23_0, Color.NewHex(var_16_0[var_22_1]))
					end)
				end)()

				local var_17_11

				table.Ipairs(var_17_2, function(arg_24_0, arg_24_1)
					local var_24_0 = var_16_4

					if var_17_6[arg_24_0] < var_17_8 then
						var_24_0 = (var_17_9 - var_17_6[arg_24_0] * (var_16_3 + var_16_9 + var_16_11)) / (var_17_6[arg_24_0] + 1)
					end

					local var_24_1 = arg_24_1:GetConfigID()
					local var_24_2 = var_17_10

					;(function()
						local var_25_0

						if arg_24_0 == 1 then
							var_25_0 = self:DequeItem(self.branchUpTpl, arg_16_1)

							setAnchoredPosition(var_25_0, var_24_2)

							var_24_2 = var_24_2 + Vector2.New(var_16_6, var_16_7)

							if var_17_6[arg_24_0] < var_17_8 then
								setSizeDelta(var_25_0, {
									x = var_16_6 + var_24_0,
									y = var_16_7
								})

								local var_25_1 = tf(var_25_0):Find("Line_1").sizeDelta

								var_25_1.x = var_25_1.x + var_24_0

								setSizeDelta(tf(var_25_0):Find("Line_1"), var_25_1)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						elseif arg_24_0 == 3 or arg_24_0 == 2 and #var_17_2 == 2 then
							var_25_0 = self:DequeItem(self.branchDownTpl, arg_16_1)

							setAnchoredPosition(var_25_0, var_24_2)

							var_24_2 = var_24_2 + Vector2.New(var_16_6, -var_16_7)

							if var_17_6[arg_24_0] < var_17_8 then
								setSizeDelta(var_25_0, {
									x = var_16_6 + var_24_0,
									y = var_16_7
								})

								local var_25_2 = tf(var_25_0):Find("Line_1").sizeDelta

								var_25_2.x = var_25_2.x + var_24_0

								setSizeDelta(tf(var_25_0):Find("Line_1"), var_25_2)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						else
							var_25_0 = self:DequeItem(self.branchCenterTpl, arg_16_1)

							setAnchoredPosition(var_25_0, var_24_2)

							var_24_2 = var_24_2 + Vector2.New(var_16_6, 0)

							if var_17_6[arg_24_0] < var_17_8 then
								local var_25_3 = tf(var_25_0).sizeDelta

								var_25_3.x = var_25_3.x + var_24_0

								setSizeDelta(var_25_0, var_25_3)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						end

						var_25_0.name = string.format("Branch%s_%s", var_17_1, var_24_1)

						local var_25_4 = self.storyNodeStatus[var_24_1].status

						eachChild(tf(var_25_0):Find("mask/Lines"), function(arg_26_0)
							setImageColor(arg_26_0, Color.NewHex(var_16_0[var_25_4]))
						end)
					end)()

					var_24_2 = var_24_2 + Vector2.New(var_16_9, 0)

					if not self:checkRequireBlock(arg_24_1) then
						var_16_12 = var_24_2.x
						var_17_11 = true

						return
					end

					local var_24_3 = self:DequeItem(self.storyNodeTpl, arg_16_1)

					var_24_3.name = var_24_1

					setAnchoredPosition(var_24_3, var_24_2)

					self.storyNodeTFsById[var_24_1] = {
						nodeTF = tf(var_24_3)
					}
					var_24_2 = var_24_2 + Vector2.New(var_16_3 + var_16_11, 0)

					local var_24_4 = self.nodeChildDict[var_24_1][1]
					local var_24_5 = arg_24_1

					while (function()
						if not var_24_4 or var_24_4 == var_17_7 then
							return
						end

						local var_27_0 = self:DequeItem(self.oneLineTpl, arg_16_1)

						var_27_0.name = string.format("Line%s_%s", var_24_5:GetConfigID(), var_24_4:GetConfigID())

						setAnchoredPosition(var_27_0, var_24_2)

						var_24_2 = var_24_2 + Vector2.New(var_24_0 + var_16_9, 0)

						setSizeDelta(var_27_0, {
							x = var_24_0,
							y = self.oneLineHeight
						})

						local var_27_1 = self.storyNodeStatus[var_24_4:GetConfigID()].status

						eachChild(tf(var_27_0):Find("mask/Lines"), function(arg_28_0)
							setImageColor(arg_28_0, Color.NewHex(var_16_0[var_27_1]))
						end)

						if not self:checkRequireBlock(var_24_4) then
							var_16_12 = var_24_2.x
							var_17_11 = true

							return
						end

						local var_27_2 = self:DequeItem(self.storyNodeTpl, arg_16_1)

						var_27_2.name = var_24_4:GetConfigID()

						setAnchoredPosition(var_27_2, var_24_2)

						self.storyNodeTFsById[var_24_4:GetConfigID()] = {
							nodeTF = tf(var_27_2)
						}
						var_24_2 = var_24_2 + Vector2.New(var_16_3 + var_16_11, 0)
						var_24_4, var_24_5 = self.nodeChildDict[var_24_4:GetConfigID()][1], var_24_4

						return true
					end)() do
						-- block empty
					end

					if var_17_7 then
						local var_24_6

						if arg_24_0 == 1 then
							var_24_6 = self:DequeItem(self.unionUpTpl, arg_16_1)

							setAnchoredPosition(var_24_6, var_24_2)

							if var_17_6[arg_24_0] < var_17_8 then
								setSizeDelta(var_24_6, {
									x = var_16_6 + var_24_0,
									y = var_16_7
								})

								local var_24_7 = tf(var_24_6):Find("Line_1").sizeDelta

								var_24_7.x = var_24_7.x + var_24_0

								setSizeDelta(tf(var_24_6):Find("Line_1"), var_24_7)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						elseif arg_24_0 == 3 or arg_24_0 == 2 and #var_17_2 == 2 then
							var_24_6 = self:DequeItem(self.unionDownTpl, arg_16_1)

							setAnchoredPosition(var_24_6, var_24_2)

							if var_17_6[arg_24_0] < var_17_8 then
								setSizeDelta(var_24_6, {
									x = var_16_6 + var_24_0,
									y = var_16_7
								})

								local var_24_8 = tf(var_24_6):Find("Line_1").sizeDelta

								var_24_8.x = var_24_8.x + var_24_0

								setSizeDelta(tf(var_24_6):Find("Line_1"), var_24_8)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						else
							var_24_6 = self:DequeItem(self.unionCenterTpl, arg_16_1)

							setAnchoredPosition(var_24_6, var_24_2)

							if var_17_6[arg_24_0] < var_17_8 then
								local var_24_9 = tf(var_24_6).sizeDelta

								var_24_9.x = var_24_9.x + var_24_0

								setSizeDelta(var_24_6, var_24_9)

								var_24_2 = var_24_2 + Vector2.New(var_24_0, 0)
							end
						end

						var_24_6.name = string.format("Union%s_%s", var_24_5:GetConfigID(), var_17_7:GetConfigID())

						local var_24_10 = self.storyNodeStatus[var_17_7:GetConfigID()].status

						eachChild(tf(var_24_6):Find("mask/Lines"), function(arg_29_0)
							setImageColor(arg_29_0, Color.NewHex(var_16_0[var_24_10]))
						end)
					end
				end)

				if nil then
					return false
				end

				var_17_10 = var_17_10 + Vector2.New(var_17_8 * (var_16_3 + var_16_9 + var_16_11) + (var_17_8 - 1) * var_16_4 + var_16_6, 0)

				if nil then
					(function()
						var_17_10 = var_17_10 + Vector2.New(var_16_6, 0)

						local var_30_0 = self:DequeItem(self.unionTailTpl, arg_16_1)

						setAnchoredPosition(var_30_0, var_17_10)

						var_17_10 = var_17_10 + Vector2.New(var_16_8 + var_16_10, 0)

						local var_30_1 = self.storyNodeStatus[var_17_7:GetConfigID()].status

						eachChild(tf(var_30_0):Find("mask/Lines"), function(arg_31_0)
							setImageColor(arg_31_0, Color.NewHex(var_16_0[var_30_1]))
						end)
					end)()
					table.insert(var_16_14, {
						node = nil,
						nodePos = var_17_10
					})
				else
					var_16_12 = var_17_10 + var_16_2
				end
			end

			return next(var_16_14)
		end)() do
			-- block empty
		end

		var_16_1 = math.max(var_16_1, 0)
	end

	setSizeDelta(self.storyContainer, {
		x = var_16_1
	})

	if self.spStoryUnreleasedNode or self.spStoryUnlockNode then
		local var_16_15 = tf(self:DequeItem(self.unreleasedNodeTpl), arg_16_1)

		setAnchoredPosition(var_16_15, {
			y = 0,
			x = 0
		})

		local var_16_16

		if self.spStoryUnreleasedNode then
			setText(var_16_15:Find("text"), i18n("scenario_unlock_pt_require", self.storyNodeStatus[self.spStoryUnreleasedNode:GetConfigID()].reuqire))

			var_16_16 = self.spStoryUnreleasedNode:GetCleanAnimator()
		elseif self.spStoryUnlockNode then
			setText(var_16_15:Find("text"), i18n("scenario_unlock"))

			local var_16_17 = self.spStoryUnlockNode:GetConfigID()

			onButton(self, var_16_15:Find("btn_unlock"), function()
				PlayerPrefs.SetInt("player_" .. getProxy(PlayerProxy):getRawData().id .. "_activity_spStoryNodeID_" .. var_16_17 .. "_unlock", 1)
				self:UpdateView(true)
				self:Move2UnlockStory()
			end)

			var_16_16 = self.spStoryUnlockNode:GetCleanAnimator()
		end

		LoadAnyAsync("ui/" .. var_16_16, "", nil, function(arg_33_0)
			tf(arg_33_0).localPosition = Vector3.New(-525, 0, 0)

			setParent(arg_33_0, var_16_15)
			WorldConst.ArrayEffectOrder(var_16_15, 200)
		end)
	end

	self.spStoryUnreleasedNode = nil
	self.spStoryUnlockNode = nil

	for iter_16_2 = 1, #self.spStoryNodes do
		local var_16_18 = self.spStoryNodes[iter_16_2]
		local var_16_19 = self.spStoryNodes[iter_16_2]:GetConfigID()

		if self.storyNodeTFsById[var_16_19] then
			local var_16_20 = self.storyNodeStatus[var_16_19].status
			local var_16_21 = self.storyNodeTFsById[var_16_19].nodeTF
			local var_16_22 = self.storyNodeTFsById[var_16_19].nodeTF:Find("info/bk/title_form/title")
			local var_16_23 = self.TITLE_ALPHA or {
				0.5,
				1,
				1
			}

			if self.TITLE_COLOR and self.TITLE_COLOR[var_16_20] then
				setTextColor(var_16_22, Color.NewHex(self.TITLE_COLOR[var_16_20]))
			end

			if var_16_20 == var_0_1 then
				local var_16_24 = var_16_18:GetUnlockDesc()
				local var_16_25 = ""

				if type(var_16_24) == "table" then
					local var_16_26 = self.storyNodeStatus[var_16_19].conditionFinishedList or {}

					var_16_25 = var_16_24[1] or ""

					for iter_16_3, iter_16_4 in ipairs(var_16_24) do
						if not var_16_26[iter_16_3] then
							var_16_25 = iter_16_4 or ""

							break
						end
					end
				else
					var_16_25 = var_16_24 or ""
				end

				self:RefreshUnlockDesc(var_16_21, HXSet.hxLan(var_16_18:GetDisplayName()), HXSet.hxLan(var_16_25))
				setTextAlpha(var_16_22, var_16_23[var_16_20] or 0.5)
			else
				self:RefreshNodeTitle(var_16_21, HXSet.hxLan(var_16_18:GetDisplayName()))
				setTextAlpha(var_16_22, var_16_23[var_16_20] or 1)
			end

			local var_16_29 = var_16_18:GetType()

			setActive(var_16_21:Find("circle/lock"), var_16_20 == var_0_1)

			if var_16_20 == var_0_1 then
				setActive(var_16_21:Find("circle/Story"), false)
				setActive(var_16_21:Find("circle/Battle"), false)
				setText(var_16_21:Find(""))
			elseif var_16_29 == ActivitySpStoryNode.NODE_TYPE.STORY then
				setActive(var_16_21:Find("circle/Story"), var_16_29 == ActivitySpStoryNode.NODE_TYPE.STORY)
				setActive(var_16_21:Find("circle/Battle"), var_16_29 == ActivitySpStoryNode.NODE_TYPE.BATTLE)
				setActive(var_16_21:Find("circle/Story/Done"), var_16_20 == var_0_3)
			elseif var_16_29 == ActivitySpStoryNode.NODE_TYPE.BATTLE then
				setActive(var_16_21:Find("circle/Story"), var_16_29 == ActivitySpStoryNode.NODE_TYPE.STORY)
				setActive(var_16_21:Find("circle/Battle"), var_16_29 == ActivitySpStoryNode.NODE_TYPE.BATTLE)
				setActive(var_16_21:Find("circle/Battle/Done"), var_16_20 == var_0_3)
			end

			setActive(var_16_21:Find("circle/bk/Inactive"), var_16_20 == var_0_1)
			setActive(var_16_21:Find("circle/bk/Active"), var_16_20 == var_0_2)
			setActive(var_16_21:Find("circle/bk/Readed"), var_16_20 == var_0_3)
			setActive(var_16_21:Find("info/bk/BG/Inactive"), var_16_20 == var_0_1)
			setActive(var_16_21:Find("info/bk/BG/Active"), var_16_20 ~= var_0_1)

			local var_16_30 = var_16_21:Find("condition")

			if var_16_30 then
				local var_16_31 = self.storyNodeStatus[var_16_19].hasTaskCondition and not self.storyNodeStatus[var_16_19].taskConditionFinished

				setActive(var_16_30, var_16_31)

				if var_16_31 then
					local var_16_32 = self.storyNodeStatus[var_16_19].taskConditionTextKey and i18n(self.storyNodeStatus[var_16_19].taskConditionTextKey) or ""
					local var_16_33 = var_16_30:Find("Text") or var_16_30:Find("text")

					if var_16_33 then
						setText(var_16_33, var_16_32)
					else
						setText(var_16_30, var_16_32)
					end
				end
			end

			onButton(self, var_16_21, function()
				if var_16_20 == var_0_1 then
					return
				end

				self:PlayStory(var_16_18:GetStoryName(), function()
					self:UpdateView(true)
					self:Move2UnlockStory()
				end, true)
			end)
		end
	end

	setText(self.progressText, self.storyReadCount .. "/" .. self.storyReadMax)
	setActive(self.storyAward, tobool(self.storyTask))

	if self.storyTask then
		local var_16_34 = self.storyTask:getConfig("award_display")
		local var_16_35 = Drop.New({
			type = var_16_34[1][1],
			id = var_16_34[1][2],
			count = var_16_34[1][3]
		})

		updateDrop(self.storyAward:Find("IconTpl"), var_16_35)

		local var_16_36 = self.storyTask:getTaskStatus()

		setActive(self.storyAward:Find("get"), var_16_36 == 1)
		setActive(self.storyAward:Find("got"), var_16_36 == 2)
		onButton(self, self.storyAward, function()
			self.coreStoryPage:emit(BaseUI.ON_DROP, var_16_35)
		end)
	end
end

function CoreScenarioTemplatePage:DequeItem(arg_37_1, arg_37_2)
	local var_37_0 = self.pools[arg_37_1]:Dequeue()

	table.insert(self.activeItems, {
		template = arg_37_1,
		active = var_37_0
	})
	setActive(var_37_0, true)
	setParent(var_37_0, self.storyContainer)

	local var_37_1 = var_37_0:GetComponent(typeof(Animation))

	if var_37_1 then
		var_37_1.enabled = not arg_37_2
	end

	return var_37_0
end

function CoreScenarioTemplatePage:Move2UnlockStory()
	local var_38_0

	for iter_38_0 = #self.spStoryNodes, 1, -1 do
		local var_38_1 = self.spStoryNodes[iter_38_0]:GetConfigID()

		if self.storyNodeStatus[var_38_1].status > var_0_1 and (not self.storyNodeStatus[var_38_1].reuqire or not self.spStoryNodes[iter_38_0]:GetCleanAnimator()) then
			var_38_0 = var_38_1

			break
		end
	end

	if not var_38_0 then
		for iter_38_1 = 1, #self.spStoryNodes do
			local var_38_2 = self.spStoryNodes[iter_38_1]:GetConfigID()

			if self.storyNodeTFsById[var_38_2] then
				var_38_0 = var_38_2

				break
			end
		end
	end

	local var_38_3

	if not var_38_0 then
		setAnchoredPosition(self.storyContainer, {
			x = 0
		})

		do return end

		var_38_3 = {}
	end

	var_38_3.x = -math.clamp(self.storyNodeTFsById[var_38_0].nodeTF.anchoredPosition.x + self.storyNodeTpl.rect.width * 0.5 - self.storyContainer.parent.rect.width * 0.5, 0, math.max(0, self.storyContainer.rect.width - self.storyContainer.parent.rect.width))

	setAnchoredPosition(self.storyContainer, var_38_3)
end

function CoreScenarioTemplatePage:SwitchStoryMapAndBGM()
	local var_39_0 = self.activity:getConfig("config_client").default_background
	local var_39_1 = self.activity:getConfig("config_client").default_bgm

	for iter_39_0 = 1, #self.spStoryNodes do
		if self.storyNodeStatus[self.spStoryNodes[iter_39_0]:GetConfigID()].status == var_0_3 then
			local var_39_3 = self.spStoryNodes[iter_39_0]:GetCleanAnimator()

			var_39_0 = self.spStoryNodes[iter_39_0]:GetCleanBG() ~= "" and self.spStoryNodes[iter_39_0]:GetCleanBG() or var_39_0

			if self.spStoryNodes[iter_39_0]:GetCleanBGM() ~= "" then
				var_39_1 = self.spStoryNodes[iter_39_0]:GetCleanBGM() or var_39_1
			end
		else
			break
		end
	end

	if var_39_0 ~= nil and var_39_0 ~= "" then
		self:SwitchBG({
			{
				BG = var_39_0
			}
		})
	end

	if var_39_1 ~= nil and var_39_1 ~= "" then
		pg.BgmMgr.GetInstance():Push(self.__cname, var_39_1)
	end
end

function CoreScenarioTemplatePage:SwitchBG(arg_40_1, arg_40_2, arg_40_3)
	if not arg_40_1 or #arg_40_1 <= 0 then
		existCall(arg_40_2)

		return
	elseif arg_40_3 then
		-- block empty
	elseif table.equal(self.currentBG, arg_40_1) then
		return
	end

	self.currentBG = arg_40_1

	SetActive(self.bg, true)
	self._loader:GetImageSprite("bg/" .. arg_40_1[1].BG, "", self.bg, false)
end

function CoreScenarioTemplatePage:TrySubmitTask()
	local var_41_0 = true

	for iter_41_0, iter_41_1 in ipairs(self.spStoryNodes) do
		local var_41_1 = iter_41_1:GetStoryName()

		if var_41_1 and var_41_1 ~= "" then
			var_41_0 = var_41_0 and pg.NewStoryMgr.GetInstance():IsPlayed(var_41_1)
		end

		if not var_41_0 then
			break
		end
	end

	self:UpdateStoryTask()

	if var_41_0 and self.storyTask and self.storyTask:getTaskStatus() == 1 then
		self.coreStoryPage:emit(ActivityMediator.ON_TASK_SUBMIT, self.storyTask)

		return
	end
end

function CoreScenarioTemplatePage:PlayStory(arg_42_1, arg_42_2, arg_42_3)
	if not arg_42_1 then
		return existCall(arg_42_2)
	end

	local var_42_0 = pg.NewStoryMgr.GetInstance()
	local var_42_1 = var_42_0:IsPlayed(arg_42_1)

	seriesAsync({
		function(arg_43_0)
			if var_42_1 and not arg_42_3 then
				return arg_43_0()
			end

			local var_43_0 = tonumber(arg_42_1)

			if var_43_0 and var_43_0 > 0 then
				self.coreStoryPage:emit(ActivityMediator.GO_PERFORM_COMBAT, {
					stageId = var_43_0,
					exitCallback = arg_42_2
				})
			else
				var_42_0:Play(arg_42_1, arg_43_0, arg_42_3)
			end
		end,
		function(arg_44_0, ...)
			existCall(arg_42_2, ...)
		end
	})
end

function CoreScenarioTemplatePage:UpdateStoryTask()
	local var_45_0 = self.activity:getConfig("config_client").task_id
	local var_45_1 = getProxy(TaskProxy):getTaskVO(var_45_0)

	if not var_45_1 then
		errorMsg("Missing Activity Task ID : " .. var_45_0)
	end

	self.storyTask = var_45_1 or Task.New({
		id = var_45_0
	})
end

function CoreScenarioTemplatePage:OnSubmitTaskDone()
	self:UpdateView()
end

function CoreScenarioTemplatePage:RefreshNodeTitle(arg_47_1, arg_47_2)
	setScrollText(arg_47_1:Find("info/bk/title_form/title"), arg_47_2)
end

function CoreScenarioTemplatePage:RefreshUnlockDesc(arg_48_1, arg_48_2, arg_48_3)
	setScrollText(arg_48_1:Find("info/bk/title_form/title"), arg_48_3)
end

function CoreScenarioTemplatePage:Show()
	CoreScenarioTemplatePage.super.Show(self)
	self:OverlayPanel(self._tf)
	self:OverlayPanel(self.topPage, {
		stopTop = true
	})
end

function CoreScenarioTemplatePage:Hide()
	self:UnOverlayPanel(self.topPage, self._tf)
	self:UnOverlayPanel(self._tf, self._parentTf)
	CoreScenarioTemplatePage.super.Hide(self)

	if self.viewComponent and not self.viewComponent.exited and self.coreStoryPage then
		self.coreStoryPage:emit(ActivityMainScene.FLUSH_TABS)

		if self.coreStoryPage.refreshStoryPoint then
			self.coreStoryPage:refreshStoryPoint()
		end
	end
end

function CoreScenarioTemplatePage:OnDestroy()
	self:RecyclePools()

	for iter_51_0, iter_51_1 in pairs(self.pools) do
		iter_51_1:Clear()
	end
end

return CoreScenarioTemplatePage
