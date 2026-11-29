local convo = ConvoTemplate:new {
    initialScreen = "greeting", templateType = "Normal", luaClassHandler = "", screens = {}
}

convo:addScreen(ConvoScreen:new {
    id = "greeting",
    leftDialog = "@elan_sel_sabagno:greeting",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:greeting_q1", "old_pitch"},
        {"@elan_sel_sabagno:greeting_q2", "cost"},
        {"@elan_sel_sabagno:greeting_q3", "friend"},
        {"@elan_sel_sabagno:greeting_q4", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "old_pitch",
    leftDialog = "@elan_sel_sabagno:old_pitch",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:old_pitch_q1", "stranger"},
        {"@elan_sel_sabagno:old_pitch_q2", "cost"},
        {"@elan_sel_sabagno:old_pitch_q3", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "cost",
    leftDialog = "@elan_sel_sabagno:cost",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:cost_q1", "sister"},
        {"@elan_sel_sabagno:cost_q2", "stranger"},
        {"@elan_sel_sabagno:cost_q3", "self"},
        {"@elan_sel_sabagno:cost_q4", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "stranger",
    leftDialog = "@elan_sel_sabagno:stranger",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:stranger_q1", "gesture"},
        {"@elan_sel_sabagno:stranger_q2", "home"},
        {"@elan_sel_sabagno:stranger_q3", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "gesture",
    leftDialog = "@elan_sel_sabagno:gesture",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:gesture_q1", "home"},
        {"@elan_sel_sabagno:gesture_q2", "back"},
        {"@elan_sel_sabagno:gesture_q3", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "home",
    leftDialog = "@elan_sel_sabagno:home",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:home_q1", "sister"},
        {"@elan_sel_sabagno:home_q2", "back"},
        {"@elan_sel_sabagno:home_q3", "self"},
        {"@elan_sel_sabagno:home_q4", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "sister",
    leftDialog = "@elan_sel_sabagno:sister",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:sister_q1", "back"},
        {"@elan_sel_sabagno:sister_q2", "friend"},
        {"@elan_sel_sabagno:sister_q3", "pot"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "back",
    leftDialog = "@elan_sel_sabagno:back",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:back_q1", "self"},
        {"@elan_sel_sabagno:back_q2", "friend"},
        {"@elan_sel_sabagno:back_q3", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "friend",
    leftDialog = "@elan_sel_sabagno:friend",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:friend_q1", "self"},
        {"@elan_sel_sabagno:friend_q2", "back"},
        {"@elan_sel_sabagno:friend_q3", "call"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "self",
    leftDialog = "@elan_sel_sabagno:self",
    stopConversation = "false",
    options = {
        {"@elan_sel_sabagno:self_q1", "sit"},
        {"@elan_sel_sabagno:self_q2", "call"},
        {"@elan_sel_sabagno:self_q3", "leave"}
    }
})

convo:addScreen(ConvoScreen:new {
    id = "sit",
    leftDialog = "@elan_sel_sabagno:sit",
    stopConversation = "true",
    options = {}
})

convo:addScreen(ConvoScreen:new {
    id = "call",
    leftDialog = "@elan_sel_sabagno:call",
    stopConversation = "true",
    options = {}
})

convo:addScreen(ConvoScreen:new {
    id = "pot",
    leftDialog = "@elan_sel_sabagno:pot",
    stopConversation = "true",
    options = {}
})

convo:addScreen(ConvoScreen:new {
    id = "leave",
    leftDialog = "@elan_sel_sabagno:leave",
    stopConversation = "true",
    options = {}
})

addConversationTemplate("elanOutlanderClub", convo)
