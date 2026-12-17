sub init()
    m.box = m.top.findNode("box")
    ' One font for every label (a little bigger than the smallest system font).
    m.font = CreateObject("roSGNode", "Font")
    m.font.uri = "font:SystemFontFile"
    m.font.size = 30
end sub

' The key images' widths (36 high): OK and the paired arrows are wider.
function keyWidth(name as String) as Integer
    if name = "ok" or name = "leftright" then return 48
    return 36
end function

sub onHints()
    m.box.removeChildrenIndex(m.box.getChildCount(), 0)
    if m.top.column
        ' One per line, hanging from the top (a row's middle is at y 0).
        m.box.layoutDirection = "vert"
        m.box.vertAlignment = "top"
        m.box.horizAlignment = "left"
        m.box.itemSpacings = [10]
    end if
    ' maxWidth can come before any hints.
    hints = m.top.hints
    if hints = invalid then return
    words = m.top.words
    if words = invalid then words = {}
    for each h in hints
        line = m.box.createChild("LayoutGroup")
        line.layoutDirection = "horiz"
        line.vertAlignment = "center"
        line.itemSpacings = [8]
        for each k in h.keys.Split(" ")
            if k = "or" or k = "hold"
                addText(line, words[k])
            else if k <> ""
                p = line.createChild("Poster")
                p.uri = "pkg:/images/ui/key_" + k + ".png"
                p.width = keyWidth(k)
                p.height = 36
            end if
        end for
        t = addText(line, h.text)
        if t <> invalid and m.top.maxWidth > 0 then fitText(line, t, m.top.maxWidth)
    end for
end sub

' Wraps a line's text onto a second line where it would pass maxWidth.
sub fitText(line as Object, t as Object, maxWidth as Integer)
    used = 0
    for i = 0 to line.getChildCount() - 2
        used = used + line.getChild(i).boundingRect().width + line.itemSpacings[0]
    end for
    room = maxWidth - used
    if room > 0 and t.boundingRect().width > room
        t.width = room
        t.wrap = true
        t.maxLines = 2
    end if
end sub

function addText(line as Object, text as Dynamic) as Dynamic
    if text = invalid or text = "" then return invalid
    t = line.createChild("Label")
    t.font = m.font
    t.color = "0x8B9BB2FF"
    t.text = text
    return t
end function
