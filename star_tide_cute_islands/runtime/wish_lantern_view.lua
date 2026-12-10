local registry = require("config.world_registry")
local Room = require("modules.wish_lantern_room")
local parts = require("runtime.lantern_workshop_ui").parts
local palette = require("ui.toy_ui_kit").palette

local View = {}
View.__index = View
local hit = registry.hud.touch_target_px
local ink,muted = palette.ink,palette.muted

function View.new(base, actions)
    local self = setmetatable({ base=base, actions=actions, lanterns={}, wishes={} },View)
    self.entry = base:button(base.root,"wish_entry","primary",actions.open)
    self.quick = base:button(base.root,"wish_quick_photo","neutral",actions.photo)
    self.exit_photo = base:button(base.root,"wish_exit_photo","close",actions.exit_photo)
    self.banner = parts.image(base.root,"wish_rain_notice",palette.paper,base.pill)
    self.banner_text = parts.label(self.banner,"message")
    self.card = base:card(base.root,"wish_card")
    self.panel = self.card.root
    self.surface = parts.label(self.panel,"wish_surface").root
    self.cap = parts.image(self.surface,"wish_title_cap",palette.peach,base.pill)
    self.title = parts.label(self.cap,"title")
    self.lantern_note = parts.label(self.surface,"lantern_label")
    self.wish_note = parts.label(self.surface,"fortune_label")
    self.status = parts.label(self.surface,"status")
    self.close_button = base:button(self.surface,"wish_close","close",actions.close)
    self.launch = base:button(self.surface,"wish_release","primary",actions.release)
    for i in ipairs(Room.lantern_ids) do
        self.lanterns[i] = base:button(self.surface,"lantern_"..i,"neutral",function() actions.lantern(i) end)
    end
    for i in ipairs(registry.wishes) do
        self.wishes[i] = base:button(self.surface,"fortune_"..i,"neutral",function() actions.fortune(i) end)
    end
    self:hide()
    return self
end

function View:hide()
    self.panel:SetActive(false)
    self.entry.root:SetActive(false)
    self.quick.root:SetActive(false)
    self.exit_photo.root:SetActive(false)
    self.banner:SetActive(false)
end

function View:layout(state)
    local s = parts.screen()
    if not s then self:hide(); return end
    local base = self.base
    local show = state.open and s.bottom-s.top >= 286
    local width = math.min(840,s.lane-8,s.h*1.17)
    local shortcut = math.min(238,s.lane-8)
    self.panel:SetActive(show)
    self.entry.root:SetActive(state.near and not show and not state.photo)
    self.quick.root:SetActive(state.quick > 0 and not show and not state.photo)
    self.exit_photo.root:SetActive(state.photo)
    self.banner:SetActive(state.announce and not show and not state.photo)

    local entry_y = math.min(s.bottom-hit-8,s.top+(s.bottom-s.top)*.68)
    if self.entry.root.activeSelf then
        base:place_control(self.entry,"放飞天灯",s.center-shortcut/2,entry_y,shortcut,hit,"primary",24)
    end
    if self.quick.root.activeSelf then
        base:place_control(self.quick,("快捷留影  %d秒"):format(math.ceil(state.quick)),
            s.center-shortcut/2,entry_y-hit-8,shortcut,hit,"neutral",22)
    end
    if self.exit_photo.root.activeSelf then
        base:place_control(self.exit_photo,"退出留影",s.left+12,s.top+12,122,hit)
    end
    if self.banner.activeSelf then
        parts.place(self.banner,s.center-width/2,s.top+69,width,52)
        base:text(self.banner_text,"百灯齐明 · 广场星光金币雨",6,0,width-12,52,24,palette.honey_ink)
    end
    if not show then return end

    local scale = math.min(1.20, math.max(1,s.h/510))
    local row = math.max(hit,math.floor(55*scale))
    local gap = width >= 460 and 9 or 5
    local margin = width >= 460 and 14 or 6
    local header = row + 2
    local caption = math.floor(20*scale)
    local height = header + 4*row + 2*caption + 3*gap + 8
    if height > s.bottom-s.top-4 then
        row, caption, header, gap = hit, 0, hit, 2
        height = header + 4*row + 3*gap
    end
    if height > s.bottom-s.top then
        self.panel:SetActive(false)
        return
    end
    self.lantern_note.root:SetActive(caption>0)
    self.wish_note.root:SetActive(caption>0)
    local y0 = math.max(s.top,(s.bottom+s.top-height)/2)
    base:place_card(self.card,s.center-width/2,y0,width,height)
    parts.place(self.surface,3,3,width-6,height-6)
    local x = margin
    local area = width - 6 - 2*margin
    local column = (area - gap*3)/4
    local back = math.max(hit,width*.12)
    local title_width = math.min(210,area-back-gap)
    parts.place(self.cap,x+3,(header-34)/2,title_width,34)
    base:text(self.title,"祈愿天灯",7,0,title_width-14,34,25*scale,ink)
    base:place_control(self.close_button,"关闭",x+area-back,math.max(0,(header-row)/2),back,row)
    base:text(self.lantern_note,"选择天灯",x,header,area,caption,16*scale,muted)
    local bag_y = header + caption
    local label_size = width >= 480 and 22*scale or 18
    for index, entry in ipairs(self.lanterns) do
        local item = registry.items[Room.lantern_ids[index]]
        local count = state.counts[index] or 0
        local selected = state.variant == index
        entry.button.interactable = count > 0 and not state.waiting
        local title = item.name.." "..item.rarity:upper().." ×"..count
        base:place_control(entry,title,x+(index-1)*(column+gap),bag_y,column,row,
            selected and "accent" or "neutral",label_size)
    end
    local wish_y = bag_y + row + gap
    base:text(self.wish_note,"选择吉言",x,wish_y,area,caption,16*scale,muted)
    for index, entry in ipairs(self.wishes) do
        local left = x+((index-1)%4)*(column+gap)
        local top = wish_y+caption+math.floor((index-1)/4)*(row+gap)
        entry.button.interactable = not state.waiting
        base:place_control(entry,registry.wishes[index],left,top,column,row,
            state.fortune==index and "accent" or "neutral",label_size)
    end
    local footer = wish_y + caption + 2*(row+gap)
    local release_width = math.max(103,area*.42)
    local status = state.ready and ("百灯齐明  %d/10"):format(state.progress) or "房间同步中"
    if state.empty then status = "背包暂无 R/SR 天灯" end
    base:text(self.status,status,x,footer,area-release_width-gap,row,19*scale,muted)
    self.launch.button.interactable = state.can_release and not state.waiting
    base:place_control(self.launch,state.waiting and "确认中" or "放飞天灯",
        x+area-release_width,footer,release_width,row,"primary",23*scale)
end

return View
