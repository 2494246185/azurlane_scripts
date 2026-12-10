local ShopMeshPainting = class("ShopMeshPainting")

function ShopMeshPainting:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function ShopMeshPainting:Ctor(arg_2_1)
	self._painting = arg_2_1
end

function ShopMeshPainting:Load(arg_3_1, arg_3_2, arg_3_3)
	self:GetLoader():GetPaintingPrefab({
		self._painting,
		arg_3_1,
		arg_3_2 or "chuanwu",
		nil,
		"shoppainting/"
	}, false, arg_3_3)
end

function ShopMeshPainting:Action(arg_4_1)
	return
end

function ShopMeshPainting:UnLoad(arg_5_1)
	self:GetLoader():RemoveInst(self._painting)
end

return ShopMeshPainting
