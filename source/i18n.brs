' Menu language translations. (Lookups are Loc / LocF, not Tr: BrightScript's built-in tr() would win.)
' (Roku-native fonts: en, es, fr, de, pt, it, id) + Broadcast language directory.

function MenuLangCodes() as Object
    return ["auto", "en", "es", "fr", "de", "pt", "it", "id"]
end function

function MenuLangLabel(code as String) as String
    names = {
        "auto": Loc("Device language")
        "en": "English"
        "es": "Español"
        "fr": "Français"
        "de": "Deutsch"
        "pt": "Português"
        "it": "Italiano"
        "id": "Bahasa Indonesia"
    }
    if names.DoesExist(code) then return names[code]
    return code
end function

sub InitI18n()
    ApplyMenuLanguage(Setting("lang"))
end sub

sub ApplyMenuLanguage(code as String)
    lang = code
    if lang = "" or lang = "auto"
        di = CreateObject("roDeviceInfo")
        deviceLocale = LCase(di.GetCurrentLocale())
        if Len(deviceLocale) >= 2
            lang = Left(deviceLocale, 2)
        else
            lang = "en"
        end if
    end if
    if lang = "in" then lang = "id"
    m.activeLang = lang
    m.i18nMap = GetI18nMap(lang)
end sub

function Loc(en as String) as String
    if m.i18nMap <> invalid and m.i18nMap.DoesExist(en)
        v = m.i18nMap[en]
        if hasText(v) then return v
    end if
    return en
end function

' Loc with values filled in: LocF("Saved {0}", [name]).
function LocF(en as String, args as Object) as String
    out = Loc(en)
    for i = 0 to args.Count() - 1
        v = args[i]
        if type(v) <> "String" and type(v) <> "roString" then v = v.ToStr()
        out = out.Replace("{" + i.ToStr() + "}", v)
    end for
    return out
end function

function BroadcastLanguages() as Object
    return [
        { code: "any", iso3: "",    radio: "",           label: "Any" }
        { code: "en",  iso3: "eng", radio: "english",    label: "English" }
        { code: "es",  iso3: "spa", radio: "spanish",    label: "Spanish" }
        { code: "fr",  iso3: "fra", radio: "french",     label: "French" }
        { code: "de",  iso3: "deu", radio: "german",     label: "German" }
        { code: "pt",  iso3: "por", radio: "portuguese", label: "Portuguese" }
        { code: "it",  iso3: "ita", radio: "italian",    label: "Italian" }
        { code: "ar",  iso3: "ara", radio: "arabic",     label: "Arabic" }
        { code: "zh",  iso3: "zho", radio: "chinese",    label: "Chinese" }
        { code: "ja",  iso3: "jpn", radio: "japanese",   label: "Japanese" }
        { code: "ko",  iso3: "kor", radio: "korean",     label: "Korean" }
        { code: "hi",  iso3: "hin", radio: "hindi",      label: "Hindi" }
        { code: "ru",  iso3: "rus", radio: "russian",    label: "Russian" }
        { code: "tr",  iso3: "tur", radio: "turkish",    label: "Turkish" }
        { code: "nl",  iso3: "nld", radio: "dutch",      label: "Dutch" }
        { code: "pl",  iso3: "pol", radio: "polish",     label: "Polish" }
        { code: "uk",  iso3: "ukr", radio: "ukrainian",  label: "Ukrainian" }
        { code: "vi",  iso3: "vie", radio: "vietnamese", label: "Vietnamese" }
        { code: "id",  iso3: "ind", radio: "indonesian", label: "Indonesian" }
        { code: "th",  iso3: "tha", radio: "thai",       label: "Thai" }
        { code: "sv",  iso3: "swe", radio: "swedish",    label: "Swedish" }
        { code: "el",  iso3: "ell", radio: "greek",      label: "Greek" }
        { code: "he",  iso3: "heb", radio: "hebrew",     label: "Hebrew" }
        { code: "fa",  iso3: "fas", radio: "persian",    label: "Persian" }
        { code: "ro",  iso3: "ron", radio: "romanian",   label: "Romanian" }
        { code: "cs",  iso3: "ces", radio: "czech",      label: "Czech" }
        { code: "hu",  iso3: "hun", radio: "hungarian",  label: "Hungarian" }
        { code: "fi",  iso3: "fin", radio: "finnish",    label: "Finnish" }
        { code: "da",  iso3: "dan", radio: "danish",     label: "Danish" }
        { code: "no",  iso3: "nor", radio: "norwegian",  label: "Norwegian" }
        { code: "bn",  iso3: "ben", radio: "bengali",    label: "Bengali" }
        { code: "ta",  iso3: "tam", radio: "tamil",      label: "Tamil" }
        { code: "te",  iso3: "tel", radio: "telugu",     label: "Telugu" }
        { code: "ur",  iso3: "urd", radio: "urdu",       label: "Urdu" }
    ]
end function

function BroadcastLangInfo(code as String) as Object
    l = BroadcastLangByCode(code)
    if l <> invalid then return l
    ' Any language: the list's first entry.
    return BroadcastLanguages()[0]
end function

' A broadcast language by its two- or three-letter code (an audio track's "eng"); invalid when there's none.
function BroadcastLangByCode(code as String) as Dynamic
    for each l in BroadcastLanguages()
        if l.code <> "any" and (l.code = code or l.iso3 = code) then return l
    end for
    return invalid
end function

function BroadcastLangLabel(code as String) as String
    if code = "" or code = "any" then return Loc("Any")
    return Loc(BroadcastLangInfo(code).label)
end function
