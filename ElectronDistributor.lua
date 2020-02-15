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
local shell_list = {
    {"1s", orbitals["s"]}, -- 1s
    {"2s", orbitals["s"]}, -- 2s
    {"2p", orbitals["p"]}, -- 2p
    {"3s", orbitals["s"]}, -- 3s
    {"3p", orbitals["p"]}, -- 3p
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
    
    n = 19 -- amount of shells, used  for iterating though this table. n itself is not being considered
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
    end
    
end


-- output = { protons, {{shell, amount}, valence} }
-- shells[i] = { shell, electrons }

function drawDistribution(gc)

    local shells = ((output[2])[1])[1]
    local amount = ((output[2])[1])[2]
    local valenceL = (output[2])[2]
    local valenceE = 0
    

    local initialX = w/8.5
    local nextX = initialX - w/15
    local yOffset = 50
    local currentLine = 1
    local lastLine = 1
    local lastBreak = 1
    local y = 0

    -- Draw each orbital, breaking to another line when needed
    -- Behold my amazing math!
    for i = 1, amount do
    
        local s = (shells[i])[1]
        local super = (shells[i])[2]
        
        if i - lastBreak > 4 then
            currentLine = currentLine + 1
            lastBreak = i
            nextX = initialX * currentLine/2.6
            yOffset = yOffset + 16
        end
            
        y = ( ( (h * currentLine)/4 )/6 ) + yOffset
        


        gc:setFont("sansserif", "r", 16)
        gc:setColorRGB(0, 0, 0)
        nextX = gc:drawString(s, nextX, y, baseline) + 2
        
        gc:setFont("sansserif", "b", 12)
        gc:setColorRGB(255, 20, 10)
        nextX = gc:drawString(super, nextX, y, top) + 2
        
        lastLine = currentLine
    end
    
    -- Count valence electrons

    for i = 1, shell_list["n"] do
    -- shells[i] = { shell, electrons }
        if shells[i] ~= nil then
            if string.sub((shells[i])[1], 1, 1) == ""..valenceL then
                valenceE = valenceE + (shells[i])[2]
            end
        end
    end
    
    -- Draw valence shell number
    
    nextX = 0
    local s = "VAL.: "
    
    -- identifier
    gc:setColorRGB(40, 80, 230)
    gc:setFont("sansserif", "b", 16)
    nextX = gc:drawString(s, w - w/2, gc:getStringHeight(s)/1.55)
    
    gc:setFont("sansserif", "r", 12)
    
    -- valence electrons
    gc:setColorRGB(0, 0, 0)
    nextX = gc:drawString(valenceE.."e", nextX + 2, gc:getStringHeight(s) * 1.05)
    
    gc:setFont("sansserif", "b", 16)
    
    -- decoration
    gc:setColorRGB(40, 80, 230)
    nextX = gc:drawString(" @ ", nextX, gc:getStringHeight(s)/1.7)
    
    gc:setFont("sansserif", "r", 12)
    
    -- valence electron shell
    gc:setColorRGB(0, 0, 0)
    nextX = gc:drawString(valenceL, nextX, gc:getStringHeight(s))

end



function drawZ(gc)

    protons = tonumber(input)
          
    local z = "Z = "
    local p = ""
    
    if protons ~= nil then
        p = ""..protons
    else
        p = "?"
    end

    --
    local zw = gc:getStringWidth(z)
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
        invalid = false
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
    
    -- Clear the screen when the input is modifier
    output = nil
    screen:invalidate()
end

function on.clearKey()
    input = ""
    protons = 0
    
    -- Clear the screen when the input is modifier
    output = nil
    screen:invalidate()
end

-- The function that is actually useful
function calculate()

    local remaining = protons
    local valence = 1
    local amount = 0
    local shells = {}
        
    -- For each level...
    for i = 1, shell_list["n"] do
        
        local subtracted = 0
        
        -- One by one, until the shell is full
        while remaining > 0 and subtracted < (shell_list[i])[2] do
            
            subtracted = subtracted + 1
            remaining = remaining - 1
        end
        
        -- If any were considered, store it
        if subtracted > 0 then
        
            local shell = (shell_list[i])[1]
        
            shells[i] = { shell, subtracted }
            amount = amount + 1
            
            -- Store the valence shell in a special way, for easy access
            if valence == "" then
                valence = 1
            end
            
            local nShell = tonumber(string.sub(shell, 1, 1))
            
            if valence < nShell then
                valence = nShell
            end
            
        end
        
    end
        
    -- The proton number is probably too large if there are still electrons left to distribute
    if remaining > 0 then
        invalid = true
    end
    
    --[[ Debug stuff
    print("<<<+>>>")
    for i = 1, shell_list["n"] do
        if shells[i] ~= nil then
            print((shells[i])[1]..": "..(shells[i])[2])
        end
    end
    print("Valence: "..valence)
    print("Amount: "..amount)
    print("-------")
    --]]
        
    output = { protons, {{shells, amount}, valence} }
end
