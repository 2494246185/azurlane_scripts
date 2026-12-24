local Dorm3dChatLayer = class("Dorm3dChatLayer", import("view.base.BaseUI"))
local var_0_1 = pg.dorm3d_ins_ship_group_template
local var_0_2 = pg.dorm3d_ins_redpackage
local var_0_3 = pg.emoji_template

function Dorm3dChatLayer:getUIName()
	return "Dorm3dChatUI"
end

function Dorm3dChatLayer:init()
	self.rightPanel = self._tf:Find("main/rightPanel")
	self.characterName = self.rightPanel:Find("rightTop/name")
	self.careBtn = self.rightPanel:Find("rightTop/careBtn")
	self.topicBtn = self.rightPanel:Find("rightTop/topicBtn")
	self.backgroundBtn = self.rightPanel:Find("rightTop/backgroundBtn")
	self.messageList = UIItemList.New(self.rightPanel:Find("messageScroll/Viewport/Content"), self.rightPanel:Find("messageScroll/Viewport/Content/messageCard"))
	self.optionPanel = self.rightPanel:Find("optionPanel")
	self.optionList = UIItemList.New(self.optionPanel, self.optionPanel:Find("option"))
	self.topicUI = self._tf:Find("subPages/InstagramTopicUI")
	self.backgroundUI = self._tf:Find("subPages/InstagramBackgroundUI")
	self.redPacketUI = self._tf:Find("subPages/InstagramRedPacketUI")
	self.pictureUI = self._tf:Find("subPages/PictureUI")

	setText(self.topicUI:Find("panel/topicScroll/Viewport/Content/topic/waiting"), i18n("juuschat_chattip3"))
	setText(self.topicUI:Find("panel/topicScroll/Viewport/Content/topic/selected/Text"), i18n("juuschat_label2"))
	setText(self.backgroundUI:Find("panel/backgroundScroll/Viewport/Content/background/selected/Text"), i18n("juuschat_label1"))
	setText(self.backgroundUI:Find("panel/backgroundScroll/Viewport/Content/background/lockFrame/Text"), i18n("juuschat_background_tip1"))

	self.redPacketGot = self.redPacketUI:Find("panel/got")
	self.noMessage = self.rightPanel:Find("noMessage")

	setText(self.noMessage:Find("Text"), i18n("dorm3d_ins_no_topics"))
	SetActive(self.topicUI, false)
	SetActive(self.backgroundUI, false)
	SetActive(self.redPacketUI, false)
	SetActive(self.pictureUI, false)

	self.timerList = {}
	self.canFresh = false

	local var_2_0 = self.rightPanel:Find("messageScroll/Scrollbar Vertical"):GetComponent(typeof(RectTransform))

	self.messageScrollWidth = var_2_0.rect.width
	self.messageScrollHeight = var_2_0.rect.height

	self.topicUI:Find("panel/title"):GetComponent(typeof(Image)):SetNativeSize()
	self.backgroundUI:Find("panel/title"):GetComponent(typeof(Image)):SetNativeSize()
	onButton(self, self.rightPanel:Find("closeBtn"), function()
		self:closeView()
	end, SFX_PANEL)
	self:OverlayPanel(self._tf)
end

function Dorm3dChatLayer:didEnter()
	self:SetData()
	self:UpdateChat(false, false)
end

function Dorm3dChatLayer:UpdateChat(arg_5_1, arg_5_2)
	SetActive(self.rightPanel, true)
	self:UpdateChatContent(arg_5_1, arg_5_2)
	self:SetTopicPanel(self.currentChat)
	self:SetBackgroundPanel(self.currentChat)

	if not arg_5_1 then
		local var_5_0 = self.rightPanel:GetComponent(typeof(Animation))

		var_5_0:Stop()
		var_5_0:Play("anim_newinstagram_chat_right_in")
	end
end

function Dorm3dChatLayer:UpdateChatContent(arg_6_1, arg_6_2)
	SetActive(self.rightPanel, true)
	setText(self.characterName, self.currentChat.name)
	SetActive(self.careBtn:Find("care"), self.currentChat.care == 1)
	onButton(self, self.careBtn, function()
		self:emit(Dorm3dChatMediator.CHANGE_CARE, self.currentChat.characterId, self.currentChat.care == 0 and 1 or 0)
	end, SFX_PANEL)

	local var_6_0 = self.rightPanel:Find("paintingMask")
	local var_6_1 = var_6_0:Find("painting")
	local var_6_2 = self.rightPanel:Find("groupBackground")

	if not self.currentChat.groupBackground or self.currentChat.groupBackground == "" then
		SetActive(var_6_0, true)
		SetActive(var_6_2, false)

		local var_6_3 = "unknown"

		if self.currentChat.skinId == 0 then
			var_6_3 = self.currentChat:GetPainting()
		else
			for iter_6_0, iter_6_1 in ipairs(self.currentChat.skins) do
				if iter_6_1.id == self.currentChat.skinId then
					var_6_3 = iter_6_1.painting
				end
			end
		end

		if self.paintingName ~= var_6_3 then
			self._loader:GetPaintingPrefab({
				var_6_1,
				var_6_3,
				"pifu"
			}, true, nil)

			self.paintingName = var_6_3
		end
	else
		SetActive(var_6_0, false)
		SetActive(var_6_2, true)

		if self.paintingName then
			self._loader:RemoveInst(var_6_1)

			self.paintingName = nil
		end

		setImageSprite(var_6_2, LoadSprite("ui/" .. self.currentChat.groupBackground), true)
	end

	setActive(self.rightPanel:Find("messageScroll"), self.currentChat.currentTopic)
	setActive(var_6_0, self.currentChat.currentTopic)
	setActive(self.noMessage, not self.currentChat.currentTopic)

	if not self.currentChat.currentTopic then
		return
	end

	local var_6_4 = self.currentChat.currentTopic:GetDisplayWordList()

	if not arg_6_2 then
		self:UpdateOptionPanel(self.currentChat.currentTopic, var_6_4)
		self:UpdateMessageList(self.currentChat.currentTopic, var_6_4, arg_6_1, self.currentChat.characterId)
	end

	if not arg_6_1 and self.currentChat.currentTopic.readFlag == 0 then
		self:emit(Dorm3dChatMediator.SET_READED, self.currentChat.characterId, {
			self.currentChat.currentTopic.topicId
		})
	end
end

function Dorm3dChatLayer:UpdateMessageList(arg_8_1, arg_8_2, arg_8_3, arg_8_4)
	self:RemoveAllTimer()

	local var_8_0

	for iter_8_0 = #arg_8_2, 1, -1 do
		if arg_8_2[iter_8_0].ship_group == 0 or arg_8_2[iter_8_0].type == 3 and arg_8_1:RedPacketGotFlag(tonumber(arg_8_2[iter_8_0].param)) then
			var_8_0 = iter_8_0

			break
		end
	end

	local var_8_1 = {}

	if var_8_0 then
		for iter_8_1 = var_8_0, 1, -1 do
			if arg_8_2[iter_8_1].ship_group == 0 then
				table.insert(var_8_1, iter_8_1)
			else
				break
			end
		end
	end

	if self.shouldShowOption and arg_8_3 then
		self:SetOptionPanelActive(false)
	end

	if arg_8_3 then
		onButton(self, self.rightPanel:Find("messageScroll"), function()
			self:SpeedUpMessage()
		end, SFX_PANEL)
	end

	local var_8_2 = GetComponent(self.rightPanel:Find("messageScroll"), typeof(ScrollRect))

	local function var_8_3(arg_10_0)
		var_8_2.normalizedPosition = Vector2(0, arg_10_0)
	end

	local var_8_4 = pg.gameset.juuschat_dialogue_trigger_time.key_value / 1000
	local var_8_5 = pg.gameset.juuschat_entering_time.key_value / 1000
	local var_8_6 = pg.gameset.juuschat_dialogue_trigger_time.key_value / 1000 - pg.gameset.juuschat_entering_time.key_value / 1000

	self.playbackInfos = {}

	self.messageList:make(function(arg_11_0, arg_11_1, arg_11_2)
		if arg_11_0 == UIItemList.EventUpdate then
			local var_11_0 = arg_8_2[arg_11_1 + 1]

			if arg_8_2[arg_11_1 + 1].ship_group == 0 and var_11_0.type == 0 then
				SetActive(arg_11_2, false)

				return
			end

			local var_11_1 = arg_11_2:Find("charaMessageCard")
			local var_11_2 = arg_11_2:Find("playerReplyCard")

			SetActive(var_11_1, var_11_0.ship_group ~= 0)
			SetActive(var_11_2, var_11_0.ship_group == 0)
			SetActive(arg_11_2:Find("nameBar"), false)

			local var_11_3

			if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
				var_11_3 = (arg_11_1 + 1 - var_8_0) * var_8_4 - var_8_5

				if #var_8_1 > 1 then
					var_11_3 = var_11_3 + (#var_8_1 - 1) * var_8_6
				end
			end

			if var_11_0.ship_group ~= 0 then
				local var_11_4 = "unknown"

				if var_0_1[var_11_0.ship_group] then
					var_11_4 = var_0_1[var_11_0.ship_group].sculpture
				end

				if var_11_0.type ~= 5 then
					setImageSprite(arg_11_2:Find("charaMessageCard/charaBg/chara"), LoadSprite("qicon/" .. var_11_4), false)
				end

				if var_11_0.type == 1 then
					self:SetCharaMessageCardActive(var_11_1, {
						3
					})
					setText(arg_11_2:Find("charaMessageCard/msgBox/msg"), var_11_0.param)

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/charaBg"):GetComponent(typeof(Animation)):Play("anim_newinstagram_charabg")
							SetActive(arg_11_2:Find("charaMessageCard/waiting"), true)
							SetActive(arg_11_2:Find("charaMessageCard/msgBox"), false)
							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:StartTimer(function()
								SetActive(arg_11_2:Find("charaMessageCard/waiting"), false)
								SetActive(arg_11_2:Find("charaMessageCard/msgBox"), true)
								arg_11_2:Find("charaMessageCard/msgBox"):GetComponent(typeof(Animation)):Play("anim_newinstagram_chat_common_in")

								if arg_11_1 + 1 == #arg_8_2 then
									self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
										arg_8_1.topicId
									})
								end

								Canvas.ForceUpdateCanvases()
								LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
								self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/msgBox"), function()
									if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
										self:SetOptionPanelActive(true)
									end
								end)
							end, var_8_5)
						end, var_11_3)
					end
				elseif var_11_0.type == 2 then
					self:SetCharaMessageCardActive(var_11_1, {
						2,
						7
					})
					pg.CriMgr.GetInstance():GetCueInfo("cv-" .. var_11_0.ship_group, var_11_0.param[1], function(arg_15_0)
						setText(arg_11_2:Find("charaMessageCard/voiceBox/time"), tostring(math.ceil(tonumber(tostring(arg_15_0.length)) / 1000)) .. "\"")
					end)

					self.playbackInfos[var_11_0.id] = nil

					setActive(arg_11_2:Find("charaMessageCard/voiceBox/play/pause"), false)
					onButton(self, arg_11_2:Find("charaMessageCard/voiceBox/play"), function()
						if self.playbackInfos[var_11_0.id].playback:GetStatus() == CriAtomExPlayback.Status.Removed then
							self.playbackInfos[var_11_0.id] = nil
						end

						if not self.playbackInfos[var_11_0.id] then
							pg.CriMgr.GetInstance():PlaySoundEffect_V3("event:/cv/" .. var_11_0.ship_group .. "/" .. var_11_0.param[1], function(arg_17_0)
								if arg_17_0 then
									self.playbackInfos[var_11_0.id] = arg_17_0
								end
							end)
							setActive(arg_11_2:Find("charaMessageCard/voiceBox/play/pause"), true)
						elseif self.playbackInfos[var_11_0.id].playback:IsPaused() then
							self.playbackInfos[var_11_0.id].playback:Resume(CriWare.CriAtomEx.ResumeMode.PausedPlayback)
							setActive(arg_11_2:Find("charaMessageCard/voiceBox/play/pause"), true)
						else
							self.playbackInfos[var_11_0.id].playback:Pause()
							setActive(arg_11_2:Find("charaMessageCard/voiceBox/play/pause"), false)
						end
					end, SFX_PANEL)
					setText(arg_11_2:Find("charaMessageCard/voiceMsgBox/voiceMsg/msg"), var_11_0.param[2])

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/charaBg"):GetComponent(typeof(Animation)):Play("anim_newinstagram_charabg")
							SetActive(arg_11_2:Find("charaMessageCard/waiting"), true)
							SetActive(arg_11_2:Find("charaMessageCard/voiceBox"), false)
							SetActive(arg_11_2:Find("charaMessageCard/voiceMsgBox"), false)
							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:StartTimer(function()
								SetActive(arg_11_2:Find("charaMessageCard/waiting"), false)
								SetActive(arg_11_2:Find("charaMessageCard/voiceBox"), true)
								SetActive(arg_11_2:Find("charaMessageCard/voiceMsgBox"), true)
								arg_11_2:Find("charaMessageCard/voiceBox"):GetComponent(typeof(Animation)):Play("anim_newinstagram_chat_common_in")
								arg_11_2:Find("charaMessageCard/voiceMsgBox"):GetComponent(typeof(Animation)):Play("anim_newinstagram_voicetip_in")

								if arg_11_1 + 1 == #arg_8_2 then
									self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
										arg_8_1.topicId
									})
								end

								Canvas.ForceUpdateCanvases()
								LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
								self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/voiceBox"), function()
									if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
										self:SetOptionPanelActive(true)
									end
								end)
							end, var_8_5)
						end, var_11_3)
					end
				elseif var_11_0.type == 3 then
					self:SetCharaMessageCardActive(var_11_1, {
						5
					})

					local var_11_5 = var_0_2[tonumber(var_11_0.param)]

					setText(arg_11_2:Find("charaMessageCard/redPacket/desc"), var_11_5.desc)

					local var_11_6 = arg_8_1:RedPacketGotFlag(var_11_5.id)

					SetActive(arg_11_2:Find("charaMessageCard/redPacket/got"), var_11_6)
					self:SetRedPacketPanel(arg_11_2:Find("charaMessageCard/redPacket"), var_11_5, var_11_6, var_11_4, arg_8_4, arg_8_1.topicId, var_11_0.id)

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/charaBg"):GetComponent(typeof(Animation)):Play("anim_newinstagram_charabg")
							SetActive(arg_11_2:Find("charaMessageCard/waiting"), true)
							SetActive(arg_11_2:Find("charaMessageCard/redPacket"), false)
							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:StartTimer(function()
								SetActive(arg_11_2:Find("charaMessageCard/waiting"), false)
								SetActive(arg_11_2:Find("charaMessageCard/redPacket"), true)
								arg_11_2:Find("charaMessageCard/redPacket"):GetComponent(typeof(Animation)):Play("anim_newinstagram_redpacket_in")

								if arg_11_1 + 1 == #arg_8_2 then
									self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
										arg_8_1.topicId
									})
								end

								Canvas.ForceUpdateCanvases()
								LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
								self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/redPacket"), function()
									if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
										self:SetOptionPanelActive(true)
									end
								end)
							end, var_8_5)
						end, var_11_3)
					end
				elseif var_11_0.type == 4 then
					self:SetCharaMessageCardActive(var_11_1, {
						4
					})
					self:ClearEmoji(arg_11_2:Find("charaMessageCard/emoji/emoticon"))
					self:SetEmoji(arg_11_2:Find("charaMessageCard/emoji/emoticon"), var_0_3[tonumber(var_11_0.param)].pic)

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/charaBg"):GetComponent(typeof(Animation)):Play("anim_newinstagram_charabg")
							SetActive(arg_11_2:Find("charaMessageCard/waiting"), true)
							SetActive(arg_11_2:Find("charaMessageCard/emoji"), false)
							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:StartTimer(function()
								SetActive(arg_11_2:Find("charaMessageCard/waiting"), false)
								SetActive(arg_11_2:Find("charaMessageCard/emoji"), true)
								arg_11_2:Find("charaMessageCard/emoji"):GetComponent(typeof(Animation)):Play("anim_newinstagram_emoji_in")

								if arg_11_1 + 1 == #arg_8_2 then
									self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
										arg_8_1.topicId
									})
								end

								Canvas.ForceUpdateCanvases()
								LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
								self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/emoji"), function()
									if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
										self:SetOptionPanelActive(true)
									end
								end)
							end, var_8_5)
						end, var_11_3)
					end
				elseif var_11_0.type == 5 then
					self:SetCharaMessageCardActive(var_11_1, {
						6
					})

					local var_11_7 = var_11_0.param

					for iter_11_0 in string.gmatch(var_11_0.param, "'%d+'") do
						var_11_7 = string.gsub(var_11_7, iter_11_0, "<color=#93e9ff>" .. var_0_1[tonumber((string.sub(iter_11_0, 2, #iter_11_0 - 1)))].name .. "</color>")
					end

					setText(arg_11_2:Find("charaMessageCard/systemTip/panel/Text"), var_11_7)

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/systemTip"):GetComponent(typeof(Animation)):Play("anim_newinstagram_tip_in")

							if arg_11_1 + 1 == #arg_8_2 then
								self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
									arg_8_1.topicId
								})
							end

							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/systemTip"), function()
								if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
									self:SetOptionPanelActive(true)
								end
							end)
						end, var_11_3)
					end
				elseif var_11_0.type == 6 then
					self:SetCharaMessageCardActive(var_11_1, {
						8
					})
					setImageSprite(arg_11_2:Find("charaMessageCard/picture/mask/img"), LoadSprite("dorm3dprivatechat/" .. var_11_0.param), false)
					self:SetPicturePanel(arg_11_2:Find("charaMessageCard/picture/mask/img"), var_11_0.param)

					if arg_8_3 and var_8_0 and arg_11_1 + 1 > var_8_0 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)
							arg_11_2:Find("charaMessageCard/charaBg"):GetComponent(typeof(Animation)):Play("anim_newinstagram_charabg")
							SetActive(arg_11_2:Find("charaMessageCard/waiting"), true)
							SetActive(arg_11_2:Find("charaMessageCard/picture"), false)
							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
							self:StartTimer(function()
								SetActive(arg_11_2:Find("charaMessageCard/waiting"), false)
								SetActive(arg_11_2:Find("charaMessageCard/picture"), true)
								arg_11_2:Find("charaMessageCard/picture"):GetComponent(typeof(Animation)):Play("anim_newinstagram_emoji_in")

								if arg_11_1 + 1 == #arg_8_2 then
									self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
										arg_8_1.topicId
									})
								end

								Canvas.ForceUpdateCanvases()
								LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
								self:SetEndAniEvent(arg_11_2:Find("charaMessageCard/picture"), function()
									if self.shouldShowOption and arg_11_1 + 1 == #arg_8_2 then
										self:SetOptionPanelActive(true)
									end
								end)
							end, var_8_5)
						end, var_11_3)
					end
				end
			else
				if var_11_0.type == 1 then
					self:SetPlayerMessageCardActive(var_11_2, {
						0
					})
					setText(arg_11_2:Find("playerReplyCard/msgBox/msg"), var_11_0.param)
				elseif var_11_0.type == 4 then
					self:SetPlayerMessageCardActive(var_11_2, {
						1
					})
					self:ClearEmoji(arg_11_2:Find("playerReplyCard/emoji/emoticon"))
					self:SetEmoji(arg_11_2:Find("playerReplyCard/emoji/emoticon"), var_0_3[tonumber(var_11_0.param)].pic)
				elseif var_11_0.type == 5 then
					self:SetPlayerMessageCardActive(var_11_2, {
						2
					})

					local var_11_8 = var_11_0.param

					for iter_11_1 in string.gmatch(var_11_0.param, "'%d+'") do
						var_11_8 = string.gsub(var_11_8, iter_11_1, "<color=#93e9ff>" .. var_0_1[tonumber((string.sub(iter_11_1, 2, #iter_11_1 - 1)))].name .. "</color>")
					end

					setText(arg_11_2:Find("playerReplyCard/systemTip/panel/Text"), var_11_8)
				end

				if arg_8_3 and var_8_0 and _.contains(var_8_1, arg_11_1 + 1) then
					if table.indexof(var_8_1, arg_11_1 + 1) < #var_8_1 then
						SetActive(arg_11_2, false)
						self:StartTimer(function()
							SetActive(arg_11_2, true)

							if var_11_0.type == 1 then
								arg_11_2:Find("playerReplyCard/msgBox"):GetComponent(typeof(Animation)):Play("anim_newinstagram_playerchat_common_in")
							elseif var_11_0.type == 4 then
								arg_11_2:Find("playerReplyCard/emoji"):GetComponent(typeof(Animation)):Play("anim_newinstagram_emoji_in")
							elseif var_11_0.type == 5 then
								arg_11_2:Find("playerReplyCard/systemTip"):GetComponent(typeof(Animation)):Play("anim_newinstagram_tip_in")
							end

							if arg_11_1 + 1 == #arg_8_2 then
								self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
									arg_8_1.topicId
								})
							end

							Canvas.ForceUpdateCanvases()
							LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
						end, (#var_8_1 - table.indexof(var_8_1, arg_11_1 + 1)) * var_8_6)
					else
						if var_11_0.type == 1 then
							arg_11_2:Find("playerReplyCard/msgBox"):GetComponent(typeof(Animation)):Play("anim_newinstagram_playerchat_common_in")
						elseif var_11_0.type == 4 then
							arg_11_2:Find("playerReplyCard/emoji"):GetComponent(typeof(Animation)):Play("anim_newinstagram_emoji_in")
						elseif var_11_0.type == 5 then
							arg_11_2:Find("playerReplyCard/systemTip"):GetComponent(typeof(Animation)):Play("anim_newinstagram_tip_in")
						end

						if arg_11_1 + 1 == #arg_8_2 then
							self:emit(Dorm3dChatMediator.SET_READED, arg_8_4, {
								arg_8_1.topicId
							})
						end
					end
				end
			end

			if not arg_8_1:isWaiting() and arg_11_1 + 1 == #arg_8_2 then
				if arg_8_3 then
					if var_11_0.ship_group ~= 0 then
						self:StartTimer(function()
							setActive(arg_11_2:Find("end"), true)
						end, var_11_3 + var_8_4)
					else
						self:StartTimer(function()
							setActive(arg_11_2:Find("end"), true)
						end, (#var_8_1 - table.indexof(var_8_1, arg_11_1 + 1)) * var_8_6 + var_8_6)
					end
				else
					setActive(arg_11_2:Find("end"), true)
				end
			else
				setActive(arg_11_2:Find("end"), false)
			end
		end
	end)
	self.messageList:align(#arg_8_2)

	if arg_8_3 then
		Canvas.ForceUpdateCanvases()
		LeanTween.value(go(self.rightPanel:Find("messageScroll")), var_8_2.normalizedPosition.y, 0, 0.5):setOnUpdate(System.Action_float(var_8_3)):setEase(LeanTweenType.easeInOutCubic)
	else
		scrollToBottom(self.rightPanel:Find("messageScroll"))
	end
end

function Dorm3dChatLayer:SetCharaMessageCardActive(arg_35_1, arg_35_2)
	if _.contains(arg_35_2, 6) then
		SetActive(arg_35_1:GetChild(0), false)
	else
		SetActive(arg_35_1:GetChild(0), true)
	end

	for iter_35_0 = 1, arg_35_1.childCount - 1 do
		if _.contains(arg_35_2, iter_35_0) then
			SetActive(arg_35_1:GetChild(iter_35_0), true)
		else
			SetActive(arg_35_1:GetChild(iter_35_0), false)
		end
	end
end

function Dorm3dChatLayer:SetPlayerMessageCardActive(arg_36_1, arg_36_2)
	for iter_36_0 = 0, arg_36_1.childCount - 1 do
		if _.contains(arg_36_2, iter_36_0) then
			SetActive(arg_36_1:GetChild(iter_36_0), true)
		else
			SetActive(arg_36_1:GetChild(iter_36_0), false)
		end
	end
end

function Dorm3dChatLayer:SetEmoji(arg_37_1, arg_37_2)
	self._loader:RegisterInst(arg_37_1, self._loader:GetPrefab("emoji/" .. arg_37_2, "", true, function(arg_38_0)
		arg_38_0.name = arg_37_2
		tf(arg_38_0).sizeDelta = arg_37_1.sizeDelta
		tf(arg_38_0).anchoredPosition = Vector2.zero

		local var_38_0 = arg_38_0:GetComponent("Animator")

		if var_38_0 then
			var_38_0.enabled = true
		end

		setParent(arg_38_0, arg_37_1, false)
	end))
end

function Dorm3dChatLayer:ClearEmoji(arg_39_1)
	self._loader:RemoveInst(arg_39_1)
end

function Dorm3dChatLayer:UpdateOptionPanel(arg_40_1, arg_40_2)
	local var_40_0 = arg_40_2[#arg_40_2].option

	if arg_40_2[#arg_40_2].option and type(arg_40_2[#arg_40_2].option) == "table" then
		self.shouldShowOption = true
		self.optionCount = #arg_40_2[#arg_40_2].option

		self:SetOptionPanelActive(true)
		self.optionList:make(function(arg_41_0, arg_41_1, arg_41_2)
			if arg_41_0 == UIItemList.EventUpdate then
				local var_41_0 = var_40_0[arg_41_1 + 1]

				setText(arg_41_2:Find("Text"), HXSet.hxLan(var_40_0[arg_41_1 + 1][2]))
				onButton(self, arg_41_2, function()
					self:emit(Dorm3dChatMediator.REPLY, arg_40_1.characterId, arg_40_1.topicId, arg_40_2[#arg_40_2].id, var_41_0[1])
				end, SFX_PANEL)
			end
		end)
		self.optionList:align(#arg_40_2[#arg_40_2].option)
	else
		self:SetOptionPanelActive(false)

		self.shouldShowOption = false
	end
end

function Dorm3dChatLayer:SetOptionPanelActive(arg_43_1)
	SetActive(self.optionPanel, arg_43_1)

	local var_43_0 = self.rightPanel:Find("messageScroll/Viewport/Content"):GetComponent(typeof(VerticalLayoutGroup))
	local var_43_1 = UnityEngine.RectOffset.New()

	var_43_1.left = 0
	var_43_1.right = 0
	var_43_1.top = 0

	local var_43_2 = self.rightPanel:Find("messageScroll/Scrollbar Vertical"):GetComponent(typeof(RectTransform))

	if arg_43_1 then
		var_43_1.bottom = 42 + 88 * self.optionCount
		var_43_2.sizeDelta = Vector2(self.messageScrollWidth, -var_43_1.bottom)
	else
		var_43_1.bottom = 50
		var_43_2.sizeDelta = Vector2(self.messageScrollWidth, 0)
	end

	var_43_0.padding = var_43_1

	scrollToBottom(self.rightPanel:Find("messageScroll"))
end

function Dorm3dChatLayer:SetTopicPanel(arg_44_1)
	SetActive(self.topicBtn:Find("tip"), arg_44_1:GetCharacterEndFlagExceptCurrent() == 0)
	onButton(self, self.topicBtn, function()
		SetActive(self.topicUI, true)
		pg.UIMgr.GetInstance():BlurPanel(self.topicUI)

		self.currentTopic = nil

		local var_45_0 = UIItemList.New(self.topicUI:Find("panel/topicScroll/Viewport/Content"), self.topicUI:Find("panel/topicScroll/Viewport/Content/topic"))

		var_45_0:make(function(arg_46_0, arg_46_1, arg_46_2)
			if arg_46_0 == UIItemList.EventUpdate then
				arg_44_1:SortTopicList()

				local var_46_0 = arg_44_1.topics[arg_46_1 + 1]

				setScrollText(arg_46_2:Find("mask/name"), HXSet.hxLan(arg_44_1.topics[arg_46_1 + 1].name))
				SetActive(arg_46_2:Find("lock"), not var_46_0.active)
				SetActive(arg_46_2:Find("waiting"), var_46_0.active and var_46_0:isWaiting())
				SetActive(arg_46_2:Find("complete"), var_46_0.active and var_46_0:IsCompleted())
				SetActive(arg_46_2:Find("selectedFrame"), arg_44_1.currentTopicId == var_46_0.topicId)
				SetActive(arg_46_2:Find("selected"), arg_44_1.currentTopicId == var_46_0.topicId)
				SetActive(arg_46_2:Find("tip"), var_46_0.active and not var_46_0:IsCompleted())

				if arg_44_1.currentTopicId == var_46_0.topicId then
					self.currentTopic = var_46_0
				end

				if var_46_0.active then
					onButton(self, arg_46_2, function()
						SetActive(arg_46_2:Find("selectedFrame"), true)

						for iter_47_0 = 1, #arg_44_1.topics do
							if iter_47_0 ~= arg_46_1 + 1 then
								SetActive(self.topicUI:Find("panel/topicScroll/Viewport/Content"):GetChild(iter_47_0 - 1):Find("selectedFrame"), false)
							end
						end

						self.currentTopic = var_46_0
					end, SFX_PANEL)
				else
					onButton(self, arg_46_2, function()
						pg.TipsMgr.GetInstance():ShowTips(var_46_0.unlockDesc)
					end, SFX_PANEL)
				end
			end
		end)
		var_45_0:align(#arg_44_1.topics)
	end, SFX_PANEL)
	onButton(self, self.topicUI:Find("bg"), function()
		self:CloseTopicPanel()
	end, SFX_PANEL)
	onButton(self, self.topicUI:Find("panel/bottom/close"), function()
		self:CloseTopicPanel()
	end, SFX_PANEL)
	onButton(self, self.topicUI:Find("panel/bottom/ok"), function()
		self:emit(Dorm3dChatMediator.SET_CURRENT_TOPIC, self.currentTopic.characterId, self.currentTopic.topicId)
		self:CloseTopicPanel()

		local var_51_0 = self.rightPanel:GetComponent(typeof(Animation))

		var_51_0:Stop()
		var_51_0:Play("anim_newinstagram_chat_right_in")
	end, SFX_PANEL)
end

function Dorm3dChatLayer:CloseTopicPanel()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.topicUI, self._tf:Find("subPages"))
	SetActive(self.topicUI, false)
end

function Dorm3dChatLayer:SetBackgroundPanel(arg_53_1)
	local var_53_0 = arg_53_1:GetPaintingId()

	onButton(self, self.backgroundBtn, function()
		SetActive(self.backgroundUI, true)
		pg.UIMgr.GetInstance():BlurPanel(self.backgroundUI)

		self.currentBgId = nil

		local var_54_0 = arg_53_1:GetSkins()
		local var_54_1 = UIItemList.New(self.backgroundUI:Find("panel/backgroundScroll/Viewport/Content"), self.backgroundUI:Find("panel/backgroundScroll/Viewport/Content/background"))

		var_54_1:make(function(arg_55_0, arg_55_1, arg_55_2)
			if arg_55_0 == UIItemList.EventUpdate then
				local var_55_0 = 0

				if var_54_0[arg_55_1 + 1].id ~= var_53_0 then
					var_55_0 = var_54_0[arg_55_1 + 1].id
				end

				LoadImageSpriteAsync("herohrzicon/" .. var_54_0[arg_55_1 + 1].painting, "", arg_55_2:Find("skinMask/skin"), false)
				setScrollText(arg_55_2:Find("skinMask/Panel/mask/Text"), var_54_0[arg_55_1 + 1].name)

				local var_55_1 = getProxy(ShipSkinProxy):hasSkin(var_54_0[arg_55_1 + 1].id)

				var_55_1 = var_55_1 or var_54_0[arg_55_1 + 1].skin_type == ShipSkin.SKIN_TYPE_DEFAULT or var_54_0[arg_55_1 + 1].skin_type == ShipSkin.SKIN_TYPE_PROPOSE or var_54_0[arg_55_1 + 1].skin_type == ShipSkin.SKIN_TYPE_REMAKE

				SetActive(arg_55_2:Find("lockFrame"), not var_55_1)
				SetActive(arg_55_2:Find("selectedFrame"), arg_53_1.skinId == var_55_0)
				SetActive(arg_55_2:Find("selected"), arg_53_1.skinId == var_55_0)

				if arg_53_1.skinId == var_55_0 then
					self.currentBgId = var_55_0
				end

				onButton(self, arg_55_2, function()
					if var_55_1 then
						SetActive(arg_55_2:Find("selectedFrame"), true)

						for iter_56_0 = 1, #var_54_0 do
							if iter_56_0 ~= arg_55_1 + 1 then
								SetActive(self.backgroundUI:Find("panel/backgroundScroll/Viewport/Content"):GetChild(iter_56_0 - 1):Find("selectedFrame"), false)
							end
						end

						self.currentBgId = var_55_0
					else
						pg.TipsMgr.GetInstance():ShowTips(i18n("juuschat_background_tip2"))
					end
				end, SFX_PANEL)
			end
		end)
		var_54_1:align(#var_54_0)
	end, SFX_PANEL)
	onButton(self, self.backgroundUI:Find("bg"), function()
		self:CloseBackgroundPanel()
	end, SFX_PANEL)
	onButton(self, self.backgroundUI:Find("panel/bottom/close"), function()
		self:CloseBackgroundPanel()
	end, SFX_PANEL)
	onButton(self, self.backgroundUI:Find("panel/bottom/ok"), function()
		self:emit(Dorm3dChatMediator.SET_CURRENT_BACKGROUND, arg_53_1.characterId, self.currentBgId)
		self:CloseBackgroundPanel()
	end, SFX_PANEL)
end

function Dorm3dChatLayer:CloseBackgroundPanel()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.backgroundUI, self._tf:Find("subPages"))
	SetActive(self.backgroundUI, false)
end

function Dorm3dChatLayer:SetRedPacketPanel(arg_61_1, arg_61_2, arg_61_3, arg_61_4, arg_61_5, arg_61_6, arg_61_7)
	onButton(self, arg_61_1, function()
		SetActive(self.redPacketUI, true)
		pg.UIMgr.GetInstance():BlurPanel(self.redPacketUI)
		setImageSprite(self.redPacketUI:Find("panel/charaBg/chara"), LoadSprite("qicon/" .. arg_61_4), false)

		if not arg_61_3 then
			SetActive(self.redPacketUI:Find("panel/get"), true)
			SetActive(self.redPacketUI:Find("panel/got"), false)
			SetActive(self.redPacketUI:Find("panel/detail"), false)
			setText(self.redPacketUI:Find("panel/get/titleBg/title"), arg_61_2.desc)
			onButton(self, self.redPacketUI:Find("panel/get/getBtn"), function()
				self:emit(Dorm3dChatMediator.GET_REDPACKET, arg_61_5, arg_61_6, arg_61_7, arg_61_2.id)
			end, SFX_PANEL)
		else
			self:UpdateRedPacketUI(arg_61_2.id)
		end
	end, SFX_PANEL)
	onButton(self, self.redPacketUI:Find("bg"), function()
		self:CloseRedPacketPanel()

		if self.canFresh then
			self.canFresh = false

			local var_64_0 = self.currentChat.currentTopic:GetDisplayWordList()

			if var_64_0[#var_64_0].type == 0 then
				self:UpdateChat(false, false)
			else
				self:UpdateChat(true, false)
			end
		end
	end, SFX_PANEL)
end

function Dorm3dChatLayer:UpdateRedPacketUI(arg_65_1)
	SetActive(self.redPacketUI:Find("panel/get"), false)
	SetActive(self.redPacketUI:Find("panel/got"), true)
	SetActive(self.redPacketUI:Find("panel/detail"), false)

	local var_65_0 = Drop.Create(var_0_2[arg_65_1].content)

	var_65_0.count = 0

	updateDrop(self.redPacketUI:Find("panel/got/item"), var_65_0)
	onButton(self, self.redPacketUI:Find("panel/got/item"), function()
		self:emit(BaseUI.ON_DROP, var_65_0)
	end, SFX_PANEL)

	self.redPacketUI:Find("panel/got/item/icon_bg"):GetComponent(typeof(Image)).enabled = false
	self.redPacketUI:Find("panel/got/item/icon_bg/frame"):GetComponent(typeof(Image)).enabled = false

	setText(self.redPacketUI:Find("panel/got/awardCount"), var_0_2[arg_65_1].content[3])
end

function Dorm3dChatLayer:CloseRedPacketPanel()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.redPacketUI, self._tf:Find("subPages"))
	SetActive(self.redPacketUI, false)
end

function Dorm3dChatLayer:SetPicturePanel(arg_68_1, arg_68_2)
	onButton(self, arg_68_1, function()
		setActive(self.pictureUI, true)
		pg.UIMgr.GetInstance():BlurPanel(self.pictureUI)
		setImageSprite(self.pictureUI:Find("picture"), LoadSprite("dorm3dprivatechat/" .. arg_68_2), true)
	end, SFX_PANEL)
	onButton(self, self.pictureUI:Find("bg"), function()
		self:ClosePicturePanel()
	end, SFX_PANEL)
	onButton(self, self.pictureUI:Find("closeBtn"), function()
		self:ClosePicturePanel()
	end, SFX_PANEL)
end

function Dorm3dChatLayer:ClosePicturePanel()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.pictureUI, self._tf:Find("subPages"))
	SetActive(self.pictureUI, false)
end

function Dorm3dChatLayer:SetData()
	self.currentChat = getProxy(Dorm3dChatProxy):GetCharacterChatById(self.contextData.chatId)

	getProxy(Dorm3dChatProxy):AutoChangeCurrentTopic(self.currentChat)
end

function Dorm3dChatLayer:willExit()
	if self.paintingName then
		self._loader:RemoveInst((self.rightPanel:Find("paintingMask/painting")))

		self.paintingName = nil
	end

	self:RemoveAllTimer()
end

function Dorm3dChatLayer:StartTimer(arg_75_1, arg_75_2)
	local var_75_0 = Timer.New(arg_75_1, arg_75_2, 1)

	var_75_0:Start()
	table.insert(self.timerList, var_75_0)
end

function Dorm3dChatLayer:RemoveAllTimer()
	for iter_76_0, iter_76_1 in ipairs(self.timerList) do
		iter_76_1:Stop()
	end

	self.timerList = {}
end

function Dorm3dChatLayer:StartTimer2(arg_77_1, arg_77_2)
	self.timer = Timer.New(arg_77_1, arg_77_2, 1)

	self.timer:Start()
end

function Dorm3dChatLayer:SpeedUpMessage()
	for iter_78_0, iter_78_1 in ipairs(self.timerList) do
		if iter_78_1.running then
			if iter_78_1.duration == pg.gameset.juuschat_entering_time.key_value / 1000 then
				iter_78_1.time = 0.05
			elseif iter_78_1.time - pg.gameset.juuschat_dialogue_trigger_time.key_value / 1000 < 0.05 then
				iter_78_1.time = 0.05

				self:StartTimer2(function()
					self:SpeedUpWaiting()
				end, 0.05)
			else
				iter_78_1.time = iter_78_1.time - pg.gameset.juuschat_dialogue_trigger_time.key_value / 1000
			end
		end
	end
end

function Dorm3dChatLayer:SpeedUpWaiting()
	for iter_80_0, iter_80_1 in ipairs(self.timerList) do
		if iter_80_1.running and iter_80_1.duration == pg.gameset.juuschat_entering_time.key_value / 1000 then
			iter_80_1.time = 0.05

			break
		end
	end
end

function Dorm3dChatLayer:ChangeFresh()
	self.canFresh = true
end

function Dorm3dChatLayer:SetEndAniEvent(arg_82_1, arg_82_2)
	local var_82_0 = arg_82_1:GetComponent(typeof(DftAniEvent))

	if var_82_0 then
		var_82_0:SetEndEvent(function()
			arg_82_2()
			var_82_0:SetEndEvent(nil)
		end)
	end
end

function Dorm3dChatLayer:onBackPressed()
	if isActive(self.topicUI) then
		self:CloseTopicPanel()

		return
	end

	if isActive(self.backgroundUI) then
		self:CloseBackgroundPanel()

		return
	end

	if isActive(self.redPacketUI) then
		self:CloseRedPacketPanel()

		return
	end

	if isActive(self.pictureUI) then
		self:ClosePicturePanel()

		return
	end

	self:closeView()
end

return Dorm3dChatLayer
