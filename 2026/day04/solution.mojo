from std.pathlib import Path
from std.collections import Counter

comptime Q_BYTE = Byte(ord('?'))

def calc_cost(line: StringSpan) -> Int:
    var size = len(line.as_bytes())

    for cost in range(1, size):
        var instrs = List[Byte]()
        for _ in range(cost):
            instrs.append(Q_BYTE)
        assert(len(instrs) == cost)

        var is_match = True

        for i in range(size):
            var b = line.as_bytes()[i]

            var ii = i % cost
            if instrs[ii] == Q_BYTE:
                instrs[ii] = b
                continue
            if b == Q_BYTE:
                continue

            assert(b != Q_BYTE)
            assert(instrs[ii] != Q_BYTE)

            if b != instrs[ii]:
                is_match = False
                break

        if is_match:
            return cost

    return size

def part1(raw: String) -> Int:
    var lines = raw.splitlines()
    var cost = 0
    for line in lines:
        cost += calc_cost(line)
    return cost

def part2(raw: String) -> Int:
    var line = "".join(raw.splitlines())
    return calc_cost(line)


def main() raises:
    var raw = Path("day04/input.txt").read_text()
    # var raw = Path("day04/sample.txt").read_text()

    print("Part 1:", part1(raw))
    print("Part 2:", part2(raw))
