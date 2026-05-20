local returntable = {}

local G,scale = T.NewGui("UI Library")

local scaleup = 1 /scale.Scale
local scaledown = scale.Scale

local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

local Data = T.GetTheme()

local cleant = {}
local clean = function(value)
    table.insert(cleant,value)
end

local filepath = "Zeouron/Profiles/"..game.PlaceId

if false then --isfile(filepath) then
    save = game:GetService("HttpService"):JSONDecode(readfile(filepath))
else
	save = {}
    save.GUIPositions = {}
    save.ModuleValues = {}
end

local steps = 0
clean(RS.Stepped:Connect(function()
    writefile(filepath,game:GetService("HttpService"):JSONEncode(save))
end))

if getgenv().CleanUI then
    getgenv().CleanUI()
end

getgenv().CleanUI = function()
    for _,v in pairs(cleant) do
        if typeof(v) == "Instance" then
        	v:Destroy()
        elseif typeof(v) == "RBXScriptConnection" then
        	v:Disconnect()
        elseif typeof(v) == "function" then
        	task.spawn(v)
        end
    end
end

local UIContents = Instance.new("Frame")
UIContents.BackgroundTransparency = 1
UIContents.Visible = false
UIContents.Size = UDim2.new(1,0,1)
UIContents.Parent = G

returntable.UIContents = UIContents

local background = Instance.new("Frame")
background.Size = UDim2.new(1,0,1)
background.BackgroundColor3 = Color3.new(0,0,0)
background.BackgroundTransparency = 1
background.ZIndex = -999
background.Parent = G

returntable.Clean = clean

returntable.OnContentsVisibility = function() end

returntable.Enabled = true
returntable.Disable = function()
    task.spawn(returntable.OnContentsVisibility,false)
    game:GetService("RunService"):SetRobloxGuiFocused(false)
	T.Tween({
        background,
        "BackgroundTransparency",
        0.2,
        1
    })
	UIContents.Visible = false
end

returntable.Enable = function()
    task.spawn(returntable.OnContentsVisibility,true)
    game:GetService("RunService"):SetRobloxGuiFocused(true)
	T.Tween({
        background,
        "BackgroundTransparency",
        0.2,
        0.55
    })
	UIContents.Visible = true
end

local enablebutton = Instance.new("ImageButton")
enablebutton.Position = UDim2.new(1,-80,0.5)
enablebutton.AnchorPoint = Vector2.new(0,0.5)
enablebutton.Size = UDim2.new(0,60,0,60)
enablebutton.ZIndex = 5
enablebutton.BackgroundTransparency = 1
enablebutton.Image = T.LoadAsset("OpenerMain.png")
enablebutton.ZIndex = 100000
enablebutton.Visible = T.IsMobile
enablebutton.Parent = G

returntable.Toggle = function()
    returntable.Enabled = not returntable.Enabled
    if returntable.Enabled then
        returntable.Enable()
    else
    	returntable.Disable()
    end
end

enablebutton.Activated:Connect(returntable.Toggle)

UIS.InputBegan:Connect(function(input)
    if not UIS:GetFocusedTextBox() and input.KeyCode == Enum.KeyCode.RightShift then
        returntable.Toggle()
    end
end)

dark = function(col, num)
    local h, s, v = col:ToHSV()
    return Color3.fromHSV(h, s, math.clamp(select(3, Data.BgC:ToHSV()) > 0.5 and v + num or v - num, 0, 1))
end

light = function(col, num)
    local h, s, v = col:ToHSV()
    return Color3.fromHSV(h, s, math.clamp(select(3, Data.BgC:ToHSV()) > 0.5 and v - num or v + num, 0, 1))
end

local tooltip = Instance.new("TextLabel")
tooltip.Position = UDim2.new(-1,0,-1)
tooltip.ZIndex = 5
tooltip.BackgroundColor3 = dark(Data.DarkerC,0.075)
tooltip.Text = ""
tooltip.TextColor3 = Data.Color
tooltip.TextSize = 18
tooltip.Font = Data.Font
tooltip.ZIndex = 10000
tooltip.Parent = G

T.AddRound(tooltip)
T.AddBlur(tooltip)

local addtooltip = function(gui, text)
	if not text then return end

	local function tooltipMoved(x, y)
     	tooltip.Visible = true
      	local pos = Vector2.new(x +5,y +5)
       	local endpos = (x *scaleup) +tooltip.AbsoluteSize.X +15
       	if endpos >workspace.CurrentCamera.ViewportSize.X then
            pos = Vector2.new(pos.X +(workspace.CurrentCamera.ViewportSize.X -endpos),pos.Y)
        end
		tooltip.Position = UDim2.new(0,pos.X *scaleup,0,pos.Y *scaleup)
	end

	gui.MouseEnter:Connect(function(x, y)
		local tooltipSize = game:GetService("TextService"):GetTextSize(text, 18, Data.Font, Vector2.new(math.huge,math.huge))
		tooltip.Size = UDim2.fromOffset(tooltipSize.X + 10, tooltipSize.Y + 10)
		tooltip.Text = text
		tooltipMoved(x, y)
	end)
	gui.MouseMoved:Connect(tooltipMoved)
	gui.MouseLeave:Connect(function()
		tooltip.Position = UDim2.new(-1,0,-1)
	end)
end

local windows = 0
local modules = 0
returntable.Tabs = {}
returntable.Modules = {}
returntable.NewTab = function(name)
 	windows = windows +1
  	local index = windows
   
   	local savedpath = save.GUIPositions[name] and UDim2.new(0,tonumber(string.split(save.GUIPositions[name],",")[1]),0,tonumber(string.split(save.GUIPositions[name],",")[2]))
  
    local window = Instance.new("Frame")
	window.Name = windows..name
	window.Size = UDim2.new(0,185,0,33)
 	window.Position = savedpath or UDim2.new(0,25 +(windows *190) -195,0,40)
	window.BackgroundColor3 = Data.BgC
	window.Visible = true
 	window.Active = true
  	window.BackgroundTransparency = 0.1
   	window.ClipsDescendants = true
    window.ZIndex = windows *100
	window.Parent = UIContents
	T.AddBlur(window)
	T.AddRound(window)
 	local drag = T.MakeDraggable(window)
  
  	drag.DragContinue:Connect(function()
       	-- why cant httpservice encode vector2s, ts pmo
    	--save.GUIPositions[name] = Vector2.new(window.Position.X.Offset,window.Position.Y.Offset)
     	save.GUIPositions[name] = window.Position.X.Offset..","..window.Position.Y.Offset
   	end)
 
 	window.DescendantAdded:Connect(function(v)
      	if v:IsA("GuiObject") then
    		v.ZIndex += window.ZIndex
      		v:GetPropertyChangedSignal("ZIndex"):Connect(function(z)
            	v.ZIndex += window.ZIndex
            end)
      	end
    end)
 
	local tabenv = {}
 	returntable.Tabs[name] = tabenv
 	tabenv.Index = index
 	tabenv.Frame = window
   	tabenv.Enabled = true
  	tabenv.Remove = function()
       	windows = windows -1
       	for _,v in pairs(returntable.Tabs) do
           	if v.Index > index then
               	v.Frame.Position -= UDim2.new(0,195,0,0)
               	v.Index -= 1
           	end
       	end
       	window:Destroy()
    end

	--window.DescendantAdded:Connect(descendantfunc)
 
 	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,0,33)
	text.BackgroundTransparency = 1
	text.Text = name
 	text.TextSize = 22
  	text.Font = Data.Font
   	text.TextColor3 = Data.Color
	text.Parent = window
 
 	local line = Instance.new("Frame")
	line.Size = UDim2.new(1,0,0,1)
	line.BackgroundTransparency = 0.97
 	line.BackgroundColor3 = Color3.new(1,1,1)
 	line.Position = UDim2.new(0,0,0,33)  	
  	line.BorderSizePixel = 0
  	line.Parent = window
 
 	local arrow = Instance.new("TextButton")
 	arrow.Position = UDim2.new(1,-33)
  	arrow.Size = UDim2.new(0,33,0,33)
   	arrow.BackgroundTransparency = 1
    arrow.Parent = window
    arrow.ZIndex = 2
    arrow.Text = ""
    
    tabenv.Open = true
    local open = true
    local tablistsize = 33
    arrow.Activated:Connect(function()
        open = not open
        tabenv.Open = open
        arrow.Rotation = not open and 180 or 0
        if open then
            window.Size = UDim2.new(0,185,0,tablistsize)
        else
            window.Size = UDim2.new(0,185,0,33)
        end
    end)
    
    local icon = Instance.new("ImageLabel")
    icon.AnchorPoint = Vector2.new(0.5,0.5)
    icon.Position = UDim2.new(0.5,0,0.5)
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0,17,0,8)
    icon.Image = T.LoadAsset("arrow.png")
    icon.ImageColor3 = Data.Color
    icon.Parent = arrow
    
    local modulelist = Instance.new("ScrollingFrame")
	modulelist.Size = UDim2.new(1,0,1,-33)
 	modulelist.Position = UDim2.new(0,0,0,33)
	modulelist.BackgroundColor3 = Data.BgC
 	modulelist.BackgroundTransparency = 1
	modulelist.Visible = true
    modulelist.ScrollBarImageColor3 = Data.DarkerC
    modulelist.CanvasSize = UDim2.new(0,0,0,0)
    modulelist.ElasticBehavior = "Never"
    modulelist.ScrollingDirection = "Y"
    modulelist.ScrollBarThickness = 0
	modulelist.Parent = window
 
 	local list = Instance.new("UIListLayout",modulelist)
  	list.SortOrder = "LayoutOrder"
   
   	local ModulePreset = function(args,env,tooltip)
        modules += 1
        if not save.ModuleValues[args.Name..modules] then
        	save.ModuleValues[args.Name..modules] = {}
        end
        
    	local frame = Instance.new("Frame")
    	frame.Name = args.Name
    	frame.Size = UDim2.new(1,0,0,33)
    	frame.BackgroundTransparency = 1
    	frame.Visible = true
     
     	frame.DescendantAdded:Connect(function(v)
        	pcall(function() v.ZIndex += frame.ZIndex end)
        end)
     
     	returntable.Modules[args.Name] = env
      	env.Remove = function() frame:Destroy() end
       	env.Enable = function(bool) frame.Visible = bool end
        
        
     
     	if tooltip == nil then
          	local tooltipframe = Instance.new("Frame")
        	tooltipframe.Size = UDim2.new(1,0,0,33)
        	tooltipframe.BackgroundTransparency = 1
        	tooltipframe.Parent = frame
         
         	addtooltip(tooltipframe,args.Tooltip)
      	end
     
     	local label = Instance.new("TextLabel")
      	label.Size = UDim2.new(1,0,0,33)
       	label.Position = UDim2.new(0,11)
        label.BackgroundTransparency = 1
        label.Text = args.Name
        label.TextColor3 = Data.Color
        label.TextSize = 22
        label.Font = Data.Font
        label.TextXAlignment = "Left"
        label.ZIndex = 2
        label.Parent = frame
       
     	env.Frame = frame
      	env.Label = label
      	return frame
    end

	local switch = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env)
      	frame.Parent = parent
       
       	local savepath = save.ModuleValues[args.Name..modules]
       
       	local buttonframe = Instance.new("TextButton")
      	buttonframe.Size = UDim2.new(1,0,0,33)
        buttonframe.BackgroundTransparency = 1
        buttonframe.BackgroundColor3 = Data.Color
        buttonframe.BorderSizePixel = 0
        buttonframe.Text = ""
        buttonframe.AutoButtonColor = false
        buttonframe.Parent = frame
        
        local line = Instance.new("Frame")
    	line.Size = UDim2.new(1,0,0,1)
    	line.BackgroundTransparency = 0.8
     	line.BackgroundColor3 = Color3.new()
     	line.Position = UDim2.new(0,0,0,33)  	
      	line.BorderSizePixel = 0
       	line.Visible = false
        line.ZIndex = 2
      	line.Parent = frame
        
        local func = args.Function or function() end
        env.Function = func
        env.Toggled = false
        env.Toggle = function(val)
            local val = typeof(val) == "boolean" and val or not env.Toggled
            env.Toggled = val
            
            env.Dots:WaitForChild("ImageLabel")
            
            buttonframe.BackgroundTransparency = env.Toggled and 0 or 1
            env.Label.TextColor3 = env.Toggled and Color3.new(1,1,1) or Data.Color
            env.Label.ZIndex = env.Toggled and 3 or 2
            line.Visible = env.Toggled
            env.Dots.ImageLabel.ImageColor3 = env.Toggled and Color3.new(1,1,1) or Data.Color
            
            func(env.Toggled)
        end
        buttonframe.Activated:Connect(env.Toggle)
        
        clean(function()
            env.Toggled = false
            func(false)
        end)
     
     	return env
    end

	local button = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env)
      	frame.Parent = parent
       
       	local buttonframe = Instance.new("TextButton")
      	buttonframe.Size = UDim2.new(1,0,0,33)
        buttonframe.BackgroundTransparency = 1
        buttonframe.BorderSizePixel = 0
        buttonframe.Text = ""
        buttonframe.ClipsDescendants = true
        buttonframe.Parent = frame
        
    	local circle = Instance.new("Frame")
     	circle.AnchorPoint = Vector2.new(0.5,0.5)
     	circle.BackgroundColor3 = Data.DarkC
      	circle.ZIndex = 5
      	
        local round = Instance.new("UICorner")
        round.Parent = circle
        round.CornerRadius = UDim.new(1,0)
        
        local func = args.Function or function() end
        env.Function = func
        buttonframe.Activated:Connect(function()
            local clone = circle:Clone()
            local mousepos = UIS:GetMouseLocation()
            clone.Position = UDim2.new(0,mousepos.X *scaleup -(buttonframe.AbsolutePosition.X *scaleup),0,mousepos.Y *scaleup -(buttonframe.AbsolutePosition.Y *scaleup) -(60 *scaleup))
            clone.Parent = buttonframe
            
            T.Tween({
                clone,
                "Size",
                1.5,
                UDim2.new(0,185,0,185)
            })
        	
         	local tween = T.Tween({
                clone,
                "BackgroundTransparency",
                1.5,
                1
            })
        
        	tween.Completed:Connect(function()
            	clone:Destroy()
            end)
            
            func()
        end)
     
     	return env
    end

	local toggle = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env)
      	frame.Parent = parent
       
       	local savepath = save.ModuleValues[args.Name..modules]
        if not savepath.Toggled then savepath.Toggled = args.Default end
       
       	--thanks vape v4 for the ui :money:
       	local knobholder = Instance.new("Frame")
		knobholder.Size = UDim2.fromOffset(22, 12)
		knobholder.Position = UDim2.new(1, -30, 0, 10)
		knobholder.BackgroundColor3 = Data.DarkC
		knobholder.Parent = frame
  
		T.AddRound(knobholder,1)
  
		local knob = knobholder:Clone()
		knob.Size = UDim2.new(0,8,0,8)
		knob.Position = UDim2.new(0,2,0,2)
		knob.BackgroundColor3 = Data.BgC
		knob.Parent = knobholder
  
  		local button = Instance.new("TextButton")
    	button.Text = ""
     	button.BackgroundTransparency = 1
      	button.Size = UDim2.new(0.5,0,0,33)
       	button.Position = UDim2.new(0.5)
        button.Parent = frame
        
        local func = args.Function or function() end
        env.Toggled = false
        env.Toggle = function(val)
            local val = typeof(val) == "boolean" and val or not env.Toggled
            env.Toggled = val
            savepath.Toggled = env.Toggled
            
            T.Tween({
                knobholder,
                "BackgroundColor3",
                0.2,
                env.Toggled and Data.Color or Data.DarkC
            })
        
        	T.Tween({
                knob,
                "Position",
                0.2,
                env.Toggled and UDim2.new(1,-10,0,2) or UDim2.new(0,2,0,2)
            })
            
            func(env.Toggled)
        end
        button.Activated:Connect(env.Toggle)
        
        if savepath.Toggled then
        	env.Toggle()
        end
     
     	return env
    end

	local slider = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env,true)
      	frame.Parent = parent
       
       	local isinsettings = false -- (scrapped feature, sob)
       	local savepath = save.ModuleValues[args.Name..modules]
        if not savepath.Value then savepath.Value = args.Default end
       	
       	env.Value = math.round(savepath.Value *100) /100
        
        local label = env.Label
        if not isinsettings then
            env.Label:Destroy()
        	label = Instance.new("TextLabel")
            label.Size = UDim2.new(1,0,0,33 /2)
            label.Position = UDim2.new(0,11)
            label.BackgroundTransparency = 1
            label.Text = args.Name
            label.TextColor3 = Data.Color
            label.TextSize = 18
            label.Font = Data.Font
            label.TextXAlignment = "Left"
            label.ZIndex = 2
            label.Parent = frame
        else
        	label.Size = UDim2.new(1,-134,0,33)
        end
        
        --addtooltip(label,args.Tooltip)
        
        local valuelabel = Instance.new("TextBox")
      	valuelabel.Size = UDim2.new(1,0,0,33 /2)
       	valuelabel.AnchorPoint = Vector2.new(1)
       	valuelabel.Position = UDim2.new(1,-11)
        valuelabel.BackgroundTransparency = 1
        valuelabel.Text = env.Value
        valuelabel.TextColor3 = Data.Color
        valuelabel.TextSize = 18
        valuelabel.Font = Data.Font
        valuelabel.TextXAlignment = "Right"
        valuelabel.ZIndex = 2
        valuelabel.ClearTextOnFocus = false
        valuelabel.Visible = not isinsettings
        valuelabel.Parent = frame
        
        local backbar = Instance.new("Frame")
        backbar.Size = not isinsettings and UDim2.new(1,-20,0,6) or UDim2.new(0,140,0,6)
        backbar.AnchorPoint = Vector2.new(isinsettings and 1 or 0,0)
        backbar.Position = not isinsettings and UDim2.new(0,10,1,-11) or UDim2.new(1,-10,0.5,-3)
        backbar.BackgroundColor3 = Data.DarkC
        backbar.Parent = frame
        
        T.AddRound(backbar,2)
        
        local bar = backbar:Clone()
        bar.BackgroundColor3 = Data.Color
        bar.Size = UDim2.new(0.5,0,1)
        if isinsettings then bar.AnchorPoint = Vector2.new() end
        bar.Position = UDim2.new()
        bar.Parent = backbar
        
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0,10,0,10)
        dot.Position = UDim2.new(1,-5,0,-2.5)
        dot.BackgroundColor3 = Data.Color
        dot.Parent = bar
        
        local holdframe = Instance.new("TextButton")
      	holdframe.Size = not isinsettings and UDim2.new(1,0,0.5) or UDim2.new(0.5,0,1)
       	holdframe.Position = not isinsettings and UDim2.new(0,0,0.5) or UDim2.new(0,0,0.5)
        holdframe.BackgroundTransparency = 1
        holdframe.Text = ""
        holdframe.Parent = frame
        
        local func = args.Function or function() end
        local holding = false
        
        env.SetValue = function(val)
            env.Value = val
            savepath.Value = val
            print(val)
            valuelabel.Text = args.Suffix and args.Suffix(val) or math.round(val *100) /100
            func(val)
        end
    
    	valuelabel.FocusLost:Connect(function(ent)
        	if ent and tonumber(valuelabel.Text) then
            	env.SetValue(tonumber(valuelabel.Text))
            else
            	valuelabel.Text = env.Value
            end
        end)
        
        local moved = function(x) 
            --if not holding then return end
            local x = math.clamp(x *scaleup -(backbar.AbsolutePosition.X *scaleup),0,backbar.AbsoluteSize.X *scaleup)
            local val = args.Min + ((args.Max -args.Min) *(x /(backbar.AbsoluteSize.X *scaleup)))
            env.SetValue(val)
            
            bar.Size = UDim2.new(0,x,1)
            func(val)
        end
        
    	holdframe.MouseMoved:Connect(moved)
    	holdframe.MouseLeave:Connect(function()
    		holding = false
    	end)
        holdframe.MouseButton1Down:Connect(function()
            holding = true
        end)
        
        T.AddRound(dot,2)
     
     	return env
    end

	local selector = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env,true)
      	env.Label:Destroy()
      	frame.Parent = parent
       
       	local savepath = save.ModuleValues[args.Name..modules]
        if not savepath.Value then savepath.Value = args.Default end
       	env.Value = savepath.Value
        
        local selector = Instance.new("Frame")
      	selector.Size = UDim2.new(1,-20,1,-18)
       	selector.Position = UDim2.new(0,10,0,9)
        selector.BackgroundColor3 = Data.DarkerC
        selector.ZIndex = 2
        selector.ClipsDescendants = true
        selector.Parent = frame
        
        local button = Instance.new("TextButton")
      	button.Size = UDim2.new(1,0,0,selector.AbsoluteSize.Y)
        button.BackgroundTransparency = 1
        button.Text = ""
        button.ZIndex = 2
        button.Parent = selector
        
        env.Selected = args.Table[savepath.Value]
        
        local label = Instance.new("TextLabel")
      	label.Size = UDim2.new(1,0,0,selector.AbsoluteSize.Y)
        label.BackgroundTransparency = 1
        label.Text = args.Name.." - "..tostring(env.Selected)
        label.TextColor3 = Data.Color
        label.TextSize = 18
        label.Font = Data.Font
        label.ZIndex = 2
        label.Parent = selector
        
        local length = 0
        for _ in pairs(args.Table) do
            length += 1
        end
        
        local opened = false
        button.Activated:Connect(function()
            opened = not opened
            frame.Size = UDim2.new(1,0,0,opened and (33 +(length *18)) or 33)
        end)
     
     	local i = 0
    	for _,v in pairs(args.Table) do
         	i += 1
            local button = Instance.new("TextButton")
          	button.Size = UDim2.new(1,0,0,15)
           	button.Position = UDim2.new(0,0,0,i *18)
            button.BackgroundTransparency = 1
            button.Text = tostring(v)
            button.TextColor3 = Data.Color
            button.TextSize = 18
            button.Font = Data.Font
            button.ZIndex = 3
            button.Parent = selector
            
            local func = args.Function or function() end
            button.Activated:Connect(function()
                opened = false
                frame.Size = UDim2.new(1,0,0,33)
                env.Selected = v
                savepath.Value = i
                label.Text = args.Name.." - "..tostring(env.Selected)
                func(v)
            end)
        end
        
        T.AddStroke(selector,Data.DarkC)
        addtooltip(selector,args.Tooltip)
        T.AddRound(selector,1)
     
     	return env
    end

	local textbox = function(args,parent)
    	local env = {}
     
     	local frame = ModulePreset(args,env,true)
      	--env.Label:Destroy()
      	frame.Parent = parent
        
        local savepath = save.ModuleValues[args.Name..modules]
        if not savepath.Value then savepath.Value = args.Default end
       
       	local default = savepath.Value
        
        local framesize = game:GetService("TextService"):GetTextSize(default, 18, Data.Font, Vector2.new(math.huge,math.huge))
        local titlesize = game:GetService("TextService"):GetTextSize(args.Name, 22, Data.Font, Vector2.new(math.huge,math.huge))
        
        local text = default
        if titlesize.X +11 > frame.AbsoluteSize.X -framesize.X -10 then
            text = "..."
        end
        
        local selector = Instance.new("Frame")
      	selector.Size = UDim2.new(0,framesize.X +10,1,-18)
       	if text == "..." then selector.Size = UDim2.new(0,20,1,-18) end
       	selector.Position = UDim2.new(1,-10,0,9)
        selector.BackgroundColor3 = Data.DarkerC
        selector.ZIndex = 2
        selector.ClipsDescendants = true
        selector.AnchorPoint = Vector2.new(1,0)
        selector.Parent = frame
        
        local button = Instance.new("TextButton")
      	button.Size = UDim2.new(0.5,0,0,selector.AbsoluteSize.Y)
       	button.Position = UDim2.new(0.5)
        button.BackgroundTransparency = 1
        button.Text = ""
        button.ZIndex = 3
        button.Parent = selector
        
        local label = Instance.new("TextBox")
      	label.Size = UDim2.new(1,0,0,selector.AbsoluteSize.Y)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Data.Color
        label.TextSize = 18
        label.Font = Data.Font
        label.ZIndex = 2
        label.Position = UDim2.new(0.5,0,0.5)
        label.AnchorPoint = Vector2.new(0.5,0.5)
        label.ClearTextOnFocus = false
        label.ShowNativeInput = false
        label.Parent = selector
        
        args.Function = args.Function or function() end
        env.Value = default
        
        local old
        label.Focused:Connect(function()
            selector.Size = UDim2.new(0,game:GetService("TextService"):GetTextSize(env.Value, 18, Data.Font, Vector2.new(math.huge,math.huge)).X +10,0,selector.AbsoluteSize.Y)
            label.Text = env.Value
            label:CaptureFocus()
        end)
    
    	label.FocusLost:Connect(function(ent)
         	env.Value = label.Text
          	savepath.Value = env.Value
          	args.Function(env.Value)
         	label.Text = text == "..." and text or env.Value
        end)
    
    	label:GetPropertyChangedSignal("Text"):Connect(function()
         	local framesize = game:GetService("TextService"):GetTextSize(label.Text, 18, Data.Font, Vector2.new(math.huge,math.huge)).X
            selector.Size = UDim2.new(0,framesize +10,0,selector.AbsoluteSize.Y)
        end)
        
        T.AddStroke(selector,Data.DarkC)
        addtooltip(selector,args.Tooltip)
        T.AddRound(selector,1)
     
     	return env
    end

	local settings = function(env)
        local modulelist = Instance.new("Frame")
    	modulelist.Size = UDim2.new(1,0,1,-33)
     	modulelist.Position = UDim2.new(0,0,0,33)
    	modulelist.BackgroundColor3 = light(Data.BgC,0.01)
     	modulelist.BackgroundTransparency = 0.6
      	modulelist.BorderSizePixel = 0
    	modulelist.Visible = true
        modulelist.ClipsDescendants = true
    	modulelist.Parent = env.Frame
     
     	local dots = Instance.new("TextButton")
     	dots.Position = UDim2.new(1,-33)
      	dots.Size = UDim2.new(0,33,0,33)
       	dots.BackgroundTransparency = 1
        dots.Parent = env.Frame
        dots.ZIndex = 2
        dots.Text = ""
        
        local open = false
        local listsize = 33
        dots.Activated:Connect(function()
            open = not open
            if open then
                env.Frame.Size = UDim2.new(1,0,0,listsize)
            else
            	env.Frame.Size = UDim2.new(1,0,0,33)
            end
        end)
        
        env.Dots = dots
        
        local icon = Instance.new("ImageLabel")
        icon.AnchorPoint = Vector2.new(0.5,0.5)
        icon.Position = UDim2.new(0.5,0,0.5)
        icon.BackgroundTransparency = 1
        icon.Size = UDim2.new(0,3,0,12)
        icon.Image = "rbxassetid://14368314459"
        icon.ImageColor3 = Data.Color
        icon.Parent = dots
     
     	local list = Instance.new("UIListLayout",modulelist)
  		list.SortOrder = "LayoutOrder"
    
    	env.NewSwitch = function(args)
         	return toggle(args,modulelist)
        end
    
    	env.NewSlider = function(args)
         	return slider(args,modulelist)
        end
    
    	env.NewSelector = function(args)
         	return selector(args,modulelist)
        end
    
    	env.NewTextBox = function(args)
         	return textbox(args,modulelist)
        end

		list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        	local size = list.AbsoluteContentSize.Y *scaleup
         	if open and tabenv.Open then
        		env.Frame.Size = UDim2.new(0,185,0,size +33)
          	end
       		listsize = size +33
    	end)
    end
  
  	tabenv.NewModule = function(func)
    	local env = {}
     
     	env.NewSwitch = function(args)
         	local env = switch(args,modulelist)
          	settings(env)
           	return env
        end
    
    	env.NewButton = function(args)
         	local env = button(args,modulelist)
          	settings(env)
           	return env
        end
     
     	func(env)
      	return env
    end

	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        local size = list.AbsoluteContentSize.Y *scaleup
    	modulelist.CanvasSize = UDim2.new(0,0,0,size)
        tablistsize = math.clamp(size +33,0, 13 *33)
        if open then
        	window.Size = UDim2.new(0,185,0,tablistsize)
        end
    end)

	return tabenv
end

returntable.Scale = scaleup

task.spawn(function(UIContents)
    if not T.IsMobile then
    	local notif = T.Notification("Zeouron", "Press Right shift to toggle the UI")
     	repeat
        	task.wait()
        until UIContents.Visible == true
    	notif.Close()
    end
end,UIContents)

if T.Developer then
	T.Notification("Zeouron","no errors occured during execution",2)
end

return returntable
