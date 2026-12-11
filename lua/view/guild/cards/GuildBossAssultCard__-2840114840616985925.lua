local GuildBossAssultCard = class("GuildBossAssultCard")

function GuildBossAssultCard:Ctor(arg_1_1)
	self._tr = tf(arg_1_1)
	self._go = arg_1_1
	self.mask = findTF(self._tr, "mask"):GetComponent(typeof(Image))
	self.icon = findTF(self._tr, "icon/icon"):GetComponent(typeof(Image))
	self.shipNameTxt = findTF(self._tr, "info/shipname"):GetComponent(typeof(Text))
	self.userNameTxt = findTF(self._tr, "info/username"):GetComponent(typeof(Text))
	self.levelTxt = findTF(self._tr, "info/lv/Text"):GetComponent(typeof(Text))
	self.startList = UIItemList.New(findTF(self._tr, "info/stars"), findTF(self._tr, "info/stars/star_tpl"))
	self.recommendBtn = findTF(self._tr, "info/recom_btn")
	self.recommendBtnMark = self.recommendBtn:Find("mark")
	self.viewEquipmentBtn = findTF(self._tr, "info/view_equipment")
	self.tag = findTF(self._tr, "tag")
end

function GuildBossAssultCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function GuildBossAssultCard:Flush(arg_3_1, arg_3_2)
	self.shipNameTxt.text = arg_3_2:getName()
	self.ship = arg_3_2
	self.member = arg_3_1
	self.levelTxt.text = arg_3_2.level

	local var_3_0 = arg_3_2:getStar()

	self.startList:make(function(arg_4_0, arg_4_1, arg_4_2)
		if arg_4_0 == UIItemList.EventUpdate then
			setActive(arg_4_2:Find("star_tpl"), arg_4_1 <= var_3_0)
		end
	end)
	self.startList:align((arg_3_2:getMaxStar()))

	self.userNameTxt.text = i18n("guild_ship_from") .. arg_3_1.name

	LoadSpriteAsync("shipYardIcon/" .. arg_3_2:getPainting(), "", function(arg_5_0)
		if self._tr then
			self.icon.sprite = arg_5_0
		end
	end)

	local var_3_1 = arg_3_2:rarity2bgPrint()
	local var_3_2 = false

	if #var_3_1 > 1 then
		if string.sub(var_3_1, 1, 1) == "1" then
			var_3_2 = true
		else
			var_3_1 = string.sub(var_3_1, 2, 1)
		end
	end

	self:LoadMetaEffect(var_3_2)

	self.mask.sprite = LoadSprite("ui/GuildBossAssultUI_atlas", var_3_1)

	setActive(self.recommendBtnMark, arg_3_2.guildRecommand)
	setActive(self.tag, arg_3_2.guildRecommand)
	setActive(self.recommendBtn, GuildMember.IsAdministrator((getProxy(GuildProxy):getRawData():getSelfDuty())))
end

local var_0_1 = "meta_huoxing"

function GuildBossAssultCard:LoadMetaEffect(arg_6_1)
	if self.loading then
		self.destoryMetaEffect = not arg_6_1

		return
	end

	if arg_6_1 and not self.metaEffect then
		self.loading = true
		self.requestEffect = self:GetLoader():GetPrefab("ui/" .. var_0_1, "", true, function(arg_7_0)
			self.loading = nil

			if self.destoryMetaEffect then
				self:RemoveMetaEffect()

				self.destoryMetaEffect = nil
			else
				self.metaEffect = arg_7_0

				SetParent(self.metaEffect, self._tr)
				setActive(arg_7_0, true)
			end
		end)
	elseif not arg_6_1 and self.metaEffect then
		self:RemoveMetaEffect()
	elseif self.metaEffect then
		setActive(self.metaEffect, true)
	end
end

function GuildBossAssultCard:RemoveMetaEffect()
	if self.metaEffect then
		self.metaEffect = nil
	end

	if self.requestEffect then
		self:GetLoader():CancelRequest(self.requestEffect)

		self.requestEffect = nil
	end
end

function GuildBossAssultCard:Dispose()
	self:RemoveMetaEffect()

	self.destoryMetaEffect = true
end

return GuildBossAssultCard
