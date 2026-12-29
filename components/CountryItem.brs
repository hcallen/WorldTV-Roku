sub init()
    m.bg = m.top.findNode("bg")
    watchHeldRow("updateStyle")
    m.codePill = m.top.findNode("codePill")
    m.flagImg = m.top.findNode("flagImg")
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
    ' A country shows its flag where other rows show their code (as on Android).
    flag = showIcon(m.flagImg, c.SDPosterUrl)
    code = hasText(c.shortDescriptionLine1) and not flag
    m.codePill.visible = code
    m.codeLabel.visible = code
    if flag or code
        m.titleLabel.translation = [104, 21]
    else
        m.titleLabel.translation = [26, 21]
    end if
    restyle()
end sub

sub updateStyle()
    flags = ""
    if m.top.itemContent <> invalid then flags = m.top.itemContent.shortDescriptionLine2
    state = nextStyleState(Instr(1, flags, "selected") > 0)
    if state < 0 then return
    paintCard(state, m.bg, m.titleLabel, m.metaLabel, invalid)
    if state = 2
        m.codeLabel.color = "0xFFFFFFFF"
    else
        m.codeLabel.color = "0x93C5FDFF"
    end if
end sub
