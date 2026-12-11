local BlackSunOmenPage = class("BlackSunOmenPage", import("view.activity.CorePage.StarsCity.StarsCityOmenPage"))

function BlackSunOmenPage:OnInit()
	BlackSunOmenPage.super.OnInit(self)

	self.redPoint = self.btnStory:Find("red")
	self.rpEffect = self.btnStory:Find("glow")
	self.taskWindow = BlackSunOmenTaskWindow.New(self._tf, self.event)
end

function BlackSunOmenPage:GetOutPostScenarioPage()
	return BlackSunScenarioPage
end

function BlackSunOmenPage:GetProgressColor()
	return "#f26949", "#977872"
end

function BlackSunOmenPage:OnUpdateFlush()
	BlackSunOmenPage.super.OnUpdateFlush(self)
	self:refreshStoryPoint()
end

function BlackSunOmenPage:refreshStoryPoint()
	if not self.redPoint then
		return
	end

	setActive(self.redPoint, ActivitySpStoryNode.HasReadableStory(self.activity))

	if not self.rpEffect then
		return
	end

	setActive(self.rpEffect, ActivitySpStoryNode.HasReadableStory(self.activity))
end

function BlackSunOmenPage:SetBtnLocal(arg_6_1)
	return
end

return BlackSunOmenPage
