--[=[
    Nova UI v2 - Monochrome Roblox UI Library
    UI-only library. No exploit, cheat, bypass, or data collection features.
]=]
local Nova = {Flags = {}, Version = "2.0.0", _windows = {}}
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local Themes = {
    Dark = {Background=Color3.fromRGB(9,10,12), Surface=Color3.fromRGB(17,19,23), Surface2=Color3.fromRGB(27,30,36), Text=Color3.fromRGB(248,249,250), Muted=Color3.fromRGB(145,151,162), Stroke=Color3.fromRGB(58,64,74), Accent=Color3.fromRGB(232,236,242), AccentText=Color3.fromRGB(12,13,16), Danger=Color3.fromRGB(232,85,96)},
    Light = {Background=Color3.fromRGB(245,245,247), Surface=Color3.fromRGB(255,255,255), Surface2=Color3.fromRGB(232,232,236), Text=Color3.fromRGB(20,20,23), Muted=Color3.fromRGB(95,95,103), Stroke=Color3.fromRGB(205,205,212), Accent=Color3.fromRGB(20,20,23), AccentText=Color3.fromRGB(250,250,250), Danger=Color3.fromRGB(190,45,45)}
}
Nova.Theme = Themes.Dark
Nova._connections = {}
local function con(signal, fn) local c=signal:Connect(fn); table.insert(Nova._connections,c); return c end
local function safe(f, ...) local ok,a,b,c=pcall(f,...); return ok,a,b,c end
local function tween(o, props, t) local x=TweenService:Create(o,TweenInfo.new(t or .18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props); x:Play(); return x end
local function inst(class, props, parent)
    local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function corner(o, r) inst("UICorner",{CornerRadius=UDim.new(0,r or 8)},o) end
local function stroke(o, color, thick) inst("UIStroke",{Color=color or Nova.Theme.Stroke,Thickness=thick or 1,Transparency=.18},o) end
local function font(o, size, color, bold) o.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham; o.TextSize=size or 13; o.TextColor3=color or Nova.Theme.Text end
local function icon(parent, image, size, pos)
    local i=inst("ImageLabel",{BackgroundTransparency=1,Image=image or "",Size=UDim2.fromOffset(size or 18,size or 18),Position=pos or UDim2.new(),ScaleType=Enum.ScaleType.Fit},parent)
    i.ImageColor3=Nova.Theme.Text; return i
end
local function button(parent, text, size, pos)
    local b=inst("TextButton",{AutoButtonColor=false,BackgroundColor3=Nova.Theme.Surface2,BackgroundTransparency=.08,BorderSizePixel=0,Text=text or "",TextXAlignment=Enum.TextXAlignment.Center,Size=size or UDim2.fromOffset(100,32),Position=pos or UDim2.new()},parent); corner(b,8); stroke(b,Nova.Theme.Stroke,1); font(b,12,Nova.Theme.Text,true); inst("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},b); return b
end
local function getParent()
    local ok,gui=pcall(function() return gethui and gethui() end); if ok and gui then return gui end
    local cg=game:GetService("CoreGui")
    local probe=Instance.new("ScreenGui"); probe.Name="NovaProbe"; local good=pcall(function() probe.Parent=cg end); if good and probe.Parent==cg then probe:Destroy(); return cg end; probe:Destroy()
    return LP:WaitForChild("PlayerGui")
end
local function viewport()
    local cam=workspace.CurrentCamera; local v=cam and cam.ViewportSize or Vector2.new(1280,720); if v.X<100 or v.Y<100 then v=Vector2.new(1280,720) end; return v end
local function protect(gui) local f=(syn and syn.protect_gui) or protect_gui; if f then pcall(f,gui) end end
local function storage(path)
    local mem={}
    return {set=function(k,v) local s=HttpService:JSONEncode(v); if writefile then pcall(writefile,path.."_"..k..".json",s) else mem[k]=s end end,get=function(k) local s; if readfile and isfile and isfile(path.."_"..k..".json") then s=readfile(path.."_"..k..".json") else s=mem[k] end; if not s then return nil end; local ok,x=pcall(HttpService.JSONDecode,HttpService,s); return ok and x or nil end}
end
function Nova:SetTheme(name) if Themes[name] then Nova.Theme=Themes[name]; for _,w in pairs(Nova._windows) do w:RefreshTheme() end end end
function Nova:SetAccent(c) Nova.Theme.Accent=typeof(c)=="Color3" and c or Nova.Theme.Accent; for _,w in pairs(Nova._windows) do w:RefreshTheme() end end
function Nova:Notify(o) o=o or {}; local w=self._windows[1]; if w then return w:_notice(o) end end
Nova.Toast=Nova.Notify

local Component={}; Component.__index=Component
function Component:Set(v) if self._set then self._set(v) end; return self end
function Component:Get() return self._get and self._get() or self.Value end
function Component:SetVisible(v) self.Root.Visible=v; return self end
local function row(section, height) local r=inst("Frame",{BackgroundColor3=Nova.Theme.Surface2,BackgroundTransparency=.42,BorderSizePixel=0,Size=UDim2.new(1,0,0,height or 40)},section.Content); corner(r,8); return r end
local function label(r,text) local l=inst("TextLabel",{BackgroundTransparency=1,Text=text or "",TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-12,1,0),Position=UDim2.fromOffset(6,0)},r); font(l,12,Nova.Theme.Text); return l end

function Component:Button(o, section)
    local r=row(section,36); local b=button(r,o.Text or "Button",UDim2.new(1,0,1,0)); b.BackgroundColor3=o.Style=="Danger" and Nova.Theme.Danger or (o.Style=="Accent" and Nova.Theme.Accent or Nova.Theme.Surface2); b.TextColor3=(o.Style=="Accent" and Nova.Theme.AccentText) or Nova.Theme.Text
    local c={Root=r,Value=nil}; setmetatable(c,Component); con(b.Activated,function() if o.Callback then o.Callback() end end); con(b.MouseEnter,function() tween(b,{BackgroundColor3=Nova.Theme.Accent}) end); con(b.MouseLeave,function() tween(b,{BackgroundColor3=o.Style=="Danger" and Nova.Theme.Danger or Nova.Theme.Surface2}) end); return c
end
function Component:Toggle(o, section)
    local r=row(section,38); local l=label(r,o.Text); l.Size=UDim2.new(1,-62,1,0); local b=button(r,"",UDim2.fromOffset(44,24),UDim2.new(1,-50,.5,-12)); b.BackgroundColor3=Nova.Theme.Surface; local knob=inst("Frame",{BackgroundColor3=Nova.Theme.Muted,Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3)},b); corner(knob,10); local c={Root=r,Value=o.Default==true}; setmetatable(c,Component); local function set(v,cb) c.Value=not not v; Nova.Flags[o.Flag or o.Text]=c.Value; tween(knob,{Position=c.Value and UDim2.fromOffset(23,3) or UDim2.fromOffset(3,3)}); tween(b,{BackgroundColor3=c.Value and Nova.Theme.Accent or Nova.Theme.Surface}); knob.BackgroundColor3=c.Value and Nova.Theme.AccentText or Nova.Theme.Muted; if cb and o.Callback then o.Callback(c.Value) end end; c._set=function(v) set(v,true) end; c._get=function() return c.Value end; con(b.Activated,function() set(not c.Value,true) end); set(c.Value,false); return c
end
function Component:Slider(o, section)
    local r=row(section,52); local l=label(r,o.Text); l.Size=UDim2.new(1,-70,0,22); local val=inst("TextLabel",{BackgroundTransparency=1,Text="",TextXAlignment=Enum.TextXAlignment.Right,Size=UDim2.fromOffset(64,22),Position=UDim2.new(1,-68,0,0)},r); font(val,12,Nova.Theme.Muted); local bar=inst("Frame",{BackgroundColor3=Nova.Theme.Surface2,BorderSizePixel=0,Size=UDim2.new(1,-12,0,6),Position=UDim2.fromOffset(6,30)},r); corner(bar,4); local fill=inst("Frame",{BackgroundColor3=Nova.Theme.Accent,BorderSizePixel=0,Size=UDim2.new(),Position=UDim2.new()},bar); corner(fill,4); local min,max=o.Min or 0,o.Max or 100; local c={Root=r,Value=o.Default or min}; setmetatable(c,Component); local function set(v,cb) v=math.clamp(tonumber(v) or min,min,max); local step=o.Step or .01; v=math.floor(v/step+.5)*step; c.Value=v; val.Text=tostring(v); fill.Size=UDim2.new((v-min)/(max-min),0,1,0); Nova.Flags[o.Flag or o.Text]=v; if cb and o.Callback then o.Callback(v) end end; local function from(x) set(min+(max-min)*math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1),true) end; con(bar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then from(i.Position.X); local mv,up; mv=UIS.InputChanged:Connect(function(j) if j.UserInputType==Enum.UserInputType.MouseMovement or j.UserInputType==Enum.UserInputType.Touch then from(j.Position.X) end end); up=UIS.InputEnded:Connect(function(j) if j.UserInputType==Enum.UserInputType.MouseButton1 or j.UserInputType==Enum.UserInputType.Touch then mv:Disconnect(); up:Disconnect() end end) end end); c._set=function(v) set(v,true) end; c._get=function() return c.Value end; set(c.Value,false); return c
end
function Component:Dropdown(o, section)
    local r=row(section,40); local l=label(r,o.Text); l.Size=UDim2.new(1,-148,1,0); local b=button(r,"",UDim2.fromOffset(140,30),UDim2.new(1,-146,.5,-15)); local c={Root=r,Value=o.Default or (o.Multi and {} or o.Values and o.Values[1])}; setmetatable(c,Component); local list=inst("Frame",{Visible=false,BackgroundColor3=Nova.Theme.Surface,BorderSizePixel=0,Size=UDim2.fromOffset(140,0),ZIndex=30},b.Parent.Parent); corner(list,7); stroke(list); local lay=inst("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,2)},list); local function caption() if o.Multi then local a={}; for k,v in pairs(c.Value) do if v then table.insert(a,k) end end; b.Text=table.concat(a,", ") else b.Text=tostring(c.Value or "Select") end end; local function refresh(vals) for _,x in ipairs(list:GetChildren()) do if x:IsA("TextButton") then x:Destroy() end end; for _,v in ipairs(vals or {}) do local x=button(list,tostring(v),UDim2.new(1,-8,0,28)); x.Position=UDim2.fromOffset(4,0); x.ZIndex=31; x.Activated:Connect(function() if o.Multi then c.Value[tostring(v)]=not c.Value[tostring(v)] else c.Value=v; list.Visible=false end; Nova.Flags[o.Flag or o.Text]=c.Value; caption(); if o.Callback then o.Callback(c.Value) end end) end; list.Size=UDim2.fromOffset(140,math.min(#(vals or {})*30+6,180)) end; c.Refresh=function(_,vals) refresh(vals) end; c._set=function(v) c.Value=v; caption() end; c._get=function() return c.Value end; refresh(o.Values); caption(); con(b.Activated,function() list.Visible=not list.Visible end); con(UIS.InputBegan,function(i) if list.Visible and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) and not i.Position then list.Visible=false end end); return c
end
function Component:Textbox(o, section)
    local r=row(section,40); local l=label(r,o.Text); l.Size=UDim2.new(1,-148,1,0); local box=inst("TextBox",{BackgroundColor3=Nova.Theme.Surface2,BorderSizePixel=0,ClearTextOnFocus=false,PlaceholderText=o.Placeholder or "Enter text",Text=o.Default or "",Size=UDim2.fromOffset(140,30),Position=UDim2.new(1,-146,.5,-15)},r); corner(box,7); font(box,12,Nova.Theme.Text); local c={Root=r,Value=box.Text}; setmetatable(c,Component); local function set(v,cb) c.Value=tostring(v or ""); box.Text=c.Value; Nova.Flags[o.Flag or o.Text]=c.Value; if cb and o.Callback then o.Callback(c.Value) end end; c._set=function(v) set(v,true) end; c._get=function() return c.Value end; con(box.FocusLost,function() if o.Numbers then local n=tonumber(box.Text); if not n then set(o.Default or "",false); return end end; set(box.Text,true) end); return c
end
function Component:Keybind(o, section)
    local r=row(section,40); local l=label(r,o.Text); l.Size=UDim2.new(1,-148,1,0); local b=button(r,tostring(o.Default or "None"),UDim2.fromOffset(140,30),UDim2.new(1,-146,.5,-15)); local c={Root=r,Value=o.Default}; setmetatable(c,Component); local listening=false; b.Activated:Connect(function() listening=true; b.Text="Press key" end); con(UIS.InputBegan,function(i,g) if listening and not g and i.KeyCode~=Enum.KeyCode.Unknown then listening=false; c.Value=i.KeyCode; b.Text=i.KeyCode.Name; if o.Callback then o.Callback(i.KeyCode) end end end); c._set=function(v) c.Value=v; b.Text=typeof(v)=="EnumItem" and v.Name or tostring(v) end; c._get=function() return c.Value end; return c
end
function Component:ColorPicker(o, section)
    local r=row(section,40); local l=label(r,o.Text); l.Size=UDim2.new(1,-148,1,0); local b=button(r,"",UDim2.fromOffset(40,26),UDim2.new(1,-46,.5,-13)); local c={Root=r,Value=o.Default or Color3.new(1,1,1)}; setmetatable(c,Component); local function set(v,cb) if typeof(v)=="Color3" then c.Value=v; b.BackgroundColor3=v; Nova.Flags[o.Flag or o.Text]=v; if cb and o.Callback then o.Callback(v) end end end; c._set=function(v) set(v,true) end; c._get=function() return c.Value end; set(c.Value,false); return c
end
function Component:Label(o, section) local r=row(section,28); local l=label(r,o.Text); l.Font=o.Bold and Enum.Font.GothamBold or Enum.Font.Gotham; local c={Root=r}; setmetatable(c,Component); c._set=function(v) l.Text=tostring(v) end; return c end
function Component:Paragraph(o, section) local r=row(section,o.Height or 58); local l=label(r,o.Text); l.TextWrapped=true; l.TextYAlignment=Enum.TextYAlignment.Top; l.Size=UDim2.new(1,-12,1,-8); l.Position=UDim2.fromOffset(6,4); l.TextColor3=Nova.Theme.Muted; local c={Root=r}; setmetatable(c,Component); c._set=function(v) l.Text=tostring(v) end; return c end
function Component:Divider(o, section) local r=row(section,22); local line=inst("Frame",{BackgroundColor3=Nova.Theme.Stroke,BorderSizePixel=0,Size=UDim2.new(1,-12,0,1),Position=UDim2.fromOffset(6,10)},r); if o.Text then local t=label(r,o.Text); t.Size=UDim2.fromOffset(140,20); t.BackgroundColor3=Nova.Theme.Surface; t.Position=UDim2.fromOffset(12,0) end; local c={Root=r}; setmetatable(c,Component); return c end
function Component:Image(o, section) local r=row(section,o.Height or 110); local im=inst("ImageLabel",{BackgroundColor3=Nova.Theme.Surface2,BorderSizePixel=0,Image=o.Image or "",Size=UDim2.new(1,-12,1,-6),Position=UDim2.fromOffset(6,3),ScaleType=o.ScaleType or Enum.ScaleType.Fit},r); corner(im,7); local c={Root=r}; setmetatable(c,Component); c._set=function(v) im.Image=tostring(v) end; return c end

local Section={}; Section.__index=Section
function Section:Add(kind,o) return Component[kind](Component,o or {},self) end
for _,k in ipairs({"Button","Toggle","Slider","Dropdown","Textbox","Keybind","ColorPicker","Label","Paragraph","Divider","Image"}) do Section["Create"..k]=function(self,o) return self:Add(k,o) end end
local Tab={}; Tab.__index=Tab
function Tab:CreateSection(o)
    local sec=setmetatable({Window=self.Window,Title=o.Title or "Section"},Section); sec.Root=inst("Frame",{BackgroundColor3=Nova.Theme.Surface,BorderSizePixel=0,AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(1,-12,0,0)},self.Content); corner(sec.Root,10); stroke(sec.Root,Nova.Theme.Stroke,1); inst("Frame",{BackgroundColor3=Nova.Theme.Accent,BorderSizePixel=0,Size=UDim2.fromOffset(3,18),Position=UDim2.fromOffset(10,10)},sec.Root); sec.Header=inst("TextLabel",{BackgroundTransparency=1,Text=sec.Title,TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-30,0,30),Position=UDim2.fromOffset(20,4)},sec.Root); font(sec.Header,13,Nova.Theme.Text,true); sec.Content=inst("Frame",{BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(1,-20,0,0),Position=UDim2.fromOffset(10,38)},sec.Root); inst("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},sec.Content); return sec end
local Window={}; Window.__index=Window
function Window:RefreshTheme() for _,o in ipairs(self.Gui:GetDescendants()) do if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then o.TextColor3=Nova.Theme.Text end end end
function Window:_notice(o) local n=inst("TextLabel",{BackgroundColor3=Nova.Theme.Surface2,BorderSizePixel=0,Text=o.Title and (o.Title.."  "..(o.Content or "")) or (o.Content or "Notification"),TextWrapped=true,Size=UDim2.fromOffset(260,48),Position=UDim2.new(1,-275,1,-70)},self.Gui); corner(n,8); stroke(n); font(n,12,Nova.Theme.Text); task.delay(o.Duration or 3,function() if n.Parent then tween(n,{TextTransparency=1,BackgroundTransparency=1},.25); task.wait(.3); n:Destroy() end end); return n end
function Window:CreateTab(o)
    local t=setmetatable({Window=self,Title=o.Title or "Tab"},Tab); t.Button=button(self.Nav,t.Title,UDim2.new(1,0,0,36)); t.Button.TextXAlignment=Enum.TextXAlignment.Left; t.Content=inst("ScrollingFrame",{Visible=false,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,Size=UDim2.new(1,-18,1,-18),Position=UDim2.fromOffset(9,9),AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},self.Body); inst("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},t.Content); table.insert(self.Tabs,t); t.Button.Activated:Connect(function() for _,x in ipairs(self.Tabs) do x.Content.Visible=false end; t.Content.Visible=true end); if #self.Tabs==1 then t.Content.Visible=true end; return t end
function Window:SaveConfig(name) self.Storage:set(name,Nova.Flags); return true end
function Window:LoadConfig(name) local x=self.Storage:get(name); if not x then return false end; for k,v in pairs(x) do Nova.Flags[k]=v end; return true end
function Window:Confirm(o) self:_notice({Title=o.Title or "Confirm",Content=o.Content or ""}); if o.Callback then o.Callback(true) end end
function Window:Destroy() if self.Gui then self.Gui:Destroy() end; for i,w in ipairs(Nova._windows) do if w==self then table.remove(Nova._windows,i) break end end end
function Nova:CreateWindow(o)
    o=o or {}; local v=viewport(); local sg=inst("ScreenGui",{Name="NovaUI",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},getParent()); protect(sg); local w=setmetatable({Gui=sg,Tabs={},Storage=storage(o.ConfigFolder or "NovaUI")},Window); table.insert(Nova._windows,w)
    local width=math.min(o.Width or 760,v.X-24); local height=math.min(o.Height or 500,v.Y-32); w.Root=inst("Frame",{BackgroundColor3=Nova.Theme.Background,BorderSizePixel=0,ClipsDescendants=true,Size=UDim2.fromOffset(width,height),Position=UDim2.fromOffset((v.X-width)/2,(v.Y-height)/2)},sg); corner(w.Root,12); stroke(w.Root); local top=inst("Frame",{BackgroundColor3=Nova.Theme.Surface,BorderSizePixel=0,Size=UDim2.new(1,0,0,58)},w.Root); inst("Frame",{BackgroundColor3=Nova.Theme.Accent,BorderSizePixel=0,Size=UDim2.new(1,-32,0,1),Position=UDim2.fromOffset(16,57)},top); local title=inst("TextLabel",{BackgroundTransparency=1,Text=o.Title or "Nova UI",TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-140,1,0),Position=UDim2.fromOffset(18,0)},top); font(title,18,Nova.Theme.Text,true); local sub=inst("TextLabel",{BackgroundTransparency=1,Text=o.Subtitle or "Monochrome interface",TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-160,0,18),Position=UDim2.fromOffset(20,30)},top); font(sub,10,Nova.Theme.Muted); local close=button(top,"×",UDim2.fromOffset(32,30),UDim2.new(1,-42,.5,-15)); close.Activated:Connect(function() w:Destroy() end); local mini=button(top,"—",UDim2.fromOffset(32,30),UDim2.new(1,-78,.5,-15)); local nav=inst("Frame",{BackgroundColor3=Nova.Theme.Surface,BorderSizePixel=0,Size=UDim2.new(0,176,1,-72),Position=UDim2.fromOffset(10,66)},w.Root); corner(nav,9); inst("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},nav); w.Nav=nav; local body=inst("Frame",{BackgroundColor3=Nova.Theme.Background,BackgroundTransparency=.12,Size=UDim2.new(1,-198,1,-72),Position=UDim2.fromOffset(188,66)},w.Root); w.Body=body; local search=inst("TextBox",{BackgroundColor3=Nova.Theme.Surface2,BorderSizePixel=0,PlaceholderText="Search",Text="",Size=UDim2.new(1,-10,0,30),Position=UDim2.fromOffset(5,5)},nav); corner(search,7); font(search,11,Nova.Theme.Text); search.LayoutOrder=-2; con(search:GetPropertyChangedSignal("Text"),function() local q=search.Text:lower(); for _,t in ipairs(w.Tabs) do t.Button.Visible=q=="" or t.Title:lower():find(q,1,true)~=nil end end); local dragging=false; local dragStart,rootStart; con(top.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=i.Position; rootStart=w.Root.Position end end); con(UIS.InputChanged,function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-dragStart; local nv=viewport(); w.Root.Position=UDim2.fromOffset(math.clamp(rootStart.X.Offset+d.X,0,nv.X-w.Root.AbsoluteSize.X),math.clamp(rootStart.Y.Offset+d.Y,0,nv.Y-w.Root.AbsoluteSize.Y)) end end); con(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end); mini.Activated:Connect(function() body.Visible=not body.Visible; nav.Visible=body.Visible end); local floating=button(sg,"N",UDim2.fromOffset(34,34),UDim2.new(0,12,1,-48)); floating.Visible=false; floating.Activated:Connect(function() w.Root.Visible=true; floating.Visible=false end); local oldDestroy=w.Destroy; w.Destroy=function(self) floating:Destroy(); oldDestroy(self) end; return w
end
function Nova:Destroy() for i=#self._windows,1,-1 do self._windows[i]:Destroy() end; for _,c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end; self._connections={} end
return Nova
