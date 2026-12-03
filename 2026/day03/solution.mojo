from std.pathlib import Path
from std.collections import Counter

comptime SYM_TREE = Byte(ord('#'))
comptime SYM_GROUND = Byte(ord('.'))

def get[origin: ImmOrigin](field: List[StringSpan[origin]], r: Int, c: Int) -> Byte:
    if r < 0 or len(field) <= r:
        return SYM_GROUND
    if c < 0 or len(field[r].as_bytes()) <= c:
        return SYM_GROUND
    return field[r].as_bytes()[c]

def part1(raw: String) -> Int:
    var field = raw.splitlines()
    var square_count = 0

    var row_count = len(field)
    if row_count == 0:
        return 0

    var col_count = len(field[0].as_bytes())
    if col_count == 0:
        return 0

    var cell_count = row_count * col_count
    for i in range(cell_count):
        var ri = i / col_count
        var ci = i % col_count
        var sym_i = get(field, ri, ci)
        if sym_i != SYM_TREE:
            continue

        for j in range(i + 1, cell_count):
            var rj = j / col_count
            var cj = j % col_count
            var sym_j = get(field, rj, cj)
            if sym_j != SYM_TREE:
                continue

            var is_square = (rj - ri) == (cj - ci)
            if not is_square:
                continue

            var sym_topanother = get(field, ri, cj)
            if sym_topanother != SYM_TREE:
                continue
            var sym_bottomanother = get(field, rj, ci)
            if sym_bottomanother != SYM_TREE:
                continue
            square_count += 1

    return square_count


@fieldwise_init
struct Vec2(ImplicitlyCopyable, Movable, Writable):
    var r: Int
    var c: Int

    def write_to[W: Writer](self, mut writer: W):
        writer.write("Point(", self.r, ", ", self.c, ")")

    def __add__(self, other: Self) -> Self:
        return Self(self.r + other.r, self.c + other.c)

    def __sub__(self, other: Self) -> Self:
        return Self(self.r - other.r, self.c - other.c)

    def __mul__(self, other: Int) -> Self:
        return Self(self.r * other, self.c * other)

    def __truediv__(self, other: Int) -> Self:
        return Self(self.r / other, self.c / other)

def get[origin: ImmOrigin](field: List[StringSpan[origin]], pos: Vec2) -> Byte:
    return get(field, pos.r, pos.c)

def part2(raw: String) -> Int:
    var field = raw.splitlines()
    var square_count = 0

    var row_count = len(field)
    if row_count == 0:
        return 0

    var col_count = len(field[0].as_bytes())
    if col_count == 0:
        return 0

    var cell_count = row_count * col_count
    for i in range(cell_count):
        var pi = Vec2(i / col_count, i % col_count)
        if get(field, pi) != SYM_TREE:
            continue

        for j in range(i + 1, cell_count):
            var pj = Vec2(j / col_count, j % col_count)

            if pi.r == pj.r or pj.c < pi.c:
                continue
            if get(field, pj) != SYM_TREE:
                continue

            # scale = x10
            var scale = 10
            assert(scale % 2 == 0)
            var is_eligible_scaled_pos = lambda(p: Vec2) -> Bool:
                p.r % scale == 0 and p.c % scale == 0

            var scaled_center = (pi + pj) * scale / 2
            var scaled_offset = pi * scale - scaled_center

            assert(scaled_center.r - scaled_offset.r == scale * pj.r)
            assert(scaled_center.c - scaled_offset.c == scale * pj.c)

            # check corner 1
            var scaled_corner = scaled_center + Vec2(scaled_offset.c, -scaled_offset.r)
            if not is_eligible_scaled_pos(scaled_corner):
                continue
            if get(field, scaled_corner / scale) != SYM_TREE:
                continue

            # check corner 2
            var scaled_corner2 = scaled_center + Vec2(-scaled_offset.c, scaled_offset.r)
            if not is_eligible_scaled_pos(scaled_corner2):
                continue
            if get(field, scaled_corner2 / scale) != SYM_TREE:
                continue

            square_count += 1

    return square_count


def main() raises:
    var raw = Path("day03/input.txt").read_text()
    # var raw = Path("day03/sample.txt").read_text()

    print("Part 1:", part1(raw))
    print("Part 2:", part2(raw))
