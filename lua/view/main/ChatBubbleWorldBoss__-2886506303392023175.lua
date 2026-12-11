local ChatBubbleWorldBoss = class("ChatBubbleWorldBoss")

function ChatBubbleWorldBoss:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function ChatBubbleWorldBoss:Ctor(arg_2_1, arg_2_2)
	self.tf = tf(arg_2_1)
	self.interactable = defaultValue(arg_2_2, true)
	self.nameTF = findTF(self.tf, "desc/name"):GetComponent("Text")
	self.face = findTF(self.tf, "face/content")
	self.circle = findTF(self.tf, "shipicon/frame")
	self.timeTF = findTF(self.tf, "time"):GetComponent("Text")
	self.headTF = findTF(self.tf, "shipicon/icon"):GetComponent("Image")
	self.stars = findTF(self.tf, "shipicon/stars")
	self.star = findTF(self.stars, "star")
	self.dutyTF = findTF(self.tf, "desc/duty")
	self.channel = findTF(self.tf, "desc/channel")
	self.chatframe = findTF(self.tf, "chat_fram")
	self.chatContent = findTF(self.tf, "chat_fram/Text"):GetComponent("Text")
	self.chatframeSel = findTF(self.tf, "chat_fram/sel")
	self.chatframeUnsel = findTF(self.tf, "chat_fram/unsel")

	setActive(self.chatframeSel, true)
	setActive(self.chatframeUnsel, false)
end

function ChatBubbleWorldBoss:update(arg_3_1)
	if self.data == arg_3_1 then
		return
	end

	self.data = arg_3_1

	if arg_3_1.player.icon == 0 then
		arg_3_1.player.icon = 101171
	end

	local var_3_0 = arg_3_1.player.propose

	self.nameTF.text = arg_3_1.player.name
	self.timeTF.text = getOfflineTimeStamp(arg_3_1.timestamp)

	local var_3_1 = pg.ship_data_statistics[arg_3_1.player.icon]

	for iter_3_0 = self.stars.childCount, Ship.New({
		configId = pg.ship_data_statistics[arg_3_1.player.icon].id
	}):getStar() - 1 do
		cloneTplTo(self.star, self.stars)
	end

	for iter_3_1 = 0, self.stars.childCount - 1 do
		self.stars:GetChild(iter_3_1).gameObject:SetActive(iter_3_1 < var_3_1.star)
	end

	if self.channel then
		setImageSprite(self.channel, LoadSprite("channel", ChatConst.GetChannelSprite(arg_3_1.type) .. "_1920"), true)
	end

	self.headTF.color = Color.New(1, 1, 1, 0)

	LoadSpriteAsync("qicon/" .. arg_3_1.player:getPainting(), "", function(arg_4_0)
		if not IsNil(self.headTF) then
			self.headTF.color = Color.white
			self.headTF.sprite = arg_4_0 or LoadSprite("heroicon/unknown")
		end
	end)

	if self.dutyTF then
		setActive(self.dutyTF, arg_3_1.player.duty)

		if arg_3_1.player.duty then
			setImageSprite(self.dutyTF, LoadSprite("dutyicon", arg_3_1.player.duty), true)
		end
	end

	local var_3_2 = AttireFrame.attireFrameRes(arg_3_1.player, false, AttireConst.TYPE_ICON_FRAME, var_3_0)

	self:GetLoader():RegisterInst(self.circle, self:GetLoader():GetPrefab("IconFrame/" .. var_3_2, "", true, function(arg_5_0)
		arg_5_0.name = var_3_2
		findTF(arg_5_0.transform, "icon"):GetComponent(typeof(Image)).raycastTarget = false

		setParent(arg_5_0, self.circle, false)
	end))

	local var_3_3 = arg_3_1.args.wordBossId

	onButton(nil, self.chatframe, function()
		if not self.interactable then
			pg.TipsMgr.GetInstance():ShowTips(i18n("world_boss_inbattle"))

			return
		end

		if arg_3_1.args.isDeath then
			self:SetGray()
			pg.TipsMgr.GetInstance():ShowTips(i18n("world_boss_none"))

			return
		end

		pg.WorldBossTipMgr.GetInstance():OnClick("", var_3_3, arg_3_1.args.lastTime, function()
			self:SetGray()
		end)
	end, SFX_PANEL)

	if arg_3_1.args.isDeath then
		self:SetGray()
	end

	self.chatContent.text = i18n("world_boss_ad", arg_3_1.args.bossName, arg_3_1.args.level)
end

function ChatBubbleWorldBoss:SetGray()
	setActive(self.chatframeSel, false)
	setActive(self.chatframeUnsel, true)
end

function ChatBubbleWorldBoss:dispose()
	removeOnButton(self.chatframe)
	self:GetLoader():RemoveInst(self.circle)
end

return ChatBubbleWorldBoss
