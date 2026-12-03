local PopularityVoteAwardCorePage = class("PopularityVoteAwardCorePage", import("view.activity.CorePage.CoreActivityMainScene"))

function PopularityVoteAwardCorePage:getUIName()
	return "PopularityVoteAwardCoreUI"
end

function PopularityVoteAwardCorePage:init(...)
	PopularityVoteAwardCorePage.super.init(self, ...)
	self.tabsList:make(function(arg_3_0, arg_3_1, arg_3_2)
		if arg_3_0 == UIItemList.EventUpdate then
			local var_3_0 = underscore.detect(self.activities, function(arg_4_0)
				return tostring(arg_4_0:getConfig("is_show")) == arg_3_2.name
			end)

			if not var_3_0 or var_3_0:isEnd() then
				setActive(arg_3_2, false)
			elseif not self.pageDic[var_3_0.id] then
				warning(string.format("without page in act:", var_3_0.id))
			else
				self:OnToggleName(arg_3_2, var_3_0)

				local var_3_1 = arg_3_2:Find("tip")
				local var_3_2 = self.pageDic[var_3_0.id]:IsShowReminder()

				if var_3_2 == nil then
					setActive(var_3_1, var_3_0:readyToAchieve())
				else
					setActive(var_3_1, var_3_2)
				end

				onToggle(self, arg_3_2, function(arg_5_0)
					if arg_5_0 then
						self:selectActivity(var_3_0)
					end
				end, SFX_PANEL)
			end
		end
	end)
	setText(self._tf:Find("adapt/top/deco/Text"), i18n("ActivityRemasterCoreActivityAdaptUI_TITLE"))
	setText(self._tf:Find("adapt/top/deco/Text/Text_1"), "ACTIVITY")
end

return PopularityVoteAwardCorePage
