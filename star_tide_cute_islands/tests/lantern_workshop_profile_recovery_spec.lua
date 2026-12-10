local Registry = require("config.world_registry")
require("modules.plaza_craft_and_claw")

for _,name in ipairs({"lifetime", "star_cat_claw", "wish_lantern_stage", "cat_bell_puzzle", "star_sea_fishing",
    "stargazing_altar", "stargazing_badge_routes"}) do
    package.loaded["runtime."..name] = {}
end

local function noop() end
package.loaded["official.core.runtime_scope"] = { from=function() return {} end }
package.loaded["official.core.logger"] = { create=function() return { warnOnce=noop } end }
package.loaded["runtime.lantern_workshop_ui"] = {
    new=function() return { expire_notice=noop, prompt_at_forge=noop, notify=noop } end,
}

local pickup_id
for _,spec in ipairs(Registry.collect_points) do
    if spec.item == "mat_starsand" then pickup_id=spec.id; break end
end
assert(pickup_id)

local function setup(mode,preview)
    local pickup_visible = true
    local pickup = {
        position={x=0,y=0,z=0},
        Find=function(_,name)
            if name=="material_pickup" then return {gameObject={SetActive=function(_,active) pickup_visible=active end}} end
        end,
    }
    local anchors = { Find=function(_,name)
        if name=="craft_station/百工炼灯坊" then return {position={x=30,y=0,z=0}} end
        if name==pickup_id then return pickup end
    end }
    self = { transform={Find=function(_,name) if name=="world_anchors" then return anchors end end} }
    local time = { realtimeSinceStartup=0 }
    local actor = { isLocal=true, position=pickup.position, IsGrounded=function() return true end }
    local player = { playerOpenID="qa_cloud_account" }
    CS = {
        UnityEngine={ Time=time, Application={isEditor=preview,platform=1,isFocused=true}, RuntimePlatform={WebGLPlayer=2} },
        DouyinActorService={GetLocalActor=function() return actor end},
        DouyinPlayerService={GetLocalPlayer=function() return player end},
    }
    local run = {
        mode=mode, reads=0, writes=0,
        stored={player_id=player.playerOpenID, inventory_map={mat_starsand=9}},
    }
    local pending, encoded
    DouyinNetService = { isNetworkSettled=true }
    DouyinDataService = { GetDataStore=function()
        return 0,{
            GetData=function()
                run.reads=run.reads+1
                if run.mode=="paused" then return coroutine.yield() end
                if run.mode=="failed" then return -10015 end
                return 0,run.stored
            end,
            UpdateData=function(_,_,update)
                assert(update(run.stored)=="encoded-profile")
                run.stored=assert(encoded)
                run.writes=run.writes+1
                return 0
            end,
        }
    end }
    dkjson = { encode=function(profile) encoded=profile; return "encoded-profile" end }
    local function resume(request,...)
        local ok, reason = coroutine.resume(request,...)
        assert(ok,reason)
    end
    DATASTORE = function(action)
        local request=coroutine.create(action)
        resume(request)
        if coroutine.status(request)=="suspended" then pending=request end
    end
    function run.finish_stale_read()
        resume(assert(pending),0,{player_id=player.playerOpenID,inventory_map={mat_starsand=2}})
    end
    function run.tick(at) time.realtimeSinceStartup=at; Update() end
    function run.assert_waiting()
        assert(GetWorkshopSnapshot()==nil, "a failed live read must not expose a temporary playable inventory")
        assert(pickup_visible and run.writes==0, "waiting for the cloud profile must leave the pickup available")
    end
    dofile("runtime/lantern_workshop.lua")
    Start()
    return run
end

local delayed = setup("paused",false)
delayed.tick(0)
delayed.tick(6.1)
delayed.assert_waiting()
delayed.mode="ready"
delayed.finish_stale_read()
delayed.tick(8.9)
delayed.assert_waiting()
assert(delayed.reads==1,"do not retry before the backoff ends")
delayed.tick(9.2)
local loaded=assert(GetWorkshopSnapshot())
assert(delayed.reads==2 and loaded.persistent and loaded.inventory.mat_starsand==10,
    "resume collection using the recovered cloud inventory")
delayed.tick(9.8)
assert(delayed.writes==1 and delayed.stored.inventory_map.mat_starsand==10 and delayed.stored.save_revision==1,
    "collection after recovery must be saved")

local failed = setup("failed",false)
failed.tick(0)
failed.tick(1)
failed.assert_waiting()
assert(failed.reads==1,"an immediate read error must also respect the backoff")
failed.mode="ready"
failed.tick(3.1)
assert(failed.reads==2 and GetWorkshopSnapshot().persistent,"retry an immediate read error")

local preview = setup("failed",true)
preview.tick(0)
local offline=assert(GetWorkshopSnapshot())
assert(not offline.persistent and offline.inventory.mat_starsand==1,"offline editor preview should still allow collection")
assert(preview.writes==0)
print("Cloud profile timeout, write after retry, and offline preview passed.")
