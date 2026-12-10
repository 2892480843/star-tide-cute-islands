package.path = "./?.lua;../?.lua;" .. package.path

local registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local checks = 0
local function check(value, message)
    checks = checks + 1
    assert(value, message)
end

local function vector(x, y, z) return {x = x, y = y, z = z} end
local rotation = setmetatable({}, {__mul = function(a) return a end})

local function node(name, position, children)
    local item = {name = name, position = position, localPosition = position,
        localRotation = rotation, localScale = vector(1, 1, 1), childCount = #(children or {})}
    item.gameObject = {transform = item, SetActive = function(self, value) self.active = value end}
    function item:GetChild(index) return children[index + 1] end
    function item:Find(id)
        for _, child in ipairs(children or {}) do if child.name == id then return child end end
    end
    return item
end

local yaw, shooting = 52, false
CS = {
    UnityEngine = {Vector3 = vector, Quaternion = {identity = rotation, Euler = function() return rotation end},
        Time = {realtimeSinceStartup = 0}, Object = {
            Instantiate = function() return node("bobber", vector(0, 0, 0)).gameObject end,
            Destroy = function(object) object.destroyed = true end,
        }},
    DouyinCameraService = {GetYaw = function() return yaw end, SetYaw = function(value) yaw = value end,
        IsPhotographMode = function() return shooting end},
}
package.loaded["official.core.logger"] = {create = function() return {warnOnce = function() end} end}
package.loaded["runtime.star_sea_fishing_view"] = {new = function(_, actions)
    local view = {actions = actions}
    function view:entry(state) self.prompt = state end
    function view:open() self.panel = true return true end
    function view:close() self.panel = false end
    function view:render() return not self.fail_render end
    function view:held() return false end
    function view:show_catalog(entries) self.entries = entries return true end
    return view
end}

local Runtime = require("runtime.star_sea_fishing")

local function client(index)
    local player = {profile = PlayerState.new("fisher-" .. index), writes = 0, notices = 0}
    player.actor = {isLocal = true, actorID = index, position = vector(0, 0, 0), speed = 5, jumpHeight = 2}
    function player.actor:IsGrounded() return true end
    function player.actor:CanMove() return not self.locked end
    function player.actor:Teleport(position, angle)
        self.position, self.angle = position, angle
    end
    local spots = {}
    for i, name in ipairs(registry.fishing_spots) do spots[i] = node(name, vector((i - 1) * 6, 0, 0)) end
    local whale = node("fish_galaxy_whale", vector(0, 2, 0))
    local station = node("dock", vector(0, 0, 0), {node("aquarium_fish", vector(0, 0, 0), {whale}),
        node("fishing_bobber", vector(1, 0, 0))})
    local base = {notify = function() player.notices = player.notices + 1 end}
    function player:lock()
        self.actor.locked, self.actor.speed, self.actor.jumpHeight = true, 0, 0
        return true
    end
    function player:release()
        self.actor.locked, self.actor.speed, self.actor.jumpHeight = false, 5, 2
        return true
    end
    player.runtime = Runtime.new(node("anchors", vector(0, 0, 0), spots), station, base, {
        actor = function() return player.actor end,
        available = function() return true end,
        profile = function() return player.profile, true end,
        lock = function() return player:lock() end,
        release = function() return player:release() end,
        changed = function() player.writes = player.writes + 1 end,
        record_badge = function() player.badge = true end,
    })
    return player
end

local alice, bob = client(1), client(2)
local a, b = alice.runtime, bob.runtime
alice.actor.position = vector(0, 0, 2.51)
a:update(alice.actor, 0, false)
check(not a.view.prompt, "outside the fishing prompt radius")
alice.actor.position = vector(0, 0, 2.5)
a:update(alice.actor, .01, false)
check(a.view.prompt, "shows prompt at 2.5 meters")
a.view.actions.begin(.02)
b.view.actions.begin(.02)
check(a.session and b.session and alice.actor.locked and bob.actor.locked, "both players can use the same spot")
check(alice.actor.angle == rotation and alice.actor.position.z == 0, "faces the water at the fixed spot")

local random = math.random
math.random = function() return 1 end
a.view.actions.cast(.2)
b.view.actions.cast(.2)
check(a.session.round.bite_at == 3.2 and a.bobber and b.bobber, "both players cast separate bobbers")
local retired = b.bobber
b.view.actions.exit(.4)
check(retired.destroyed and not b.session and not bob.actor.locked, "exit clears the bobber and unlocks Bob")
check(a.session and alice.actor.locked, "exiting leaves Alice's round active")
for frame = 1, 220 do
    local now = .4 + frame * .05
    a:update(alice.actor, now, false)
    if not a.session then break end
    local round = a.session.round
    if round.phase == "reeling" and round.tension < .47 then a.view.actions.tap(now) end
end
math.random = random

check(a:snapshot().result and a:snapshot().result.id == "fish_galaxy_whale", "reeling settles the caught whale")
check(not alice.actor.locked and alice.actor.speed == 5 and alice.actor.jumpHeight == 2, "catch immediately restores the actor")
check(alice.profile.total_fish == 1 and alice.writes == 1 and alice.badge, "credits fish, save and whale badge")
check(a:snapshot().displayed == 1 and b:snapshot().displayed == 0, "aquarium reveals only the player's discovery")
check(bob.profile.total_fish == 0 and bob.writes == 0, "another player's exit changes no balance or codex")

a.view.actions.begin(14)
a:update(alice.actor, 14.1, true)
check(not a.session and not alice.actor.locked, "suspension interrupts the round")
a.view.actions.begin(15)
a.view.fail_render = true
a:update(alice.actor, 15.1, false)
check(not a.session and not alice.actor.locked, "invalidated UI immediately restores movement")
a.view.fail_render = false
a.view.actions.begin(16)
shooting = true
a:update(alice.actor, 16.1, false)
check(not a.session and not alice.actor.locked, "photography mode releases fishing controls")

print("Star sea fishing runtime checks passed: " .. checks)
