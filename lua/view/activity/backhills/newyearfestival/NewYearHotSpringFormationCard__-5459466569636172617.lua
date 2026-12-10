local FormationCard = class("FormationCard")

function FormationCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function FormationCard:Ctor(arg_2_1)
	self.go = arg_2_1
	self.tr = arg_2_1.transform
	self.content = self.tr:Find("content")
	self.bgImage = self.content:Find("bg"):GetComponent(typeof(Image))
	self.paintingTr = self.content:Find("ship_icon/painting")
	self.paintingDefaultAngle = self.paintingTr.localEulerAngles
	self.detailTF = self.content:Find("detail")
	self.lvTxt = self.detailTF:Find("top/level"):GetComponent(typeof(Text))
	self.shipType = self.detailTF:Find("top/type")
	self.propsTr = self.detailTF:Find("info")
	self.propsTr1 = self.detailTF:Find("info1")
	self.nameTxt = self.detailTF:Find("name_mask/name")
	self.frame = self.content:Find("front/frame")
	self.UIlist = UIItemList.New(self.content:Find("front/stars"), self.content:Find("front/stars/star_tpl"))
	self.shipState = self.content:Find("front/flag")
	self.otherBg = self.content:Find("front/bg_other")

	setActive(self.propsTr1, false)
	setActive(self.shipState, false)
end

function FormationCard:update(arg_3_1)
	if arg_3_1 then
		setActive(self.content, true)

		self.shipVO = arg_3_1

		self:flush()
	else
		setActive(self.content, false)
	end
end

function FormationCard:flush()
	self.lvTxt.text = "Lv." .. self.shipVO.level

	local var_4_0 = self.shipVO:getStar()

	self.UIlist:make(function(arg_5_0, arg_5_1, arg_5_2)
		if arg_5_0 == UIItemList.EventUpdate then
			setActive(arg_5_2:Find("star"), arg_5_1 < var_4_0)
		end
	end)
	self.UIlist:align((self.shipVO:getMaxStar()))
	setScrollText(self.nameTxt, self.shipVO:getName())
	self:updateProps({})
	self:GetLoader():GetPaintingPrefab({
		self.paintingTr,
		self.shipVO:getPainting(),
		"biandui",
		[6] = {
			skinID = self.shipVO:getSkinId(),
			rotateZ = self.paintingDefaultAngle.z
		}
	}, true, nil)

	local var_4_1 = self.shipVO:rarity2bgPrint()

	GetImageSpriteFromAtlasAsync("bg/star_level_card_" .. var_4_1, "", self.bgImage)

	local var_4_2, var_4_3 = self.shipVO:GetFrameAndEffect(true)

	setRectShipCardFrame(self.frame, var_4_1, var_4_2)
	setFrameEffect(self.otherBg, var_4_3)
	setImageSprite(self.shipType, LoadSprite("shiptype", shipType2print((self.shipVO:getShipType()))))
end

function FormationCard:updateProps(arg_6_1)
	for iter_6_0 = 0, 2 do
		local var_6_0 = self.propsTr:GetChild(iter_6_0)

		if iter_6_0 < #arg_6_1 then
			var_6_0.gameObject:SetActive(true)

			var_6_0:GetChild(0):GetComponent("Text").text = arg_6_1[iter_6_0 + 1][1]
			var_6_0:GetChild(1):GetComponent("Text").text = arg_6_1[iter_6_0 + 1][2]
		else
			var_6_0.gameObject:SetActive(false)
		end
	end
end

function FormationCard:updateProps1(arg_7_1)
	for iter_7_0 = 0, 2 do
		local var_7_0 = self.propsTr1:GetChild(iter_7_0)

		if iter_7_0 < #arg_7_1 then
			var_7_0.gameObject:SetActive(true)

			var_7_0:GetChild(0):GetComponent("Text").text = arg_7_1[iter_7_0 + 1][1]
			var_7_0:GetChild(1):GetComponent("Text").text = arg_7_1[iter_7_0 + 1][2]
		else
			var_7_0.gameObject:SetActive(false)
		end
	end
end

function FormationCard:clear()
	self:GetLoader():RemoveInst(self.paintingTr)
end

return FormationCard
