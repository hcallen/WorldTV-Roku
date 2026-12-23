' Country search, alias matching, accent folding, and A-Z letter jumping.


function CountryAliases() as Object
    return {
        "usa": "US"
        "u.s.a": "US"
        "u.s.": "US"
        "america": "US"
        "united states of america": "US"
        "uk": "GB"
        "u.k.": "GB"
        "britain": "GB"
        "great britain": "GB"
        "england": "GB"
        "scotland": "GB"
        "wales": "GB"
        "holland": "NL"
        "turkey": "TR"
        "turkiye": "TR"
        "czech republic": "CZ"
        "czechia": "CZ"
        "south korea": "KR"
        "korea": "KR"
        "north korea": "KP"
        "russia": "RU"
        "uae": "AE"
        "emirates": "AE"
        "dubai": "AE"
        "deutschland": "DE"
        "espana": "ES"
        "brasil": "BR"
        "italia": "IT"
        "nippon": "JP"
        "nihon": "JP"
        "mexico": "MX"
        "canada": "CA"
        "aussie": "AU"
        "nz": "NZ"
        "hk": "HK"
        "taiwan": "TW"
        "ivory coast": "CI"
        "swaziland": "SZ"
        "burma": "MM"
        "persia": "IR"
    }
end function

function SearchCountries(countries as Object, query as String) as Object
    out = []
    if countries = invalid or countries.Count() = 0 then return out
    q = FoldSearchText(query)
    if q = "" then return out

    aliases = CountryAliases()
    aliasCode = ""
    if aliases.DoesExist(q) then aliasCode = aliases[q]

    ' Countries with another name that contains the search (worked out once, not per country)
    aliasHits = []
    for each ak in aliases
        if Instr(1, ak, q) > 0 then aliasHits.Push(aliases[ak])
    end for

    exact = []
    starts = []
    contains = []
    seen = {}

    for each c in countries
        code = UCase(c.code)
        matched = 0
        if not seen.DoesExist(code) then matched = countryMatch(c.name, code, q, aliasCode, aliasHits)

        if matched > 0
            seen[code] = true
            if matched = 1
                exact.Push(c)
            else if matched = 2
                starts.Push(c)
            else
                contains.Push(c)
            end if
        end if
    end for

    for each c in exact
        out.Push(c)
    end for
    for each c in starts
        out.Push(c)
    end for
    for each c in contains
        out.Push(c)
    end for
    return out
end function

' How well a country fits a folded search: 1 exact (code, name or alias), 2 its name or another name starts with it, 3 its name contains it, 0 not at all.
function countryMatch(name as String, code as String, q as String, aliasCode as String, aliasHits as Object) as Integer
    if code = UCase(q) or sameCountry(code, aliasCode) then return 1
    cname = FoldSearchText(name)
    if cname = q then return 1
    if Left(cname, Len(q)) = q then return 2
    if Instr(1, cname, q) > 0 then return 3
    for each ac in aliasHits
        if sameCountry(code, ac) then return 2
    end for
    return 0
end function

' Whether a country code is the one an alias stands for (iptv-org lists Britain as UK, ISO as GB).
function sameCountry(code as String, aliasCode as String) as Boolean
    return aliasCode <> "" and IsoCountry(code) = aliasCode
end function



' Where a list's A-Z part starts: from there on the rows go by first letter ("#" rows, digits and signs, fit
' anywhere). Rows above it (what you play most) are one stop for the letter jump, "*". A list mostly not in
' A-Z order (a ranking) has none: the row count. floor: rows that are always above it (All countries).
function AlphaStart(items as Object, floor = 0 as Integer) as Integer
    n = items.Count()
    start = floor
    lo = ""
    for i = n - 1 to floor step -1
        l = letterOf(items[i])
        if l <> "#"
            if lo <> "" and l > lo
                start = i + 1
                exit for
            end if
            lo = l
        end if
    end for
    if n - start < start - floor then return n
    return start
end function

' The letter shown for a row while jumping: "*" above the A-Z part.
function RunLetter(items as Object, idx as Integer, minIdx as Integer) as String
    if idx < minIdx or idx >= items.Count() then return "*"
    return letterOf(items[idx])
end function

function JumpByLetterIndex(items as Object, curIdx as Integer, delta as Integer, minIdx = 0 as Integer) as Integer
    n = items.Count()
    if n <= minIdx then return curIdx
    ' From the rows above the letters, the first letter is next.
    if curIdx < minIdx and delta > 0 then return minIdx
    if curIdx < minIdx then curIdx = minIdx
    curLetter = ""
    if curIdx < n then curLetter = letterOf(items[curIdx])

    if delta > 0
        for i = curIdx + 1 to n - 1
            ltr = letterOf(items[i])
            if ltr <> "" and ltr <> curLetter then return i
        end for
        return minIdx
    end if

    ' First move back to the start of the previous letter group
    prevLetter = ""
    foundIdx = -1
    for i = curIdx - 1 to minIdx step -1
        ltr = letterOf(items[i])
        if prevLetter = ""
            if ltr <> "" and ltr <> curLetter
                prevLetter = ltr
                foundIdx = i
            end if
        else if ltr = prevLetter
            foundIdx = i
        else
            exit for
        end if
    end for
    if foundIdx >= minIdx then return foundIdx
    ' Wrap to first item of the last letter group
    lastLtr = letterOf(items[n - 1])
    firstOfLast = n - 1
    for i = n - 2 to minIdx step -1
        if letterOf(items[i]) <> lastLtr then exit for
        firstOfLast = i
    end for
    return firstOfLast
end function

' The flag image bundled for a country code, or "" when there is none. iptv-org writes the United Kingdom as UK.
function flagUri(code as Dynamic) as String
    if code = invalid or Len(code) <> 2 then return ""
    c = LCase(IsoCountry(code))
    if m.flagCodes = invalid then m.flagCodes = " ad ae af ag ai al am ao aq ar as at au aw ax az ba bb bd be bf bg bh bi bj bl bm bn bo bq br bs bt bv bw by bz ca cc cd cf cg ch ci ck cl cm cn co cr cu cv cw cx cy cz de dj dk dm do dz ec ee eg eh er es et eu fi fj fk fm fo fr ga gb gd ge gf gg gh gi gl gm gn gp gq gr gs gt gu gw gy hk hm hn hr ht hu id ie il im in io iq ir is it je jm jo jp ke kg kh ki km kn kp kr kw ky kz la lb lc li lk lr ls lt lu lv ly ma mc md me mf mg mh mk ml mm mn mo mp mq mr ms mt mu mv mw mx my mz na nc ne nf ng ni nl no np nr nu nz om pa pe pf pg ph pk pl pm pn pr ps pt pw py qa re ro rs ru rw sa sb sc sd se sg sh si sj sk sl sm sn so sr ss st sv sx sy sz tc td tf tg th tj tk tl tm tn to tr tt tv tw tz ua ug um un us uy uz va vc ve vg vi vn vu wf ws xk ye yt za zm zw "
    if Instr(1, m.flagCodes, " " + c + " ") = 0 then return ""
    return "pkg:/images/flags/" + c + ".png"
end function

' ------------------------------------------------------------------ prime time

' The countries by the hours they keep: minutes from UTC (in winter, for those that change their clocks), whose
' summer time they follow (SummerRules, "-" for none), then their codes. A country with several time zones goes by
' the one most of its people live in. As in the Android app (its PrimeTime), from the time zone database of 2026.
function PrimeZones() as Object
    if m.primeZones <> invalid then return m.primeZones
    table = [
        "-660 - AS NU"
        "-600 - CK PF"
        "-480 - PN"
        "-360 - BZ CR GT HN MX NI SV"
        "-300 - CO EC JM KY PA PE"
        "-300 cu CU"
        "-300 us BS CA HT TC US"
        "-240 - AG AI AW BB BL BO BQ CW DM DO GD GP GY KN LC MF MQ MS PR SX TT VC VE VG VI"
        "-240 us BM"
        "-240 cl CL"
        "-180 - AR BR FK GF PY SR UY"
        "-180 us PM"
        "-120 eu GL"
        "-60 - CV"
        "0 - BF CI EH GH GM GN GW IS LR MA ML MR SH SL SN ST TG"
        "0 eu FO GB GG IE IM JE PT"
        "60 - AO BJ CD CF CG CM DZ GA GQ NE NG TD TN"
        "60 eu AD AL AT BA BE CH CZ DE DK ES FR GI HR HU IT LI LU MC ME MK MT NL NO PL RS SE SI SJ SK SM VA XK"
        "120 - BI BW LS LY MW MZ NA RW SD SS SZ ZA ZM ZW"
        "120 eu AX BG CY EE FI GR LT LV MD RO UA"
        "120 eg EG"
        "120 il IL"
        "120 lb LB"
        "120 ps PS"
        "180 - BH BY DJ ER ET IQ JO KE KM KW MG QA RU SA SO SY TR TZ UG YE YT"
        "210 - IR"
        "240 - AE AM AZ GE MU OM RE SC"
        "270 - AF"
        "300 - KZ MV PK TJ TM UZ"
        "330 - IN LK"
        "345 - NP"
        "360 - BD BT IO KG"
        "390 - CC MM"
        "420 - CX ID KH LA TH VN"
        "480 - BN CN HK MN MO MY PH SG TW"
        "540 - JP KP KR PW TL"
        "600 - GU MP PG"
        "600 au AU"
        "660 - FM NC SB VU"
        "660 au NF"
        "720 - FJ KI MH NR TV WF"
        "720 nz NZ"
        "780 - TK TO WS"
    ]
    m.primeZones = []
    for each line in table
        codes = line.Split(" ")
        offset = Int(Val(codes.Shift()))
        rule = codes.Shift()
        m.primeZones.Push({ offset: offset, rule: rule, codes: codes })
    end for
    return m.primeZones
end function

' When summer time starts and ends: the first such weekday (0 Sunday) of the month from that day on, at that minute
' of the day by the winter clock (UTC for the EU, whose countries all change at once). Clocks go forward an hour.
' Cuba stays on summer time from March 2026 until 7 November 2027, 5:00 UTC (stays): no change back in 2026.
function SummerRules() as Object
    if m.summerRules = invalid
        m.summerRules = {
            eu: { utc: true, starts: [3, 0, 25, 60], ends: [10, 0, 25, 60] }
            us: { starts: [3, 0, 8, 120], ends: [11, 0, 1, 60] }
            cu: { starts: [3, 0, 8, 0], ends: [11, 0, 1, 0], stays: 1825563600 }
            eg: { starts: [4, 5, 24, 0], ends: [10, 4, 25, 1380] }
            il: { starts: [3, 5, 23, 120], ends: [10, 0, 25, 60] }
            lb: { starts: [3, 0, 25, 0], ends: [10, 0, 25, -60] }
            ps: { starts: [3, 6, 24, 120], ends: [10, 6, 24, 60] }
            au: { starts: [10, 0, 1, 120], ends: [4, 0, 1, 120] }
            nz: { starts: [9, 0, 24, 120], ends: [4, 0, 1, 120] }
            cl: { starts: [9, 0, 2, 0], ends: [4, 0, 2, -60] }
        }
    end if
    return m.summerRules
end function

' When a clock change (starts or ends of a rule) falls in a year, in seconds since 1970.
function clockChange(year as Integer, change as Object, offset as Integer) as Integer
    ' Days since 1970, counting years from March so that a leap day comes last.
    y = year
    mon = change[0] - 3
    if mon < 0
        mon = mon + 12
        y = y - 1
    end if
    days = 365 * y + Int(y / 4) - Int(y / 100) + Int(y / 400) + Int((153 * mon + 2) / 5) + change[2] - 1 - 719468
    ' 1 January 1970 was a Thursday.
    days = days + (change[1] - (days + 4) mod 7 + 7) mod 7
    return days * 86400 + (change[3] - offset) * 60
end function

' The countries where it is prime time at a moment (seconds since 1970), from one hour to another there: past
' midnight when it ends before it starts, all day when both are the same. home, the Roku's own country, goes by the
' Roku's clock (homeOffset, minutes from UTC). Returns { codes: a set of ISO codes, key: the same as text, until:
' when a country next comes in or goes out, or changes its clocks }.
function PrimeTimeAt(now as Integer, fromHour as Integer, toHour as Integer, home as Dynamic, homeOffset as Integer) as Object
    dt = CreateObject("roDateTime")
    dt.FromSeconds(now)
    year = dt.GetYear()
    length = ((toHour - fromHour + 24) mod 24) * 3600
    out = { codes: {}, key: "", until: now + 86400 }
    found = []
    homeZone = { offset: homeOffset, rule: "-", codes: [], home: true }
    zones = []
    zones.Append(PrimeZones())
    zones.Push(homeZone)
    for each z in zones
        offset = z.offset
        rule = SummerRules()[z.rule]
        if rule <> invalid
            base = iifInt(rule.utc = true, 0, offset)
            starts = clockChange(year, rule.starts, base)
            ends = clockChange(year, rule.ends, base)
            if starts < ends
                summer = now >= starts and now < ends
            else
                summer = now >= starts or now < ends
            end if
            if rule.stays <> invalid and now < rule.stays then summer = true
            if summer then offset = offset + 60
            for each t in [starts, ends]
                if t > now and t < out.until then out.until = t
            end for
        end if
        ' Seconds since prime time last started there (three days more: never below zero).
        since = (now mod 86400 + (offset - fromHour * 60) * 60 + 259200) mod 86400
        inside = length = 0 or since < length
        if length > 0
            turn = now + iifInt(inside, length, 86400) - since
            if turn < out.until then out.until = turn
        end if
        for each code in z.codes
            if code = home and z.home <> true
                homeZone.codes.Push(code)
            else if inside
                out.codes[code] = true
                found.Push(code)
            end if
        end for
    end for
    out.key = found.Join(" ")
    return out
end function
