function init(self)
	self.model = render.predicate({ "model" }) -- <1>
	self.shield = render.predicate({ "shield" })
	local background = vmath.vector4(
		sys.get_config_number("render.clear_color_red"),
		sys.get_config_number("render.clear_color_green"),
		sys.get_config_number("render.clear_color_blue"), 1)
	self.clear_buffers = {
		[graphics.BUFFER_TYPE_COLOR0_BIT] = background,
		[graphics.BUFFER_TYPE_DEPTH_BIT] = 1,
	}
end

function update(self)
	local width, height = render.get_window_width(), render.get_window_height()
	if width == 0 or height == 0 then return end
	render.set_viewport(0, 0, width, height)
	render.set_depth_mask(true)
	render.clear(self.clear_buffers) -- <2>
	local scene_camera = camera.get_cameras()[1] -- <3>
	if not scene_camera then return end
	render.set_camera(scene_camera, { use_frustum = true })

	render.enable_state(graphics.STATE_DEPTH_TEST)
	render.enable_state(graphics.STATE_CULL_FACE)
	render.set_cull_face(graphics.FACE_TYPE_BACK) -- <4>
	render.draw(self.model) -- <5>

	render.set_depth_mask(false) -- <6>
	render.enable_state(graphics.STATE_BLEND)
	render.set_blend_func(graphics.BLEND_FACTOR_ONE, graphics.BLEND_FACTOR_ONE) -- <7>
	render.draw(self.shield)
	render.disable_state(graphics.STATE_BLEND)
	render.set_depth_mask(true)
end

--[[
1. Select the materials for the solid models and the glowing shield separately.
2. Clear the previous frame’s colors and depths before drawing the scene.
3. Use the same perspective camera for the scene and the pointer ray.
4. Draw front faces so the far side of the shell cannot double the hex grid.
5. The logo and floor write their colors and depths first.
6. Test the shield against those depths while keeping the stored depths intact.
7. Add the shield’s RGB to the existing scene color. Dark areas let the core show through.
]]
