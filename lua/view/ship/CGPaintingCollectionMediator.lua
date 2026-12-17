local CGPaintingCollectionMediator = class("CGPaintingCollectionMediator", import("..base.ContextMediator"))

function CGPaintingCollectionMediator:register()
	return
end

function CGPaintingCollectionMediator:initNotificationHandleDic()
	self.handleDic = {}
end

return CGPaintingCollectionMediator
