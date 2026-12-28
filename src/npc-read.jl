# Create the struct and functions to load the .npc files.
struct NpcLine
    content::String 
    table::Vector{String}
end
NpcLine(s::AbstractString) = NpcLine(s, String[])
hastable(d::NpcLine) = !isempty(d.table)

function concatenate(inSettings::InputSettings, l1::NpcLine, l2::NpcLine)
    for c in inSettings.concatenators 
        str1 = match_last(c.match, l1.content, c.remove)
        if isnothing(str1)
            continue
        end
        str1 = c.addWhitespace ? str1 * " " : str1
        return NpcLine(str1 * l2.content)
    end
    return nothing
end

find_row(inSettings::InputSettings, ll::NpcLine) = match_first(inSettings.row, ll.content, true)

# The "//" in a url does not start a comment.
rex_comment(m::Match) = Regex("(?<!http:)(?<!https:)" * rex_str(m), "i")
comment(str::Match, inSettings::InputSettings) = split(str, rex_comment(inSettings.comment); limit = 2) |> first |> strip # only keep characters to the left of any comment

function read_npc(fileLoc::AbstractString, inSettings::InputSettings)
    data = NpcLine[] # read the data line by line, with commenting and pruning.
    for str in eachline(fileLoc)
        str = comment(str, inSettings)
        if !isempty(str)
            push!(data, NpcLine(str))
        end
    end

    k = 1
    while k < length(data) # concantenate lines that need concatenating.
        res = concatenate(inSettings, data[k], data[k+1])
        if isnothing(res) # no concantenation
            k += 1
        else 
            data[k] = res
            deleteat!(data, k+1)
        end
    end

    k = 1
    while k < length(data) # it the line is part of a row, add it to the previous entry table
        res = find_row(inSettings, data[k+1])
        if isnothing(res) #does not start with a row-char.
            k += 1
        else
            push!(data[k].table, res)
            deleteat!(data, k+1)
        end
    end

    return data
end