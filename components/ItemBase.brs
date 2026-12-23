' Shared by the list rows (ChannelItem, CountryItem, MenuItem, OptionItem,
' SettingItem). Each row defines its own updateStyle() and keeps m.lastStyleState.

sub onFocus()
    updateStyle()
end sub

' Forgets the drawn state and draws the row again.
sub restyle()
    m.lastStyleState = -1
    updateStyle()
end sub

' While a held key steps its list by letter the list has no focus; the scene names the row reached, which
' looks highlighted. Rows of lists that do this call watchHeldRow in init, with the sub that redraws them.
sub watchHeldRow(handler as String)
    m.global.observeField("heldRow", handler)
end sub

function heldHere() as Boolean
    h = m.global.heldRow
    c = m.top.itemContent
    return h <> invalid and c <> invalid and h.isSameNode(c)
end function

' The row's style state: 2 focused, 1 active, 0 idle; -1 when it hasn't
' changed since the last redraw.
function nextStyleState(active as Boolean) as Integer
    state = 0
    ' The highlight moves with the key press, not halfway through the scroll: quick presses
    ' restart the scroll, and a row that waited for it would never light up.
    if m.top.itemHasFocus or heldHere()
        state = 2
    else if active
        state = 1
    end if
    if state = m.lastStyleState then return -1
    m.lastStyleState = state
    return state
end function

' Card background and text colours by state (0 idle, 1 active, 2 focus).
function cardStyle() as Object
    if m.cardStyle = invalid
        m.cardStyle = {
            bg: ["pkg:/images/ui/card_idle.9.png", "pkg:/images/ui/card_active.9.png", "pkg:/images/ui/card_focus.9.png"]
            title: ["0xF1F5F9FF", "0xFFFFFFFF", "0xFFFFFFFF"]
            meta: ["0x8B9BB2FF", "0x93C5FDFF", "0xBFDBFEFF"]
            value: ["0x60A5FAFF", "0x60A5FAFF", "0x93C5FDFF"]
            ' Numbers beside a row's text: menu counts, channel numbers.
            count: ["0x6E7E94FF", "0x93C5FDFF", "0xBFDBFEFF"]
        }
    end if
    return m.cardStyle
end function

' Paints a card row; meta and value may be invalid when the row has none.
sub paintCard(state as Integer, bg as Object, title as Object, meta as Object, value as Object)
    s = cardStyle()
    bg.uri = s.bg[state]
    title.color = s.title[state]
    if meta <> invalid then meta.color = s.meta[state]
    if value <> invalid then value.color = s.value[state]
    for each l in [title, meta, value]
        if l <> invalid then scrollLong(l, state = 2)
    end for
end sub

' While the row has the highlight, text too long for its label scrolls by twice, then rests at its start (the
' Roku's own ScrollingLabel, which stays still when the text fits). The scrolling copy is made the first time the
' row is highlighted; rows that never are don't get one, and only the highlighted row moves.
sub scrollLong(label as Object, on as Boolean)
    if m.scrollers = invalid then m.scrollers = {}
    s = m.scrollers[label.id]
    if not on or label.text = "" or not label.visible
        if s <> invalid then s.visible = false
        label.opacity = 1
        return
    end if
    if s = invalid
        s = newScroller(label)
        s.repeatCount = 2
        m.scrollers[label.id] = s
    end if
    s.translation = label.translation
    s.maxWidth = label.width
    s.height = label.height
    s.horizAlign = label.horizAlign
    s.color = label.color
    s.text = ""
    s.text = label.text
    s.visible = true
    label.opacity = 0
end sub

' A ScrollingLabel beside the label, in its font.
function newScroller(label as Object) as Object
    s = label.getParent().createChild("ScrollingLabel")
    s.font = label.font
    s.vertAlign = label.vertAlign
    return s
end function

' Watches fields of the row's content node (calling handler when they change),
' moving the watch over when the row gets another node.
sub watchContent(c as Object, fields as Object, handler as String)
    if m.watched <> invalid
        if m.watched.isSameNode(c) then return
        for each f in fields
            m.watched.unobserveFieldScoped(f)
        end for
    end if
    for each f in fields
        c.observeFieldScoped(f, handler)
    end for
    m.watched = c
end sub

' Prime time's mark at the end of a country's row, in the colour of the text beside it.
sub showPrimeMark(icon as Object, marked as Boolean, beside as Object)
    if icon.visible <> marked then icon.visible = marked
    if marked then icon.blendColor = beside.color
end sub

' A row's number: lists run into the thousands, so four digits take a smaller font and none is cut short.
function rowNumberFont(num as String) as String
    if Len(num) >= 4 then return "font:SmallestBoldSystemFont"
    return "font:SmallBoldSystemFont"
end function
