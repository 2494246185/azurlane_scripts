local NewCgSkinMediator = class("NewCgSkinMediator", import("..base.ContextMediator"))

function NewCgSkinMediator:register()
	return
end

function NewCgSkinMediator:listNotificationInterests()
	return {}
end

function NewCgSkinMediator:handleNotification(arg_3_1)
	local var_3_0 = arg_3_1:getName()
	local var_3_1 = arg_3_1:getBody()
end

return NewCgSkinMediator
