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
    if m.watched = invalid or not m.watched.isSameNode(c)
        if m.watched <> invalid then m.watched.unobserveFieldScoped("shortDescriptionLine2")
        c.observeFieldScoped("shortDescriptionLine2", "onActive")
        m.watched = c
    end if
    isHeader = (c.description = "header")
    m.titleLabel.text = c.title

    if isHeader
        m.icon.visible = false
        m.titleLabel.color = "0x6E7E94FF"
        m.titleLabel.font = "font:SmallestBoldSystemFont"
        m.titleLabel.translation = [14, 22]
        m.titleLabel.width = 352
        m.countLabel.text = ""
    else
        m.titleLabel.font = "font:SmallBoldSystemFont"
        hasCount = (c.shortDescriptionLine1 <> invalid and c.shortDescriptionLine1 <> "")
        if c.HDPosterUrl <> invalid and c.HDPosterUrl <> ""
            m.icon.uri = c.HDPosterUrl
            m.icon.visible = true
            m.titleLabel.translation = [56, 13]
            if hasCount
                m.titleLabel.width = 256
            else
                m.titleLabel.width = 308
            end if
        else
            m.icon.visible = false
            m.titleLabel.translation = [18, 13]
            if hasCount
                m.titleLabel.width = 294
            else
                m.titleLabel.width = 346
            end if
        end if
        if hasCount
            m.countLabel.text = c.shortDescriptionLine1
        else
            m.countLabel.text = ""
        end if
    end if
    m.lastStyleState = -1
    updateStyle()
end sub

sub onActive()
    updateStyle()
end sub

sub onFocus()
    updateStyle()
end sub

sub updateStyle()
    c = m.top.itemContent
    if c = invalid then return
    if c.description = "header"
        m.bg.visible = false
        return
    end if
    state = 0
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5
        state = 2
    else if c.shortDescriptionLine2 = "active"
        state = 1
    end if
    if state = m.lastStyleState then return
    m.lastStyleState = state

    if state = 2
        m.bg.uri = "pkg:/images/ui/menu_focus.9.png"
        m.bg.visible = true
        m.titleLabel.color = "0xFFFFFFFF"
        m.countLabel.color = "0xBFDBFEFF"
    else if state = 1
        m.bg.uri = "pkg:/images/ui/menu_active.9.png"
        m.bg.visible = true
        m.titleLabel.color = "0xE6EDF3FF"
        m.countLabel.color = "0x93C5FDFF"
    else
        m.bg.visible = false
        m.titleLabel.color = "0xCBD5E1FF"
        m.countLabel.color = "0x6E7E94FF"
    end if
end sub
