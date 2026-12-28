# Run with: julia --project=. test/runtests.jl
using Test, JSON3

for f in ("npc-json.jl", "npc-split.jl", "npc-read.jl", "npc-parse.jl")
    include(joinpath(@__DIR__, "..", "src", f))
end

const CONFIG = Dict(k => read_config(joinpath(@__DIR__, "..", "config", "npc_config_$k.json")) for k in ("html", "tex"))

function convert_npc(kind, text)
    mktemp() do path, io
        write(io, text); close(io)
        lines = [parse_cmd(d, CONFIG[kind]) for d in read_npc(path, CONFIG[kind].inputSettings)]
        out = replace(join(lines, "\n"), r" (//|%)[A-Z][^\n]*$"m => "")
        return replace(strip(out), r"\n\n+" => "\n")
    end
end
html(text) = convert_npc("html", text)
tex(text) = convert_npc("tex", text)

@testset "keywords are complete words" begin
    @test tex("!NE Elf, !Age 30") == raw"\alignmentage{NE}{Elf}{30}"
    @test tex("!Nameless one") == raw"\primary{!Nameless one}"
end

@testset "single keywords" begin
    for k in ("Init", "Senses", "Resist", "Immune", "vp", "wp", "DR", "Fort", "Ref", "Will", "Space", "AC", "BAB", "CMB", "CMD")
        @test tex("!$k 5") == "\\primaryheader{$k}{5}"
    end
    # A combination takes precedence over its first keyword.
    @test tex("!BAB +1; !CMB +2; !CMD 13") == raw"\triplebold{Base Attack}{+1}{CMB}{+2}{CMD}{13}"
    @test tex("!Fort +1; !Ref +2; !Will +3") == raw"\triplebold{Fort}{+1}{Ref}{+2}{Will}{+3}"
    @test tex("!Init +1; !Senses good") == raw"\doublebold{Init}{+1}{Senses}{good}"
    @test tex("!FastHealing 5") == raw"\primaryheader{Fast Healing}{5}"
    @test tex("!Carry 5") == raw"\primaryheader{Carrying Capacity}{5}"
end

@testset "bold headings containing a colon" begin
    @test tex("##A: b") == raw"\primarybold{A: b}"
    @test tex("%%A: b") == raw"\secondarybold{A: b}"
    @test tex("_##A: b") == raw"\primaryindentbold{A: b}"
    @test tex("_%%A: b") == raw"\secondaryindentbold{A: b}"
end

@testset "comments and concatenation" begin
    @test tex("See https://a.b/c // gone") == raw"\primary{See https://a.b/c}"
    @test tex("!Spell 2nd --\nSleep") == raw"\spelllist{2nd}{Sleep}"
    @test tex("caf\u00e9\u2026\nnext") == "\\primary{caf\u00e9 next}"
end

@testset "abilities and spells" begin
    @test tex("@Inspire: a [compulsion] b") == raw"\secondaryheader{Inspire}{a [compulsion] b}"
    @test tex("@Smite [Su] {3/day} hit") == raw"\specialabilityfreq{Smite}{Su}{3/day}{hit}"
    @test tex("@Smite [Su] hit {hard}") == raw"\specialability{Smite}{Su}{hit \{hard\}}"
    @test tex("!Spell 1st -- Fireball (DC 15), note: burns") == raw"\spelllist{1st}{Fireball (DC 15), note: burns}"
    @test tex("!Spells 1st (3/day): Sleep") == raw"\spelllistmod{1st}{3/day}{Sleep}"
    @test tex("|1b|Dodge: +1 AC") == raw"\quasitable{1b}{Dodge}{+1 AC}"
end

@testset "tables" begin
    @test tex("!hp 9 = 1d8 [rolls: 8]\n> Fort: +2 = +0 | +1") == raw"\hpsavetable{9}{1d8}{rolls: 8}{Fort&+2&+0&+1}"
    @test (@test_logs (:warn,) tex("Text\n> row")) == "\\primary{Text}\n\\primary{row}"
    @test tex("!Skills\n> |Climb +3 = 1 | +3") == raw"\skilltable{}{&Climb +3&&1&+3}"
    @test (@test_logs (:warn,) tex("!Feats\n> 1 |Dodge")) == raw"\feattable{}{1&Dodge&}"
end

@testset "escaping" begin
    @test html("<b> & 5\\% `x` \${y}") == "textPrimary(`&lt;b&gt; &amp; 5% &#96;x&#96; &#36;{y}`);"
    @test tex("a & 5% 5\\% #1 \$x_y^2~\\foo") == raw"\primary{a \& 5\% 5\% \#1 \$x\_y\textasciicircum{}2\textasciitilde{}\textbackslash{}foo}"
end
