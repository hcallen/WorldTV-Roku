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
    ' A group's mark, or a second press asked for, changes in place.
    watchContent(c, ["title", "shortDescriptionLine1"], "onContent")
    m.titleLabel.text = c.title

    subText = ""
    if hasText(c.shortDescriptionLine1)
        subText = c.shortDescriptionLine1
    else if hasText(c.description)
        subText = c.description
    end if
    m.subLabel.text = subText

    if showIcon(m.icon, c.HDPosterUrl)
        xPos = 76
        w = 560
    else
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

    restyle()
end sub

sub updateStyle()
    state = nextStyleState(false)
    if state >= 0 then paintCard(state, m.bg, m.titleLabel, invalid, m.subLabel)
end sub
