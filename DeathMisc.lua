            or key == Enum.KeyCode.RightShift
            or key == Enum.KeyCode.LeftControl then

            notify("Choose a non-movement key",RED)
            return
        end

        menuKey = key
        changingBind = false

        bindButton.Text = "MENU KEYBIND: "..key.Name
        notify("Menu keybind updated",GREEN)
        return
    end

    if processed or UIS:GetFocusedTextBox() then return end

    if key == menuKey then
        hideHub()

    elseif key == Enum.KeyCode.RightShift then
        toggleFeature("ESP")
    end
end)

-- RESPAWN HANDLING

connect(LP.CharacterRemoving,function()
    clearFlight()
    idleStart = time()
    returnPosition = nil
end)

connect(LP.CharacterAdded,function()
    idleStart = time()
    applyCamera()
    notify("Character reloaded",GREEN)
end)

-- MAIN UPDATE LOOP

local elapsed = 0

connect(RS.Heartbeat,function(dt)
    if not running then return end

    updateAFK()

    elapsed += dt

    if elapsed >= 0.2 then
        elapsed = 0

        updateESP()
        updatePlayerList()
        resize()
    end
end)

-- UNIVERSAL UNLOAD

local unload = button(main,"U N L O A D  A L L")

unload.Position = UDim2.new(0,12,1,-55)
unload.Size = UDim2.new(1,-24,0,32)
unload.BackgroundColor3 = C(175,22,35)
unload.TextColor3 = WHITE
border(unload,RED,1)

local footer = label(
    main,
    "D E A T H  S C R I P T S  |  V9.0",
    10,GRAY
)

footer.Position = UDim2.new(0,0,1,-22)
footer.Size = UDim2.new(1,0,0,20)

connect(unload.Activated,function()
    if not running then return end

    running = false

    state.AFK = false
    state.Fly = false
    state.ESP = false
    state.Camera = false

    clearFlight()
    clearESP()
    stopSpectate()
    applyCamera()

    for _,c in ipairs(connections) do
        c:Disconnect()
    end

    table.clear(connections)
    table.clear(checkpoints)
    table.clear(playerRows)

    gui:Destroy()

    print("DEATH MISC V9 Unloaded")
end)

-- INITIALIZE

refreshToggles()
updatePlayerList()
openTab("Home")

print("DEATH MISC V9 - UNIVERSAL HUB LOADED")
