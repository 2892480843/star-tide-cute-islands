local Registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Plaza = require("modules.plaza_craft_and_claw")

local rules = Registry.gameplay.craft
local sand, crystal, badge = "mat_starsand", "mat_cloud_sugar", "badge_craft_lantern"
local assertions = 0
local function equal(actual, expected)
    assert(actual == expected, ("expected %s, received %s"):format(tostring(expected),tostring(actual)))
    assertions = assertions + 1
end
local function player(id, amount)
    local profile = PlayerState.new(id)
    profile.inventory_map[sand] = amount or 0
    return profile, Plaza.new(profile)
end

local first, a = player("first")
equal(select(2,a:begin(0)), "missing_materials")
equal(a:view(0), nil)
for _=1,3 do equal(a:collect(sand),true) end
equal(first.quest_step,2)
equal(first.inventory_map.coin_star,0)
equal(a:begin(0),true)
equal(a:toggle_auxiliary(crystal,0),false)
equal(a:collect(crystal),true)
equal(a:toggle_auxiliary(crystal,0),true)
equal(a:view(0).perfect_width,rules.perfect_width*1.35)
equal(Plaza.score_at(.579,rules.perfect_width),1)
equal(Plaza.score_at(.579,a:view(0).perfect_width),2)
equal(Plaza.score_at(.05,a:view(0).perfect_width),0)
equal(a:toggle_auxiliary(crystal,0),true)
equal(a:view(0).perfect_width,rules.perfect_width)
equal(a:toggle_auxiliary(crystal,0),true)
local mid = rules.sweep_seconds/2
a:tap(mid)
a:tap(mid+.05)
equal(a:view(mid+.05).remaining,2)
equal(a:toggle_auxiliary(crystal,mid+.06),false)
a:tap(mid+rules.sweep_seconds)
local result=a:tap(mid+rules.sweep_seconds*2)
equal(result.grade,"ssr")
equal(result.score,6)
equal(result.item,badge)
equal(first.badges[badge],true)
equal(first.codex[badge],true)
equal(first.inventory_map[sand],0)
equal(first.inventory_map[crystal],0)
equal(first.quest_step,3)
equal(a:finish("completed"),nil)

local second,b=player("second",24)
local other,c=player("other",6)
equal(c:begin(0),true)
equal(b:begin(0),true)
equal(c:view(0).remaining,3)
equal(b:finish("exited").reason,"exited")
equal(second.inventory_map[sand],24)
equal(second.crafts_without_badge,0)
equal(c:view(0).remaining,3)
equal(c:finish("interrupted").reason,"interrupted")
equal(other.inventory_map[sand],6)
equal(other.crafts_without_badge,0)

for i=1,5 do
    local now=100*i
    equal(b:begin(now),true)
    equal(b:tick(now+rules.seconds-.01),nil)
    local settled=b:tick(now+rules.seconds)
    equal(settled.reason,"timeout")
    equal(settled.grade,i==5 and "ssr" or "r")
    equal(settled.pity,i==5)
    equal(second.crafts_without_badge,i==5 and 0 or i)
    equal(second.inventory_map[sand],24-3*i)
end
equal(b:begin(900),true)
b:tap(900+mid)
b:tap(900+mid+rules.sweep_seconds)
local duplicate=b:tap(900+mid+rules.sweep_seconds*2)
equal(duplicate.item,"curio_craft_lantern")
equal(second.inventory_map[badge],1)
equal(second.inventory_map.curio_craft_lantern,1)
equal(b:begin(925),true)
b:tap(925+mid)
b:tap(925+mid+rules.sweep_seconds)
local partial=b:tick(925+rules.seconds)
equal(partial.score,4)
equal(partial.grade,"sr")
equal(partial.item,"lnt_jelly_fish")

equal(b:begin(960),true)
second.inventory_map[sand]=2
equal(b:tick(960+rules.seconds).reason,"missing_materials")
equal(second.inventory_map[sand],2)
equal(second.crafts_without_badge,1)

local previous,mode=PlayerState.restore("previous",{
    inventory_map={[sand]=4,coin_star=17},
    crafts_without_badge=4,
})
equal(mode,"loaded")
equal(previous.inventory_map.curio_craft_lantern,0)
equal(previous.inventory_map.coin_star,17)
local old=Plaza.new(previous)
equal(old:begin(1000),true)
equal(old:tick(1000+rules.seconds).pity,true)
equal(previous.badges[badge],true)
equal(previous.inventory_map.coin_star,17)
print(("Lantern workshop assertions passed: %d"):format(assertions))
