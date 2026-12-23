sub init()
    m.bg = m.top.findNode("bg")
    m.flagImg = m.top.findNode("flagImg")
    watchHeldRow("onHeldRow")
    m.numLabel = m.top.findNode("numLabel")
    m.logoTile = m.top.findNode("logoTile")
    m.logoFallback = m.top.findNode("logoFallback")
    m.logoImg = m.top.findNode("logoImg")
    m.specialIcon = m.top.findNode("specialIcon")
    m.nameLabel = m.top.findNode("nameLabel")
    ' The text column, as ChannelItem.xml lays it out: labels move right (play mark, flag) but end at the same place.
    m.textX = m.nameLabel.translation[0]
    m.textEnd = m.textX + m.nameLabel.width
    m.metaLabel = m.top.findNode("metaLabel")
    m.favIcon = m.top.findNode("favIcon")
    m.chevronIcon = m.top.findNode("chevronIcon")
    m.primeIcon = m.top.findNode("primeIcon")
    m.lastStyleState = -1
    m.numFont = "font:SmallBoldSystemFont" ' as in ChannelItem.xml

    m.logoImg.observeField("loadStatus", "onLogoStatus")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return

    watchContent(c, ["shortDescriptionLine2"], "onFlagsChanged")

    applyFlags(c)
    m.nameLabel.text = c.title
    m.metaLabel.text = c.description

    if m.isCountry or m.isAdd
        m.numLabel.visible = false
        m.logoTile.visible = false
        m.logoFallback.visible = false
        m.logoImg.visible = false
        m.favIcon.visible = false
        m.specialIcon.visible = true
        if m.isCountry
            ' The country's flag; the globe when there is none.
            icon = c.SDPosterUrl
            if not hasText(icon) then icon = "pkg:/images/ui/ic_globe.png"
            m.specialIcon.uri = icon
            m.chevronIcon.visible = true
        else
            m.specialIcon.uri = "pkg:/images/ui/ic_plus.png"
            m.chevronIcon.visible = false
        end if
        m.flagImg.visible = false
        placeSpecialText()
    else
        m.specialIcon.visible = false
        m.chevronIcon.visible = false
        m.numLabel.visible = true
        m.numLabel.text = c.shortDescriptionLine1
        ' Only when it changes: a new font lays the label out again.
        f = rowNumberFont(c.shortDescriptionLine1)
        if f <> m.numFont
            m.numFont = f
            m.numLabel.font = f
        end if
        m.logoTile.visible = true
        ' The country's flag before the details, which start with it (as on Android).
        shift = iifInt(showIcon(m.flagImg, c.SDPosterUrl), 42, 0)
        placeText(m.nameLabel, m.textX, 12)
        placeText(m.metaLabel, m.textX + shift, 58)
        applyChannelMarkers()

        m.logoFallback.text = makeMonogram(c.title)
        showLogo(c.HDPosterUrl)
    end if

    restyle()
end sub

sub applyFlags(c as Object)
    flags = ""
    if c.shortDescriptionLine2 <> invalid then flags = c.shortDescriptionLine2
    m.isCountry = (Instr(1, flags, "country") > 0)
    ' A group ("country|group") is drawn as a country is, but without a playing row's colours.
    m.isGroup = (Instr(1, flags, "group") > 0)
    m.isAdd = (Instr(1, flags, "add") > 0)
    m.isFav = (Instr(1, flags, "fav") > 0)
    m.isPrime = (Instr(1, flags, "prime") > 0)
    m.isPlaying = (Instr(1, flags, "play") > 0)
end sub

sub applyChannelMarkers()
    if m.isCountry = true or m.isAdd = true then return
    ' What plays is shown by its card's colours alone.
    m.favIcon.visible = m.isFav
end sub

sub onFlagsChanged()
    c = m.top.itemContent
    if c = invalid then return
    applyFlags(c)
    applyChannelMarkers()
    if m.isCountry then placeSpecialText()
    restyle()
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

' The first letters of the first two words, signs left out (".977 Hitz" is 9H, "'80s Mixed" 8M).
function makeMonogram(title as String) as String
    words = []
    for each w in title.Split(" ")
        clean = ""
        for i = 1 to Len(w)
            ch = Mid(w, i, 1)
            a = Asc(ch)
            if (a >= 48 and a <= 57) or (a >= 65 and a <= 90) or (a >= 97 and a <= 122) or a > 127 then clean = clean + ch
        end for
        if clean <> "" then words.Push(clean)
    end for
    if words.Count() = 0 then return "TV"
    if words.Count() >= 2 then return UCase(Left(words[0], 1) + Left(words[1], 1))
    return UCase(Left(words[0], 2))
end function

sub updateStyle()
    state = nextStyleState(m.isPlaying = true or (m.isCountry = true and m.isGroup <> true))
    if state < 0 then return
    paintCard(state, m.bg, m.nameLabel, m.metaLabel, invalid)
    showPrimeMark(m.primeIcon, m.isPrime = true, m.metaLabel)
    m.numLabel.color = cardStyle().count[state]
end sub

' The channel's logo, or its initials until the logo has loaded. While a held key steps the list by letter, pages of
' rows go by four times a second: their logos wait until the list stops, rather than each being downloaded and drawn
' for a moment.
sub showLogo(url as Dynamic)
    m.logoWaiting = invalid
    if not hasText(url)
        m.logoImg.uri = ""
        m.logoImg.visible = false
        m.logoFallback.visible = true
        return
    end if
    if m.logoImg.uri = url
        ready = (m.logoImg.loadStatus = "ready")
        m.logoImg.visible = ready
        m.logoFallback.visible = not ready
        return
    end if
    m.logoImg.visible = false
    m.logoFallback.visible = true
    if m.global.heldRow <> invalid
        m.logoImg.uri = ""
        m.logoWaiting = url
        return
    end if
    m.logoImg.uri = url
end sub

sub onHeldRow()
    updateStyle()
    if m.logoWaiting <> invalid then showLogo(m.logoWaiting)
end sub

' A country's or Add row's text, short of prime time's mark when the country has it.
sub placeSpecialText()
    room = iifInt(m.isPrime, 46, 0)
    placeText(m.nameLabel, 90, 12, room)
    placeText(m.metaLabel, 90, 58, room)
end sub

' room: what the text leaves free at its end.
sub placeText(label as Object, x as Integer, y as Integer, room = 0 as Integer)
    label.translation = [x, y]
    label.width = m.textEnd - x - room
end sub
