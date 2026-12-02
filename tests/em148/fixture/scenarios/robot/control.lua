-- Real construction robots replace the centre of a visible contact span.
local H='em-high-speed-straight-rail'
local function create(s,name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force='player',direction=d,raise_built=true})
end
local function contacts(s)
    local n=0
    for _,o in pairs(rendering.get_all_objects('ElectrifiedMainline')) do
        if o.valid and o.surface==s and o.type=='sprite' and o.sprite=='em-25kv-contact-043' then n=n+1 end
    end
    return n
end
script.on_init(function()
    local s=game.create_surface('robot-repair',{width=128,height=128});s.generate_with_lab_tiles=true
    s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
    local st={s=s};storage.st=st
    for x=-33,33,2 do
        local r=create(s,H,x,1,defines.direction.east)
        if x==-11 then st.rail=r end
    end
    st.a=create(s,'em-35kv-catenary-pole',-21.5,2.5)
    st.b=create(s,'em-35kv-catenary-pole',-1.5,2.5)
    local port=create(s,'roboport',-10,12)
    local chest=create(s,'storage-chest',-15,12)
    assert(chest.insert{name='em-high-speed-rail',count=10}==10)
    assert(port.insert{name='construction-robot',count=5}==5)
    port.energy=port.electric_buffer_size
    local source=create(s,'electric-energy-interface',-9,18)
    create(s,'substation',-14,17)
    source.power_production=100000000/60
    source.energy=source.electric_buffer_size
end)
script.on_event(defines.events.on_robot_mined_entity,function(e)
    if e.entity.surface==storage.st.s and e.entity.name==H then storage.st.mined=game.tick end
end)
script.on_event(defines.events.on_robot_built_entity,function(e)
    if e.entity.surface==storage.st.s and e.entity.name==H then storage.st.built=game.tick end
end)
script.on_event(defines.events.on_tick,function(e)
    local st=storage.st
    if e.tick==120 then
        st.full=contacts(st.s);assert(st.full>0 and st.a.electric_network_id==st.b.electric_network_id)
        assert(st.rail.order_deconstruction(game.forces.player))
    elseif st.mined and not st.ghost and e.tick>st.mined+2 then
        assert(contacts(st.s)==0 and st.a.electric_network_id~=st.b.electric_network_id,'cut')
        st.ghost=assert(st.s.create_entity{name='entity-ghost',inner_name=H,position={-11,1},
            direction=defines.direction.east,force='player',raise_built=true})
    elseif st.built and e.tick>st.built+2 then
        assert(contacts(st.s)==st.full and st.a.electric_network_id==st.b.electric_network_id,'rebuild')
        log('[EM148 ROBOT PASS] mined='..st.mined..' built='..st.built..' sprites='..st.full)
        script.finish_test(true)
    end
end)
