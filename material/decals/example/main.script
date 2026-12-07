local WIDTH = sys.get_config_number("display.width") -- <1>
local HEIGHT = sys.get_config_number("display.height")

local UP = vmath.vector3(0, 1, 0) -- <2>
local DRAG_SPEED = 0.4 -- <3>
local MODEL_OFFSET = vmath.matrix4_translation(vmath.vector3(0, -2, 0)) -- <4>
local CAMERA_OBJECT_URL = "/camera"

local function place_sticker(x, y) -- <5>
	local projection = camera.get_projection(msg.url("/camera#camera")) -- <6>
	local screen_x = 2 * x / WIDTH - 1 -- <7>
	local screen_y = 2 * y / HEIGHT - 1
	local ray = vmath.vector3(screen_x / projection.m00, screen_y / projection.m11, -1) -- <8>
	local distance = go.get_position(CAMERA_OBJECT_URL).z / go.get_scale().x -- <9>
	local center = vmath.vector3(ray.x * distance, ray.y * distance, 0) -- <10>
	local stamp = vmath.matrix4_look_at(center, center + ray, UP) -- <11>
	local rotation = vmath.matrix4_quat(go.get_rotation()) -- <12>
	local model_to_projector_matrix = stamp * rotation * MODEL_OFFSET -- <13>
	go.set("#model", "model_to_projector", model_to_projector_matrix) -- <14>
end

local function rotate(self) -- <15>
	local yaw = vmath.quat_rotation_y(math.rad(self.yaw))
	local pitch = vmath.quat_rotation_x(math.rad(self.pitch))
	go.set_rotation(yaw * pitch) -- <16>
end

function init(self)
	msg.post(".", "acquire_input_focus") -- <17>
	self.yaw = -30 -- <18>
	self.pitch = 0
	rotate(self)
	go.set("#model", "model_to_projector", MODEL_OFFSET) -- <19>
end

function on_input(self, id, action)
	if id == hash("touch") then -- <20>
		if action.pressed then
			self.drag_x, self.drag_y = action.x, action.y -- <21>
		elseif action.released then
			self.drag_x = nil -- <22>
		end
	elseif id == hash("move_decal") then -- <23>
		if action.released then
			self.moving = false
			model.play_anim("#model", "Walk", go.PLAYBACK_LOOP_FORWARD) -- <24>
		elseif action.pressed then
			self.moving = true
			model.play_anim("#model", "0.Targeting Pose", go.PLAYBACK_LOOP_FORWARD) -- <25>
			place_sticker(action.x, action.y) -- <26>
		end
	elseif id == nil and action.x then -- <27>
		if self.moving then
			place_sticker(action.x, action.y) -- <26>
		elseif self.drag_x then
			self.yaw = self.yaw + (action.x - self.drag_x) * DRAG_SPEED -- <28>
			local pitch = self.pitch - (action.y - self.drag_y) * DRAG_SPEED
			self.pitch = math.max(-90, math.min(90, pitch)) -- <29>
			self.drag_x, self.drag_y = action.x, action.y -- <30>
			rotate(self)
		end
	elseif (id == hash("zoom_in") or id == hash("zoom_out")) and action.pressed then -- <31>
		local step = id == hash("zoom_in") and -0.6 or 0.6 -- <32>
		local distance = go.get_position(CAMERA_OBJECT_URL).z + step
		distance = math.max(2.4, math.min(12, distance)) -- <33>
		go.set_position(vmath.vector3(0, 0, distance), CAMERA_OBJECT_URL)
	end
end

--[[
1. Read the display width and height configured in game.project.
2. The Y axis points toward the top of the stamp, perpendicular to the surface.
3. Dragging rotates the character by this many degrees per pixel.
4. Move points down by the model component's Y offset in the collection.
5. Place the stamp at the pointer position (x, y), perpendicular to the axis of the camera looking at the model.
6. Read the perspective camera's projection matrix.
7. Normalize the screen coordinates. Both are 0 at the center. The right and top edges have a value of 1.
8. The ray points from the camera through the clicked point on screen. The projection matrix's m00 and m11 account for field of view and aspect ratio.
9. Calculate the camera distance in model units.
10. Calculate the stamp's center on the character's plane.
11. Point the stamp along the ray.
12. Include the current rotation of the character.
13. Calculate the matrix that transforms model points into positions relative to the stamp. Multiplication works from right to left.
	Rotation accounts for the character's rotation, and stamp accounts for the stamp position. The offset places the model origin below the rotation pivot.
14. Pass the matrix to the shader.
15. Apply horizontal rotation (yaw) and vertical tilt (pitch). Angles are in degrees.
16. Turn the character around its pivot.
17. Request mouse and touch events.
18. Start with the character turned and tilted by these angles in degrees.
19. Place the initial stamp on the torso.
20. If left mouse button or touch is used:
21. Save the starting position for rotation.
22. A missing starting position means the rotation has ended.
23. If right mouse button is used:
24. Resume walking when the button is released. The marked surface carries the logo.
25. Kenney includes a still pose in walk.glb.
26. Clicking also places the logo. During a drag, the stamp follows the mouse.
27. If Pointer movement is detected between pressing and releasing:
28. Horizontal dragging turns the character around Y.
29. Stop the tilt at vertical.
30. Calculate the next movement from this pointer position.
31. If scroll is used:
32. Each scroll step moves the camera closer or farther away.
33. The allowed camera distance from the character.
--]]
