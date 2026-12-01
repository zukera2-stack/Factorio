local H='em-high-speed-straight-rail';local M='em-35kv-catenary-pole';local A='em-25kv-technical-anchor-046'
local function ck(v,m) if not v then error(m) end end
local function mk(s,n,x,y,raise)
 local e=s.create_entity{name=n,position={x,y},force='player',direction=defines.direction.east,auto_connect=false,raise_built=raise}
 ck(e and e.valid,'create '..n..' '..x..','..y);return e
end
local function report(st,label)
 local a,b=st.m[1].electric_network_id,st.m[2].electric_network_id
 local n=#st.s.find_entities_filtered{name=A}
 log('[EM147] '..label..' tick='..game.tick..' anchors='..n..' net='..tostring(a)..'/'..tostring(b)..' same='..tostring(a~=nil and a==b))
 return n,a~=nil and a==b
end
script.on_init(function()
 local s=game.create_surface('audit',{width=256,height=128});s.generate_with_lab_tiles=true;s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
 local st={s=s,m={},rails={}};storage.st=st
 for x=-43,43,2 do if math.abs(x+21)>4 and math.abs(x+1)>4 then st.rails[x]=mk(s,H,x,1,true) end end
 for _,x in ipairs({-21.5,-1.5}) do st.m[#st.m+1]=mk(s,M,x,2.5,true) end
end)
script.on_event(defines.events.on_tick,function(e)
 local st=storage.st;local t=e.tick
 if t==120 then local n,same=report(st,'initial no adjacent rail');ck(n==0 and not same,'initial fixture invalid')
 elseif t==599 then for x=-43,43,2 do if not st.rails[x] then st.rails[x]=mk(st.s,H,x,1,false) end end
 elseif t==601 then local n,same=report(st,'after silent adjacent rail creation');ck(n==2 and same,'F01 first audit');st.silent_ok=true
 elseif t==1201 then local n,same=report(st,'after second full audit');ck(n==2 and same,'F01 second audit');st.silent2_ok=true
 elseif t==1202 then local r=st.rails[-21];r.destroy{raise_destroy=true};st.rails[-21]=mk(st.s,H,-21,1,true)
 elseif t==1210 then local n,same=report(st,'after notified rail replacement');ck(n==2 and same,'notified control failed');log('[EM147] silent_recovery='..tostring(st.silent_ok)..' second_audit='..tostring(st.silent2_ok)..' raised_control=true');script.finish_test(true) end
end)
