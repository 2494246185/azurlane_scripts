local CardCarouselRect = class("CardCarouselRect")
local CardCarouselPerspective = import("view.main.MainUI.CardCarouselPerspective")
local var_0_2 = {
	interval = 2,
	moveTime = 0.45,
	frontCount = 3,
	sideOffsetY = 0,
	shadePath = "shade",
	sideAngleZ = 0,
	sideScale = 0.9,
	sidePerspective = 0.09,
	sideDarkness = 0.45,
	cardGap = 28,
	sideAngleY = 25
}

function CardCarouselRect:CreateConfig()
	local var_1_0 = {}

	for iter_1_0, iter_1_1 in pairs(var_0_2) do
		var_1_0[iter_1_0] = iter_1_1
	end

	for iter_1_2, iter_1_3 in pairs(self or {}) do
		var_1_0[iter_1_2] = iter_1_3
	end

	return var_1_0
end

local function var_0_3(arg_2_0)
	return math.max(0, math.min(1, arg_2_0))
end

function CardCarouselRect:Ctor(arg_3_1, arg_3_2, arg_3_3)
	assert(not IsNil(arg_3_1), "CardCarouselRect: container is nil")
	assert(not IsNil(arg_3_2), "CardCarouselRect: itemTpl is nil")

	arg_3_3 = CardCarouselRect.CreateConfig(arg_3_3)
	self.container = tf(arg_3_1)
	self.itemTpl = tf(arg_3_2)
	self.interval = arg_3_3.interval
	self.moveTime = arg_3_3.moveTime
	self.frontCount = arg_3_3.frontCount
	self.cardGap = arg_3_3.cardGap
	self.spacing = arg_3_3.spacing or self.itemTpl.sizeDelta.x + self.cardGap
	self.sideScale = arg_3_3.sideScale
	self.sideDarkness = arg_3_3.sideDarkness
	self.sidePerspective = arg_3_3.sidePerspective
	self.perspectiveMaterial = arg_3_3.perspectiveMaterial
	self.sideAngleY = arg_3_3.sideAngleY
	self.sideAngleZ = arg_3_3.sideAngleZ
	self.sideOffsetY = arg_3_3.sideOffsetY
	self.shadePath = arg_3_3.shadePath

	assert(self.interval > 0, "CardCarouselRect: interval must be > 0")
	assert(self.moveTime > 0, "CardCarouselRect: moveTime must be > 0")
	assert(self.frontCount > 0 and self.frontCount % 2 == 1, "CardCarouselRect: frontCount must be a positive odd integer")

	self.frontRadius = (self.frontCount - 1) * 0.5

	assert(self.spacing > 0, "CardCarouselRect: spacing must be > 0")
	assert(self.sideScale > 0, "CardCarouselRect: sideScale must be > 0")
	assert(self.sidePerspective >= 0 and self.sidePerspective <= 0.5, "CardCarouselRect: sidePerspective must be between 0 and 0.5")
	assert(self.sidePerspective == 0 or not IsNil(self.perspectiveMaterial), "CardCarouselRect: perspectiveMaterial is required when perspective is enabled")

	self.sideDarkness = var_0_3(self.sideDarkness)

	local var_3_0 = self.itemTpl:Find(self.shadePath)

	assert(not IsNil(var_3_0) and not IsNil(var_3_0:GetComponent(typeof(Image))), "CardCarouselRect: itemTpl needs a black Image child at " .. self.shadePath)

	self.items = {}
	self.running = false
	self.moving = false
	self.disposed = false

	self:_InitPosition()
	setActive(self.itemTpl, false)
end

function CardCarouselRect:_InitPosition()
	local var_4_0 = self.itemTpl.sizeDelta

	assert(self.itemTpl.sizeDelta.x > 0 and var_4_0.y > 0, "CardCarouselRect: itemTpl must have a fixed positive size")

	self.container.pivot = Vector2(0.5, 0.5)
	self.container.sizeDelta = Vector2(var_4_0.x + (self.frontCount - 1) * self.spacing, var_4_0.y)
	self.container.anchoredPosition = Vector2(self.container.anchoredPosition.x + (0.5 - self.container.pivot.x) * (var_4_0.x + (self.frontCount - 1) * self.spacing), self.container.anchoredPosition.y + (0.5 - self.container.pivot.y) * var_4_0.y)
end

function CardCarouselRect:_Prepare(arg_5_1)
	arg_5_1.anchorMin = Vector2(0.5, 0.5)
	arg_5_1.anchorMax = Vector2(0.5, 0.5)
	arg_5_1.pivot = Vector2(0.5, 0.5)

	local var_5_0 = arg_5_1:Find(self.shadePath)
	local var_5_1 = var_5_0:GetComponent(typeof(Image))

	var_5_1.raycastTarget = false

	setActive(var_5_0, true)
	var_5_0:SetAsLastSibling()

	local var_5_2 = {
		tf = arg_5_1,
		group = GetOrAddComponent(arg_5_1, typeof(CanvasGroup)),
		shade = var_5_1
	}

	self:_RefreshItemPerspective(var_5_2)

	return var_5_2
end

function CardCarouselRect:_RefreshItemPerspective(arg_6_1)
	if self.sidePerspective == 0 then
		return
	end

	if arg_6_1.perspective then
		arg_6_1.perspective:Refresh()
	else
		arg_6_1.perspective = CardCarouselPerspective.New(arg_6_1.tf, self.perspectiveMaterial)
	end
end

function CardCarouselRect:_RefreshPerspective()
	for iter_7_0, iter_7_1 in ipairs(self.items) do
		self:_RefreshItemPerspective(iter_7_1)
	end
end

function CardCarouselRect:ClearPerspective()
	for iter_8_0, iter_8_1 in ipairs(self.items) do
		if iter_8_1.perspective then
			iter_8_1.perspective:Dispose()

			iter_8_1.perspective = nil
		end
	end
end

function CardCarouselRect:AddItem()
	assert(not self.disposed, "CardCarouselRect has been disposed")
	self:_StopTimer()
	self:_CancelAnimation()

	local var_9_0 = cloneTplTo(self.itemTpl, self.container)

	table.insert(self.items, self:_Prepare(var_9_0))
	self:_RefreshPerspective()
	self:_Render(0)

	if self.running then
		self:_Schedule()
	end

	return var_9_0
end

function CardCarouselRect:_Bounds()
	local var_10_0 = -math.min(self.frontRadius + 1, math.floor((#self.items - 1) / 2))
	local var_10_1 = math.min(self.frontRadius + 1, var_10_0 + #self.items - 1)

	return var_10_0, var_10_0 + #self.items - 1, var_10_1, (var_10_0 + var_10_1) * 0.5
end

function CardCarouselRect:_RenderItem(arg_11_1, arg_11_2, arg_11_3)
	if IsNil(arg_11_1.tf) then
		return
	end

	local var_11_0, var_11_1, var_11_2, var_11_3 = self:_Bounds()
	local var_11_4 = var_0_3(math.abs(arg_11_2 - var_11_3) - self.frontRadius)
	local var_11_5 = 1 + (self.sideScale - 1) * var_11_4
	local var_11_6 = arg_11_2 - var_11_3 < 0 and -1 or 1
	local var_11_7 = var_0_3(math.min(arg_11_2 - var_11_0 + 1, var_11_2 + 1 - arg_11_2))

	arg_11_1.tf.anchoredPosition3D = Vector3((arg_11_2 - var_11_3) * self.spacing, var_11_4 * self.sideOffsetY, 0)
	arg_11_1.tf.localScale = Vector3(var_11_5, var_11_5, 1)
	arg_11_1.tf.localEulerAngles = Vector3(0, -var_11_6 * var_11_4 * self.sideAngleY, var_11_6 * var_11_4 * self.sideAngleZ)
	arg_11_1.group.alpha = var_11_7
	arg_11_1.group.interactable = not arg_11_3 and not self.moving and var_11_7 > 0.99
	arg_11_1.group.blocksRaycasts = arg_11_1.group.interactable
	arg_11_1.shade.color = Color.New(0, 0, 0, var_11_4 * self.sideDarkness)

	if arg_11_1.perspective then
		arg_11_1.perspective:Apply(var_11_6 * var_11_4 * self.sidePerspective)
	end
end

function CardCarouselRect:_Render(arg_12_1)
	if #self.items == 0 then
		return
	end

	local var_12_0, var_12_1 = self:_Bounds()

	for iter_12_0, iter_12_1 in ipairs(self.items) do
		self:_RenderItem(iter_12_1, var_12_0 + iter_12_0 - 1 - arg_12_1, false)
	end

	if self.ghost then
		self:_RenderItem(self.ghost, var_12_1 + 1 - arg_12_1, true)
	end
end

function CardCarouselRect:_DestroyGhost()
	if self.ghost then
		if self.ghost.perspective then
			self.ghost.perspective:Dispose()
		end

		if not IsNil(self.ghost.tf) then
			setActive(self.ghost.tf, false)
			Object.Destroy(go(self.ghost.tf))
		end

		self.ghost = nil
	end
end

function CardCarouselRect:Next()
	if self.disposed or self.moving or #self.items < 2 then
		return false
	end

	if IsNil(self.container) or not go(self.container).activeInHierarchy then
		self:Stop()

		return false
	end

	self:_StopTimer()
	self:_RefreshPerspective()

	local var_14_0, var_14_1, var_14_2 = self:_Bounds()

	if var_14_1 == var_14_2 then
		self.ghost = self:_Prepare(cloneTplTo(self.items[1].tf, self.container))
	end

	self.moving = true

	self:_Render(0)

	self.tweenId = LeanTween.value(go(self.container), 0, 1, self.moveTime):setEase(LeanTweenType.easeInOutSine):setIgnoreTimeScale(true):setOnUpdate(System.Action_float(function(arg_15_0)
		self:_Render(arg_15_0)
	end)):setOnComplete(System.Action(function()
		self.tweenId = nil

		table.insert(self.items, table.remove(self.items, 1))

		self.moving = false

		self:_DestroyGhost()
		self:_Render(0)

		if self.running then
			self:_Schedule()
		end
	end)).id

	return true
end

function CardCarouselRect:_StopTimer()
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function CardCarouselRect:_Schedule()
	self:_StopTimer()

	if not self.running or #self.items < 2 then
		return
	end

	self.timer = Timer.New(function()
		self.timer = nil

		self:Next()
	end, self.interval, 1, false)

	self.timer:Start()
end

function CardCarouselRect:Start()
	assert(not self.disposed, "CardCarouselRect has been disposed")
	self:_RefreshPerspective()

	if self.running then
		return
	end

	self.running = true

	if not self.moving then
		self:_Schedule()
	end
end

function CardCarouselRect:_CancelAnimation()
	if self.tweenId ~= nil then
		LeanTween.cancel(self.tweenId)

		self.tweenId = nil
	end

	self.moving = false

	self:_DestroyGhost()
	self:_Render(0)
end

function CardCarouselRect:Stop()
	self.running = false

	self:_StopTimer()
	self:_CancelAnimation()
end

function CardCarouselRect:Dispose()
	if self.disposed then
		return
	end

	self:Stop()
	self:ClearPerspective()

	self.disposed = true

	for iter_23_0, iter_23_1 in ipairs(self.items) do
		if not IsNil(iter_23_1.tf) then
			setActive(iter_23_1.tf, false)
			Object.Destroy(go(iter_23_1.tf))
		end
	end

	self.items = {}
end

return CardCarouselRect
