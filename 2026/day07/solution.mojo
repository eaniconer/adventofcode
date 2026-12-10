from std.pathlib import Path
from std.collections import Dict, Set, Deque
from std.math import gcd

from std.os import abort
from std.reflection import call_location


@always_inline
def ensure(cond: Bool, msg: StringLiteral = "Assertion failed"):
    if not cond:
        var loc = call_location()
        print("FAILED at", loc, ":", msg)
        abort(msg)


comptime MyInt = Int128
comptime Coord = Tuple[MyInt, MyInt]
comptime Equation = Dict[String, MyInt]


def my_gcd(a: Int128, b: Int128) -> Int128:
    var x = abs(a)
    var y = abs(b)
    while y != 0:
        var temp = y
        y = x % y
        x = temp
    return x


@fieldwise_init
struct Env(Copyable, Movable):
    var xs: Dict[String, MyInt]
    var ys: Dict[String, MyInt]

    var x_equations: List[Equation]
    var y_equations: List[Equation]

    def __init__(out self):
        self.xs = Dict[String, MyInt]()
        self.ys = Dict[String, MyInt]()

        self.x_equations = List[Equation]()
        self.y_equations = List[Equation]()

    def add_value(mut self, id: String, coord: Coord) raises:
        ensure(id not in self.xs)
        ensure(id not in self.ys)
        var (x, y) = coord
        var _ = self.xs.insert(id, x)
        var _ = self.ys.insert(id, y)

    def add_isbetween_expr(mut self, Z: String, X: String, Y: String) raises:
        var eq: Dict[String, MyInt] = {Z: -2, X: 1, Y: 1}
        self.x_equations.append(eq.copy())
        self.y_equations.append(eq^)

    def add_offset_expr(mut self, Y: String, X: String, offset: Coord) raises:
        var (x_offset, y_offset) = offset

        var xo_id = String(x_offset)
        var yo_id = String(y_offset)

        var _ = self.xs.insert(xo_id, x_offset)
        var _ = self.ys.insert(yo_id, y_offset)

        self.x_equations.append({Y: 1, X: -1, xo_id: -1})
        self.y_equations.append({Y: 1, X: -1, yo_id: -1})


def parse_into_desc(raw: StringSpan, mut env: Env) raises:
    var parts = raw.split()

    if "is at" in raw:
        # X is at 10606,13707
        ensure(len(parts) == 4)
        var raw_coords = parts[3].split(",")
        ensure(len(raw_coords) == 2)
        var X = String(parts[0])
        var coords = (MyInt(Int(raw_coords[0])), MyInt(Int(raw_coords[1])))
        env.add_value(X, coords)
    elif "is between" in raw:
        # Z is between X and Y
        ensure(len(parts) == 6)
        var Z = String(parts[0])
        var X = String(parts[3])
        var Y = String(parts[5])
        env.add_isbetween_expr(Z, X, Y)
    elif "is" in raw and "from" in raw:
        # Y is -2,+8 from X
        ensure(len(parts) == 5)
        var Y = String(parts[0])
        var X = String(parts[4])
        var raw_coords = parts[2].split(",")
        ensure(len(raw_coords) == 2)
        var x_offset = MyInt(Int(raw_coords[0]))
        var y_offset = MyInt(Int(raw_coords[1]))
        env.add_offset_expr(Y, X, (x_offset, y_offset))
    else:
        print("Failed to parse:", raw)
        ensure(False, "unexpected string")


def zerocnt_print(lst: List[MyInt]):
    print("[", end="")
    var z_count = 0
    for item in lst:
        if item == 0:
            z_count += 1
        else:
            if z_count > 0:
                print("0 x", z_count, end=" ")
                z_count = 0
            print(item, end=" ")
    if z_count > 0:
        print("0 x", z_count, end=" ")
    print("]")


def checked_mul(a: MyInt, b: MyInt) -> MyInt:
    var res = a * b

    if a != 0 and res / a != b:
        print("checked mul failed:", a, " * ", b, "=", res)
        print("    but", res, "/", a, "!=", b)

    ensure(a == 0 or res / a == b)
    ensure(b == 0 or res / b == a)
    return res


def solve(
    xs: Dict[String, MyInt], equations: List[Equation], target: String
) raises -> MyInt:
    var touched_ids = Set[String]()
    var unknown_ids = List[String]()

    var to_see = Deque[String]()
    to_see.append(target)

    while to_see:
        var id = to_see.popleft()
        touched_ids.add(id)
        if id not in xs:
            unknown_ids.append(id)

        for d in equations:
            if id not in d:
                continue
            for related in d:
                if related in touched_ids:
                    continue
                if related in to_see:
                    continue
                to_see.append(related)
    # print(touched_ids)
    # print('Found', len(touched_ids), 'ids')
    # print('Found', len(unknown_ids), 'unknown ids')

    var eqs = List[Equation]()
    for eq in equations:
        for v in eq:
            if v in unknown_ids:
                eqs.append(eq.copy())
                break
    # print('Number of equations:', len(eqs))

    var id2col = Dict[String, MyInt]()
    for i in range(len(unknown_ids)):
        id2col[unknown_ids[i]] = MyInt(i)

    var ncols = len(unknown_ids) + 1
    var LAST_IDX = ncols - 1

    var matrix = List[List[MyInt]]()

    for eq in eqs:
        var row = [MyInt(0) for _ in range(ncols)]
        for kv in eq.items():
            var id = kv.key
            var coef = kv.value
            if id in xs:
                var value = xs[id]
                row[LAST_IDX] -= value * coef
            else:
                var col_idx = id2col[id]
                row[col_idx] = coef
        matrix.append(row^)

    var nrows = len(matrix)
    # print("Matrix", nrows, "x", ncols, "created")

    var col = 0
    for i in range(nrows):
        # finding rows with value at i-th position
        var found = False
        while not found and col < (ncols - 1):
            for j in range(i, nrows):
                if matrix[j][col] != 0:
                    var t = matrix[i].copy()
                    matrix[i] = matrix[j].copy()
                    matrix[j] = t^
                    found = True
                    ensure(matrix[i][col] != 0)
                    break
            if not found:
                col += 1

        if not found:
            break

        ensure(matrix[i][col] != 0)

        var rj_coef = matrix[i][col]
        for j in range(i + 1, nrows):
            if matrix[j][col] == 0:
                continue
            var ri_coef = matrix[j][col]
            ensure(ri_coef != 0)
            for c in range(col, ncols):
                matrix[j][c] = checked_mul(matrix[j][c], rj_coef)
                matrix[j][c] -= checked_mul(matrix[i][c], ri_coef)
                if c == col:
                    ensure(matrix[j][c] == 0)

    for index in range(len(matrix)):
        var i = len(matrix) - 1 - index
        var c = -1
        for j in range(ncols - 1):
            if matrix[i][j] != 0:
                c = j
                break

        if c == -1:
            continue
        ensure(c != -1)
        for ii in range(i):
            if matrix[ii][c] == 0:
                continue

            var ri_coef = matrix[ii][c]
            for j in range(ncols):
                ensure(matrix[i][c] != 0)
                matrix[ii][j] *= matrix[i][c]

            for j in range(c, ncols):
                matrix[ii][j] -= ri_coef * matrix[i][j]
            var g = MyInt(0)
            for j in range(ncols):
                g = my_gcd(g, matrix[ii][j])
            if g:
                for j in range(ncols):
                    matrix[ii][j] /= g

    # zerocnt_print(matrix[0])
    return matrix[0][len(matrix[0]) - 1] / matrix[0][0]


def solve(env: Env, id: String) raises:
    var x = solve(env.xs, env.x_equations, id)
    var y = solve(env.ys, env.y_equations, id)
    print("Coordinates of", id, ":(", x, ",", y, ")")


def part_1(env: Env) raises:
    solve(env, "SHOVEL")


def part_2(env: Env) raises:
    solve(env, "X")


def main() raises:
    var raw = Path("day07/input.txt").read_text()
    # var raw = Path("day07/sample.txt").read_text()

    var env = Env()
    for line in raw.splitlines():
        parse_into_desc(line, env)

    part_1(env)
    part_2(env)
