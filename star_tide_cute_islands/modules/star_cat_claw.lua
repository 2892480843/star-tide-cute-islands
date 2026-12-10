local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Link = require("modules.world_interconnect")

local Claw = {}
local rules = registry.gameplay.claw
local FULL = (1 << rules.pool_size) - 1
local MAX_HISTORY = 32
local OPEN_SECONDS = 10

local function finite(n)
    return type(n)=="number" and n==n and math.abs(n)<math.huge
end

local function integer(n, lo, hi)
    return finite(n) and n%1==0 and n>=lo and n<=hi
end

local function token(value)
    return type(value)=="string" and #value<=32 and value:match("^%d+%.%d+$")~=nil
end

local function issued_at(ticket)
    if token(ticket) then return tonumber(ticket:match("^(%d+)")) end
end

local function valid_aim(x,z)
    return finite(x) and finite(z) and math.abs(x)<=rules.limit_x and math.abs(z)<=rules.limit_z
end

function Claw.date(now)
    if not finite(now) or now<1 or now>4102444800 then return nil end
    return os.date("!%Y-%m-%d",math.floor(now)+28800)
end

function Claw.quote(profile, now, payment)
    if not profile then return nil, "profile_unavailable" end
    local day=Claw.date(now)
    local free=PlayerState.claw_remaining(profile,day)
    if free==nil or day<profile.daily.claw_date then return nil,"clock_unavailable" end
    if payment=="wind" then return Link.claw_free(profile) and "wind" or nil,"missing_ticket" end
    if free>0 then return "free",free end
    if Link.claw_free(profile) then return "wind" end
    if PlayerState.quantity(profile,"coin_star")>=rules.coin_cost then return "coin",0 end
    return nil,"missing_coins"
end

function Claw.species(slot)
    return rules.pool_species[math.ceil(slot/2)]
end

function Claw.owns(profile,id)
    return profile and profile.pets[id] and profile.pets[id].owned==true
end

function Claw.apply(profile, receipt)
    if not profile or type(receipt)~="table" or not token(receipt.ticket)
        or not integer(receipt.slot,0,rules.pool_size) then return nil,"invalid_result" end
    if receipt.ticket==profile.last_claw_claim then return nil,"already_claimed" end
    local day=Claw.date(receipt.accepted_at)
    local pending=profile.claw_pending
    local payment=pending and pending.ticket==receipt.ticket and pending.payment
    local mode,remaining=Claw.quote(profile,receipt.accepted_at,payment)
    if not mode then return nil,remaining end
    local pet=Claw.species(receipt.slot)
    local already=pet and Claw.owns(profile,pet) or false
    if mode=="free" then
        profile.daily.claw_date,profile.daily.claw_used=day,rules.daily_free-remaining+1
    elseif mode=="wind" then
        if not Link.use_claw_ticket(profile) then return nil,"missing_ticket" end
    else
        profile.inventory_map.coin_star=PlayerState.quantity(profile,"coin_star")-rules.coin_cost
    end
    if pet then
        profile.pets[pet].owned=true
        profile.inventory_map[pet],profile.codex[pet]=1,true
    end
    profile.claw_lifetime=math.min(999999,profile.claw_lifetime+1)
    profile.last_claw_claim=receipt.ticket
    return {pet=pet,owned=already,paid=mode}
end

function Claw.new_room()
    return {mask=FULL,receipts={},closed={}}
end

function Claw.has_ball(room,index)
    return (room.mask & (1 << (index-1)))~=0
end

function Claw.remaining(room)
    local count=0
    for i=1,rules.pool_size do
        if Claw.has_ball(room,i) then count=count+1 end
    end
    return count
end

function Claw.target(room,x,z)
    if not valid_aim(x,z) then return 0,0 end
    local index,best=0,rules.catch_radius^2
    for i,p in ipairs(rules.slots) do
        local d=(x-p.x)^2+(z-p.z)^2
        if Claw.has_ball(room,i) and d<=best then index,best=i,d end
    end
    if index==0 then return 0,0 end
    local accuracy=math.max(0,1-math.sqrt(best)/rules.catch_radius)
    return index,.12+.88*accuracy^1.55
end

function Claw.receipt(room,player,ticket)
    for i=#room.receipts,1,-1 do
        local r=room.receipts[i]
        if r.player==player and r.ticket==ticket then return r end
    end
end

function Claw.closed(room,player,ticket)
    for _,row in ipairs(room.closed or {}) do
        if row[1]==player and row[2]==ticket then return true end
    end
    return false
end

function Claw.expired(ticket,now)
    local issued=issued_at(ticket)
    return not issued or now>issued+OPEN_SECONDS+rules.target_seconds+rules.grab_seconds+5
end

local function current(room,player,ticket)
    local round=room.round
    if round and round.player==player and round.ticket==ticket then return round end
end

function Claw.open(room,player,ticket,now)
    local issued=issued_at(ticket)
    if not integer(player,0,2147483647) or not issued or not Claw.date(now) then return false,"invalid" end
    if issued<now-OPEN_SECONDS or issued>now+2 then return false,"stale_request" end
    if Claw.closed(room,player,ticket) then return false,"canceled" end
    if room.round then return false,"busy" end
    if Claw.receipt(room,player,ticket) then return false,"already_claimed" end
    room.round={player=player,ticket=ticket,phase="aim",x=0,z=0,beat_at=now,until_at=now+rules.target_seconds}
    return true
end

function Claw.aim(room,player,ticket,x,z,now)
    local round=current(room,player,ticket)
    if not round or round.phase~="aim" or now>=round.until_at or not valid_aim(x,z) then return false end
    if math.abs(x-round.x)<.008 and math.abs(z-round.z)<.008 and now-round.beat_at<.5 then return false end
    round.x,round.z,round.beat_at=x,z,now
    return true
end

local function grab(room,round,x,z,now,random)
    local index,chance=Claw.target(room,x,z)
    local slot=index~=0 and random()<=chance and index or 0
    if valid_aim(x,z) then round.x,round.z=x,z end
    if slot~=0 then room.mask=room.mask & ~(1 << (slot-1)) end
    round.phase,round.slot,round.grab_at="grab",slot,now
    round.until_at=now+rules.grab_seconds
    local receipts=room.receipts
    receipts[#receipts+1]={ player=round.player,ticket=round.ticket,slot=slot,accepted_at=now }
    if #receipts>MAX_HISTORY then table.remove(receipts,1) end
end

function Claw.drop(room,player,ticket,x,z,now,random)
    local round=current(room,player,ticket)
    if not round or round.phase~="aim" or now>=round.until_at then return false end
    grab(room,round,x,z,now,random)
    return true
end

function Claw.cancel(room,player,ticket,now)
    local round=current(room,player,ticket)
    if not round then
        local issued=issued_at(ticket)
        if not integer(player,0,2147483647) or not issued or not Claw.date(now)
            or issued<now-OPEN_SECONDS or issued>now+2
            or Claw.closed(room,player,ticket) or Claw.receipt(room,player,ticket) then return false end
    else
        room.round=nil
        if room.mask==0 then room.mask=FULL end
        if round.phase=="grab" then return true end
    end
    -- A cancel can arrive before its open request on an unordered transport.
    room.closed=room.closed or {}
    room.closed[#room.closed+1]={player,ticket}
    if #room.closed>MAX_HISTORY then table.remove(room.closed,1) end
    return true
end

function Claw.tick(room,now,present,random)
    local round=room.round
    if not round then return false end
    if not present or (round.phase=="aim" and now-round.beat_at>2.8) then
        return Claw.cancel(room,round.player,round.ticket,now)
    end
    if now<round.until_at then return false end
    if round.phase=="aim" then
        grab(room,round,round.x,round.z,now,random)
        return true
    end
    return Claw.cancel(room,round.player,round.ticket,now)
end

function Claw.pack(json,room)
    local wire=json.encode(room)
    return type(wire)=="string" and #wire<=6400 and wire or nil
end

function Claw.unpack(json,wire)
    if wire==nil or wire=="" then return Claw.new_room() end
    if type(wire)~="string" or #wire>6400 then return nil end
    local ok,room=pcall(json.decode,wire)
    if not ok or type(room)~="table" or not integer(room.mask,0,FULL)
        or type(room.receipts)~="table" or #room.receipts>MAX_HISTORY then return nil end
    if room.closed==nil then room.closed={} end
    if type(room.closed)~="table" or #room.closed>MAX_HISTORY then return nil end
    for _,row in ipairs(room.closed) do
        if type(row)~="table" or not integer(row[1],0,2147483647) or not token(row[2]) then return nil end
    end
    local round=room.round
    if round then
        if type(round)~="table" or not integer(round.player,0,2147483647) or not token(round.ticket)
            or not valid_aim(round.x,round.z) or not Claw.date(round.until_at) or not Claw.date(round.beat_at)
            or (round.phase~="aim" and round.phase~="grab") then return nil end
        if round.phase=="grab" and (not Claw.date(round.grab_at) or not integer(round.slot,0,rules.pool_size)) then
            return nil
        end
    elseif room.mask==0 then
        return nil
    end
    for _,r in ipairs(room.receipts) do
        if type(r)~="table" or not integer(r.player,0,2147483647) or not token(r.ticket)
            or not integer(r.slot,0,rules.pool_size) or not Claw.date(r.accepted_at) then return nil end
    end
    return room
end

return Claw
