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
    if m.watched = invalid or not m.watched.isSameNode(c)
        if m.watched <> invalid
            m.watched.unobserveFieldScoped("title")
            m.watched.unobserveFieldScoped("description")
            m.watched.unobserveFieldScoped("shortDescriptionLine1")
        end if
        c.observeFieldScoped("title", "onContent")
        c.observeFieldScoped("description", "onContent")
        c.observeFieldScoped("shortDescriptionLine1", "onContent")
        m.watched = c
    end if
    isHeader = (c.description = "__header__")
    m.titleLabel.text = c.title
    if isHeader
        m.bg.visible = false
        m.titleLabel.font = "font:SmallestBoldSystemFont"
        m.titleLabel.color = "0x6E7E94FF"
        m.titleLabel.translation = [8, 46]
        m.descLabel.visible = false
        m.valLabel.visible = false
    else
        m.bg.visible = true
        m.titleLabel.font = "font:SmallBoldSystemFont"
        m.titleLabel.translation = [28, 15]
        m.descLabel.text = c.description
        m.descLabel.visible = (c.description <> invalid and c.description <> "")
        m.valLabel.text = c.shortDescriptionLine1
        m.valLabel.visible = true
        ' The texts get all the room the value leaves.
        room = 804 - Len(m.valLabel.text) * 16
        m.titleLabel.width = room
        m.descLabel.width = room
    end if
    m.lastStyleState = -1
    updateStyle()
end sub

sub onFocus()
    updateStyle()
end sub

sub updateStyle()
    c = m.top.itemContent
    if c = invalid or c.description = "__header__" then return
    state = 0
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5 then state = 1
    if state = m.lastStyleState then return
    m.lastStyleState = state

    if state = 1
        m.bg.uri = "pkg:/images/ui/card_focus.9.png"
        m.titleLabel.color = "0xFFFFFFFF"
        m.descLabel.color = "0xBFDBFEFF"
        m.valLabel.color = "0x93C5FDFF"
    else
        m.bg.uri = "pkg:/images/ui/card_idle.9.png"
        m.titleLabel.color = "0xF1F5F9FF"
        m.descLabel.color = "0x8B9BB2FF"
        m.valLabel.color = "0x60A5FAFF"
    end if
end sub
