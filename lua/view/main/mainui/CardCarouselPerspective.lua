local CardCarouselPerspective = class("CardCarouselPerspective")

local function var_0_1(arg_1_0, arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
	if IsNil(arg_1_0) then
		return
	end

	local var_1_0 = arg_1_0:GetInstanceID()

	if arg_1_1[var_1_0] then
		return
	end

	arg_1_1[var_1_0] = true

	arg_1_0:SetMatrix("_CardWorldToLocal", arg_1_2)
	arg_1_0:SetMatrix("_CardLocalToWorld", arg_1_3)
	arg_1_0:SetFloat("_CardHalfWidth", arg_1_4)
	arg_1_0:SetFloat("_CardPerspective", arg_1_5)
end

function CardCarouselPerspective:Ctor(arg_2_1, arg_2_2)
	assert(not IsNil(arg_2_2), "CardCarouselPerspective: materialTemplate is nil")

	self.root = arg_2_1
	self.strength = 0
	self.bindings = {}
	self.materials = {}
	self.disposed = false
	self.materialTemplate = arg_2_2

	self:Refresh()

	self.renderHandle = LateUpdateBeat:CreateListener(self.Render, self)

	LateUpdateBeat:AddListener(self.renderHandle)
end

function CardCarouselPerspective:Refresh()
	for iter_3_0, iter_3_1 in ipairs((self.root:GetComponentsInChildren(typeof(UnityEngine.UI.Graphic), true):ToTable())) do
		local var_3_0 = iter_3_1:GetInstanceID()

		if not self.bindings[var_3_0] then
			local var_3_1 = iter_3_1.material:GetInstanceID()
			local var_3_2 = self.materials[var_3_1]

			if not self.materials[var_3_1] then
				var_3_2 = Material.New(self.materialTemplate)

				var_3_2:CopyPropertiesFromMaterial(iter_3_1.material)

				self.materials[var_3_1] = var_3_2
			end

			self.bindings[var_3_0] = {
				graphic = iter_3_1,
				original = iter_3_1.material
			}
			iter_3_1.material = var_3_2
		end
	end
end

function CardCarouselPerspective:Apply(arg_4_1)
	self.strength = arg_4_1
end

function CardCarouselPerspective:Render()
	if self.disposed then
		return
	end

	if IsNil(self.root) then
		self:Dispose()

		return
	end

	if not go(self.root).activeInHierarchy then
		return
	end

	local var_5_0 = self.root.worldToLocalMatrix
	local var_5_1 = {}

	for iter_5_0, iter_5_1 in pairs(self.bindings) do
		if not IsNil(iter_5_1.graphic) and iter_5_1.graphic.isActiveAndEnabled then
			var_0_1(iter_5_1.graphic.material, var_5_1, var_5_0, self.root.localToWorldMatrix, self.root.sizeDelta.x * 0.5, self.strength)
			var_0_1(iter_5_1.graphic.materialForRendering, var_5_1, var_5_0, self.root.localToWorldMatrix, self.root.sizeDelta.x * 0.5, self.strength)

			for iter_5_2 = 0, iter_5_1.graphic.canvasRenderer.popMaterialCount - 1 do
				var_0_1(iter_5_1.graphic.canvasRenderer:GetPopMaterial(iter_5_2), var_5_1, var_5_0, self.root.localToWorldMatrix, self.root.sizeDelta.x * 0.5, self.strength)
			end
		end
	end
end

function CardCarouselPerspective:Dispose()
	if self.disposed then
		return
	end

	self.disposed = true

	if self.renderHandle then
		LateUpdateBeat:RemoveListener(self.renderHandle)

		self.renderHandle = nil
	end

	for iter_6_0, iter_6_1 in pairs(self.bindings) do
		if not IsNil(iter_6_1.graphic) then
			iter_6_1.graphic.material = iter_6_1.original
		end
	end

	for iter_6_2, iter_6_3 in pairs(self.materials) do
		Object.Destroy(iter_6_3)
	end

	self.bindings = {}
	self.materials = {}
end

return CardCarouselPerspective
