local BlackSunMainPage = class("BlackSunMainPage", import("view.activity.CorePage.ShadowCity.ShadowCityMainPage"))

function BlackSunMainPage:OnFirstFlush()
	BlackSunMainPage.super.OnFirstFlush(self)
	onButton(self, self.Manual, function()
		self:emit(ActivityMediator.ON_ADD_SUBLAYER, (Context.New({
			mediator = MedalAlbumTemplateMediator,
			viewComponent = BlackSunMedalAlbumView
		})))
	end)
end

return BlackSunMainPage
