' ParseJson as the Roku has it, where brs differs: tests/run.py puts it in ParseJson's place in both suites. What the
' app saved there has lower-case names (those of { tvMins: 0 } and x.tvMins = 0 are made so), and what is read back
' tells upper and lower case apart: x.tvMins finds "tvmins", x["tvMins"] and x.Delete("tvMins") don't.
function RokuParseJson(text as String) as Dynamic
    return asOnRoku(ParseJson(text))
end function

function asOnRoku(v as Dynamic) as Dynamic
    if type(v) = "roArray"
        for i = 0 to v.Count() - 1
            v[i] = asOnRoku(v[i])
        end for
    else if type(v) = "roAssociativeArray"
        out = {}
        out.SetModeCaseSensitive()
        for each k in v
            out[LCase(k)] = asOnRoku(v[k])
        end for
        return out
    end if
    return v
end function
