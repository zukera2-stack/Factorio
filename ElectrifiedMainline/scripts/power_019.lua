-- 0.1.12 rail-following visual contact graph, cosmetic sprites only; no MW transfer.
-- 0.1.27: C mast + native wire probe, no scripted overhead lines.
local M = {}
local axis056 = require("scripts.catenary_axis_056")
local view = require("scripts.overhead_geometry_012")
local face022 = require("scripts.mast_facing_022")
local limits = require("scripts.catenary_limits_029")
local mast034 = require("scripts.mast_visual_034")
local POLE,NORTH,SUB = "em-35kv-catenary-pole","em-35kv-catenary-pole-north","em-35kv-traction-substation"
local POLES={POLE,NORTH}
local function is_pole(name) return name==POLE or name==NORTH end
local SPAN,RADIUS = limits.STRAIGHT,3
local RAILS = {"em-high-speed-straight-rail","em-curved-high-speed-rail",
    "em-curved-high-speed-rail-b","em-half-diagonal-high-speed-rail"}
local RAIL_SET = {}
for _,name in pairs(RAILS) do RAIL_SET[name]=true end

function M.ensure_storage()
    storage.em=storage.em or {}
    storage.em.power_019=storage.em.power_019 or {version=6,nodes={},edges={},rail_queue={},sprites={}}
    local s=storage.em.power_019
    s.nodes=s.nodes or {};s.edges=s.edges or {};s.rail_queue=s.rail_queue or {}
    s.sprites=s.sprites or {}
    return s
end
local function edge_key(a,b)
    if a>b then a,b=b,a end
    return tostring(a)..":"..tostring(b)
end
local function delete_edge(s,key)
    local e=s.edges[key]
    if not e then return end
    local ids=e.render_ids or {e.contact_render,e.messenger_render}
    for _,id in pairs(ids) do
        if id then
            local o=rendering.get_object_by_id(id)
            if o and o.valid then o.destroy() end
        end
    end
    s.edges[key]=nil
end
local function clear_sprite(s,id)
    local rid=s.sprites[id]
    if rid then
        local o=rendering.get_object_by_id(rid)
        if o and o.valid then o.destroy() end
    end
    s.sprites[id]=nil
end
local function render_sprite(s,e)
    local id=e.unit_number
    if not id then return end
    clear_sprite(s,id)
    -- Both native mast sprites are SHAFT ONLY: restored separate arm for
    -- the north-side shorter mast; never suppress the cantilever here.
    -- 0.1.33 skipped NORTH here, leaving bare shafts (user screenshot).
    local n=s.nodes[id]
    local face=n and n.face or "east"
    local obj=rendering.draw_sprite{
        sprite="em-35kv-facing-"..face,
        surface=e.surface,
        target={entity=e,offset={0,mast034.cantilever_shift(e.name)}},
        -- Native shaft is drawn by the engine on the object layer.
        -- The C arm must be in front of its own native mounting plate.
        render_layer="higher-object-above",
    }
    s.sprites[id]=obj.id
end
local function rail_tangent(e)
    local rails=e.surface.find_entities_filtered{
        position=e.position,radius=RADIUS,name=RAILS,force=e.force}
    local best,d2=nil,math.huge
    for _,r in pairs(rails) do
        local x,y=e.position.x-r.position.x,e.position.y-r.position.y
        local v=x*x+y*y
        if r.valid and v<d2 then best,d2=r,v end
    end
    if not best then return nil end
    local dx,dy=e.position.x-best.position.x,e.position.y-best.position.y
    local tx,ty
    if best.name=="em-high-speed-straight-rail" or d2<0.64 then
        local angle=(best.direction%16)*math.pi/8
        tx,ty=math.sin(angle),-math.cos(angle)
    else
        local length=math.sqrt(d2)
        tx,ty=-dy/length,dx/length
    end
    if tx < -0.000001 or (math.abs(tx)<0.000001 and ty<0) then
        tx,ty=-tx,-ty
    end
    local cross=tx*dy-ty*dx
    local side=cross>0.25 and 1 or (cross < -0.25 and -1 or 0)
    return tx,ty,side,best
end
local function register(s,e)
    local id=e.unit_number
    if not id then return end
    local n={id=id,name=e.name,x=e.position.x,y=e.position.y,
        surface_index=e.surface.index,force_name=e.force.name,
        rail_adjacent=e.name==SUB}
    if is_pole(e.name) then
        local rail
        n.tx,n.ty,n.side,rail=rail_tangent(e)
        n.rail_adjacent=n.tx~=nil
        n.rail_id=rail and rail.unit_number or nil
        -- The visual G-arm must face the closest point of running track,
        -- not the arbitrary entity center of a curved/half-diagonal rail.
        -- Rail tangent and contact-line graph semantics remain unchanged.
        local rails=e.surface.find_entities_filtered{
            position=e.position,radius=RADIUS,name=RAILS,force=e.force}
        local reference=face022.nearest(e.position,rails,
            defines.rail_direction.front,defines.rail_direction.back,
            defines.rail_layer.ground)
        local target=reference and reference.point or (rail and rail.position)
        n.face=view.face(e.position,target)
        n.face_source=reference and reference.method or "no_rail_default"
        n.face_rail_name=reference and reference.rail_name or nil
        n.face_target=target and {x=target.x,y=target.y} or nil
    end
    s.nodes[id]=n
end
local function resolve(s,id)
    if s.preview and s.preview.unit_number==id then return s.preview end
    local n=s.nodes[id]
    if not n then return nil end
    local e=game.get_entity_by_unit_number(id)
    if e and e.valid and e.name==n.name and
        e.surface.index==n.surface_index and e.force.name==n.force_name then
        return e
    end
end
-- This is deliberately *not* RailSignalPrototype: no changes to train blocks.
-- Check real rail connectivity, so nearby but independent tracks do not join.
-- EM087C: a native rail segment has no interior branch, signal or stop.
-- Certify ONLY a complete cardinal straight HSR chain, with exact 2-tile
-- spacing and the same force/surface. A reachable boundary with an external
-- HSR neighbour defeats the certificate (the original bounded walk wins).
-- This is a per-plan read of the engine, never a persistent permission.
local function native_straight_path(start,b,max_walk,context)
    if not context or context.disable_native_segments then return nil end
    if start.name~="em-high-speed-straight-rail" then return nil end
    context.native_segments=context.native_segments or {}
    local segments=context.native_segments
    local id=start.unit_number
    local c=segments[id]
    if c==nil then
        -- Avoid copying arbitrarily large segments to Lua. A 100km line
        -- therefore falls back to the ordinary bounded walker.
        local ok,rails=pcall(function()
            if start.get_rail_segment_length()>8192 then return nil end
            return start.get_rail_segment_rails(defines.rail_direction.front)
        end)
        if not ok or not rails or #rails<2 then segments[id]=false;return nil end
        local positions,seen,ordered={},{},{}
        local axis,step,first,last,prev
        local force,surface=start.force,start.surface
        local good=true
        for i,r in ipairs(rails) do
            if not (r.valid and r.name==start.name and r.unit_number and
                r.force==force and r.surface==surface and not seen[r.unit_number]) then good=false;break end
            local pos=r.position
            if prev then
                local dx,dy=pos.x-prev.x,pos.y-prev.y
                local ax=(math.abs(dx)==2 and dy==0) and 'x' or ((math.abs(dy)==2 and dx==0) and 'y' or nil)
                local d=ax and (ax=='x' and dx or dy)
                if not ax or (axis and (axis~=ax or step~=d)) then good=false;break end
                axis,step=ax,d
            end
            if i==1 then first=r end
            last=r;prev=pos;seen[r.unit_number]=true;positions[r.unit_number]=(i-1)*2;ordered[i]=r
        end
        if good and seen[id] and axis then
            local function outside(r)
                for _,d in ipairs({defines.rail_direction.front,defines.rail_direction.back}) do
                    for _,turn in ipairs({defines.rail_connection_direction.straight,defines.rail_connection_direction.left,defines.rail_connection_direction.right}) do
                        local n=r.get_connected_rail{rail_direction=d,rail_connection_direction=turn}
                        if n and n.valid and RAIL_SET[n.name] and n.unit_number and n.force==force and n.surface==surface and not seen[n.unit_number] then return true end
                    end
                end
                return false
            end
            c={positions=positions,ordered=ordered,last=(#rails-1)*2,left_external=outside(first),right_external=outside(last)}
            for rid in pairs(seen) do segments[rid]=c end
        else
            for _,r in ipairs(rails) do if r.valid and r.unit_number then segments[r.unit_number]=false end end
            segments[id]=false;return nil
        end
    end
    if not c then return nil end
    local from,to=c.positions[id],c.positions[b.rail_id]
    if from==nil then return nil end
    if (c.left_external and from<=max_walk) or (c.right_external and c.last-from<=max_walk) then return nil end
    -- Certified cardinal segment, no reachable external HSR continuation.
    -- Every admissible bounded walk stays on this chain. An absent target
    -- (e.g. a parallel disconnected line) cannot be reached. False is a
    -- proven negative, nil means unknown and invokes the exact walker.
    if to==nil then return false end
    local length=math.abs(from-to)
    if length>max_walk then return false end
    -- Original bounded search allows 192 accepted pops. On a chain spaced
    -- exactly 2 tiles, at most 2*floor(max_walk/2)+1 nodes can be popped.
    if length<=max_walk and 2*math.floor(max_walk/2)+1<=192 then
        context.native_segment_hits=(context.native_segment_hits or 0)+1
        local result={length=length,curved=false}
        if context.capture_paths then
            result.rails={}
            for i=math.min(from,to)/2+1,math.max(from,to)/2+1 do
                result.rails[#result.rails+1]=c.ordered[i]
            end
        end
        return result
    end
    return nil
end
function M.attached_rail(a)
    local surface=game.surfaces[a.surface_index]
    local force=game.forces[a.force_name]
    if not (surface and force and a.rail_id) then return nil end
    for _,r in pairs(surface.find_entities_filtered{
        position={x=a.x,y=a.y},radius=RADIUS,name=RAILS,force=force}) do
        if r.valid and r.unit_number==a.rail_id then return r end
    end
end
local function rail_path_info(a,b,max_distance,context)
    if not (a and b and a.rail_id and b.rail_id
        and a.surface_index==b.surface_index
        and a.force_name==b.force_name) then return nil end
    local surface=game.surfaces[a.surface_index]
    local force=game.forces[a.force_name]
    if not (surface and force) then return nil end
    local start=context and a.id and context.starts[a.id]
    if start==nil then
        for _,r in pairs(surface.find_entities_filtered{
            position={x=a.x,y=a.y},radius=RADIUS,name=RAILS,force=force}) do
            if r.unit_number==a.rail_id then start=r;break end
        end
        if context and a.id then context.starts[a.id]=start or false end
    end
    if not (start and start.valid and RAIL_SET[start.name]) then return nil end
    local straight="em-high-speed-straight-rail"
    if a.rail_id==b.rail_id then
        return {length=0,curved=start.name~=straight,rails=context and context.capture_paths and {start} or nil}
    end
    local directions={defines.rail_direction.front,defines.rail_direction.back}
    local turns={defines.rail_connection_direction.straight,
        defines.rail_connection_direction.left,defines.rail_connection_direction.right}
    -- Phase-local cache: the technical plan reads native rail adjacency but
    -- never mutates rails. Reuse only exact ordered neighbours during this
    -- synchronous plan; no cache across ticks, events or save/load.
    local function neighbours(rail)
        local id=rail.unit_number
        local result=context and context.neighbours[id]
        if result then return result end
        result={}
        local pos=rail.position
        for _,d in ipairs(directions) do
            for _,turn in ipairs(turns) do
                local other=rail.get_connected_rail{
                    rail_direction=d,rail_connection_direction=turn}
                if other and other.valid and RAIL_SET[other.name]
                    and other.unit_number and other.force.name==a.force_name
                    and other.surface.index==a.surface_index then
                    local op=other.position
                    local dx=op.x-pos.x
                    local dy=op.y-pos.y
                    result[#result+1]={rail=other,id=other.unit_number,
                        length=math.max(1,math.sqrt(dx*dx+dy*dy)),curved=other.name~=straight}
                end
            end
        end
        if context then context.neighbours[id]=result end
        return result
    end
    -- Bounded lowest-cost rail walk; never traverse vanilla, elevated,
    -- enemy or disconnected rail. Cost is approximate entity-centre path
    -- distance, not Factorio's exact rail spline length.
    local max_walk=max_distance or (limits.STRAIGHT*1.5+4)
    local direct=native_straight_path(start,b,max_walk,context)
    if direct==false then return nil end
    if direct then return direct end
    -- Resume the exact original bounded traversal for another target from
    -- the same start, ONLY within the synchronous technical plan. Each
    -- target uses its first accepted pop, with the same tie order and cap.
    local walk
    if context then
        context.walks=context.walks or {}
        local row=context.walks[a.rail_id]
        if not row then row={};context.walks[a.rail_id]=row end
        walk=row[max_walk]
        if not walk then
            walk={queue={{rail=start,id=a.rail_id,length=0,curved=start.name~=straight,
                path=context.capture_paths and {rail=start} or nil}},
                best={[a.rail_id]=0},visited=0,results={}}
            row[max_walk]=walk
        end
    else
        walk={queue={{rail=start,id=a.rail_id,length=0,curved=start.name~=straight}},
            best={[a.rail_id]=0},visited=0,results={}}
    end
    if walk.results[b.rail_id] then return walk.results[b.rail_id] end
    local queue,best=walk.queue,walk.best
    while #queue>0 and walk.visited<192 do
        local best_i=1
        for i=2,#queue do
            if queue[i].length<queue[best_i].length then best_i=i end
        end
        local cur=table.remove(queue,best_i)
        if cur.length<=best[cur.id]+0.00001 then
            walk.visited=walk.visited+1
            if not walk.results[cur.id] then
                walk.results[cur.id]={length=cur.length,curved=cur.curved,path=cur.path}
            end
            if not context and cur.id==b.rail_id then return walk.results[cur.id] end
            for _,other in ipairs(neighbours(cur.rail)) do
                local cost=cur.length+other.length
                if cost<=max_walk and
                    (not best[other.id] or cost<best[other.id]-0.00001) then
                    best[other.id]=cost
                    queue[#queue+1]={rail=other.rail,id=other.id,length=cost,
                        curved=cur.curved or other.curved,
                        path=cur.path and {rail=other.rail,previous=cur.path} or nil}
                end
            end
            if cur.id==b.rail_id then return walk.results[cur.id] end
        end
    end
    return nil
end
local function connected_rail_path(a,b)
    return rail_path_info(a,b)~=nil
end
-- HSR continuity only; no geometric side/angle gate.
function M.technical_path(a,b,context)
    if not (a and b and a.rail_adjacent and b.rail_adjacent) then return nil end
    return rail_path_info(a,b,limits.WIRE_REACH*1.5+4,context)
end

-- Deterministic complete cosmetic plan, no rail walk.
-- Feeder metadata remains for future substation work.
local function build_edges(s)
    s.visual_plan_dirty=nil
    for key in pairs(s.edges) do delete_edge(s,key) end
    s.edges=axis056.plan(s.nodes)
    for id,n in pairs(s.nodes) do
        if n.name==SUB then
            local e=resolve(s,id)
            if e then
                local best,nearest=SPAN*SPAN+1,nil
                for _,pole in pairs(e.surface.find_entities_filtered{
                    position=e.position,radius=SPAN,name=POLES,force=e.force}) do
                    local q=s.nodes[pole.unit_number]
                    if q and q.rail_adjacent then
                        local dx,dy=q.x-n.x,q.y-n.y
                        local d=dx*dx+dy*dy
                        if d<best or (d==best and nearest and q.id<nearest) then best,nearest=d,q.id end
                    end
                end
                if nearest then s.edges[edge_key(id,nearest)]={a=id,b=nearest,kind="feeder",corner=false} end
            end
        end
    end
end
-- EM149B: coalesce real mast/rail notifications until the first graph
-- consumer. Registration and arm rendering still happen in their own events.
-- Never defer native topology validation or the paid energy phase.
local function flush_visual_plan(s)
    if s.visual_plan_dirty then build_edges(s) end
end
-- An unraised create_entity has no build event. Compare native rail identities,
-- not just counts: a cut and a replacement can leave the count unchanged.
-- The inventory only schedules geometry work; it never grants contact or power.
local function audit_rail_inventory(s)
    local surfaces={}
    for _,node in pairs(s.nodes) do surfaces[node.surface_index]=true end
    local previous=s.rail_inventory or {}
    local current,changed={},{}
    for index in pairs(surfaces) do
        local surface=game.surfaces[index]
        if surface then
            local rails=surface.find_entities_filtered{name=RAILS}
            local old=previous[index]
            local dirty=not old or old.count~=#rails
            if not dirty then
                for _,rail in ipairs(rails) do
                    if not old.ids[rail.unit_number] then dirty=true;break end
                end
            end
            if dirty then
                local ids={}
                for _,rail in ipairs(rails) do ids[rail.unit_number]=true end
                current[index]={count=#rails,ids=ids}
                changed[index]=true
            else
                current[index]=old
            end
        end
    end
    s.rail_inventory=current
    if not next(changed) then return false end

    local attachment_changed=false
    for id,node in pairs(s.nodes) do
        if changed[node.surface_index] and is_pole(node.name) then
            local pole=resolve(s,id)
            if pole then
                register(s,pole)
                local fresh=s.nodes[id]
                if fresh.face~=node.face then render_sprite(s,pole) end
                if fresh.rail_id~=node.rail_id or fresh.face~=node.face
                    or fresh.force_name~=node.force_name then attachment_changed=true end
            end
        end
    end
    -- A cold save often already has an exact notified plan. Preserve its live
    -- edges and avoid a second copper sync when observation found no change.
    local plan={nodes=s.nodes,edges={}}
    build_edges(plan)
    local different=false
    for key,edge in pairs(plan.edges) do
        local old=s.edges[key]
        if not old or old.kind~=edge.kind or old.axis_length~=edge.axis_length
            or old.axis~=edge.axis or old.corner~=edge.corner then different=true;break end
    end
    if not different then
        for key in pairs(s.edges) do
            if not plan.edges[key] then different=true;break end
        end
    end
    if different then
        for key in pairs(s.edges) do delete_edge(s,key) end
        s.edges=plan.edges
    end
    -- The comparison above was against a fresh complete plan, including
    -- all registered mast events already delivered in this Lua phase.
    s.visual_plan_dirty=nil
    return different or attachment_changed
end
-- Collect one set of affected physical nodes across a synchronous rail batch.
-- Preserve the existing search radius and immediate mast event semantics.
local function collect_refresh(s,surface,force,pos,touched)
    for _,e in pairs(surface.find_entities_filtered{
        position=pos,radius=SPAN*2+2,name={POLE,NORTH,SUB},force=force}) do
        if e.valid and s.nodes[e.unit_number] then touched[e.unit_number]=e end
    end
end
local function apply_refresh(s,touched)
    for id,e in pairs(touched) do
        register(s,e)
        if is_pole(e.name) then render_sprite(s,e) end
    end
    -- Preserve the feeder neighbourhood of every touched pole. Each pole
    -- needs this lookup only once, regardless of overlapping refresh circles.
    local additional={}
    for _,e in pairs(touched) do
        if is_pole(e.name) then
            for _,sub in pairs(e.surface.find_entities_filtered{
                position=e.position,radius=SPAN,name=SUB,force=e.force}) do
                if sub.valid and s.nodes[sub.unit_number] and not touched[sub.unit_number] then
                    additional[sub.unit_number]=sub
                end
            end
        end
    end
    for id,e in pairs(additional) do register(s,e) end
    -- The graph is consumed only after power019.on_tick, or explicitly
    -- through graph()/status(). Ghost preview has its own fresh dry-run.
    s.visual_plan_dirty=true
end
local function refresh(surface,force,pos)
    local s=M.ensure_storage()
    local touched={}
    collect_refresh(s,surface,force,pos,touched)
    apply_refresh(s,touched)
end
function M.rebuild_all()
    local s=M.ensure_storage()
    for key in pairs(s.edges) do delete_edge(s,key) end
    for id in pairs(s.sprites) do clear_sprite(s,id) end
    s.nodes={};s.edges={};s.rail_queue={};s.sprites={}
    for _,surface in pairs(game.surfaces) do
        for _,e in pairs(surface.find_entities_filtered{name={POLE,NORTH,SUB}}) do
            if e.valid and e.unit_number then
                register(s,e)
                if is_pole(e.name) then render_sprite(s,e) end
            end
        end
    end
    s.version=6
    s.rail_inventory=nil
    build_edges(s)
    log("[ElectrifiedMainline][25kv] rebuilt rail-axis cosmetic graph (056)")
end
function M.on_built(event)
    local e=event.entity
    if not (e and e.valid and (is_pole(e.name) or e.name==SUB)) then return end
    local s=M.ensure_storage()
    register(s,e)
    if is_pole(e.name) and not s.nodes[e.unit_number].rail_adjacent then
        local player=event.player_index and game.get_player(event.player_index)
        if player and player.valid then player.print({"message.em-35kv-no-rail"}) end
    end
    refresh(e.surface,e.force,e.position)
    if is_pole(e.name) then
        local n=s.nodes[e.unit_number]
        if n then
            local target=n.face_target
            log(string.format(
                "[ElectrifiedMainline][face022] pole=(%.3f,%.3f) face=%s via=%s rail=%s target=%s",
                n.x,n.y,tostring(n.face),tostring(n.face_source),
                tostring(n.face_rail_name),target and
                string.format("(%.3f,%.3f)",target.x,target.y) or "nil"))
        end
    end
end
function M.on_removed(event)
    local e=event.entity
    if not (e and e.valid and (is_pole(e.name) or e.name==SUB)) then return end
    local s=M.ensure_storage()
    s.nodes[e.unit_number]=nil
    clear_sprite(s,e.unit_number)
    local stale={}
    for key,edge in pairs(s.edges) do
        if edge.a==e.unit_number or edge.b==e.unit_number then
            stale[#stale+1]=key
        end
    end
    for _,key in pairs(stale) do delete_edge(s,key) end
    -- The entity is still alive during removal; missing node excludes it.
    refresh(e.surface,e.force,e.position)
end
function M.on_rail_changed(e,built)
    if not (e and e.valid and RAIL_SET[e.name]) then return end
    -- The ordinary event queue already covers this identity. Keep the audit
    -- baseline in step without acknowledging any unrelated silent edits.
    local s=M.ensure_storage()
    local row=s.rail_inventory and s.rail_inventory[e.surface.index]
    local id=e.unit_number
    if row and id then
        if built and not row.ids[id] then row.ids[id]=true;row.count=row.count+1
        elseif built==false and row.ids[id] then row.ids[id]=nil;row.count=row.count-1 end
    end
    M.queue_rail_change(e.surface.index,e.force.name,e.position)
end
-- Destruction notifications carry no live entity. Use its recorded location
-- to run exactly the same local mast refresh before next settlement.
function M.queue_rail_change(surface_index,force_name,position)
    local s=M.ensure_storage()
    local x,y=position.x,position.y
    local key=tostring(surface_index)..":"..force_name..":"..
        tostring(math.floor(x/4))..":"..tostring(math.floor(y/4))
    s.rail_queue[key]={surface_index=surface_index,
        force_name=force_name,position={x=x,y=y},tick=game.tick+1}
end
function M.on_tick(tick)
    local s=M.ensure_storage()
    -- Additive v5 -> v6: optional pending visual plan, persisted in storage.
    -- Keep the v5 rail inventory; older saves still require its initialization.
    if s.version~=6 then
        if s.version~=5 then s.rail_inventory=nil end
        s.version=6
    end
    -- Initialize a v4 disk save immediately. Its first periodic copper sync
    -- should not also pay for a one-time visual migration on a stable line.
    local audited=(not s.rail_inventory or tick%600==0) and audit_rail_inventory(s)
    if not next(s.rail_queue) then
        flush_visual_plan(s)
        return audited
    end
    local buckets,changes={},{}
    local changed=false
    for key,change in pairs(s.rail_queue) do
        if tick>=change.tick then
            s.rail_queue[key]=nil
            changed=true
            changes[#changes+1]=change
            local surface=game.surfaces[change.surface_index]
            local force=game.forces[change.force_name]
            if surface and force then
                for _,pole in pairs(surface.find_entities_filtered{
                    -- A removed middle rail can be 8+ tiles from BOTH masts.
                    -- Rescan the full eligible span, not just a 5-tile circle.
                    position=change.position,radius=limits.WIRE_REACH*1.5+4+RADIUS,
                    name=POLES,force=force}) do
                    local bucket=tostring(surface.index)..":"..force.name..":"..
                        tostring(math.floor(pole.position.x/16))..":"..
                        tostring(math.floor(pole.position.y/16))
                    buckets[bucket]={surface=surface,force=force,
                        position={x=pole.position.x,y=pole.position.y}}
                end
            end
        end
    end
    if next(buckets) then
        local touched={}
        for _,entry in pairs(buckets) do
            collect_refresh(s,entry.surface,entry.force,entry.position,touched)
        end
        apply_refresh(s,touched)
    end
    flush_visual_plan(s)
    -- Even a rail-only edit can split a technical path.
    if audited then return true end
    return changed,changes
end
function M.status(player)
    local s=M.ensure_storage()
    flush_visual_plan(s)
    local poles,subs,contacts,feeders,stale,turns=0,0,0,0,0,0
    for id,n in pairs(s.nodes) do
        if is_pole(n.name) then poles=poles+1 else subs=subs+1 end
        if not resolve(s,id) then stale=stale+1 end
    end
    for _,e in pairs(s.edges) do
        if e.kind=="contact" then
            contacts=contacts+1
            if e.corner then turns=turns+1 end
        elseif e.kind=="feeder" then feeders=feeders+1 end
    end
    player.print("[ElectrifiedMainline][25kv] poles="..poles..
        " substations="..subs.." contact_spans="..contacts..
        " feeder_lines="..feeders.." curved_spans="..turns..
        " oriented_sprites="..tostring(s.sprites and (function()
            local count=0;for _ in pairs(s.sprites) do count=count+1 end
            return count end)() or 0).." stale_nodes="..stale..
        " visual_span=32 tech_reach=40 energized=NO transfer_MW=0")
end
-- Share the same RailEnd projection with non-native ghost images.
-- This does not mutate real poles or their contact graph.
function M.facing_at(entity)
    local rails=entity.surface.find_entities_filtered{
        position=entity.position,radius=RADIUS,name=RAILS,force=entity.force}
    local reference=face022.nearest(entity.position,rails,
        defines.rail_direction.front,defines.rail_direction.back,
        defines.rail_layer.ground)
    return view.face(entity.position,reference and reference.point)
end
-- Dry-run the SAME real placement graph calculation on a local copy.
-- Only predicts one hypothetical real mast against currently built masts.
-- No create/destroy, no rendering, no mutation of real nodes/edges.
function M.preview_at(ghost)
    local live=M.ensure_storage()
    local id=9007199254740991
    local e={unit_number=id,name=ghost.ghost_name,position=ghost.position,
        surface=ghost.surface,force=ghost.force,valid=true}
    if not is_pole(e.name) then return nil,{} end
    local s={nodes={},edges={},preview=e}
    for k,n in pairs(live.nodes) do s.nodes[k]=n end
    register(s,e)
    local n=s.nodes[id]
    local touched={[id]=e}
    for _,other in pairs(e.surface.find_entities_filtered{
        position=e.position,radius=SPAN*2+2,name={POLE,NORTH,SUB},force=e.force}) do
        if other.valid and s.nodes[other.unit_number] then
            register(s,other);touched[other.unit_number]=other
        end
    end
    -- The hypothetical mast cannot have an axis edge into another
    -- surface or force. Keep the full returned nodes for compatibility.
    local group={}
    for k,node in pairs(s.nodes) do
        if node.surface_index==n.surface_index and node.force_name==n.force_name then group[k]=node end
    end
    s.edges=axis056.plan(group)
    local spans={}
    for _,edge in pairs(s.edges) do
        if edge.kind=="contact" and (edge.a==id or edge.b==id) then
            spans[#spans+1]={a=s.nodes[edge.a],b=s.nodes[edge.b],corner=edge.corner}
        end
    end
    return n,spans,s.nodes
end
-- Read-only visual graph view.
function M.graph()
    local s=M.ensure_storage()
    flush_visual_plan(s)
    return s
end
-- Used by pure-Lua regression to prove disconnected ВСМ tracks are rejected.
M.connected_rail_path=connected_rail_path
M.rail_path_info=rail_path_info
return M
