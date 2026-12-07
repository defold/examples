-- Distances in pixels
local COLUMNS = 90
local SPACING = 3
local CENTER = vmath.vector3(360, 350, 0)

-- Angular speed in radians per second
local ROTATION_SPEED = math.rad(15)

local COLORS = {
	vmath.vector4(0.35, 0.80, 0.88, 1),
	vmath.vector4(0.98, 0.70, 0.38, 1),
	vmath.vector4(0.71, 0.82, 0.47, 1),
	vmath.vector4(0.85, 0.58, 0.69, 1),
}

-- Spawn a grid of boxes
local function start_position(index, count)
	local column = (index - 1) % COLUMNS
	local row = math.floor((index - 1) / COLUMNS)
	local rows = math.ceil(count / COLUMNS)
	return CENTER + vmath.vector3(
		(column - (COLUMNS - 1) / 2) * SPACING,
		(row - (rows - 1) / 2) * SPACING, 0)
end

-- Keep the live ids so trigger messages can count and delete each box once.
local function spawn_boxes(self)
	for i = 1, self.box_count do
		local id = factory.create("#box_factory", start_position(i, self.box_count))
		go.set(msg.url(nil, id, "sprite"), "tint", COLORS[(i - 1) % #COLORS + 1])
		self.boxes[id] = true
	end
	msg.post("/info#gui", "simulation_started", { count = self.box_count })
end

-- Replace the surviving boxes with the count requested by the GUI.
local function reset(self, count)
	for id in pairs(self.boxes) do
		go.delete(id)
	end
	self.boxes = {}
	self.box_count = count
	self.angle = 0
	self.rotation = vmath.quat()
	self.rotation_changed = false
	go.set_rotation(self.rotation, "/container")
	go.set("/container#collisionobject", "angular_velocity", vmath.vector3(0, 0, ROTATION_SPEED))
	self.fallen = 0
	self.reported_fallen = 0
	-- Deletion finishes at the end of this frame. Spawn after those slots are free.
	timer.delay(0, false, spawn_boxes)
end

function init(self)
	self.boxes = {}
end

function update(self, dt)
	if self.pending_count then
		reset(self, self.pending_count)
		self.pending_count = nil
	elseif self.rotation_changed then
		-- Fixed physics steps run before update. Show the angle they reached.
		go.set_rotation(self.rotation, "/container")
		self.rotation_changed = false
	end
	-- Send one count update even when several boxes enter the collector together.
	if self.fallen ~= self.reported_fallen then
		msg.post("/info#gui", "fallen_changed", { count = self.fallen })
		self.reported_fallen = self.fallen
	end
end

-- Start each step at the previous angle. Box2D then advances it using angular velocity.
-- Tracking the same angle in Lua avoids raw body access, which disables event buffers.
function fixed_update(self, dt)
	if self.rotation then
		go.set_rotation(self.rotation, "/container")
		self.angle = (self.angle + ROTATION_SPEED * dt) % (2 * math.pi)
		self.rotation = vmath.quat_rotation_z(self.angle)
		self.rotation_changed = true
	end
end

-- Only entering the collector counts. Remove the id before deferred deletion.
function on_message(self, message_id, message, sender)
	if message_id == hash("reset_simulation") then
		self.pending_count = math.max(1000, math.min(6000, math.floor(message.count / 1000) * 1000))
	elseif message_id == hash("trigger_response") and message.enter and self.boxes[message.other_id] then
		self.boxes[message.other_id] = nil
		go.delete(message.other_id)
		self.fallen = self.fallen + 1
	end
end

