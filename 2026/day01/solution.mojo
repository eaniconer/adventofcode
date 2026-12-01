from std.pathlib import Path
from std.collections import Counter

def part1[origin: ImmOrigin](lines: List[StringSpan[origin]]) raises -> Int:
    var top3 = Counter(lines).most_common(3)
    var result = 1
    for item in top3:
        var elem = item[0]
        result *= Int(elem[StringSpan[origin]])
    return result

def part2[origin: ImmOrigin](lines: List[StringSpan[origin]]) raises -> Int:
    var pairs = List[Tuple[StringSpan[origin], Int]]()
    for item in Counter(lines).items():
        pairs.append((item.key, item.value))

    def cmp(a: Tuple[StringSpan[origin], Int], b: Tuple[StringSpan[origin], Int]) -> Bool:
        return a[1] < b[1]
    sort(pairs, cmp)

    var result = 1
    for i in range(3):
        print(pairs[i][0])
        result *= Int(pairs[i][0])
    return result

def main() raises:
    var raw = Path("day01/input.txt").read_text()
    # var raw = Path("day01/sample.txt").read_text()
    var lines = raw.splitlines()

    print("Part 1:", part1(lines))
    print("Part 2:", part2(lines))
