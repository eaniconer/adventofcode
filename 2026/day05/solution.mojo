from std.pathlib import Path
from std.collections import Set
from std.os import abort
from std.reflection import call_location


@always_inline
def ensure(cond: Bool, msg: StringLiteral = "Assertion failed"):
    if not cond:
        var loc = call_location()
        print("FAILED at", loc, ":", msg)
        abort(msg)


def is_digit(value: Int) -> Bool:
    return 0 <= value and value < 10


@fieldwise_init
struct Display(ImplicitlyCopyable, Movable, Writable):
    var value: Int

    def write_to[W: Writer](self, mut writer: W):
        writer.write("Display(", self.value, ")")

    def enter(mut self, command_value: Int):
        ensure(is_digit(command_value))
        self.value *= 10
        self.value += command_value

    def apply_mul(mut self, command_value: Int):
        ensure(is_digit(command_value))
        self.value *= command_value

    def apply_div(mut self, command_value: Int):
        ensure(is_digit(command_value))
        self.value /= command_value

    def replace(mut self, what: Int, by: Int):
        ensure(is_digit(what))
        ensure(is_digit(by))

        if what == 0 and self.value == 0:
            self.value = by
            return

        var scanner = 1
        while scanner <= self.value:
            var digit = (self.value / scanner) % 10
            if digit == what:
                self.value -= digit * scanner
                self.value += by * scanner
            scanner *= 10

    def octalize(mut self):
        try:
            self.value = Int(oct(self.value)[byte=2:])
        except:
            ensure(False)

    def backspace(mut self):
        self.value /= 10


@fieldwise_init
struct GenericAction(ImplicitlyCopyable, Movable):
    var command: def(mut Display, Self) thin -> None
    var arg_1: Int
    var arg_2: Int

    @staticmethod
    def make_enter(v: Int) -> Self:
        return Self(lambda (mut d: Display, ga: Self): d.enter(ga.arg_1), v, 0)

    @staticmethod
    def make_mul(v: Int) -> Self:
        return Self(
            lambda (mut d: Display, ga: Self): d.apply_mul(ga.arg_1), v, 0
        )

    @staticmethod
    def make_div(v: Int) -> Self:
        return Self(
            lambda (mut d: Display, ga: Self): d.apply_div(ga.arg_1), v, 0
        )

    @staticmethod
    def make_replace(what: Int, by: Int) -> Self:
        return Self(
            lambda (mut d: Display, ga: Self): d.replace(ga.arg_1, ga.arg_2),
            what,
            by,
        )

    @staticmethod
    def make_oct() -> Self:
        return Self(lambda (mut d: Display, ga: Self): d.octalize(), 0, 0)

    @staticmethod
    def make_bksp() -> Self:
        return Self(lambda (mut d: Display, ga: Self): d.backspace(), 0, 0)

    def __call__(self, mut d: Display) -> None:
        self.command(d, self)


def parse(s: String) raises -> GenericAction:
    ensure(s.startswith("["))
    ensure(s.endswith("]"))
    var cmd = s.removeprefix("[").removesuffix("]")

    if cmd.startswith("*"):
        return GenericAction.make_mul(Int(cmd.removeprefix("*")))
    if cmd.startswith("/"):
        return GenericAction.make_div(Int(cmd.removeprefix("/")))
    if "->" in cmd:
        var args = cmd.split("->")
        var what = Int(args[0])
        var by = Int(args[1])
        return GenericAction.make_replace(what, by)

    if cmd == "oct":
        return GenericAction.make_oct()
    if cmd == "bksp":
        return GenericAction.make_bksp()

    return GenericAction.make_enter(Int(cmd))


def part1(raw: String) raises -> Int:
    var commands = List[GenericAction]()
    for raw_cmd in raw.split():
        commands.append(parse(String(raw_cmd)))

    var seen = Set[Int]()
    seen.add(0)

    for _ in range(3):
        for s in seen.copy():
            for command in commands:
                var d = Display(s)
                command(d)
                seen.add(d.value)

    var sum = 0
    for s in seen:
        sum += s
    return sum


def part2(raw: String) raises -> Int:
    var commands = List[GenericAction]()
    for raw_cmd in raw.split():
        commands.append(parse(String(raw_cmd)))

    var seen = Set[Int]()
    seen.add(0)

    var wave = seen.copy()

    while wave:
        var new_wave = Set[Int]()
        for s in wave.copy():
            for command in commands:
                var d = Display(s)
                command(d)

                if d.value > 9999:
                    continue
                if d.value in seen:
                    continue

                seen.add(d.value)
                new_wave.add(d.value)
        wave = new_wave^

    var sum = 0
    for s in seen:
        sum += s
    return sum


from std.testing import assert_true


def smoke_tests() raises:
    var display = Display(0)
    display.enter(1)
    display.enter(2)
    display.enter(1)
    assert_true(display.value == 121)

    display.apply_mul(2)
    assert_true(display.value == 242)

    display.replace(2, 3)
    assert_true(display.value == 343)

    display = Display(100)
    display.replace(1, 2)
    assert_true(display.value == 200)
    display.replace(0, 9)
    assert_true(display.value == 299)

    display = Display(18)
    display.replace(8, 4)
    assert_true(display.value == 14)

    display = Display(123)
    display.octalize()
    assert_true(display.value == 173)
    display.backspace()
    assert_true(display.value == 17)

    var command = parse("[1]")
    display = Display(0)
    command(display)
    assert_true(display.value == 1)

    command = parse("[2]")
    command(display)
    assert_true(display.value == 12)

    parse("[*3]")(display)
    assert_true(display.value == 36)

    parse("[/2]")(display)
    assert_true(display.value == 18)

    parse("[8->4]")(display)
    assert_true(display.value == 14)

    parse("[oct]")(display)
    assert_true(display.value == 16)

    parse("[bksp]")(display)
    assert_true(display.value == 1)

    print("Smoke tests are passed")


def main() raises:
    smoke_tests()

    var raw = Path("day05/input.txt").read_text()
    # var raw = Path("day05/sample.txt").read_text()

    print("Part 1:", part1(raw))
    print("Part 2:", part2(raw))
