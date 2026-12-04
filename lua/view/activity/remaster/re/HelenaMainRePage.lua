local HelenaMainRePage = class("HelenaMainRePage", import("view.activity.CorePage.DAL.DALMainPage"))

function HelenaMainRePage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	HelenaMainRePage.super.Ctor(self, arg_1_1, arg_1_2, arg_1_3)
	ActivityRemasterUtil.AdapterCoreScene(self, arg_1_1, arg_1_2, arg_1_3)
end

function HelenaMainRePage:OnInit()
	self.AD = self._tf:Find("bg")
	self.list = self.AD:Find("list")
	self.build = self.list:Find("buildbtn")
	self.build_bgtime = self.build:Find("time_bg")
	self.build_time = self.build_bgtime:Find("time")
	self.fight = self.list:Find("fightbtn")
	self.Manual = self.AD:Find("Manualbtn")

	SetActive(self.build_bgtime, false)
	setText(self.fight:Find("fight"), i18n("yumia_main_tip_2"))
	setText(self.build:Find("build"), i18n("yumia_main_tip_1"))
	setText(self.Manual:Find("Manual"), i18n("fengfanV3_20251023_jinianshouce"))
end

function HelenaMainRePage:OnFirstFlush()
	HelenaMainRePage.super.OnFirstFlush(self)
	onButton(self, self.Manual, function()
		self:emit(ActivityMediator.ON_ADD_SUBLAYER, (Context.New({
			mediator = MedalAlbumTemplateMediator,
			viewComponent = TianqiongMedalAlbumView
		})))
	end)
	self:UpdateTime()
end

function HelenaMainRePage:updateUI()
	setActive(self.build_bgtime, false)
	onButton(self, self.build, function()
		self:emit(ActivityMediator.EVENT_GO_SCENE, SCENE.GETBOAT, {
			page = BuildShipScene.PAGE_BUILD,
			projectName = BuildShipScene.PROJECTS.ACTIVITY
		})
	end)
	onButton(self, self.fight, function()
		self:emit(ActivityMediator.SPECIAL_BATTLE_OPERA)
	end)
end

function HelenaMainRePage:UpdateTime()
	ActivityRemasterUtil.UpdateTime(self)
end

return HelenaMainRePage
