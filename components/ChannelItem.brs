sub init()
    m.bg = m.top.findNode("bg")
    m.numLabel = m.top.findNode("numLabel")
    m.logoTile = m.top.findNode("logoTile")
    m.logoFallback = m.top.findNode("logoFallback")
    m.logoImg = m.top.findNode("logoImg")
    m.specialIcon = m.top.findNode("specialIcon")
    m.playMark = m.top.findNode("playMark")
    m.nameLabel = m.top.findNode("nameLabel")
    m.metaLabel = m.top.findNode("metaLabel")
    m.favIcon = m.top.findNode("favIcon")
    m.chevronIcon = m.top.findNode("chevronIcon")
    m.lastStyleState = -1
    m.watched = invalid

    m.logoImg.observeField("loadStatus", "onLogoStatus")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return

    if m.watched = invalid or not m.watched.isSameNode(c)
        if m.watched <> invalid
            m.watched.unobserveFieldScoped("shortDescriptionLine2")
        end if
        c.observeFieldScoped("shortDescriptionLine2", "onFlagsChanged")
        m.watched = c
    end if

    applyFlags(c)
    m.nameLabel.text = c.title
    m.metaLabel.text = c.description

    if m.isCountry or m.isAdd
        m.numLabel.visible = false
        m.logoTile.visible = false
        m.logoFallback.visible = false
        m.logoImg.visible = false
        m.playMark.visible = false
        m.favIcon.visible = false
        m.specialIcon.visible = true
        if m.isCountry
            m.specialIcon.uri = "pkg:/images/ui/ic_globe.png"
            m.chevronIcon.visible = true
        else
            m.specialIcon.uri = "pkg:/images/ui/ic_plus.png"
            m.chevronIcon.visible = false
        end if
        m.nameLabel.translation = [84, 15]
        m.nameLabel.width = 690
        m.metaLabel.translation = [84, 51]
        m.metaLabel.width = 690
    else
        m.specialIcon.visible = false
        m.chevronIcon.visible = false
        m.numLabel.visible = true
        m.numLabel.text = c.shortDescriptionLine1
        m.logoTile.visible = true
        m.metaLabel.translation = [200, 51]
        m.metaLabel.width = 576
        applyChannelMarkers()

        m.logoFallback.text = makeMonogram(c.title)
        if c.HDPosterUrl <> invalid and c.HDPosterUrl <> ""
            if m.logoImg.uri = c.HDPosterUrl
                if m.logoImg.loadStatus = "ready"
                    m.logoImg.visible = true
                    m.logoFallback.visible = false
                else
                    m.logoImg.visible = false
                    m.logoFallback.visible = true
                end if
            else
                m.logoImg.visible = false
                m.logoFallback.visible = true
                m.logoImg.uri = c.HDPosterUrl
            end if
        else
            m.logoImg.uri = ""
            m.logoImg.visible = false
            m.logoFallback.visible = true
        end if
    end if

    m.lastStyleState = -1
    updateStyle()
end sub

sub applyFlags(c as Object)
    flags = ""
    if c.shortDescriptionLine2 <> invalid then flags = c.shortDescriptionLine2
    m.isCountry = (Instr(1, flags, "country") > 0)
    m.isAdd = (Instr(1, flags, "add") > 0)
    m.isFav = (Instr(1, flags, "fav") > 0)
    m.isPlaying = (Instr(1, flags, "play") > 0)
end sub

sub applyChannelMarkers()
    if m.isCountry = true or m.isAdd = true then return
    m.favIcon.visible = m.isFav
    if m.isPlaying
        m.playMark.visible = true
        m.nameLabel.translation = [224, 15]
        m.nameLabel.width = 552
    else
        m.playMark.visible = false
        m.nameLabel.translation = [200, 15]
        m.nameLabel.width = 576
    end if
end sub

sub onFlagsChanged()
    c = m.top.itemContent
    if c = invalid then return
    applyFlags(c)
    applyChannelMarkers()
    m.lastStyleState = -1
    updateStyle()
end sub

sub onLogoStatus()
    if m.isCountry = true or m.isAdd = true then return
    st = m.logoImg.loadStatus
    if st = "ready"
        m.logoImg.visible = true
        m.logoFallback.visible = false
    else if st = "failed"
        m.logoImg.visible = false
        m.logoFallback.visible = true
    end if
end sub

function makeMonogram(title as String) as String
    t = title.Trim()
    if t = "" then return "TV"
    parts = t.Split(" ")
    if parts.Count() >= 2 and Len(parts[0]) > 0 and Len(parts[1]) > 0
        return UCase(Left(parts[0], 1) + Left(parts[1], 1))
    end if
    if Len(t) >= 2 then return UCase(Left(t, 2))
    return UCase(t)
end function

sub onFocus()
    updateStyle()
end sub

sub updateStyle()
    state = 0
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5
        state = 2
    else if m.isPlaying = true or m.isCountry = true
        state = 1
    end if
    if state = m.lastStyleState then return
    m.lastStyleState = state

    if state = 2
        m.bg.uri = "pkg:/images/ui/card_focus.9.png"
        m.bg.visible = true
        m.nameLabel.color = "0xFFFFFFFF"
        m.metaLabel.color = "0xBFDBFEFF"
        m.numLabel.color = "0x93C5FDFF"
        m.playMark.color = "0x93C5FDFF"
    else if state = 1
        m.bg.uri = "pkg:/images/ui/card_active.9.png"
        m.bg.visible = true
        m.nameLabel.color = "0xFFFFFFFF"
        m.metaLabel.color = "0x93C5FDFF"
        m.numLabel.color = "0x93C5FDFF"
        m.playMark.color = "0x60A5FAFF"
    else
        m.bg.uri = "pkg:/images/ui/card_idle.9.png"
        m.bg.visible = true
        m.nameLabel.color = "0xF1F5F9FF"
        m.metaLabel.color = "0x8B9BB2FF"
        m.numLabel.color = "0x6E7E94FF"
        m.playMark.color = "0x60A5FAFF"
    end if
end sub
