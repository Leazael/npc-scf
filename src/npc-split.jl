
function match_first(mt::Match, s::AbstractString, remove::Bool)
    rx = rex(mt)
    if !startswith(s, rx)
        return nothing 
    end
    m = match(rx, s)[1]
    return strip(remove ? chop(s; head = length(m), tail = 0) : s)
end

function match_last(mt::Match, s::AbstractString, remove::Bool)
    rx = rex(mt)
    if !endswith(s, rx)
        return nothing 
    end
    m = match(r".*" * rx, s)[1]
    return strip(remove ? chop(s; tail = length(m)) : s)
end

function match_split(mp::Mapping, s::AbstractString)
    m = match(rex(mp.pattern, mp.between), s)
    if isnothing(m) || !isempty(strip(m[1])) # the line must start with the first match.
        return nothing
    end
    return strip.(string.(collect(m)[2:end]))
end

# Split a table row into columns. A missing delimiter yields an empty column, so that later columns stay aligned.
function split_row(ts::TableSettings, s::AbstractString)
    columns, missed, rest = String[], 0, s
    for d in (ts.repeat ? ts.delimiters[1:end-1] : ts.delimiters)
        parts = split(rest, rex(d); limit = 2)
        if length(parts) == 1
            missed += 1
            continue
        end
        push!(columns, parts[1])
        append!(columns, fill("", missed))
        missed, rest = 0, parts[2]
    end

    tail = ts.repeat ? split(rest, rex(ts.delimiters[end])) : [rest]
    append!(columns, [tail[1]; fill("", missed); tail[2:end]])
    missed > 0 && @warn "Table row does not contain all expected delimiters." row = s
    return columns
end
