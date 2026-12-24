local ManualsMediator = class("ManualsMediator", import("..base.ContextMediator"))

ManualsMediator.GO_SCENE = "ManualsMediator.GO_SCENE"
ManualsMediator.GO_SUBLAYER = "ManualsMediator.GO_SUBLAYER"

function ManualsMediator:register()
	self:bind(ManualsMediator.GO_SCENE, function(arg_2_0, arg_2_1, ...)
		self:sendNotification(GAME.GO_SCENE, arg_2_1, ...)
	end)
	self:bind(ManualsMediator.GO_SUBLAYER, function(arg_3_0, arg_3_1, arg_3_2)
		self:addSubLayers(arg_3_1, nil, arg_3_2)
	end)
end

function ManualsMediator:listNotificationInterests()
	return {}
end

function ManualsMediator:handleNotification(arg_5_1)
	local var_5_0 = arg_5_1:getName()
	local var_5_1 = arg_5_1:getBody()
end

return ManualsMediator
