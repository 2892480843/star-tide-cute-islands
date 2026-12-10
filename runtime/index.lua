local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Net = CS.DouyinNetService
local world = require("runtime.phase2").start()
local altar = require("runtime.phase4").start(world)
local timer, social
local stopped = false

local function on_disconnect()
    world.connection_interrupted, world.connected = true, false
    world:interrupt_controls()
    altar:interrupt_camera()
    if altar.flight then pcall(altar.flight.suspend, altar.flight, altar.flight.actor) end
    if social then social:guard(function() social:disconnect() end) end
end

local function on_reconnect()
    world.connection_interrupted = false
end

local function teardown()
    if stopped then return end
    stopped = true
    if timer then pcall(clearInterval, timer) end
    pcall(function() Net.onDisconnect:RemoveListener(on_disconnect) end)
    pcall(function() Net.onReconnect:RemoveListener(on_reconnect) end)
    world:shutdown()
    altar:shutdown()
    if social then social:shutdown() end
    Lifetime.dispose()
end

social = require("runtime.phase5").start(world, altar, teardown)
Net.onDisconnect:AddListener(on_disconnect)
Net.onReconnect:AddListener(on_reconnect)
timer = setInterval(function()
    if stopped then return end
    if world.world.root and not Lifetime.alive(world.world.root) then teardown(); return end
    local now, focused = U.Time.realtimeSinceStartup, U.Application.isFocused
    local ok, actor = pcall(world.world.local_actor, world.world)
    if not ok then actor = nil end
    world:guard(function() world:update(now, actor, focused) end)
    altar:guard(function() altar:update(now, actor, focused) end)
    social:guard(function() social:update(now, actor, focused) end)
end, 33)
