sub init()
    m.bg = m.top.findNode("bg")
    m.numLabel = m.top.findNode("numLabel")
    m.logoTile = m.top.findNode("logoTile")
    m.logoFallback = m.top.findNode("logoFallback")
    m.logoImg = m.top.findNode("logoImg")
    m.playMark = m.top.findNode("playMark")
    m.nameLabel = m.top.findNode("nameLabel")
    m.metaLabel = m.top.findNode("metaLabel")
    m.favIcon = m.top.findNode("favIcon")

    m.logoImg.observeField("loadStatus", "onLogoStatus")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.numLabel.text = c.shortDescriptionLine1
    m.nameLabel.text = c.title
    m.metaLabel.text = c.description

    flags = ""
    if c.shortDescriptionLine2 <> invalid then flags = c.shortDescriptionLine2
    m.isFav = (Instr(1, flags, "fav") > 0)
    m.isPlaying = (Instr(1, flags, "play") > 0)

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

    m.logoFallback.text = makeMonogram(c.title)
    if c.HDPosterUrl <> invalid and c.HDPosterUrl <> ""
        m.logoImg.uri = c.HDPosterUrl
        m.logoImg.visible = true
        m.logoFallback.visible = false
    else
        m.logoImg.uri = ""
        m.logoImg.visible = false
        m.logoFallback.visible = true
    end if

    updateStyle()
end sub

sub onLogoStatus()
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
    if m.top.itemHasFocus and m.top.focusPercent >= 0.5
        m.bg.uri = "pkg:/images/ui/card_focus.9.png"
        m.bg.visible = true
        m.nameLabel.color = "0xFFFFFFFF"
        m.metaLabel.color = "0xBFDBFEFF"
        m.numLabel.color = "0x93C5FDFF"
        m.playMark.color = "0x93C5FDFF"
    else if m.isPlaying = true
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
