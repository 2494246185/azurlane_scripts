local BlackSunScenarioPage = class("BlackSunScenarioPage", import("view.activity.CorePage.CoreScenarioTemplatePage"))

BlackSunScenarioPage.LINE_COLOR = {
	"939393",
	"9963c7",
	"ee1210"
}
BlackSunScenarioPage.TITLE_COLOR = {
	"cdcdcd",
	"ffffff",
	"ffffff"
}
BlackSunScenarioPage.TITLE_ALPHA = {
	1,
	1,
	1
}

function BlackSunScenarioPage:getUIName()
	return "BlackSunScenarioPage"
end

function BlackSunScenarioPage:OnInit()
	BlackSunScenarioPage.super.OnInit(self)
	setText(self.top:Find("top/deco/Text"), i18n("261210_story_title"))
	setText(self.top:Find("top/deco/Text/Text_1"), i18n("261210_story_title_en"))
end

function BlackSunScenarioPage:UpdateStory(arg_3_1)
	BlackSunScenarioPage.super.UpdateStory(self, arg_3_1)
	setText(self.progressText, "<color=#ffffff>" .. self.storyReadCount .. "</color><color=#ffb9b9>/" .. self.storyReadMax .. "</color>")
end

return BlackSunScenarioPage
