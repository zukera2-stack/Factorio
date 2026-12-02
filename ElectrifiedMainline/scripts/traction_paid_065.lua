-- EM065 research P0: finite, source-paid native locomotive traction.
-- ALL charge comes from live native EM070 output buffer on same real 25kV network.
-- No speed writes or fabricated energy. Multiple block helpers per
-- REAL locomotive heading (up to two headings) share the SAME paid 25kV sink.
-- Native Factorio alone decides which of the opposite locomotives moves.
local M={MAX_PER_TICK=2000000/60,BUFFER_CAP=2000000}
local energy088=require("scripts.train_energy_088")
local battery089=require("scripts.onboard_storage_089")
local dispatch089=require("scripts.bridge_dispatch_059")
local motor067=require("scripts.helper_lifecycle_067")
local function entity(id)
  if not id then return nil end
  local e=game.get_entity_by_unit_number(id)
  return e and e.valid and e or nil
end
local function ensure()
  storage.em=storage.em or {}
  storage.em.traction_paid_065=storage.em.traction_paid_065 or
    {debited_J=0,credited_J=0,charged_ticks=0,miss_contact=0,miss_grid=0,miss_supply=0}
  return storage.em.traction_paid_065
end
local function network_for_contact(e,art,pantograph,for_charge)
  -- EM112 opt-in storage mode: same hysteresis as the visible collector.
  -- EM118: verified departure request also raises the collector at zero speed.
  -- Legacy disabled mode is unchanged.
  if battery089.enabled() then
    local row=storage.em and storage.em.pantograph_049 and storage.em.pantograph_049[e.unit_number]
    if not (e.train and e.train.valid and pantograph.train_state(e.train,row and row.state,for_charge)=='up') then return nil,'pantograph-down' end
  end
  local h=pantograph.head_offset(pantograph.frame(e.orientation))
  local surface=e.surface.index
  local force=e.force
  local pos=e.position
  local contact=art.contact_at(surface,force.name,
    {x=pos.x+h.x,y=pos.y+h.y})
  if not contact or not contact.key then return nil,"no-contact" end
  local a,b=contact.key:match("^(%d+):(%d+)$")
  a=tonumber(a);b=tonumber(b)
  if not (a and b and a~=b) then return nil,"invalid-contact-key" end
  local t=storage.em and storage.em.technical_046
  if not (t and t.helpers and t.mast_connected and t.mast_connected[a]
    and t.mast_connected[b]) then return nil,"mast-not-native-connected" end
  local aa,ab=entity(t.helpers[a]),entity(t.helpers[b])
  if not (aa and ab and aa.surface.index==surface
    and ab.surface.index==surface and aa.force==force
    and ab.force==force) then
    return nil,"native-25kv-network-unverified"
  end
  local net=aa.electric_network_id
  if not net or net~=ab.electric_network_id then
    return nil,"native-25kv-network-unverified"
  end
  return net,nil,aa,a
end
-- EM087D: index live eligible import bridges in one synchronous phase.
-- No network/permission persists between ticks or across bridge settlement.
local SINK="em-25kv-native-traction-consumer-068"
local PER_STANDARD_BRIDGE_J_TICK=20000000/60
M.contact=network_for_contact
local term094=require("scripts.line_terminal_094")
local function active_bridge_index()
  local index={}
  local bridge=storage.em and storage.em.bridge058
  if not (bridge and bridge.stations) then term094.append_donors(index);return index end
  for id,r in pairs(bridge.stations) do
    local output=r.output
    if r.direction=="import" and r.status=="active"
      and output and output.valid and r.input and r.input.valid
      and r.factory_port and r.factory_port.valid
      and r.line_port and r.line_port.valid then
      local net=output.electric_network_id
      if net and r.line_port.electric_network_id==net and entity(id) then
        local f=output.force.index
        local row=index[f]
        if not row then row={};index[f]=row end
        local rec=row[net]
        if not rec then rec={count=0};row[net]=rec end
        rec.count=rec.count+1
        if not rec.id or id<rec.id then rec.id=id;rec.donor=r end
      end
    end
  end
  term094.append_donors(index)
  return index
end
local function phase_bridge(cache,net,force)
  if not cache.index then cache.index=active_bridge_index() end
  local row=cache.index[force.index]
  return row and row[net] or nil
end
local function phase_capacity(cache,net,force)
  local rec=phase_bridge(cache,net,force)
  return rec and rec.count*PER_STANDARD_BRIDGE_J_TICK or 0
end
local function native_state()
  storage.em=storage.em or {}
  storage.em.traction_native_068=storage.em.traction_native_068 or
    {sinks={},metered_native_J=0,discarded_J=0,created=0}
  local n=storage.em.traction_native_068
  n.sinks_meta=n.sinks_meta or {}
  n.charge_sinks=n.charge_sinks or {};n.charge_sinks_meta=n.charge_sinks_meta or {}
  return n
end
-- EM086: retire buffers only when the original output AND the physical
-- feeder are irrecoverably absent. A temporary split or replacement on the
-- same surviving feeder must retain paid energy for the EM069 rejoin path.
-- Never transfer a retired buffer to a different network. Measure the loss
-- before destruction; stale invalid references have unknown loss, not zero.
local function retire_orphan_sinks(n,tick,charging)
  local sinks=charging and n.charge_sinks or n.sinks
  local meta_map=charging and n.charge_sinks_meta or n.sinks_meta
  local ids={}
  for id in pairs(sinks) do ids[#ids+1]=id end
  table.sort(ids)
  for _,id in ipairs(ids) do
    local sink=sinks[id]
    local meta=meta_map[id]
    if not (sink and sink.valid) then
      sinks[id]=nil;meta_map[id]=nil
      n.unobserved_removed=(n.unobserved_removed or 0)+1
      log(string.format('[EM086 SINK UNOBSERVED LOSS] tick=%d output=%d',tick,id))
    elseif not entity(id) and meta and meta.feeder and not entity(meta.feeder) then
      local j=math.max(0,sink.energy)
      local unit=sink.unit_number
      sink.input_flow_limit=0;sink.output_flow_limit=0
      if sink.destroy() then
        n.discarded_J=(n.discarded_J or 0)+j
        n.retired=(n.retired or 0)+1
        sinks[id]=nil;meta_map[id]=nil
        log(string.format('[EM086 SINK RETIRED] tick=%d output=%d feeder=%d sink=%d loss_J=%.3f cumulative_loss_J=%.3f',
          tick,id,meta.feeder,unit,j,n.discarded_J))
      end
    end
  end
end
local function sink_for_output(source,charging)
  local id=source.output.unit_number
  local state=native_state()
  local sinks=charging and state.charge_sinks or state.sinks
  local meta_map=charging and state.charge_sinks_meta or state.sinks_meta
  if charging and source.mode~='auto' then return nil end
  if source.mode=='terminal-094' then
    local sink=source.terminal_sink
    if not(sink and sink.valid and sink.electric_network_id==source.line_port.electric_network_id)then return nil end
    sinks[id]=sink
    return sink
  end
  local sink=sinks[id]
  if sink and not sink.valid then sinks[id]=nil;sink=nil end
  local port=source.line_port
  if not (port and port.valid and port.electric_network_id and source.output
    and source.output.valid and source.output.electric_network_id==
      port.electric_network_id) then return nil end
  -- Reuse paid native-J buffers after a same-feeder station is rebuilt.
  -- Demolishing a bridge station removes its old port: the native sink may
  -- survive at 0-connection with real credited Joules but no grid. We may
  -- reattach ONLY to the exact original physical feeder and original native
  -- network ID, with equal surface/force and confirmed old output removal.
  -- Native same-surface EEI teleport reconnects wires while preserving J.
  -- No cross-grid refund, no deletion of positive energy, no double credit.
  local bridge=storage.em and storage.em.bridge058
  local feeder=bridge and bridge.feeders and bridge.feeders[source.owner_id]
  -- Populate provenance for sinks created by the older 0.1.68 runtime, too.
  -- Otherwise an old save retains paid native sinks with no recovery metadata.
  if sink and feeder and not meta_map[id]
      and sink.electric_network_id==port.electric_network_id then
    meta_map[id]={feeder=feeder,network=port.electric_network_id}
  end
  if not sink and feeder then
    local ids={}
    for old_id in pairs(sinks) do ids[#ids+1]=old_id end
    table.sort(ids)
    for _,old_id in ipairs(ids) do
      local old=sinks[old_id]
      local meta=meta_map[old_id]
      if old_id~=id and old and old.valid and meta
         and meta.feeder==feeder and meta.network==port.electric_network_id
         and not entity(old_id) and not old.electric_network_id
         and old.force==port.force and old.surface==port.surface then
        local before=old.energy
        local pos=old.position
        old.input_flow_limit=0; old.output_flow_limit=0
        local ok=old.teleport(port.position)
        if ok and old.electric_network_id==port.electric_network_id
           and math.abs(old.energy-before)<0.05 then
          sinks[old_id]=nil;meta_map[old_id]=nil
          sinks[id]=old;meta_map[id]=meta
          sink=old
          log(string.format("[EM069 NATIVE PAID SINK REJOIN] former_output=%d new_output=%d sink=%d feeder=%d paid_J=%.3f native_net=%d",
              old_id,id,sink.unit_number,feeder,before,port.electric_network_id))
          break
        end
        if ok then old.teleport(pos) end
        -- A disputed topology stays isolated with all real J unchanged.
        log("[EM069 NATIVE REJOIN DENIED] old_output="..old_id..
          " new_output="..id.." native sink retained isolated")
      end
    end
  end
  if sink then
    if sink.electric_network_id~=port.electric_network_id or
      sink.force~=port.force then
      -- Do not destroy a native sink holding paid Joules when a network splits.
      sink.input_flow_limit=0
      log("[EM068 NATIVE SINK ISOLATED] id="..id..
        " saved_J="..sink.energy.." disconnected; no free refund")
      return nil
    end
    return sink
  end
  sink=port.surface.create_entity{name=SINK,position=port.position,
    force=port.force,raise_built=false,create_build_effect_smoke=false}
  if not (sink and sink.valid and sink.unit_number) then
    error("[EM068 NATIVE FAIL] real EEI sink creation refused")
  end
  sink.electric_interface_mode=charging and defines.electric_interface_mode.tertiary_input or defines.electric_interface_mode.secondary_input
  sink.electric_buffer_size=2000000
  sink.input_flow_limit=0
  sink.output_flow_limit=0
  sink.power_production=0
  sink.power_usage=0
  sink.energy=0
  if sink.electric_network_id~=port.electric_network_id then
    error("[EM068 NATIVE FAIL] sink not on ACTUAL native 25kv network "..id)
  end
  sinks[id]=sink
  meta_map[id]={feeder=feeder,network=port.electric_network_id}
  state.created=state.created+1
  log(string.format("[EM068 NATIVE EEI CREATED] sink=%d port=%d native_line_net=%d source_output=%d buffer_cap_J=2000000",
    sink.unit_number,port.unit_number,sink.electric_network_id,id))
  return sink
end

-- Source-paid Joules are allocated per actual native EM070 output buffer.
-- Two equal-need real locomotives can never be charged greedily by unit_number.
-- No train.speed writes; no extra fuel; only the real EM locomotive has a reserve.
-- Phase-local donor/contact memo. No cache spans bridge settlement, helper
-- reconciliation, tick boundaries or a save/load. False records negative results.
local function phase_donor(cache,net,force)
  local rec=phase_bridge(cache,net,force)
  return rec and rec.donor or nil
end
-- Both native charging and its bootstrap advertisement must use the same
-- finite headroom threshold. A request smaller than the charging deadband
-- cannot activate a real consumer and must not wake an idle bridge.
local function pending_want(old,limit,cap)
  if old>=cap-limit/2 then return 0 end
  return math.max(0,math.min(limit,cap-old))
end
local function eligible(e,art,pantograph,stats,target,contacts,donors)
  local contact_owner=target and target.owner or e
  if not (e and e.valid and e.unit_number and e.burner and
      contact_owner and contact_owner.valid and
      contact_owner.name=="em-electric-locomotive") then return nil end
  if target then
    if e.name:match('^em%-c5%-technical%-booster%-%d+$')==nil or
      e.train.id~=contact_owner.train.id or e.force~=contact_owner.force or
      e.surface~=contact_owner.surface then return nil end
  elseif e.name~="em-electric-locomotive" then return nil end
  -- EM128: no new traction request from an idle train in storage mode.
  -- Departure request and moving trains retain the existing finite paid path.
  if battery089.enabled() and contact_owner.train.speed==0 and not pantograph.departure_requested(contact_owner.train) then return nil end
  local limit=target and target.watts/60 or M.MAX_PER_TICK
  local cap=target and limit or M.BUFFER_CAP
  local burner=e.burner
  local old=math.max(0,burner.remaining_burning_fuel or 0)
  if old>cap+1 then
    error('[EM072 PAID FAIL] finite native burner exceeded cap unit='..e.unit_number..' J='..old..' cap='..cap)
  end
  -- Keep one native-tick reserve in the hidden engine; real EM retains 2 MJ.
  local want=pending_want(old,limit,cap)
  if want<=0 then return nil end
  local uid=contact_owner.unit_number
  local c=contacts[uid]
  if not c then
    local net,why=network_for_contact(contact_owner,art,pantograph)
    c={net=net,why=why};contacts[uid]=c
  end
  local net,why=c.net,c.why
  local req={e=e,owner=contact_owner,burner=burner,want=want,grant=0,limit=limit,cap=cap,kind=target and "motor" or "loco"}
  if not net then
    stats.miss_contact=stats.miss_contact+1
    stats.last_contact_reason=why
    return battery089.enabled() and req or nil
  end
  local source=phase_donor(donors,net,contact_owner.force)
  if not source then
    stats.miss_supply=stats.miss_supply+1
    return battery089.enabled() and req or nil
  end
  req.source=source
  return req
end

local function credit_paid(req,stats)
  req.grid_paid=energy088.transfer_grid_to_burner(req,stats,native_state()) or 0
end

local function fair_charge(owners,art,pantograph,stats,charge_budget)
  local groups,ids={},{}
  local pending,blocked={},{}
  local contacts,donors={},{}
  for _,e in ipairs(owners) do
    local req=eligible(e,art,pantograph,stats,nil,contacts,donors)
    if req then
      pending[#pending+1]=req
    end
    if req and req.source then
      local id=req.source.output.unit_number
      if not id then error("[EM066 PAID FAIL] donor EEI has no native unit_number") end
      if not groups[id] then
        groups[id]={source=req.source,requests={}}
        ids[#ids+1]=id
      end
      groups[id].requests[#groups[id].requests+1]=req
    end
  end
  -- Source topology, contact and donor authorization belong ONLY to an EM
  -- locomotive. Helpers cannot touch a mast directly and never get a second
  -- independent reservoir or second direct EEI sink.
  for _,target in ipairs(motor067.targets()) do
    local req=eligible(target.helper,art,pantograph,stats,target,contacts,donors)
    if req then
      pending[#pending+1]=req
    end
    if req and req.source then
      local id=req.source.output.unit_number
      if not groups[id] then groups[id]={source=req.source,requests={}};ids[#ids+1]=id end
      groups[id].requests[#groups[id].requests+1]=req
    end
  end
  table.sort(ids)
  for _,id in ipairs(ids) do
    local group=groups[id]
    local output=sink_for_output(group.source)
    if output then
      if output.electric_interface_mode~=defines.electric_interface_mode.secondary_input then
        output.electric_interface_mode=defines.electric_interface_mode.secondary_input
      end
      local requested=0
      for _,req in ipairs(group.requests) do
        requested=requested+req.want
        req.native_sink=output
      end
      -- Genuine 25kV native input power demand, never a virtual Lua consumer.
      -- Native EEI demand cannot exceed the aggregate 20MW per REAL bridge.
      -- Never reintroduce a 120MW single-station or global 120MW ceiling.
      local net=group.source.line_port.electric_network_id
      output.input_flow_limit=math.min(requested,
        phase_capacity(donors,net,group.source.line_port.force))
    end
    local available=output and output.valid and
      math.max(0,output.energy) or 0
    -- Finite max-min water-fill: an underfilled equal-priority locomotive
    -- receives its share before the first locomotive gets any second share.
    local pending={}
    for _,req in ipairs(group.requests) do
      if req.want>0 then pending[#pending+1]=req end
    end
    while available>0.0001 and #pending>0 do
      local share=available/#pending
      local delivered=0
      local next_pending={}
      for _,req in ipairs(pending) do
        local remaining=req.want-req.grant
        local amount=math.max(0,math.min(share,remaining))
        req.grant=req.grant+amount
        delivered=delivered+amount
        if remaining-amount>0.0001 then
          next_pending[#next_pending+1]=req
        end
      end
      if delivered<=0.0001 then break end
      available=math.max(0,available-delivered)
      pending=next_pending
    end
    for _,req in ipairs(group.requests) do credit_paid(req,stats) end
  end
  if not battery089.enabled() then return end
  local discharged=battery089.discharge(owners,pending,game.tick)
  -- A separate real tertiary-input sink keeps charging below traction and
  -- other loads. Charge only a consist with every traction request paid.
  for _,req in ipairs(pending) do
    if req.want-(req.grid_paid or 0)>0.05 then blocked[req.owner.train.id]=true end
  end
  local charging,cids,seen_train={},{},{}
  charge_budget=charge_budget or {}
  for _,e in ipairs(owners) do
    local train_id=e.train.id
    local want=not blocked[train_id] and not discharged[train_id] and not seen_train[train_id] and battery089.want(e) or 0
    if want>1 then
      local net,_,anchor=network_for_contact(e,art,pantograph,true)
      local key=net and anchor and dispatch089.network_key(anchor)
      local source=net and phase_donor(donors,net,e.force)
      if source and source.mode=='auto' and key and (charge_budget[key] or 0)>1 then
        local id=source.output.unit_number
        seen_train[e.train.id]=true
        if not charging[id] then charging[id]={source=source,owners={},key=key};cids[#cids+1]=id end
        charging[id].owners[#charging[id].owners+1]={e=e,want=want}
      end
    end
  end
  table.sort(cids)
  for _,id in ipairs(cids) do
    local c=charging[id];local output=sink_for_output(c.source,true)
    if output and (charge_budget[c.key] or 0)>1 then
      if output.electric_interface_mode~=defines.electric_interface_mode.tertiary_input then
        output.electric_interface_mode=defines.electric_interface_mode.tertiary_input
      end
      local requested=0;for _,r in ipairs(c.owners) do requested=requested+r.want end
      local allowance=math.min(requested,charge_budget[c.key])
      local available=math.min(allowance,math.max(0,output.energy))
      for _,r in ipairs(c.owners) do
        battery089.charge(r.e,c.source,output,math.min(r.want,available*r.want/requested),game.tick)
      end
      charge_budget[c.key]=math.max(0,charge_budget[c.key]-allowance)
      local want=0;for _,r in ipairs(c.owners) do want=want+battery089.want(r.e) end
      output.input_flow_limit=math.min(want,allowance,phase_capacity(donors,c.source.line_port.electric_network_id,c.source.line_port.force))
    end
  end
end

local function all_real_locomotives()
  -- Static 0.1.62 legacy Lua mock tests intentionally lack the actual native
  -- train_manager. In real Factorio 2.1.24 this manager always exists.
  if not (game and game.train_manager and game.train_manager.get_trains) then
    return {}
  end
  local owners={}
  for _,t in pairs(game.train_manager.get_trains{stock="em-electric-locomotive"}) do
    if t.valid then
      local groups=t.locomotives
      for _,heading in ipairs({"front_movers","back_movers"}) do
        for _,e in ipairs(groups[heading] or {}) do
          if e.valid and e.name=="em-electric-locomotive" then
            owners[#owners+1]=e
          end
        end
      end
    end
  end
  table.sort(owners,function(a,b)return a.unit_number<b.unit_number end)
  return owners
end

function M.requests(art,pantograph,dispatch)
  local helpers={}
  for _,target in ipairs(motor067.targets()) do
    local old=target.helper.burner and (target.helper.burner.remaining_burning_fuel or 0) or 0
    local cap=target.watts/60
    local left=pending_want(math.max(0,old),cap,cap)
    helpers[target.owner.unit_number]=(helpers[target.owner.unit_number] or 0)+left
  end
  -- The native EM070 planner otherwise sees zero factory-grid/line demand:
  -- a Lua locomotive has no native electrical energy source. Advertise only
  -- finite, verified pending train demand on that REAL anchor network.
  local requests,donors,charges,seen_train={},{},{},{}
  local sink_index=nil
  for _,e in ipairs(all_real_locomotives()) do
    local burner=e.burner
    if burner then
      local left=pending_want(math.max(0,burner.remaining_burning_fuel or 0),M.MAX_PER_TICK,M.BUFFER_CAP)+(helpers[e.unit_number] or 0)
      if left>1 and not (battery089.enabled() and e.train.speed==0 and not pantograph.departure_requested(e.train)) then
        local net,_,anchor=network_for_contact(e,art,pantograph)
        if net then
          local key=anchor and dispatch.network_key(anchor)
          if key then
            -- Keep ONLY cold-start bootstrap virtual demand. Once an actual
            -- native 25kV consumer is installed and connected, native
            -- flow_last_tick.secondary_demand is the real EM070 input signal.
            if not sink_index then
              sink_index={}
              local n=storage.em and storage.em.traction_native_068
              if n and n.sinks then
                for _,sink in pairs(n.sinks) do
                  if sink.valid and sink.electric_interface_mode==defines.electric_interface_mode.secondary_input then
                    local raw=sink.electric_network_id
                    if raw then
                      local f=sink.force.index
                      local row=sink_index[f]
                      if not row then row={};sink_index[f]=row end
                      row[raw]=true
                    end
                  end
                end
              end
            end
            local row=sink_index[e.force.index]
            local has_native=row and row[net] or false
            -- A native sink can outlive a contact outage. Once the bridge
            -- goes auto-idle, it cannot reactivate from sink demand alone:
            -- fair_charge only enables that sink after donor() is active.
            -- Restore the finite virtual BOOTSTRAP request while the donor
            -- is inactive, even if a valid native sink already exists.
            -- The request does not grant Joules; only the engine-paid sink
            -- can credit the real burner. Once donor() is active, native
            -- demand takes over without double-advertising the same train.
            local active_donor=phase_donor(donors,net,e.force)
            if not has_native or not active_donor then
              requests[key]=(requests[key] or 0)+
                left
            end
          end
        end
      end
      if battery089.enabled() and not seen_train[e.train.id] then
        local want=battery089.want(e)
        if want>1 then
          local net,_,anchor=network_for_contact(e,art,pantograph,true)
          local key=net and anchor and dispatch.network_key(anchor)
          if key then charges[key]=(charges[key] or 0)+want;seen_train[e.train.id]=true end
        end
      end
    end
  end
  return requests,charges
end

function M.on_tick(tick,art,pantograph,charge_budget)
  local stats=ensure()
  local n=native_state()
  -- Disabled default for every old sink. Only current live authenticated
  -- real-loco contact permits native 25kV current input this tick.
  for _,sink in pairs(n.sinks) do
    if sink.valid then sink.input_flow_limit=0 end
  end
  for _,sink in pairs(n.charge_sinks) do
    if sink.valid then sink.input_flow_limit=0;sink.output_flow_limit=0 end
  end
  local owners=all_real_locomotives()
  term094.prepare(owners,function(e) return network_for_contact(e,art,pantograph) end,tick)
  fair_charge(owners,art,pantograph,stats,charge_budget)
  if tick%60==0 then
    energy088.audit(stats)
    battery089.audit()
    retire_orphan_sinks(n,tick)
    retire_orphan_sinks(n,tick,true)
  end
end
return M