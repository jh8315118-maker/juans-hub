-- JUAN'S HUB | COMPACT v2.0.0
-- 8 BALL DUELS | Physics trajectory renderer | Delta / Luau
-- Note: engine integration is source-version dependent; verify in a private match.

local P=game:GetService('Players').LocalPlayer
local U=game:GetService('UserInputService')
local R=game:GetService('RunService')
local Core=game:GetService('CoreGui')
local KEY='JUAN-ACCESS-005'
local URL='https://nokeyscript.com/script/8-ball-script-autoplay/6747/raw/'
local C={bg=Color3.fromRGB(12,15,24),panel=Color3.fromRGB(20,26,39),card=Color3.fromRGB(29,38,55),blue=Color3.fromRGB(45,125,255),green=Color3.fromRGB(40,255,110),white=Color3.new(1,1,1),muted=Color3.fromRGB(145,160,185)}
local S={auto=false,lines=false,pockets=false,lowPerf=false,dark=false,ringSize=28,ringColor=C.green,lineThickness=2,targetFPS=30,robloxFPS=30}
local alive,engine=true,nil
local history={}
local fpsCap
pcall(function() fpsCap=setfpscap end)
if type(fpsCap)~='function' and type(getgenv)=='function' then pcall(function() fpsCap=getgenv().setfpscap end) end
local function applyCap(v)
 S.robloxFPS=v
 if type(fpsCap)~='function' then return false,'Executor does not support setfpscap' end
 local ok,e=pcall(fpsCap,v);return ok,ok and ('Roblox FPS cap: '..v) or tostring(e)
end
local function make(k,p,props)
 local o=Instance.new(k);for a,b in pairs(props or {}) do o[a]=b end;o.Parent=p;return o
end
local function round(o,r) make('UICorner',o,{CornerRadius=UDim.new(0,r or 7)}) end
local function label(p,t,pos,size,col,bold)
 return make('TextLabel',p,{Text=t,Position=pos,Size=size,BackgroundTransparency=1,TextColor3=col or C.white,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(p,t,pos,size)
 local b=make('TextButton',p,{Text=t,Position=pos,Size=size,BackgroundColor3=C.card,TextColor3=C.white,Font=Enum.Font.GothamSemibold,TextSize=11,AutoButtonColor=false});round(b);return b
end
local gui=make('ScreenGui',nil,{Name='JuansHub',ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=10001,ZIndexBehavior=Enum.ZIndexBehavior.Global})
pcall(function() gui.Parent=Core end);if not gui.Parent then gui.Parent=P:WaitForChild('PlayerGui') end
local function window(sz,pos)
 local f=make('Frame',gui,{Size=sz,Position=pos,BackgroundColor3=C.bg});round(f);make('UIStroke',f,{Color=C.blue,Transparency=.35})
 local v=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
 make('UIScale',f,{Scale=math.clamp(math.min((v.X-24)/440,(v.Y-24)/350),.65,1)});return f
end
-- Access screen
local access=window(UDim2.fromOffset(320,190),UDim2.new(.5,-160,.5,-95))
label(access,"JUAN'S HUB",UDim2.fromOffset(18,10),UDim2.new(1,-36,0,30),C.white,true).TextSize=18
label(access,'8 BALL DUELS | COMPACT 2.0.0',UDim2.fromOffset(18,42),UDim2.new(1,-36,0,22),C.blue,true)
local key=make('TextBox',access,{Position=UDim2.fromOffset(18,75),Size=UDim2.new(1,-36,0,36),BackgroundColor3=C.card,Text='',PlaceholderText='Access key...',TextColor3=C.white,Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false});round(key)
local unlock=button(access,'UNLOCK',UDim2.fromOffset(18,120),UDim2.new(1,-36,0,34));unlock.BackgroundColor3=C.blue
local msg=label(access,'Waiting for key...',UDim2.fromOffset(18,158),UDim2.new(1,-36,0,20),C.muted)
-- Loading
local load=window(UDim2.fromOffset(330,150),UDim2.new(.5,-165,.5,-75));load.Visible=false
label(load,"JUAN'S HUB",UDim2.fromOffset(18,10),UDim2.new(1,-36,0,28),C.white,true)
local stage=label(load,'Preparing...',UDim2.fromOffset(18,43),UDim2.new(1,-36,0,22),C.muted)
local track=make('Frame',load,{Position=UDim2.fromOffset(18,76),Size=UDim2.new(1,-36,0,12),BackgroundColor3=C.card});round(track)
local fill=make('Frame',track,{Size=UDim2.new(0,0,1,0),BackgroundColor3=C.blue});round(fill)
local pct=label(load,'0%',UDim2.fromOffset(18,98),UDim2.new(1,-36,0,22))
local function progress(n,t) fill.Size=UDim2.new(n/100,0,1,0);pct.Text=n..'%';stage.Text=t end
-- Main window
local main=window(UDim2.fromOffset(440,350),UDim2.new(.5,-220,.5,-175));main.Visible=false
local head=make('Frame',main,{Size=UDim2.new(1,0,0,48),BackgroundColor3=C.panel});round(head)
label(head,"JUAN'S HUB",UDim2.fromOffset(14,4),UDim2.new(0,175,0,25),C.white,true).TextSize=16
label(head,'8 BALL DUELS | 2.0.0',UDim2.fromOffset(15,27),UDim2.new(0,175,0,16),C.blue,true).TextSize=9
local hubFPS=label(head,'HUB: 0 / 30',UDim2.new(1,-180,0,5),UDim2.fromOffset(85,18),C.green,true);hubFPS.TextSize=10
local robloxFPS=label(head,'ROBLOX: 0 / 30',UDim2.new(1,-180,0,24),UDim2.fromOffset(105,18),C.white,true);robloxFPS.TextSize=10
local mini=button(head,'-',UDim2.new(1,-67,0,9),UDim2.fromOffset(27,27));local close=button(head,'X',UDim2.new(1,-35,0,9),UDim2.fromOffset(27,27))
local side=make('Frame',main,{Position=UDim2.fromOffset(9,57),Size=UDim2.new(0,112,1,-66),BackgroundColor3=C.panel});round(side)
local content=make('Frame',main,{Position=UDim2.fromOffset(130,57),Size=UDim2.new(1,-139,1,-66),BackgroundColor3=C.panel,ClipsDescendants=true});round(content)
local pages={}
local function page(n)
 local f=make('ScrollingFrame',content,{Name=n,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
 make('UIListLayout',f,{Padding=UDim.new(0,6)});make('UIPadding',f,{PaddingTop=UDim.new(0,9),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)});pages[n]=f;return f
end
local home=page('Home');local gameplay=page('Gameplay');local visuals=page('Visuals');local practice=page('Practice');local settings=page('Settings');local logs=page('Update Logs')
local function heading(p,t) local x=label(p,t,UDim2.new(),UDim2.new(1,0,0,27),C.white,true);x.LayoutOrder=1;x.TextSize=15 end
local function note(p,t,n) local x=label(p,t,UDim2.new(),UDim2.new(1,0,0,27),C.muted);x.LayoutOrder=n;return x end
local function action(p,t,n,fn) local b=button(p,t,UDim2.new(),UDim2.new(1,0,0,34));b.LayoutOrder=n;b.Activated:Connect(fn);return b end
local function setEngine(k,v) if engine and engine.State then engine.State[k]=v end end
local function applyTheme(on)
 local bg=on and Color3.fromRGB(12,15,24) or Color3.fromRGB(239,243,250)
 local panel=on and Color3.fromRGB(20,26,39) or Color3.fromRGB(218,226,238)
 local card=on and Color3.fromRGB(29,38,55) or Color3.fromRGB(250,252,255)
 local fg=on and Color3.new(1,1,1) or Color3.fromRGB(25,34,49)
 for _,o in ipairs(gui:GetDescendants()) do
  if o:IsA('Frame') or o:IsA('ScrollingFrame') then
   if o==main or o==access or o==load then o.BackgroundColor3=bg elseif o==side or o==content or o==head then o.BackgroundColor3=panel elseif o:IsA('Frame') and o.BackgroundTransparency<1 then o.BackgroundColor3=card end
  elseif o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox') then
   if o~=unlock then o.TextColor3=fg end
  end
 end
end
local function toggle(p,t,n,field)
 local b; b=action(p,t..' [OFF]',n,function()
  S[field]=not S[field];local on=S[field];b.Text=t..(on and ' [ON]' or ' [OFF]');b.BackgroundColor3=on and C.blue or C.card;setEngine(field,on)
  if field=='auto' and engine and engine.State and on then engine.State.requestPlan=true end
  if field=='dark' then applyTheme(on) end
 end);b.BackgroundColor3=S[field] and C.blue or C.card;return b
end
-- Home
heading(home,'WELCOME BACK');note(home,'Physics-based 8 Ball Duels control center.',2)
local status=label(home,'ENGINE: WAITING',UDim2.new(),UDim2.new(1,0,0,25),C.muted,true);status.LayoutOrder=3
local perf=label(home,'PERFORMANCE: READY',UDim2.new(),UDim2.new(1,0,0,24),C.green,true);perf.LayoutOrder=4
local featureText=label(home,'Autoplay OFF | Trajectory OFF | Pocket OFF',UDim2.new(),UDim2.new(1,0,0,35),C.muted);featureText.LayoutOrder=5
-- Gameplay
heading(gameplay,'GAMEPLAY');toggle(gameplay,'AUTOPLAY',2,'auto')
local hist
local function addHistory(t) table.insert(history,1,t);while #history>10 do table.remove(history) end;if hist then hist.Text=table.concat(history,'\n') end end
action(gameplay,'FIND BEST SHOT',3,function() if engine and engine.Plan then local ok=pcall(engine.Plan);addHistory(ok and 'Shot calculation requested' or 'Shot calculation failed') end end)
note(gameplay,'Find Best Shot requests a fresh physics search.',4)
-- Dropdowns
local function dropdown(p,title,opts,default,fn,order)
 local row=make('Frame',p,{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,LayoutOrder=order,ZIndex=5})
 local l=label(row,title,UDim2.new(),UDim2.new(.42,0,1,0),C.white,true);l.TextSize=10;l.ZIndex=6
 local b=button(row,opts[default].name,UDim2.new(.43,0,0,2),UDim2.new(.57,0,0,32));b.ZIndex=7
 local menu=make('Frame',row,{Position=UDim2.new(.43,0,0,36),Size=UDim2.new(.57,0,0,#opts*29),BackgroundColor3=C.panel,Visible=false,ZIndex=20});round(menu)
 make('UIListLayout',menu,{Padding=UDim.new(0,2)})
 local function choose(i) b.Text=opts[i].name;fn(opts[i].value);menu.Visible=false;row.Size=UDim2.new(1,0,0,36) end
 for i,v in ipairs(opts) do local q=button(menu,v.name,UDim2.new(0,3,0,0),UDim2.new(1,-6,0,27));q.LayoutOrder=i;q.ZIndex=21;q.Activated:Connect(function() choose(i) end) end
 b.Activated:Connect(function() menu.Visible=not menu.Visible;row.Size=UDim2.new(1,0,0,menu.Visible and 36+#opts*29 or 36) end)
 choose(default);return b
end
-- Visuals
heading(visuals,'VISUAL SETTINGS');toggle(visuals,'TRAJECTORY',2,'lines');toggle(visuals,'PREDICTED POCKET',3,'pockets');toggle(visuals,'LOW PERFORMANCE MODE',4,'lowPerf')
local colors={{name='Green',value=Color3.fromRGB(40,255,110)},{name='Cyan',value=Color3.fromRGB(0,210,255)},{name='Purple',value=Color3.fromRGB(180,80,255)},{name='Yellow',value=Color3.fromRGB(255,220,40)},{name='Red',value=Color3.fromRGB(255,55,65)},{name='White',value=C.white}}
local sizes,widths,fpsOpts={},{},{}
for _,v in ipairs({16,20,24,28,32,36,40,44}) do sizes[#sizes+1]={name=v..' px',value=v} end
for _,v in ipairs({1,2,3,4,5}) do widths[#widths+1]={name=v..' px',value=v} end
for _,v in ipairs({30,60,90,120,144}) do fpsOpts[#fpsOpts+1]={name=v..' FPS',value=v} end
local function setHubFPS(v) S.targetFPS=v;setEngine('targetFPS',v);hubFPS.Text='HUB: 0 / '..v end
local function setRobloxFPS(v) local ok,m=applyCap(v);robloxFPS.Text='ROBLOX: 0 / '..v end
local ringStatus
 dropdown(visuals,'RING COLOR',colors,1,function(v) S.ringColor=v;setEngine('ringColor',v) end,5)
 dropdown(visuals,'RING SIZE',sizes,4,function(v) S.ringSize=v;setEngine('ringSize',v) end,6)
 dropdown(visuals,'LINE WIDTH',widths,2,function(v) S.lineThickness=v;setEngine('lineThickness',v) end,7)
 dropdown(visuals,'HUB FPS',fpsOpts,1,setHubFPS,8)
 ringStatus=note(visuals,'Roblox FPS cap: waiting...',9)
 dropdown(visuals,'ROBLOX FPS',fpsOpts,1,function(v) local ok,m=applyCap(v);robloxFPS.Text='ROBLOX: 0 / '..v;ringStatus.Text=m;ringStatus.TextColor3=ok and C.green or Color3.fromRGB(255,170,70) end,10)
 note(visuals,'Solids: solid | Stripes: dotted | 8-ball: black | Cue: white',11)
 note(visuals,'Paths use the engine physics simulation, including collisions and cushion rebounds.',12)
-- Practice
heading(practice,'PRACTICE CENTER');note(practice,'Recent shot actions',2)
hist=label(practice,'No shot actions yet.',UDim2.new(),UDim2.new(1,0,0,120),C.muted);hist.LayoutOrder=3;hist.TextYAlignment=Enum.TextYAlignment.Top
action(practice,'CLEAR HISTORY',4,function() table.clear(history);hist.Text='No shot actions yet.' end)
-- Settings
heading(settings,'CUSTOMIZATION');toggle(settings,'DARK THEME',2,'dark')
local scale=1
action(settings,'CHANGE UI SCALE',3,function() scale=scale-.1;if scale<.7 then scale=1 end;for _,f in ipairs({main,access,load}) do local x=f:FindFirstChildOfClass('UIScale');if x then x.Scale=scale end end end)
action(settings,'HIDE HUB',4,function() main.Visible=false end)
local function unload() alive=false;if engine and engine.Unload then pcall(engine.Unload) end;gui:Destroy() end
action(settings,'UNLOAD HUB',5,unload);note(settings,'RightShift toggles the hub.',6)
-- Logs
heading(logs,'UPDATE LOGS')
for i,v in ipairs({'Physics-based path simulation','Ball-specific trajectory colors','Dotted stripe trajectories','Six pocket markers with target highlight','Independent trajectory and pocket toggles','Ring color and size controls','Line width and FPS controls','Low performance mode','Practice history','Mobile and PC controls'}) do note(logs,'✓ '..v,i+1) end
-- Navigation
for i,n in ipairs({'Home','Gameplay','Visuals','Practice','Settings','Update Logs'}) do local b=button(side,n,UDim2.fromOffset(6,7+(i-1)*41),UDim2.new(1,-12,0,34));b.TextSize=10;b.Activated:Connect(function() for _,f in pairs(pages) do f.Visible=false end;pages[n].Visible=true end) end
for n,f in pairs(pages) do f.Visible=n=='Home' end
-- Minimize / close
local minimized=false
mini.Activated:Connect(function() minimized=not minimized;side.Visible=not minimized;content.Visible=not minimized;main.Size=minimized and UDim2.fromOffset(440,48) or UDim2.fromOffset(440,350);mini.Text=minimized and '+' or '-' end)
close.Activated:Connect(unload)
-- Dragging
local dragging,dragStart,startPos=false
head.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true;dragStart=i.Position;startPos=main.Position end end)
U.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-dragStart;main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
U.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
U.InputBegan:Connect(function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.RightShift and not access.Visible and not load.Visible then main.Visible=not main.Visible end end)
-- Engine source patch helpers
local function replaceOnce(src,old,new)
 local a,b=src:find(old,1,true);assert(a,'Engine patch target missing: '..old:sub(1,90));return src:sub(1,a-1)..new..src:sub(b+1)
end
local function replaceBetween(src,startText,endText,replacement)
 local a=assert(src:find(startText,1,true),'Missing start marker: '..startText)
 local b=assert(src:find(endText,a+1,true),'Missing end marker: '..endText)
 return src:sub(1,a-1)..replacement..src:sub(b)
end
local function patch(src)
 src=replaceOnce(src,'local connections={}',[[state.pockets=false;state.lowPerf=false;state.ringSize=28;state.ringColor=Color3.fromRGB(40,255,110);state.lineThickness=2;state.targetFPS=30
local connections={}]])
 local panel="local panel=make('Frame',gui,{Size=UDim2.fromOffset(300,130),Position=UDim2.new(0,18,.5,-65),BackgroundColor3=Color3.fromRGB(16,18,25),BorderSizePixel=0,Active=true,ZIndex=10})"
 src=replaceOnce(src,panel,panel..'\npanel.Visible=false')
 src=replaceOnce(src,'if state.lines and not state.job then','if (state.lines or state.pockets) and not state.job then')
 src=replaceOnce(src,'state.drawAge+=dt;if state.drawAge<1/30 then return end;state.drawAge=0',"state.drawAge+=dt;local hz=math.clamp(tonumber(state.targetFPS) or 30,30,144);if state.lowPerf then hz=math.min(hz,30) end;local step=1/hz;if state.drawAge<step then return end;state.drawAge=state.drawAge%step;state.hubFrameCount=(state.hubFrameCount or 0)+1")
 local renderer=[[
local function draw()
 local c=state.current
 if (not state.lines and not state.pockets) or not ready(c) or not state.pathResult or state.pathResult.key~=state.key then
  hideLines();for _,r in pocketRings do r.Visible=false end;return
 end
 local n=0;local maxSeg=state.lowPerf and 220 or 600
 local cueId=Physics.CueNumber(c.Simulation)
 local palette={[1]=Color3.fromRGB(255,220,35),[2]=Color3.fromRGB(45,105,255),[3]=Color3.fromRGB(235,45,55),[4]=Color3.fromRGB(145,65,210),[5]=Color3.fromRGB(245,135,35),[6]=Color3.fromRGB(35,170,85),[7]=Color3.fromRGB(125,45,55)}
 local function ballColor(id)
  if id==cueId then return Color3.new(1,1,1),false end
  local b=state.pathResult.sim.Balls[id];local num=b and tonumber(b.Number or id)
  if num==8 then return Color3.new(0,0,0),false end
  if num and num>=9 and num<=15 then return palette[num-8] or Color3.new(1,1,1),true end
  return palette[num] or Color3.new(1,1,1),false
 end
 local function segment(a,b,color)
  local d=b-a;local len=d.Magnitude;if len<1 then return end
  local obj=lineObjects[n+1]
  if not obj then obj=make('Frame',gui,{BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=2,BackgroundTransparency=.08});lineObjects[n+1]=obj end
  n+=1;obj.Size=UDim2.fromOffset(len,math.clamp(tonumber(state.lineThickness) or 2,1,5));obj.Position=UDim2.fromOffset((a.X+b.X)*.5,(a.Y+b.Y)*.5);obj.Rotation=math.deg(math.atan2(d.Y,d.X));obj.BackgroundColor3=color;obj.Visible=true
 end
 if state.lines then
  for id,path in state.paths do
   local color,dotted=ballColor(id)
   for i=2,#path do
    if n>=maxSeg then break end
    local a,va=project(c,path[i-1]);local b,vb=project(c,path[i])
    if va and vb then
     if dotted then
      local d=b-a;local len=d.Magnitude;local unit=len>0 and d.Unit or Vector2.zero;local at=0
      while at<len and n<maxSeg do local finish=math.min(at+8,len);if finish>at then segment(a+unit*at,a+unit*finish,color) end;at+=13 end
     else segment(a,b,color) end
    end
   end
   if n>=maxSeg then break end
  end
 end
 for i=n+1,#lineObjects do lineObjects[i].Visible=false end
 if state.pockets then
  local pockets=Geometry.GetPockets(Physics.GetTable(c.Simulation));local target=state.pathResult.shot and state.pathResult.shot.call
  for i,pocket in ipairs(pockets) do
   local pos=pocket.BowlCentre or pocket.MouthCentre
   if pos then
    local screen,visible=project(c,pos);local ring=pocketRings[i]
    if not ring then
     ring=make('Frame',gui,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),ZIndex=4})
     round(ring,100);make('UIStroke',ring,{Thickness=2,Color=state.ringColor});pocketRings[i]=ring
    end
    local stroke=ring:FindFirstChildOfClass('UIStroke');local selected=target~=nil and pocket.Id==target
    ring.Size=UDim2.fromOffset(math.clamp(tonumber(state.ringSize) or 28,16,44),math.clamp(tonumber(state.ringSize) or 28,16,44))
    if stroke then stroke.Color=selected and state.ringColor or Color3.fromRGB(105,115,135);stroke.Thickness=selected and 3 or 1.5 end
    ring.Position=UDim2.fromOffset(screen.X,screen.Y);ring.Visible=visible
   end
  end
  for i=#pockets+1,#pocketRings do pocketRings[i].Visible=false end
 else for _,r in pocketRings do r.Visible=false end end
end
]]
 src=replaceOnce(src,'local function draw()', 'local pocketRings={}\nlocal function draw()')
 src=replaceBetween(src,'local function draw()','local function tick(dt)',renderer)
 return src
end
-- Start engine
local function start()
 progress(10,'Downloading engine...')
 local ok,src=pcall(function() return game:HttpGet(URL) end)
 if not ok or type(src)~='string' then error('Engine download failed') end
 progress(35,'Installing upgraded renderer...');src=patch(src)
 local run,e=loadstring(src);if not run then error(e or 'Engine compile failed') end
 progress(70,'Starting physics engine...');local result=run()
 if type(result)~='table' or not result.State then error('Engine did not return state') end
 engine=result
 for k,v in pairs(S) do engine.State[k]=v end
 local capOK,capMessage=applyCap(S.robloxFPS);ringStatus.Text=capMessage;ringStatus.TextColor3=capOK and C.green or Color3.fromRGB(255,170,70)
 progress(100,'Hub ready!');task.wait(.4)
 if alive then load.Visible=false;main.Visible=true;status.Text='ENGINE: LOADED';status.TextColor3=C.green end
end
unlock.Activated:Connect(function()
 if key.Text:gsub('%s','')~=KEY then msg.Text='Incorrect key.';return end
 access.Visible=false;load.Visible=true
 task.spawn(function() local ok,e=pcall(start);if not ok and alive then stage.Text='Error: '..tostring(e):sub(1,130);status.Text='ENGINE: FAILED';task.wait(1.5);if alive then load.Visible=false;access.Visible=true end end end)
end)
key.FocusLost:Connect(function(enter) if enter then unlock:Activate() end end)
-- Counters
local gameFrames,lastHubFrames,elapsed=0,0,0
R.RenderStepped:Connect(function(dt)
 if not alive then return end;gameFrames+=1;elapsed+=dt
 if elapsed>=.5 then
  local gameFPS=math.floor(gameFrames/elapsed);local count=engine and engine.State and tonumber(engine.State.hubFrameCount) or 0
  hubFPS.Text='HUB: '..math.floor((count-lastHubFrames)/elapsed)..' / '..S.targetFPS;robloxFPS.Text='ROBLOX: '..gameFPS..' / '..S.robloxFPS
  lastHubFrames=count;gameFrames=0;elapsed=0
 end
 featureText.Text='Autoplay '..(S.auto and 'ON' or 'OFF')..' | Trajectory '..(S.lines and 'ON' or 'OFF')..' | Pocket '..(S.pockets and 'ON' or 'OFF')
end)
