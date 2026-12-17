local WorldPortMediator = class("WorldPortMediator", import("..base.ContextMediator"))

WorldPortMediator.OnOpenBay = "WorldPortMediator.OnOpenBay"
WorldPortMediator.OnTaskGoto = "WorldPortMediator.OnTaskGoto"
WorldPortMediator.OnAccepetTask = "WorldPortMediator.OnAccepetTask"
WorldPortMediator.OnSubmitTask = "WorldPortMediator.OnSubmitTask"
WorldPortMediator.OnReqPort = "WorldPortMediator.OnReqPort"
WorldPortMediator.OnBuyGoods = "WorldPortMediator.OnBuyGoods"
WorldPortMediator.OnBuyNShopGoods = "WorldPortMediator.OnBuyNShopGoods"
WorldPortMediator.RefreshItemList = "WorldPortMediator:RefreshItemList"
WorldPortMediator.OnBulkPurchaseGoods = "WorldPortMediator:OnBulkPurchaseGoods"

function WorldPortMediator:register()
	self:bind(WorldPortMediator.OnOpenBay, function()
		self:sendNotification(GAME.GO_SCENE, SCENE.DOCKYARD, {
			selectedMax = 1,
			selectedMin = 0,
			mode = DockyardScene.MODE_WORLD,
			hideTagFlags = ShipStatus.TAG_HIDE_WORLD
		})
	end)
	self:bind(WorldPortMediator.OnTaskGoto, function(arg_3_0, arg_3_1)
		self.viewComponent:closeView()
		self:sendNotification(WorldMediator.OnTriggerTaskGo, {
			taskId = arg_3_1
		})
	end)
	self:bind(WorldPortMediator.OnAccepetTask, function(arg_4_0, arg_4_1, arg_4_2)
		self:sendNotification(GAME.WORLD_TRIGGER_TASK, {
			taskId = arg_4_1.id,
			portId = arg_4_2
		})
	end)
	self:bind(WorldPortMediator.OnSubmitTask, function(arg_5_0, arg_5_1)
		self:sendNotification(GAME.WORLD_SUMBMIT_TASK, {
			taskId = arg_5_1.id
		})
	end)
	self:bind(WorldPortMediator.OnReqPort, function(arg_6_0, arg_6_1)
		self:sendNotification(GAME.WORLD_PORT_REQ, {
			mapId = arg_6_1
		})
	end)
	self:bind(WorldPortMediator.OnBuyGoods, function(arg_7_0, arg_7_1)
		self:sendNotification(GAME.WORLD_PORT_SHOPPING, {
			goodsList = {
				[arg_7_1.id] = {
					buyCount = 1,
					vo = arg_7_1
				}
			}
		})
	end)
	self:bind(WorldPortMediator.OnBuyNShopGoods, function(arg_8_0, arg_8_1)
		self:sendNotification(GAME.WORLD_PORT_NEW_SHOPPING, {
			goodsList = arg_8_1
		})
	end)
	self:bind(WorldPortMediator.RefreshItemList, function(arg_9_0)
		self.viewComponent:updateShopGoodList()
	end)
	self.viewComponent:SetPlayer(getProxy(PlayerProxy):getRawData())

	local var_1_0 = nowWorld()

	self.viewComponent:SetAtlas(var_1_0:GetAtlas())
	self.viewComponent:SetPort(var_1_0:GetActiveMap():GetPort())
	self:CheckTaskNotify(var_1_0:GetTaskProxy())
end

function WorldPortMediator:initNotificationHandleDic()
	self.handleDic = {
		[PlayerProxy.UPDATED] = function(arg_11_0, arg_11_1)
			arg_11_0.viewComponent:SetPlayer(getProxy(PlayerProxy):getRawData())
		end,
		[GAME.WORLD_PORT_SHOPPING_DONE] = function(arg_12_0, arg_12_1)
			arg_12_0.viewComponent:emit(BaseUI.ON_ACHIEVE, arg_12_1:getBody().drops)
			arg_12_0.viewComponent:UpdateCDTip()
		end,
		[GAME.WORLD_PORT_NEW_SHOPPING_DONE] = function(arg_13_0, arg_13_1)
			arg_13_0.viewComponent:emit(BaseUI.ON_ACHIEVE, arg_13_1:getBody().drops)
		end
	}
end

function WorldPortMediator:CheckTaskNotify(arg_14_1)
	for iter_14_0, iter_14_1 in pairs((arg_14_1:getTasks())) do
		if iter_14_1:getState() == WorldTask.STATE_ONGOING and iter_14_1.config.complete_condition == WorldConst.TaskTypeArrivePort then
			local var_14_0 = WBank:Fetch(WorldMapOp)

			var_14_0.op = WorldConst.OpReqTask

			self:sendNotification(GAME.WORLD_MAP_OP, var_14_0)
		end
	end
end

return WorldPortMediator
