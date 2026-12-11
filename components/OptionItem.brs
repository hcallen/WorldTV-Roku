sub init()
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.titleLabel = m.top.findNode("titleLabel")
    m.subLabel = m.top.findNode("subLabel")
    m.lastStyleState = -1
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.titleLabel.text = c.title

    subText = ""
    if c.shortDescriptionLine1 <> invalid and c.shortDescriptionLine1 <> ""
        subText = c.shortDescriptionLine1
    else if c.description <> invalid and c.description <> ""
        subText = c.description
    end if
    m.subLabel.text = subText

    hasIcon = (c.HDPosterUrl <> invalid and c.HDPosterUrl <> "")
    if hasIcon
        m.icon.uri = c.HDPosterUrl
        m.icon.visible = true
        xPos = 76
        w = 560
    else
        m.icon.visible = false
        xPos = 24
        w = 612
    end if

    m.titleLabel.width = w
    m.subLabel.width = w
    if subText = ""
        m.titleLabel.translation = [xPos, 29]
        m.subLabel.visible = false
    else
        m.titleLabel.translation = [xPos, 15]
        m.subLabel.translation = [xPos, 49]
        m.subLabel.visible = true
    end if

    m.lastStyleState = -1
    updateStyle()
end sub

sub onFocus()
    updateStyle()
end sub

sub updateStyle()
    state = 0
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5 then state = 1
    if state = m.lastStyleState then return
    m.lastStyleState = state

    if state = 1
        m.bg.uri = "pkg:/images/ui/card_focus.9.png"
        m.titleLabel.color = "0xFFFFFFFF"
        m.subLabel.color = "0x93C5FDFF"
    else
        m.bg.uri = "pkg:/images/ui/card_idle.9.png"
        m.titleLabel.color = "0xF1F5F9FF"
        m.subLabel.color = "0x60A5FAFF"
    end if
end sub
