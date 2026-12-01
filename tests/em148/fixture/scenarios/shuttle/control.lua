-- EM148. One reversible shuttle per independent electrified corridor.
local function make(s,n,x,y,d,raised)
    return assert(s.create_entity{name=n,position={x,y},direction=d,force='player',raise_built=raised})
end
local E,W=defines.direction.east,defines.direction.west
local function stop(s,x,y,d,name)
    local e=make(s,'train-stop',x,y,d,true)
    assert(e.connected_rail,'stop '..name)
    e.backer_name=name
    return e
end
script.on_init(function()
    local N=tonumber(settings.startup['em148-shuttles'].value)
    local s=game.create_surface('shuttles',{width=256,height=40*N+128})
    s.generate_with_lab_tiles=true
    for i=1,N do s.request_to_generate_chunks({0,(i-math.ceil(N/2))*40},3) end
    s.force_generate_chunk_requests()
    storage.trains={}
    for i=1,N do
        local y=(i-math.ceil(N/2))*40+1
        for x=-63,63,2 do make(s,'em-high-speed-straight-rail',x,y,E,false) end
        for x=-57.5,62.5,20 do make(s,'em-35kv-catenary-pole',x,y+1.5,E,true) end
        make(s,'em-35kv-traction-substation',0,y+8,E,true)
        local g=make(s,'electric-energy-interface',0,y+12,E,true)
        g.electric_interface_mode=defines.electric_interface_mode.primary_output
        g.electric_buffer_size=1000000000;g.energy=g.electric_buffer_size
        g.power_usage=0;g.power_production=20000000/60;g.output_flow_limit=g.power_production;g.input_flow_limit=0
        local a=make(s,'em-electric-locomotive',9,y,W,true)
        local b=make(s,'em-electric-locomotive',16,y,E,true)
        assert(a.train==b.train)
        stop(s,-44,y-2,W,'west'..i)
        stop(s,44,y+2,E,'east'..i)
        storage.trains[i]=a
    end
    game.speed=64
end)
script.on_event(defines.events.on_tick,function(event)
    local t=event.tick
    if t==1250 and game.is_multiplayer() then
        game.server_save('idle')
    elseif t==1260 and game.is_multiplayer() then
        for i,a in ipairs(storage.trains) do
            local wait={{type='time',compare_type='and',ticks=1}}
            a.train.schedule={current=1,records={{station='west'..i,wait_conditions=wait},{station='east'..i,wait_conditions=wait}}}
            a.train.manual_mode=false
        end
    elseif t==1320 and game.is_multiplayer() then
        for _,a in ipairs(storage.trains) do assert(math.abs(a.train.speed)>0.001,'stationary shuttle state '..a.train.state) end
        game.server_save('moving')
    end
    if t%120==0 then
        local moving=0
        for _,a in ipairs(storage.trains) do if math.abs(a.train.speed)>0.001 then moving=moving+1 end end
        log('[EM148 shuttle] tick='..t..' moving='..moving..' total='..#storage.trains)
    end
end)
