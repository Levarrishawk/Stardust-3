local template = ConvoTemplate:new {
    initialScreen = "", templateType = "Lua", luaClassHandler = "DescentVennHandler", screens = {}
}
local function screen(id, text, options)
    template:addScreen(ConvoScreen:new {
        id = id, leftDialog = "", customDialogText = text,
        stopConversation = options and "false" or "true", options = options or {}
    })
end
screen("offer", "Yesterday an empty cage came up with a Cthon clinging underneath. Today we pulled twelve off the roof. They live thousands of levels down. Something is calling them up my line.", {
    {"I'll take a crew down. What needs doing?", "accept"},
    {"What should we bring?", "kit"},
    {"I'm staying up here.", "away"},
})
screen("kit", "A working lamp and a Death Watch rebreather each. A sealed Mandalorian helmet will do. You need the seal from Level 117 down. Pick the same hoist number as your crew.", {
    {"I'll trace the signal.", "accept"}, {"Another time.", "away"},
})
screen("accept", "Start at 3286. Clear both intake nests and get freight power back. Follow the empty cars down until you find whoever is calling them. Bring me the truth, even if it hurts.")
screen("active", "I can still hear it over the line. Your journal has the last good reading. If the hoist has reset, you'll need to restore the freight relays again.")
screen("debrief", "The cages stopped moving. What did you find down there?", {
    {"Sela Taris survived the purge. She used the younglings' calls to lead the Cthon out of the rising water. She and the guardian are dead.", "report"},
    {"Give me a moment.", "away"},
})
screen("report", "All those filters we sent down. I thought someone was selling them. We'll keep the pumps on for the little ones. Take the last cage bell. I can't listen to it anymore.")
screen("survey", "A lit promenade. A court of empty flats. A broken transit line. A drowned market. And that place beneath the Temple. You've seen all five?", {
    {"I brought you the survey readings.", "atlas"}, {"Keep those places off the public charts.", "away"},
})
screen("atlas", "I wired your readings into this model. Five places the city forgot. Keep it somewhere the lights can stay on.")
screen("space", "Make room for one more item and speak to me again. I'll hold it for you.")
screen("thanks", "Nothing on the line this shift. Just the pumps and the occasional drip. I think they're going to make it.")
screen("away", "Watch your footing near the cage.")
addConversationTemplate("crsc_descent_venn", template)
