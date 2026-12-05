package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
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


main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	// NOTE: switched to fields() because split() could break on
	// dbl new lines which would cause clean[0] indexing to panic
	input := strings.fields(strings.trim_space(string(data)))
	defer delete(input)
	ops := make([]Operations, len(input))
	defer delete(ops)
	parse_operations(input, ops)

	part_1(ops)
	part_2(ops)
}

part_2 :: proc(ops: []Operations) {
	results := [dynamic]int{}
	append(&results, 0)
	defer delete(results)

	// NOTE: track the uniques so we can do O(1)
	// instead of a slice.contains O(n) lookup
	key := [10000]bool{}

	// NOTE: new valid results grow the array so
	// they can be checked later against the buttons
	for input in results {
		for op in ops {
			result := calc(input, op)

			// NOTE: track only the valid results we still need
			// to explore in future iters
			if result > 0 && result <= 9999 && !key[result] {
				//fmt.println("FOUND", result)
				key[result] = true
				append(&results, result)
			}
		}
	}

	sum := math.sum(results[:])
	fmt.println("Part 2:", sum)
}

part_1 :: proc(ops: []Operations) {
	results := [dynamic]int{}
	defer delete(results)

	for b1 in ops {
		b1_result := calc(0, b1)
		append(&results, b1_result)
		//fmt.println("RESULT 1:", b1_result, b1)

		for b2 in ops {
			b2_result := calc(b1_result, b2)
			append(&results, b2_result)
			//fmt.println("RESULT 2:", b2_result, b1, b2)

			for b3 in ops {
				b3_result := calc(b2_result, b3)
				append(&results, b3_result)
				//fmt.println("RESULT 3:", b3_result, b1, b2, b3)
			}
		}
	}

	// TODO: sum all possible combo result values
	slice.sort(results[:])
	distinct_results := slice.unique(results[:])
	sum := math.sum(distinct_results[:])
	fmt.println("Part 1:", sum)
}

calc :: proc(p1: int, b2: Operations) -> int {
	result := p1
	buf: [4]byte
	str := strconv.write_int(buf[:], i64(p1), 10)
	scratch_buf: [8]byte
	//fmt.println("Processing", result, str, b2)
	switch b2.Op {
	case .Number:
		s := strconv.write_int(scratch_buf[:], i64(b2.Values[0]), 10)
		str = strings.concatenate({str, s}, context.temp_allocator)
		result, _ = strconv.parse_int(str)
	//fmt.println("num", result, str)
	case .Mult:
		result *= b2.Values[0]
		str = strconv.write_int(scratch_buf[:], i64(result), 10)
	//fmt.println("mult", result, str)
	case .Divide:
		result /= b2.Values[0]
		str = strconv.write_int(scratch_buf[:], i64(result), 10)
	//fmt.println("divide", result, str)
	case .Octal:
		str = strconv.write_int(scratch_buf[:], i64(result), 8)
		result, _ = strconv.parse_int(str)
	//fmt.println("oct", result, str)
	case .Replace:
		//fmt.printfln("swapping %v with %v in %v", b2.Values[0], b2.Values[1], str)
		str_slice := make([]u8, len(str), context.temp_allocator)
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
		str_slice := make([]u8, len(str) - 1, context.temp_allocator)
		copy(str_slice, str)
		str = string(str_slice)
		result, _ = strconv.parse_int(str)
	//fmt.println("back", result, str)
	}

	// NOTE: make sure we're in sync
	temp, _ := strconv.parse_int(str)
	assert(temp == result)

	free_all(context.temp_allocator)
	return result
}

parse_operations :: proc(input: []string, ops: []Operations) {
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
}

ascii_u8_to_int :: proc(input: u8) -> int {
	//r := rune(input)
	//buf, n := utf8.encode_rune(r)
	//str := string(buf[:n])
	//out, _ := strconv.parse_int(str)

	// NOTE: the better way
	// since it's ascii we can just subtract the value
	// from '0' then cast to an int
	return int(input - '0')
}

int_to_ascii_u8 :: proc(input: int) -> u8 {
	//buf: [4]byte
	//str := strconv.write_int(buf[:], i64(input), 10)
	//return str[0]

	// NOTE: the better way
	// since it's ascii we can just convert the input
	// to a u8 and add '0'
	return u8(input) + '0'
}
