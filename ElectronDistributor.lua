-- By Raquel Gameiro, 2020

local screen = platform.window
local w = screen:width()
local h = screen:height()


local orbitals = {
    s = 2,
    p = 6,
    d = 10,
    f = 14
}
-- 1s < 2s < 2p < 3s < 3p < 4s < 3d
local levels = {
    {"1s", orbitals["s"]}, -- 1s
    {"2s", orbitals["s"]}, {"2p", orbitals["p"]}, --2s, 2p
    
    {"3s", orbitals["s"]}, {"3p", orbitals["p"]}, -- 3s, 3p
    {"4s", orbitals["s"]}, -- 4s
    {"3d", orbitals["d"]}, -- 3d
    {"4p", orbitals["p"]}, -- 4p
    {"5s", orbitals["s"]}, -- 5s
    {"4d", orbitals["d"]}, -- 4d
    {"5p", orbitals["p"]}, -- 5p
    {"6s", orbitals["s"]}, -- 6s
    {"4f", orbitals["f"]}, -- 4f
    {"5d", orbitals["d"]}, -- 5d
    {"6p", orbitals["p"]}, -- 6p
    {"7s", orbitals["s"]}, -- 7s
    {"5f", orbitals["f"]}, -- 5f
    {"6d", orbitals["d"]}, -- 6d
    {"7p", orbitals["p"]}, -- 7p
    
    
    n = 19 -- amount of levels, used  for iterating. n itself is not being considered
}



local input = ""
local invalid = false
local protons = 0

local lastKeyWasEnter = false

local output



function on.paint(gc)
    gc:setColorRGB(0, 0, 0)

    drawZ(gc)
    
    if output ~= nil and invalid == false then
        drawDistribution(gc)
    end
    
    if invalid == true then
        local s = "!!!"
        gc:setColorRGB(255, 20, 10)
        gc:drawString(s, w- gc:getStringWidth(s)*1.6, h-gc:getStringHeight(s)*1.6)
        invalid = false
    end
    
end


-- output = { protons, {{lev, length}, valence} }
-- lev[i] = { layer, electrons }

function drawDistribution(gc)

    local lev = ((output[2])[1])[1]
    local length = ((output[2])[1])[2]
    local valenceL = (output[2])[2]
    local valenceE = 0

    local nextX = 0
    local neededLines = 1
    local currentLine = 1
    local lastLine = 1
    
    -- Make sure the monster fits the screen
    if valenceL >= 5 then neededLines = 2 end
    if valenceL >= 7 then neededLines = 3 end

    -- Draw the monster with using my incredible math techniques
    for i = 1, length do
    
        local s = (lev[i])[1]
        local super = (lev[i])[2]
        
        if string.find(s, 5) or string.find(s, 7) then
            currentLine = currentLine + 1
        end
        
        if lastLine ~= currentLine then
            nextX = w/8
        end
        
        local y = ( ( (h * currentLine)/(neededLines + 1) )/3 ) + h/4.5

        gc:setFont("sansserif", "r", 16)
        gc:setColorRGB(0, 0, 0)
        nextX = gc:drawString(s, nextX, y, baseline) + 2
        
        gc:setFont("sansserif", "r", 12)
        gc:setColorRGB(255, 20, 10)
        nextX = gc:drawString(super, nextX, y, top) + 2
        
        lastLine = currentLine  
    end
    
    -- Count valence electrons

    for i = 1, levels["n"] do
    -- lev[i] = { layer, electrons }
        if lev[i] ~= nil then
            if string.sub((lev[i])[1], 1, 1) == ""..valenceL then
                valenceE = valenceE + (lev[i])[2]
            end
        end
    end
    
    -- Draw valence layer number
    
    local nextX
    local s = "VAL.: "
    
    -- identifier
    gc:setColorRGB(40, 80, 230)
    gc:setFont("sansserif", "b", 16)
    nextX = gc:drawString(s, w - w/2, gc:getStringHeight(s)/1.7)
    
    gc:setFont("sansserif", "r", 12)
    
    -- valence electrons
    gc:setColorRGB(0, 0, 0)
    nextX = gc:drawString(valenceE.."e", nextX + 2, gc:getStringHeight(s) * 1.05)
    
    gc:setFont("sansserif", "b", 16)
    
    -- decoration
    gc:setColorRGB(40, 80, 230)
    nextX = gc:drawString(" @ ", nextX, gc:getStringHeight(s)/1.7)
    
    gc:setFont("sansserif", "r", 12)
    
    -- valence electron layer
    gc:setColorRGB(0, 0, 0)
    nextX = gc:drawString(valenceL, nextX, gc:getStringHeight(s))

end



function drawZ(gc)

    protons = tonumber(input)
          
    local z = "Z = "
    local p = ""
    
    if protons ~= nil then
        p = ""..protons
    end

    --
    local zw = gc:getStringWidth(z)
    local pw = gc:getStringWidth(p)
    --
    local zh = gc:getStringHeight(z)
    --
    local nextX = 0
    
    gc:setFont("sansserif", "b", 24)
    gc:setColorRGB(40, 80, 230)
    nextX = gc:drawString(z, zw, zh/2)
    
    gc:setFont("sansserif", "r", 16)
    gc:setColorRGB(0, 0, 0)
    gc:drawString(p, nextX, zh*0.95)
    
end


function on.enterKey()

    protons = tonumber(input)
    
    if protons ~= nil and protons > 0 then
        calculate()
    else 
        invalid = true
    end
    
    lastKeyWasEnter = true
    
    screen:invalidate()
end

function on.charIn(char)
    local got = tonumber(string.match(char, "%d+"))
    
    if lastKeyWasEnter == true then
        input = ""
        protons = 0
        output = nil
        lastKeyWasEnter = false
    end
    
    
    
    if got ~= nil and got >= 0 then
        -- Large numbers aren't supposed to work anyways
        if not (got == 0 and input:len() == 0) then
            if input:len() + 1 <= 3 then
                input = input..got
            end
        end
    end
    
    screen:invalidate()
end

function on.backspaceKey()
    local out = input:sub(0,-2)
    
    if out == nil then
        input = ""
    else
        input = out
    end
    
    screen:invalidate()
end

function on.clearKey()
    input = ""
    protons = 0
    
    screen:invalidate()
end

-- The function that is actually useful
function calculate()

    local rem = protons
    local valence = 1
    local length = 0
    local lev = {}
        
    -- For each level...
    for i = 1, levels["n"] do
        
        local subtracted = 0
        
        -- One by one to keep track until the layer is full
        while rem > 0 and subtracted < (levels[i])[2] do
            
            subtracted = subtracted + 1
            rem = rem - 1
        end
        
        -- If any were considered, store it
        if subtracted > 0 then
        
            local layer = (levels[i])[1]
        
            lev[i] = { layer, subtracted }
            length = length + 1
            
            -- Store the valence layer in a special way, for easy highlighting
            -- Some boring checks are needed though...
            if valence == "" then
                valence = 1
            end
            
            nLayer = tonumber(string.sub(layer, 1, 1))
            
            if valence < nLayer then
                valence = nLayer
            end
            
        end
        
    end
    
    -- Debug stuff
    print("<<<+>>>")
    for i = 1, levels["n"] do
        if lev[i] ~= nil then
            print((lev[i])[1]..": "..(lev[i])[2])
        end
    end
    print("Valence: "..valence)
    print("Length: "..length)
    print("-------")
    
        
    output = { protons, {{lev, length}, valence} }
end
