local H='em-high-speed-straight-rail'
local M='em-35kv-catenary-pole'
local A='em-25kv-technical-anchor-046'
local E,W=defines.direction.east,defines.direction.west
local dark=script.test_arg=='dark'
local budget=dark and 0 or 200000000
local function make(s,n,x,y,d,raised)
    return assert(s.create_entity{name=n,position={x,y},direction=d or E,
        force='player',auto_connect=false,raise_built=raised})
end
local function sprites(s)
    local n=0
    for _,o in pairs(rendering.get_all_objects('ElectrifiedMainline')) do
        if o.valid and o.type=='sprite' and o.sprite=='em-25kv-contact-043' and o.surface==s then n=n+1 end
    end
    return n
end
local function anchors(s) return s.count_entities_filtered{name=A} end
local function paid() return remote.call('em072_native_qa_071','snapshot').paid_J end
local function measure(st)
    local hidden=0
    for _,name in ipairs({'em-25kv-isolated-bridge-058','em094-terminal-lab'}) do
        local lab=game.surfaces[name]
        if lab then for _,e in pairs(lab.find_entities_filtered{type='electric-energy-interface'}) do hidden=hidden+e.energy end end
    end
    local z=remote.call('em089_onboard_storage','snapshot')
    local q=remote.call('em091_brake_recovery','snapshot')
    local total=st.source.energy+hidden+paid()+z.stored_J+z.discharged_J+z.lost_J-q.recovered_J-q.qa_pending_J
    local err=math.abs(total-budget)
    st.max_error=math.max(st.max_error or 0,err)
    assert(err<1,'closed J '..total..' tick '..game.tick)
    assert(math.abs(q.estimated_J-q.recovered_J-q.rejected_J-q.qa_pending_J)<0.05,'regen accounting')
    assert(q.qa_uncertain_J==0,'unverified regenerative credit')
end
script.on_init(function()
    local s=game.create_surface('em148-paid',{width=256,height=128});s.generate_with_lab_tiles=true
    s.request_to_generate_chunks({0,0},3);s.force_generate_chunk_requests()
    local st={s=s};storage.st=st
    for x=-63,63,2 do local rail=make(s,H,x,1,E,true);if x==3 then st.middle=rail end end
    for x=-61.5,58.5,20 do
        local m=make(s,M,x,2.5,E,true)
        if x==-1.5 then st.left=m elseif x==18.5 then st.right=m end
    end
    make(s,'em-35kv-traction-substation',-18,9,E,true)
    st.source=make(s,'electric-energy-interface',-18,13,E,true)
    local g=st.source;g.electric_interface_mode=defines.electric_interface_mode.primary_output
    g.electric_buffer_size=200000000;g.energy=budget;g.power_usage=0;g.power_production=0;g.input_flow_limit=0;g.output_flow_limit=20000000/60
    st.stop=make(s,'train-stop',-44,-1,W,true);assert(st.stop.connected_rail);st.stop.backer_name='EM148'
    if game.is_multiplayer() then game.speed=32 end
end)
script.on_event(defines.events.on_tick,function(event)
    local st=storage.st;local t=event.tick
    if t==120 then
        st.full=sprites(st.s);st.anchors=anchors(st.s);assert(st.full>0 and st.anchors==7)
        assert(st.middle.destroy{raise_destroy=false})
        st.middle=make(st.s,'straight-rail',3,1,E,false)
    elseif t==200 then
        assert(st.left.electric_network_id~=st.right.electric_network_id and sprites(st.s)<st.full)
        st.loco=make(st.s,'em-electric-locomotive',9,1,W,true);st.x=st.loco.position.x
        st.loco.train.schedule={current=1,records={{station='EM148',wait_conditions={{type='time',ticks=6000}}}}}
        st.loco.train.manual_mode=false
    elseif t==570 then
        assert(paid()==0 and st.x==st.loco.position.x,'free traction on vanilla gap')
        if game.is_multiplayer() then game.server_save('broken') end
    elseif t==599 then
        assert(st.middle.destroy{raise_destroy=false});st.middle=make(st.s,H,3,1,E,false)
    elseif t==601 then
        st.restored=sprites(st.s)==st.full and anchors(st.s)==st.anchors
        if script.test_arg~='observe' then assert(st.restored,'restored geometry or duplicates') end
        assert(st.left.electric_network_id==st.right.electric_network_id,'copper')
    end
    if t>=200 then measure(st) end
    if t>600 and st.loco.position.x>2 and st.loco.position.x<17 then
        local j=remote.call('em088_train_energy','snapshot',st.loco.unit_number).owners[1].loco_J
        if j>0 and math.abs(st.loco.train.speed)>0 then st.span_J=j end
    end
    if t==1100 or t==1210 then
        log(string.format('[EM148 observation] t=%d paid_J=%.6f x=%.3f restored=%s',t,paid(),st.loco.position.x,tostring(st.restored)))
        assert(st.restored,'geometry at first audit')
        if dark then
            assert(paid()==0 and st.loco.position.x==st.x and st.source.energy==0,'free traction')
            log('[EM148 DARK PASS] restored contact, source and paid_J both zero')
            script.finish_test(true);return
        end
        assert(st.span_J and st.span_J>1000,'no paid motion inside repaired span')
        assert(st.loco.train.station==st.stop and st.source.energy<budget,'arrival/source debit')
        assert(sprites(st.s)==st.full and anchors(st.s)==st.anchors,'duplicate or missing topology')
        log(string.format('[EM148 PAID PASS] tick=%d span_J=%.6f paid_J=%.6f source_J=%.6f max_closed_error_J=%.9f sprites=%d anchors=%d x=%.3f',t,st.span_J,paid(),st.source.energy,st.max_error,st.full,st.anchors,st.loco.position.x))
        if t==1100 and game.is_multiplayer() then game.server_save('repaired') end
        if t==1210 and not game.is_multiplayer() then script.finish_test(true) end
    end
end)
