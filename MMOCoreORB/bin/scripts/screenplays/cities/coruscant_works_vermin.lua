CoruscantWorksVermin = ScreenPlay:new { screenplayName = "CoruscantWorksVermin", numberOfActs = 1 }
registerScreenPlay("CoruscantWorksVermin", true)

-- Each site is one drain kreetle or a loose pair, in world X/Y. Two sites per mesa edge.
local sites = {
    -- Foundry. Keep the shuttle apron and Shift Walk clear.
    {3228, 3290, 3225, 3293}, {3396, 3322},
    {3468, 3035}, {3471, 3236},
    {3198, 2915}, {3356, 2912, 3352, 2913},
    {3083, 3025}, {3083, 3157},

    -- Breaker's Yard
    {3681, 3316}, {3943, 3320},
    {4020, 3037}, {4025, 3244, 4029, 3246},
    {3728, 2909}, {3895, 2906, 3897, 2902},
    {3635, 3020, 3639, 3018}, {3612, 3180, 3616, 3178},

    -- Company Rows
    {3125, 2757}, {3350, 2740},
    {3475, 2445}, {3441, 2649},
    {3220, 2355, 3216, 2356}, {3381, 2357, 3383, 2353},
    {3064, 2475, 3067, 2478}, {3068, 2669, 3070, 2673},

    -- The Sump supports a pair at every site.
    {3734, 2743, 3738, 2741}, {3887, 2762, 3884, 2765},
    {4015, 2427, 4011, 2425}, {4018, 2685, 4014, 2683},
    {3688, 2356, 3692, 2358}, {3894, 2365, 3897, 2368},
    {3618, 2456, 3614, 2458}, {3610, 2673, 3613, 2676},
}

function CoruscantWorksVermin:start()
    if not isZoneEnabled("coruscant") then return end
    for _, site in ipairs(sites) do
        for i = 1, #site, 2 do
            local x, y = site[i], site[i + 1]
            -- Core3 owns the randomized respawn, including while a post is empty.
            local slot = self.screenplayName .. ":" .. x .. ":" .. y
            if readData(slot) == 0 then
                local p = spawnMobile("coruscant", "coruscant_drain_kreetle", 240, x, 0, y, math.random(0, 359), 0, true)
                if p then writeData(slot, 1) end
            end
        end
    end
end
