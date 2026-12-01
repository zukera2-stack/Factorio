local H='em-high-speed-straight-rail'
local M='em-35kv-catenary-pole'
local function create(s,name,x,y,force,raised)
    return assert(s.create_entity{name=name,position={x,y},direction=defines.direction.east,
        force=force,auto_connect=false,raise_built=raised})
end
local function contact_count(s)
    local n=0
    for _,o in pairs(rendering.get_all_objects('ElectrifiedMainline')) do
        if o.valid and o.surface==s and o.type=='sprite' and o.sprite=='em-25kv-contact-043' then n=n+1 end
    end
    return n
end
script.on_init(function()
    game.create_force('em148-other')
    for i=1,2 do
        local s=game.create_surface('isolated'..i,{width=128,height=128})
        s.generate_with_lab_tiles=true;s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
        for x=-33,33,2 do
            if x~=-11 or i==2 then create(s,H,x,1,'player',true) end
            create(s,H,x,7,'em148-other',true)
        end
        local m={}
        for _,x in ipairs({-21.5,-1.5}) do
            m[#m+1]=create(s,M,x,2.5,'player',true)
            create(s,M,x,8.5,'em148-other',true)
        end
        if i==1 then
            storage.m=m
            storage.gap=create(s,H,-11,1,'em148-other',false)
        end
    end
end)
script.on_event(defines.events.on_tick,function(e)
    local s=game.surfaces.isolated1;local m=storage.m
    if e.tick==601 then
        assert(m[1].electric_network_id~=m[2].electric_network_id,'cross-force or cross-surface path')
        local foreign=s.find_entities_filtered{name=M,force='em148-other'}[1]
        assert(foreign.electric_network_id~=m[1].electric_network_id,'parallel short')
        storage.cut=contact_count(s);storage.other=contact_count(game.surfaces.isolated2)
        assert(storage.cut>0 and storage.other>storage.cut,'reference contact counts')
    elseif e.tick==1199 then
        storage.gap.destroy{raise_destroy=false};create(s,H,-11,1,'player',false)
    elseif e.tick==1201 then
        assert(m[1].electric_network_id==m[2].electric_network_id,'same-count silent replacement')
        assert(contact_count(s)==storage.other and contact_count(game.surfaces.isolated2)==storage.other,'surface contamination')
        local foreign=s.find_entities_filtered{name=M,force='em148-other'}[1]
        assert(foreign.electric_network_id~=m[1].electric_network_id,'parallel short after repair')
        log('[EM148 ISOLATION PASS] same-count force replacement, separate surface and track')
        script.finish_test(true)
    end
end)
