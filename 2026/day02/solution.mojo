from std.pathlib import Path
from std.collections import Counter

comptime R_BYTE = Byte(ord('r'))
comptime O_BYTE = Byte(ord('o'))
comptime Y_BYTE = Byte(ord('y'))
comptime G_BYTE = Byte(ord('g'))
comptime B_BYTE = Byte(ord('b'))
comptime V_BYTE = Byte(ord('v'))

comptime WAYPOINTS = [R_BYTE, O_BYTE, Y_BYTE, G_BYTE, B_BYTE, V_BYTE]
comptime WAYPOINTS_COUNT: Int = len(WAYPOINTS)


def decode(cmd: Byte) -> Int:
    for i in range(WAYPOINTS_COUNT):
        if cmd == materialize[WAYPOINTS]()[i]:
            return i
    return 42


def distance(cur_cmd: Int, prev_cmd: Int) -> Int:
    var d = cur_cmd - prev_cmd
    while d <= 0:
        d += WAYPOINTS_COUNT
    return d


def part1(program: String) -> Int:
    var pos = 0
    var last_decoded_cmd = decode(R_BYTE);
    for cmd in program.bytes():
        var decoded_cmd = decode(cmd)
        pos += distance(decoded_cmd, last_decoded_cmd)
        last_decoded_cmd = decoded_cmd

    return pos

def part2(program: String) -> Int:
    var counter = Counter(program.bytes())
    var pos = 0
    var last_decoded_cmd = decode(R_BYTE)
    for i in range(WAYPOINTS_COUNT):
        var index = (WAYPOINTS_COUNT - i) % WAYPOINTS_COUNT
        var cmd = materialize[WAYPOINTS]()[index]
        if counter[cmd] == 0:
            continue
        var decoded_cmd = decode(cmd)
        pos += distance(decoded_cmd, last_decoded_cmd)
        pos += (counter[cmd] - 1) * WAYPOINTS_COUNT
        last_decoded_cmd = decoded_cmd

    return pos

def main() raises:
    var raw = Path("day02/input.txt").read_text()
    # var raw = Path("day02/sample.txt").read_text()
    print("Part 1:", part1(raw))
    print("Part 2:", part2(raw))
