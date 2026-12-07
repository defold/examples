function init(self)
	msg.post(".", "acquire_input_focus") --<1>
	self.box = gui.get_node("box") --<2>
	self.position = -0.15 --<3>
	self.flash = 0 --<4>
end

function update(self, dt)
	self.position = (self.position + 0.15 + 0.3 * dt) % 1.3 - 0.15 --<5>
	gui.set(self.box, "highlight", vmath.vector4(self.position, 0, 0, 0)) --<6>

	if self.flash > 0 then
		self.flash = math.max(0, self.flash - dt / 0.6) --<7>
		gui.set(self.box, "damage_flash", vmath.vector4(self.flash, 0, 0, 0)) --<8>
	end
end

function on_input(self, action_id, action)
	if action_id == hash("damage") and action.pressed
	and gui.pick_node(self.box, action.x, action.y) then --<9>
		self.flash = 1 --<10>
		gui.set(self.box, "damage_flash", vmath.vector4(self.flash, 0, 0, 0)) --<11>
		return true
	end
end

--[[
First, in init:
1. Receive input in this GUI script.
2. Get the box node.
3. Start the highlight just outside the left edge.
4. Start without a damage flash.

Each frame, in update:
5. Move the highlight across 30% of the box per second. Wrap after it leaves the right edge.
6. Pass the highlight position to the box's material constant.
7. Fade an active flash from 1 to 0 over 0.6 seconds.
8. Pass the fading flash strength to the material constant.

Then, on input:
9. Check for a press inside the box.
10. Start or restart the flash at full strength.
11. Set the material constant immediately so the box flashes red.
]]
