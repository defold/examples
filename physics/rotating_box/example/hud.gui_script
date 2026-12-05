-- Counts change in steps of 1,000. The target only takes effect on reset.
local MIN_BOXES = 1000
local MAX_BOXES = 5000
local BOX_STEP = 1000
local SAMPLE_SECONDS = 0.5

local NORMAL_SCALE = vmath.vector3(1)
local HOVER_SCALE = vmath.vector3(1.05, 1.05, 1)
local PRESSED_SCALE = vmath.vector3(0.95, 0.95, 1)

-- Pick at the normal size so scaling does not change the clickable area.
local function button_at(self, x, y)
	for _, button in ipairs(self.buttons) do
		local scale = gui.get_scale(button)
		gui.set_scale(button, NORMAL_SCALE)
		local inside = gui.pick_node(button, x, y)
		gui.set_scale(button, scale)
		if inside then return button end
	end
end

-- A held press takes priority over hover. Releasing restores the current hover size.
local function show_buttons(self)
	for _, button in ipairs(self.buttons) do
		local scale = self.hovered == button and HOVER_SCALE or NORMAL_SCALE
		for _, pressed in pairs(self.pressed) do
			if pressed == button then scale = PRESSED_SCALE end
		end
		gui.set_scale(button, scale)
	end
end

-- Keep the target visible and dim buttons when their limit is reached.
local function show_target(self)
	gui.set_text(self.target_node, "Target: " .. self.target)
	gui.set_alpha(self.decrease, self.target > MIN_BOXES and 1 or 0.35)
	gui.set_alpha(self.increase, self.target < MAX_BOXES and 1 or 0.35)
end

-- Wait for the simulation to confirm spawning before changing the active count.
local function reset_simulation(self)
	if self.reset_pending then return end
	self.reset_pending = true
	msg.post("/controller#script", "reset_simulation", { count = self.target })
end

-- Apply the action once, when the button is pressed.
local function press(self, button)
	if button == self.decrease then
		self.target = math.max(MIN_BOXES, self.target - BOX_STEP)
		show_target(self)
	elseif button == self.increase then
		self.target = math.min(MAX_BOXES, self.target + BOX_STEP)
		show_target(self)
	elseif button == self.reset_button then
		reset_simulation(self)
	end
end

function init(self)
	msg.post(".", "acquire_input_focus")
	self.total = gui.get_node("total")
	self.fallen = gui.get_node("fallen")
	self.frame_time = gui.get_node("frame_time")
	self.target_node = gui.get_node("target")
	self.decrease = gui.get_node("decrease")
	self.increase = gui.get_node("increase")
	self.reset_button = gui.get_node("reset")
	self.buttons = { self.decrease, self.increase, self.reset_button }
	self.pressed = {}
	self.target = 3000
	self.sample_time = 0
	self.sample_frames = 0
	show_target(self)
	reset_simulation(self)
end

-- Measure real frame intervals, including physics, rendering and frame pacing.
function update(self, dt)
	local now = socket.gettime()
	if self.previous_time then
		local elapsed = now - self.previous_time
		if elapsed > 0 then
			self.sample_time = self.sample_time + elapsed
			self.sample_frames = self.sample_frames + 1
		else
			self.sample_time = 0
			self.sample_frames = 0
		end
		if self.sample_time >= SAMPLE_SECONDS then
			gui.set_text(self.frame_time, string.format("%.2f ms / frame", 1000 * self.sample_time / self.sample_frames))
			self.sample_time = 0
			self.sample_frames = 0
		end
	end
	self.previous_time = now
end

function on_message(self, message_id, message, sender)
	if message_id == hash("simulation_started") then
		gui.set_text(self.total, message.count .. " boxes")
		gui.set_text(self.fallen, "0 fallen")
		gui.set_text(self.frame_time, "Measuring...")
		self.previous_time = nil
		self.sample_time = 0
		self.sample_frames = 0
		self.reset_pending = false
	elseif message_id == hash("fallen_changed") then
		gui.set_text(self.fallen, message.count .. " fallen")
	end
end

function on_input(self, action_id, action)
	if action_id == nil or action_id == hash("click") then
		self.hovered = button_at(self, action.x, action.y)
		if action.pressed then
			self.pressed.mouse = self.hovered
			press(self, self.hovered)
		elseif action.released then
			self.pressed.mouse = nil
		end
	elseif action_id == hash("touch") then
		self.hovered = nil
		for _, touch in ipairs(action.touch or {}) do
			if touch.pressed then
				self.pressed[touch.id] = button_at(self, touch.x, touch.y)
				press(self, self.pressed[touch.id])
			elseif touch.released then
				self.pressed[touch.id] = nil
			end
		end
	elseif action_id == hash("reset") then
		if action.pressed then
			self.pressed.keyboard = self.reset_button
			reset_simulation(self)
		elseif action.released then
			self.pressed.keyboard = nil
		end
	end
	show_buttons(self)
end
