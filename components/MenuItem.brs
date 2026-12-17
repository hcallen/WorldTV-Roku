sub init()
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.titleLabel = m.top.findNode("titleLabel")
    m.countLabel = m.top.findNode("countLabel")
    m.lastStyleState = -1
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    ' The open section changes in place; watch this row's mark so it redraws.
    watchContent(c, ["shortDescriptionLine2"], "updateStyle")
    m.titleLabel.text = c.title

    hasCount = hasText(c.shortDescriptionLine1)
    if showIcon(m.icon, c.HDPosterUrl)
        m.titleLabel.translation = [66, 16]
        m.titleLabel.width = iifInt(hasCount, 288, 358)
    else
        m.titleLabel.translation = [20, 16]
        m.titleLabel.width = iifInt(hasCount, 334, 404)
    end if
    if hasCount
        m.countLabel.text = c.shortDescriptionLine1
    else
        m.countLabel.text = ""
    end if
    restyle()
end sub

sub updateStyle()
    c = m.top.itemContent
    if c = invalid then return
    state = nextStyleState(c.shortDescriptionLine2 = "active")
    if state < 0 then return

    if state = 2
        m.bg.uri = "pkg:/images/ui/menu_focus.9.png"
        m.bg.visible = true
        m.titleLabel.color = "0xFFFFFFFF"
    else if state = 1
        m.bg.uri = "pkg:/images/ui/menu_active.9.png"
        m.bg.visible = true
        m.titleLabel.color = "0xE6EDF3FF"
    else
        m.bg.visible = false
        m.titleLabel.color = "0xCBD5E1FF"
    end if
    m.countLabel.color = cardStyle().count[state]
end sub
