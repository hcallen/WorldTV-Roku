sub init()
    m.bg = m.top.findNode("bg")
    m.codePill = m.top.findNode("codePill")
    m.codeLabel = m.top.findNode("codeLabel")
    m.titleLabel = m.top.findNode("titleLabel")
    m.metaLabel = m.top.findNode("metaLabel")
    m.lastStyleState = -1
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.titleLabel.text = c.title
    m.codeLabel.text = c.shortDescriptionLine1
    m.metaLabel.text = c.description
    m.isSelected = (c.shortDescriptionLine2 = "selected")
    if c.shortDescriptionLine1 = invalid or c.shortDescriptionLine1 = ""
        m.codePill.visible = false
        m.codeLabel.visible = false
        m.titleLabel.translation = [26, 21]
    else
        m.codePill.visible = true
        m.codeLabel.visible = true
        m.titleLabel.translation = [104, 21]
    end if
    m.lastStyleState = -1
    updateStyle()
end sub

sub onFocus()
    updateStyle()
end sub

sub updateStyle()
    state = 0
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5
        state = 2
    else if m.isSelected = true
        state = 1
    end if
    if state = m.lastStyleState then return
    m.lastStyleState = state

    if state = 2
        m.bg.uri = "pkg:/images/ui/card_focus.9.png"
        m.titleLabel.color = "0xFFFFFFFF"
        m.metaLabel.color = "0xBFDBFEFF"
        m.codeLabel.color = "0xFFFFFFFF"
    else if state = 1
        m.bg.uri = "pkg:/images/ui/card_active.9.png"
        m.titleLabel.color = "0xFFFFFFFF"
        m.metaLabel.color = "0x93C5FDFF"
        m.codeLabel.color = "0x93C5FDFF"
    else
        m.bg.uri = "pkg:/images/ui/card_idle.9.png"
        m.titleLabel.color = "0xF1F5F9FF"
        m.metaLabel.color = "0x8B9BB2FF"
        m.codeLabel.color = "0x93C5FDFF"
    end if
end sub
