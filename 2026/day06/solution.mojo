from std.pathlib import Path
from std.collections import Dict, Set

from std.os import abort
from std.reflection import call_location

from std.math import sqrt


@always_inline
def ensure(cond: Bool, msg: StringLiteral = "Assertion failed"):
    if not cond:
        var loc = call_location()
        print("FAILED at", loc, ":", msg)
        abort(msg)


comptime Graph = Dict[Int, List[Int]]


def validate_graph(g: Graph) raises:
    var vs_count = len(g)

    ensure(vs_count > 0, "Graph should not be empty")

    var side = Int(sqrt(Float64(vs_count)))
    ensure(side * side == vs_count, "Number of vertices should be a square")


def part1(g: Graph) raises -> Int:
    validate_graph(g)

    var vs = Set[Int]()
    for v in g:
        ensure(len(g[v]) > 1)
        if len(g[v]) < 4:
            vs.add(v)

    var seen = vs.copy()

    while len(vs) != 1:
        ensure(len(vs) > 0)

        var us = Set[Int]()
        for v in vs:
            for u in g[v]:
                if u in seen:
                    continue
                us.add(u)
                seen.add(u)
        vs = us^

    ensure(len(vs) == 1)
    for v in vs:
        return v
    return -1


def part2(g: Graph) raises -> Int:
    validate_graph(g)
    var side = Int(sqrt(Float64(len(g))))

    var mat = [[0 for _ in range(side)] for _ in range(side)]

    var first = 0
    for v in g:
        if len(g[v]) == 2:
            first = v
            break
    ensure(first != 0)

    var seen = Set[Int]()
    seen.add(first)
    mat[0][0] = first

    var r = 0
    var c = 0

    while c != side - 1 or r != side - 1:
        if r == 0 and c + 1 < side:
            r = c + 1
            c = 0
        elif c == side - 1:
            c = r + 1
            r = side - 1
        else:
            r -= 1
            c += 1

        if c == 0:
            ensure(r != 0)
            var u = mat[r - 1][c]
            for v in g[u]:
                if v not in seen and len(g[v]) < 4:
                    mat[r][c] = v
                    seen.add(v)
                    break
        elif r == 0:
            ensure(c != 0)
            var u = mat[r][c - 1]
            for v in g[u]:
                if v not in seen and len(g[v]) < 4:
                    mat[r][c] = v
                    seen.add(v)
                    break
        else:
            ensure(r > 0)
            ensure(c > 0)
            var u = mat[r - 1][c]
            var l = mat[r][c - 1]
            for u_neib in g[u]:
                if u_neib in seen:
                    continue
                if u_neib in g[l]:
                    mat[r][c] = u_neib
                    seen.add(u_neib)
                    break

    var id_coords = Dict[Int, Tuple[Int, Int]]()
    var target_id = 2026
    var interesting_ids = (1, 2, 3, target_id)

    for r in range(side):
        for c in range(side):
            if mat[r][c] in interesting_ids:
                var _ = id_coords.insert(mat[r][c], (r, c))

    # The light with ID 1 goes at coordinates 47,30.
    # The light with ID 2 goes at coordinates 29,59.
    # The light with ID 3 goes at coordinates 56,35.
    var target_coords = Dict[Int, Tuple[Int, Int]]()
    var _ = target_coords.insert(1, (47, 30))
    var _ = target_coords.insert(2, (29, 59))
    var _ = target_coords.insert(3, (56, 35))

    for _ in range(4):
        var (r1, c1) = id_coords[1]
        var (tr1, tc1) = target_coords[1]
        var r_offset = tr1 - r1
        var c_offset = tc1 - c1

        var match_offset = True
        for j in range(2, 4):
            var (rj, cj) = id_coords[j]
            var (trj, tcj) = target_coords[j]
            if rj + r_offset != trj or cj + c_offset != tcj:
                match_offset = False
                break

        if match_offset:
            var (tr, tc) = id_coords[target_id]
            print("found for ", target_id, ":", tr + r_offset, tc + c_offset)
            break
        else:
            for k in id_coords:
                var (r, c) = id_coords[k]
                id_coords[k] = (side - 1 - c, r)

    return 42


def parse_graph(raw: String) raises -> Graph:
    var g = Graph()
    for line in raw.splitlines():
        var pts = line.split("-")
        ensure(len(pts) == 2)
        var v = Int(pts[0])
        for raw_u in pts[1].split(","):
            var u = Int(raw_u)
            g.setdefault(v, List[Int]()).append(u)
            g.setdefault(u, List[Int]()).append(v)

    return g^


def main() raises:
    var raw = Path("day06/input.txt").read_text()
    # var raw = Path("day06/sample.txt").read_text()
    var graph = parse_graph(raw)

    print("Part 1:", part1(graph))
    print("Part 2:", part2(graph))

    print("Done!")
