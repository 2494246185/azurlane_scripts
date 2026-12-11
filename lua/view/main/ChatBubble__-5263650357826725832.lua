local ChatBubble = class("ChatBubble")

function ChatBubble:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function ChatBubble:Ctor(arg_2_1)
	self.tf = tf(arg_2_1)
	self.isLoadChatBg = false

	self:init()

	self.chatFrameTr = findTF(self.tf, "chat_fram")

	if IsNil(self.chatFrameTr) then
		self.chatFrameTr = self.tf
	end
end

function ChatBubble:init()
	self.nameTF = findTF(self.tf, "desc/name"):GetComponent("Text")
	self.face = findTF(self.tf, "face/content")
	self.circle = findTF(self.tf, "shipicon/frame")
	self.timeTF = findTF(self.tf, "time"):GetComponent("Text")
	self.headTF = findTF(self.tf, "shipicon/icon"):GetComponent("Image")
	self.stars = findTF(self.tf, "shipicon/stars")
	self.star = findTF(self.stars, "star")
	self.dutyTF = findTF(self.tf, "desc/duty")
	self.channel = findTF(self.tf, "desc/channel")
	self.chatBgWidth = 665
end

function ChatBubble:update(arg_4_1)
	if self.data == arg_4_1 then
		return
	end

	self.data = arg_4_1

	local var_4_0 = arg_4_1.isSelf
	local var_4_1 = arg_4_1.player

	if arg_4_1.player.icon == 0 then
		var_4_1.icon = 101171
	end

	local var_4_2 = pg.ship_data_statistics[var_4_1.icon]
	local var_4_3 = false

	if not var_4_0 then
		var_4_3 = var_4_1.propose
	elseif var_4_1.character then
		local var_4_4 = getProxy(BayProxy):getShipById(var_4_1.character)

		if var_4_4 then
			var_4_3 = var_4_4:ShowPropose()
		end
	end

	self.nameTF.text = var_4_1.name
	self.timeTF.text = getOfflineTimeStamp(arg_4_1.timestamp)

	if self.dutyTF then
		self:UpdateDuty(var_4_1)
	end

	for iter_4_0 = self.stars.childCount, Ship.New({
		configId = var_4_2.id
	}):getStar() - 1 do
		cloneTplTo(self.star, self.stars)
	end

	for iter_4_1 = 0, self.stars.childCount - 1 do
		self.stars:GetChild(iter_4_1).gameObject:SetActive(iter_4_1 < var_4_2.star)
	end

	if self.channel then
		self:UpdateChannel(arg_4_1)
	end

	self.headTF.color = Color.New(1, 1, 1, 0)

	LoadSpriteAsync("qicon/" .. var_4_1:getPainting(), "", function(arg_5_0)
		if not IsNil(self.headTF) then
			self.headTF.color = Color.white
			self.headTF.sprite = arg_5_0 or LoadSprite("heroicon/unknown")
		end
	end)

	local var_4_5 = AttireFrame.attireFrameRes(var_4_1, var_4_0, AttireConst.TYPE_ICON_FRAME, var_4_3)

	self:GetLoader():RegisterInst(self.circle, self:GetLoader():GetPrefab("IconFrame/" .. var_4_5, "", true, function(arg_6_0)
		arg_6_0.name = var_4_5
		findTF(arg_6_0.transform, "icon"):GetComponent(typeof(Image)).raycastTarget = false

		setParent(arg_6_0, self.circle, false)
	end))

	if arg_4_1.emojiId then
		local var_4_6 = pg.emoji_template[arg_4_1.emojiId]

		self:GetLoader():RegisterInst(self.face, self:GetLoader():GetPrefab("emoji/" .. pg.emoji_template[arg_4_1.emojiId].pic, "", true, function(arg_7_0)
			arg_7_0.name = var_4_6.pic

			local var_7_0 = arg_7_0:GetComponent("Animator")

			if var_7_0 then
				var_7_0.enabled = true
			end

			setParent(arg_7_0, self.face, false)

			rtf(arg_7_0).sizeDelta = Vector2.New(180, 180)
			rtf(arg_7_0).localPosition = var_4_0 and Vector3(-50, 0, 0) or Vector3(50, 0, 0)
		end))
	else
		local var_4_7 = self:GetAttireFrameRes(var_4_1, var_4_0, var_4_3)

		self:GetLoader():RegisterInst(self.chatFrameTr, self:GetLoader():GetPrefab("ChatFrame/" .. var_4_7, "", true, function(arg_8_0)
			local var_8_0 = tf(arg_8_0):Find("Text"):GetComponent("RichText")

			var_8_0.supportRichText = false

			eachChild(tf(arg_8_0):Find("Text"), function(arg_9_0)
				Destroy(arg_9_0)
			end)

			local var_8_1 = arg_4_1.content
			local var_8_2

			if not arg_4_1.content then
				var_8_1 = ""
				var_8_2 = false
			end

			for iter_8_0 in string.gmatch(var_8_1, ChatConst.EmojiIconCodeMatch) do
				if table.contains(pg.emoji_small_template.all, tonumber(iter_8_0)) then
					var_8_2 = true

					var_8_0:AddSprite(iter_8_0, (LoadSprite("emoji/" .. pg.emoji_small_template[tonumber(iter_8_0)].pic .. "_small", nil)))
				end
			end

			local var_8_3 = GetComponent(arg_8_0, "VerticalLayoutGroup")

			if var_8_2 then
				onNextTick(function()
					var_8_3.padding.bottom = 30

					Canvas.ForceUpdateCanvases()
				end)
			else
				var_8_3.padding.bottom = var_8_3.padding.top
			end

			local var_8_5 = string.gsub((arg_4_1.needBanRichText or nil) and SwitchSpecialChar(arg_4_1.content), ChatConst.EmojiIconCodeMatch, function(arg_11_0)
				if table.contains(pg.emoji_small_template.all, tonumber(arg_11_0)) then
					return string.format("<icon name=%s w=1 h=1/>", arg_11_0)
				end
			end)

			var_8_0.text = var_8_5

			self:UpdateContent(var_8_0, var_8_5)

			self.isLoadChatBg = true
			arg_8_0:GetComponent(typeof(LayoutElement)).preferredWidth = self.chatBgWidth
			arg_8_0.name = var_4_7

			setParent(arg_8_0, self.chatFrameTr, false)
			tf(arg_8_0):SetAsFirstSibling()
			Canvas.ForceUpdateCanvases()
			self:OnChatFrameLoaded(arg_8_0)
		end))
	end

	setActive(self.face.parent, arg_4_1.emojiId)
end

function ChatBubble:UpdateContent(arg_12_1, arg_12_2)
	arg_12_1.text = arg_12_2
end

function ChatBubble:GetAttireFrameRes(arg_13_1, arg_13_2, arg_13_3)
	return (AttireFrame.attireFrameRes(arg_13_1, arg_13_2, AttireConst.TYPE_CHAT_FRAME, arg_13_3))
end

function ChatBubble:UpdateDuty(arg_14_1)
	setActive(self.dutyTF, arg_14_1.duty)

	if arg_14_1.duty then
		setImageSprite(self.dutyTF, LoadSprite("dutyicon", arg_14_1.duty), true)
	end
end

function ChatBubble:UpdateChannel(arg_15_1)
	setImageSprite(self.channel, LoadSprite("channel", ChatConst.GetChannelSprite(arg_15_1.type) .. "_1920"), true)
end

function ChatBubble:dispose()
	self:GetLoader():RemoveInst(self.face)
	self:GetLoader():RemoveInst(self.circle)
	self:GetLoader():RemoveInst(self.chatFrameTr)

	if self.isLoadChatBg then
		self.isLoadChatBg = false
	end

	self.data = nil
end

function ChatBubble:OnChatFrameLoaded(arg_17_1)
	return
end

return ChatBubble
