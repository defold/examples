local MAX_HITS = 6 -- <1>
local HIT_DAMAGE = 0.12 -- <2>
local LOGO_ROTATION_SPEED = math.rad(40) -- <3>

local SHIELD_GROUPS = { hash("shield") } -- <4>

local SHIELD_MODEL = "#model"	--<5>
local SHIELD_GO = "/shield"
local CAMERA = "/camera#camera"
local CORE_GO = "/core"

local SHIELD_STATE = "shield_state" -- <6>
local SHIELD_REVEAL = "shield_state.x"
local SHIELD_LIFE = "shield_state.y"
local SHIELD_DISSOLVE_VARIANT = "shield_state.z"

local SPHERE_NODE_INVERSE = vmath.quat_rotation_x(math.rad(-90)) -- <7>

local function set_shield_visible(self, visible)
	self.shield_visible = visible -- <8>

	local shield_state = go.get(SHIELD_MODEL, SHIELD_STATE)

	if visible and shield_state.x <= 0.001 then -- <9>
		local next_variant = (shield_state.z + 0.6180339) % 1 -- <10>
		go.set(SHIELD_MODEL, SHIELD_DISSOLVE_VARIANT, next_variant)
	end

	go.cancel_animations(SHIELD_MODEL, SHIELD_REVEAL) -- <11>
	go.animate( -- <12>
		SHIELD_MODEL,
		SHIELD_REVEAL,
		go.PLAYBACK_ONCE_FORWARD,
		visible and 1 or 0,
		visible and go.EASING_OUTQUAD or go.EASING_INQUAD,
		visible and 1.6 or 0.9
	)
end

local function hit_shield(self, screen_x, screen_y)
	local camera_url = msg.url(CAMERA)
	local ray_from = camera.screen_xy_to_world(screen_x, screen_y, camera_url) -- <13>
	local ray_to = camera.screen_to_world(vmath.vector3(screen_x, screen_y, camera.get_far_z(camera_url)), camera_url) -- <14>
	local hit = physics.raycast(ray_from, ray_to, SHIELD_GROUPS) -- <15>
	if not hit then return end -- <16>

	local local_hit = go.world_to_local_position(hit.position, SHIELD_GO) -- <17>
	local_hit = vmath.rotate(SPHERE_NODE_INVERSE, local_hit) -- <18>

	self.hit_slot = self.hit_slot % MAX_HITS + 1 -- <19>
	local ripple = vmath.vector4(local_hit.x, local_hit.y, local_hit.z, self.elapsed) -- <20>
	go.set(SHIELD_MODEL, "hits", ripple, { index = self.hit_slot }) -- <21>

	local life = math.max(0, go.get(SHIELD_MODEL, SHIELD_LIFE) - HIT_DAMAGE) -- <22>
	go.set(SHIELD_MODEL, SHIELD_LIFE, life) -- <23>
	go.animate(SHIELD_MODEL, SHIELD_LIFE, go.PLAYBACK_ONCE_FORWARD, 1, go.EASING_INOUTSINE, 7) -- <24>
end

function init(self)
	msg.post(".", "acquire_input_focus") -- <25>

	self.elapsed = 0 -- <26>
	self.logo_start_rotation = go.get_rotation(CORE_GO) -- <27>
	self.hit_slot = 0 -- <28>

	go.set(SHIELD_MODEL, SHIELD_REVEAL, 0) -- <29>
	set_shield_visible(self, true)
end

function update(self, dt)
	self.elapsed = self.elapsed + dt -- <30>

	local spin = vmath.quat_rotation_y(self.elapsed * LOGO_ROTATION_SPEED) -- <31>
	go.set_rotation(self.logo_start_rotation * spin, CORE_GO)
end

local POINTER = hash("hit") -- <32>
local TOGGLE_SHIELD = hash("energy_shield_toggle")

function on_input(self, action_id, action)
	if action_id == POINTER and action.released and self.shield_visible then -- <33>
		hit_shield(self, action.screen_x, action.screen_y)
	elseif action_id == TOGGLE_SHIELD and action.pressed then -- <34>
		set_shield_visible(self, not self.shield_visible)
	end
end

--[[
Settings and material properties
1. Maximum ripples that appear on hit. This must be the same as MAX_HITS in shield.fp.
2. Life ranges from 0 to 1. When you hit the shield a small amount of health is removed.
3. Speed of the rotation animation of the logo model in degrees per second.
4. Constant for the shield group - we only test collision objects in the shield group when looking for a raycast hit.
5. Constants with URL addresses.

6. We have for variables needed for shield shader, so we put them in a vector4. These property names help access given vector places. X is for revealing the shell, Y sets its life color, and Z selects a different dissolve pattern.
7. The built-in sphere mesh is turned 90 degrees around X inside its model, so we need the opposite turn to align physics hits with the shader’s mesh coordinates.

set_shield_visible helper function:
8. Remember the target visibility so we can hit the shield only while it is visible.
9. Choose a different noise pattern only when showing an almost fully hidden shield. This keeps the pattern steady even if you reverse the effect halfway through.
10. Advance the noise offset and wrap it into the range from 0 up to 1. Sending it to Z changes where the next patches appear.
11. Stop the previous reveal animation at its current value.
12. Animate X to 1 to reveal the shell over 1.6 seconds, or to 0 to dissolve it over 0.9 seconds.

hit_shield helper function:
13. Find the point under the pointer on the camera’s near plane. This is the start of the ray in world coordinates.
14. Use the same screen pixel at the far plane to find the other end. The line between these points runs through the scene under the pointer.
15. Find the nearest point where that ray crosses the shield collider.
16. Stop here if the pointer missed the sphere.
17. Convert the world-space contact point to the shield game object’s coordinates. This accounts for its position, rotation and scale.
18. Undo the mesh’s own turn so the shader draws the ring on the side you touched.
19. Cycle through slots 1 to 6. When all six have been used, overwrite the oldest hit.
20. Pack the mesh-local contact point into XYZ and the start time in seconds into W.
21. Send the hit to its slot in the shader. The other five slots keep their values.
22. Read life from the model while it is recovering. Subtract damage from that current value and clamp the result at zero.
23. Apply the lower life immediately. On hit, the shell shifts toward its damage color.
24. Recover life back to full over time. Another hit will interrupt this recovery.

init:
25. Request input focus so the controller receives mouse, touch and keyboard events.
26. Start the clock used to time hits and spin the logo.
27. Save the tilt set on the core in the collection so it can spin around its own tilted axis.
28. Start at zero, so the first release action will write to slot 1.
29. Start fully hidden and begin the reveal immediately.

update:
30. Add the seconds since the previous frame to the clock used for hit timestamps and the logo’s rotation.
31. Multiply elapsed seconds by the rotation speed to get the angle. Combine that Y rotation with the core’s original tilt.

on_input:
32. Pre-hash the action ids. These hashes match the input bindings for a click or tap on the shield and for the Space key.
33. Cast the ray through the release position of the left mouse button or finger, wherever the press began.
34. Toggle once when Space is pressed. Pass the opposite visibility to start the reveal or dissolve.
]]
