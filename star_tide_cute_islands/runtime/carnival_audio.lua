local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Audio = {}
local clips = {}
local tau = 2 * math.pi

local function create(kind)
    local rate = 12000
    local length = kind == "wind" and 9600 or (kind == "piano" and 8640 or 3120)
    local samples = CS.System.Array.CreateInstance(typeof(CS.System.Single),length)
    local seed, air = 41, 0
    for i=0,length-1 do
        local t=i/rate
        local a=math.min(1,t*280,(length-i-1)/300)
        local value
        if kind=="piano" then
            local f=t*tau*261.625565
            value=.47*(math.sin(f)*math.exp(-5.7*t)+.30*math.sin(f*2.002)*math.exp(-10*t)
                +.21*math.sin(f*3.006)*math.exp(-18*t))
        elseif kind=="wind" then
            seed = (seed*1664525+1013904223)%4294967296
            air = .82*air+.18*(seed/2147483648-1)
            local swell = .48 + .26*math.sin(t*12)
            value=.72*air*swell+.06*math.sin(tau*(155*t+36*t*t))*(math.sin(t*9)^2)
        else
            value=.53*math.sin(tau*(228*t-300*t*t))*math.exp(-14*t)+.22*math.sin(tau*712*t)*math.exp(-27*t)
        end
        samples[i]=value*a
    end
    local clip=Lifetime.keep(U.AudioClip.Create("Carnival "..kind,length,1,rate,false))
    assert(clip:SetData(samples,0),"carnival audio samples unavailable")
    return clip
end

function Audio.source(parent, spatial)
    local source=parent:AddComponent(typeof(U.AudioSource))
    source.playOnAwake,source.loop,source.spatialBlend=false,false,spatial
    source.minDistance,source.maxDistance=1.3,17
    return source
end

function Audio.play(source, kind, pitch, volume)
    clips[kind]=clips[kind] or create(kind)
    source.pitch=pitch
    source:PlayOneShot(clips[kind],volume)
end

function Audio.wind(source, speed)
    if not source.isPlaying then
        clips.wind=clips.wind or create("wind")
        source.clip,source.loop=clips.wind,true
        source:Play()
    end
    source.pitch=.78+math.min(.8,speed*.055)
    source.volume=math.min(.75,.09+speed*.06)
end

function Audio.warm()
    clips.piano=clips.piano or create("piano")
    clips.bump=clips.bump or create("bump")
    clips.wind=clips.wind or create("wind")
end

return Audio
