package main

import "core:math"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:unicode/utf8"

Buttons :: enum {
	Number,
	Mult,
	Divide,
	Replace,
	Octal,
	Back,
}

Operations :: struct {
	Op:     Buttons,
	Values: [2]int,
}

BUTTON_COUNT :: 6

main :: proc() {
	data, err := os.read_entire_file("temp.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	input := strings.split(strings.trim_space(string(data)), " ")
	ops := parse_operations(input)

	results := [dynamic]int{}
	for b1 in ops {
		if b1.Op != .Number {
			continue
		}

		result := b1.Values[0]
		buf: [4]byte
		str := strconv.write_int(buf[:], i64(b1.Values[0]), 10)
		append(&results, b1.Values[0])

		for b2 in ops {
			result, str = calc(result, str, b2)
			append(&results, result)

			for b3 in ops {
				result, str = calc(result, str, b3)
				append(&results, result)

				fmt.println("RESULT:", result, str, b1, b2, b3)

				// NOTE: reset
				result = b1.Values[0]
				str = strconv.write_int(buf[:], i64(b1.Values[0]), 10)
			}
		}
	}

	// TODO: sum all possible combo result values
	sum := math.sum(results[:])
	fmt.println("Part 1:", sum)
}

calc :: proc(p1: int, p2: string, b2: Operations) -> (int, string) {
	result := p1
	str := p2
	fmt.println("Processing", result, str, b2)
	switch b2.Op {
	case .Number:
		buf: [4]byte
		s := strconv.write_int(buf[:], i64(b2.Values[0]), 10)
		str = strings.concatenate({str, s})
		result, _ = strconv.parse_int(str)
		//fmt.println("num", result, str)
	case .Mult:
		result *= b2.Values[0]
		buf: [4]byte
		str = strconv.write_int(buf[:], i64(result), 10)
		//fmt.println("mult", result, str)
	case .Divide:
		result /= b2.Values[0]
		buf: [4]byte
		str = strconv.write_int(buf[:], i64(result), 10)
		//fmt.println("divide", result, str)
	case .Octal:
		buf: [4]byte
		str = strconv.write_int(buf[:], i64(result), 8)
		result, _ = strconv.parse_int(str)
		//fmt.println("oct", result, str)
	case .Replace:
		//fmt.printfln("swapping %v with %v in %v", b2.Values[0], b2.Values[1], str)
		str_slice := make([]u8, len(str))
		copy(str_slice, str)
		for i in 0 ..< len(str_slice) {
			value := ascii_u8_to_int(str[i])
			if value == b2.Values[0] {
				str_slice[i] = int_to_ascii_u8(b2.Values[1])
			}
		}
		str = string(str_slice)
		result, _ = strconv.parse_int(str)
		//fmt.println("swap", result, str)
	case .Back:
		str_slice := make([]u8, len(str) - 1)
		copy(str_slice, str)
		str = string(str_slice)
		result, _ = strconv.parse_int(str)
		//fmt.println("back", result, str)
	}

	// NOTE: make sure we're in sync
	temp, _ := strconv.parse_int(str)
	assert(temp == result)

	return result, str
}

parse_operations :: proc(input: []string) -> [BUTTON_COUNT]Operations {
	ops := [BUTTON_COUNT]Operations{}
	idx := 0
	for raw in input {
		clean := strings.trim_right(strings.trim_left(raw, "["), "]")
		switch {
		case clean == "oct":
			ops[idx].Op = .Octal
		case clean == "bksp":
			ops[idx].Op = .Back
		case clean[0] == '*':
			ops[idx].Op = .Mult
			ops[idx].Values[0] = ascii_u8_to_int(clean[1])
		case clean[0] == '/':
			ops[idx].Op = .Divide
			ops[idx].Values[0] = ascii_u8_to_int(clean[1])
		case len(clean) == 4 && clean[1] == '-' && clean[2] == '>':
			ops[idx].Op = .Replace
			ops[idx].Values[0] = ascii_u8_to_int(clean[0])
			ops[idx].Values[1] = ascii_u8_to_int(clean[3])
		case:
			ops[idx].Op = .Number
			ops[idx].Values[0] = ascii_u8_to_int(clean[0])
		}
		idx += 1
	}
	return ops
}

ascii_u8_to_int :: proc(input: u8) -> int {
	r := rune(input)
	buf, n := utf8.encode_rune(r)
	str := string(buf[:n])
	out, _ := strconv.parse_int(str)
	return out
}

int_to_ascii_u8 :: proc(input: int) -> u8 {
	buf: [4]byte
	str := strconv.write_int(buf[:], i64(input), 10)
	return str[0]
}
