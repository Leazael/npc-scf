# Create the structs and bindings for the JSON parsing.

const Match = Union{String,Vector{String}}
const Pattern = Vector{Match}
# A string ending in a letter must be a complete word: "!N" does not match "!NE", nor "!Name" "!Nameless".
rex_quote(m::String) = "\\Q" * escape_string(m) * "\\E" * (isletter(last(m)) ? "(?!\\p{L})" : "")
rex_str(m::Vector{String}) = "(" * join(rex_quote.(m), "|") * ")"
rex_str(m::String) = rex_str([m])
rex(m::Match) = Regex(rex_str(m), "i")
# between[k] is a regex that limits the text allowed between the kth and (k+1)th element of the pattern.
function rex(mm::Pattern, between::Vector{String} = String[])
    isempty(mm) && return Regex("()()(.*)")
    gap(k) = k == length(mm) ? "(.*)" : "(" * get(between, k, ".*?") * ")"
    return Regex("(.*?)" * join(rex_str(mm[k]) * gap(k) for k in eachindex(mm)), "i")
end
match_strip(s::AbstractString, m::Match) = strip(s, collect(join(m) * " "))
match_strip(ss::Vector{<:AbstractString}, m::Match) = map(s -> match_strip(s, m), ss)

struct Concatenator
    match::Match
    remove::Bool
    addWhitespace::Bool
end

struct InputSettings
    comment::Match
    row::Match
    concatenators::Vector{Concatenator}
end

struct ParseSettings
    keyword::Match
    var::String 
    tableVar::String
    descriptionVar::String
    tableColDelim::String
    tableRowDelim::String
    escape::Union{Nothing, Vector{Vector{String}}} # [from, to] pairs, applied to all text from the .npc file.
end

struct TableSettings
    delimiters::Pattern
    repeat::Bool 
    TableSettings(delim, repeat) = new(vcat(Match[], delim), repeat)
end  

struct Mapping
    description::String
    pattern::Pattern
    cmd::String
    stripChars::Match
    table::Union{TableSettings, Nothing}
    between::Vector{String}
    function Mapping(description, pattern, cmd, stripChars, table, between)
        # println(description)
        return new(
            description,
            vcat(Match[], pattern),
            cmd,
            isnothing(stripChars) ? String[] : stripChars,
            table,
            isnothing(between) ? String[] : between)
    end
end
istable(mp::Mapping) = !isnothing(mp.table)
istrivial(mp::Mapping) = isempty(mp.pattern)

struct NpcConfig
    inputSettings::InputSettings
    parseSettings::ParseSettings
    mappings::Vector{Mapping}
end

JSON3.StructType(::Type{<:NpcConfig}) = JSON3.Struct()
JSON3.StructType(::Type{<:Mapping}) = JSON3.Struct()
JSON3.StructType(::Type{<:Concatenator}) = JSON3.Struct()
JSON3.StructType(::Type{<:InputSettings}) = JSON3.Struct()
JSON3.StructType(::Type{<:ParseSettings}) = JSON3.Struct()

function read_config(fileLoc::AbstractString)
    json = open(fileLoc) do io
        JSON3.read(io, NpcConfig)
    end
    return json 
end