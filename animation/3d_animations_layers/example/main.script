local function play_guard(self)
	model.play_anim("#model", "Sword_Idle", go.PLAYBACK_LOOP_FORWARD, { -- <1>
		layer = self.upper_body,
		blend_duration = 0.12,
	})
end

function init(self)
	assert(model.animation_layer, "Skeletal animation layers require Defold 1.14.2 or newer.")
	self.upper_body = model.animation_layer("upper_body", { -- <2>
		order = 1,
		bones = { "spine_03" },
	})

	model.play_anim("#model", "Jog_Fwd_Loop", go.PLAYBACK_LOOP_FORWARD) -- <3>
	play_guard(self)	--<4>
	msg.post(".", "acquire_input_focus") --<5>
end

function on_input(self, action_id, action)
	if action_id == hash("slash") and action.pressed then -- <6>
		model.play_anim("#model", "Sword_Attack", go.PLAYBACK_ONCE_FORWARD, { -- <7>
			layer = self.upper_body,
			blend_duration = 0.08,
		}, play_guard)
	end
end

function final(self)
	if self.upper_body then
		model.destroy_animation_layer(self.upper_body) -- <8>
	end
end

--[[
1. Helper function to play the `Sword_Idle` animation on the upper body with a smoothing blend duration.
2. Start at the chest so the head and arms follow the sword clips while the run controls the lower spine.
3. Start the run on the whole skeleton before applying the guard pose over it.
4. Use the helper function to play the `Sword_Idle` animation at start.
5. Acquire input focus.
6. When the player presses the mouse button, touches the screen or presses Space key:
7. Play one `Sword_Attack` animation on the same layer and call the helper function `play_guard` when it is finished.
8. Release the layer definition when the character is removed.
--]]
