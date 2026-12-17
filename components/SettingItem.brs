sub init()
    m.bg = m.top.findNode("bg")
    m.titleLabel = m.top.findNode("titleLabel")
    m.descLabel = m.top.findNode("descLabel")
    m.valLabel = m.top.findNode("valLabel")
    m.lastStyleState = -1
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    ' Settings change their values in place; watch this row's fields so it redraws.
    watchContent(c, ["title", "description", "shortDescriptionLine1"], "onContent")
    m.titleLabel.text = c.title
    m.descLabel.text = c.description
    m.descLabel.visible = hasText(c.description)
    m.valLabel.text = c.shortDescriptionLine1
    ' The texts get all the room the value leaves.
    room = 804 - Len(m.valLabel.text) * 16
    m.titleLabel.width = room
    m.descLabel.width = room
    restyle()
end sub

sub updateStyle()
    if m.top.itemContent = invalid then return
    state = nextStyleState(false)
    if state >= 0 then paintCard(state, m.bg, m.titleLabel, m.descLabel, m.valLabel)
end sub
