local NewShopCgCard = class("NewShopCgCard")

function NewShopCgCard:Ctor(arg_1_1)
	self._go = arg_1_1
	self._tf = tf(arg_1_1)
	self._tf.anchoredPosition = Vector2(0, 0)
	self._content = self._tf:Find("frame/content")
	self._icon = self._tf:Find("frame/content/main/bg/mask/icon"):GetComponent(typeof(Image))
	self.tagImg = self._tf:Find("frame/content/top/tag_activity"):GetComponent(typeof(Image))
	self.isSelected = false
end

function NewShopCgCard:Update(arg_2_1, arg_2_2)
	self.commodity = arg_2_1

	LoadSpriteAsync("cgpaintingshopicon/" .. self.commodity:getCgConfig("prefab"), "", function(arg_3_0)
		self._icon.sprite = arg_3_0
	end)
	self:UpdateSelected(arg_2_2)

	local var_2_0

	if arg_2_1:getBuyCount() > 0 then
		var_2_0 = "yigoumai"
	elseif arg_2_1:isOwn() then
		var_2_0 = "yigoumai"
	end

	self.tagImg.enabled = var_2_0 and var_2_0 ~= "" or false

	if self.tagImg.enabled then
		self.tagImg.sprite = LoadSprite("ui/SkinShopUI_atlas", "tag_" .. var_2_0)

		self.tagImg:SetNativeSize()
	end

	setActive(self.tagImg.gameObject, self.tagImg.enabled)
end

function NewShopCgCard:UpdateSelected(arg_4_1)
	if self.isSelected ~= arg_4_1 then
		self.isSelected = arg_4_1
		self._content.localPosition = Vector3(0, arg_4_1 and -7.8 or -61, 0)
	end
end

function NewShopCgCard:Dispose()
	self:UpdateSelected(false)

	self._go = nil
	self._tf = nil
end

return NewShopCgCard
