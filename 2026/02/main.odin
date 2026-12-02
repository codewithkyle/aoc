package main

import "core:fmt"
import "core:math"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		// TODO: handle err
	}
	defer delete(data, context.allocator)

	//   r o y g b v
	// r 6 1 2 3 4 5
	// o 5 6 1 2 3 4
	// y 4 5 6 1 2 3
	// g 3 4 5 6 1 2
	// b 2 3 4 5 6 1
	// v 1 2 3 4 5 6
	key := matrix[6, 6]int{}
	for col in 0 ..< 6 {
		for row in 0 ..< 6 {
			value := 6
			if col > row {
				value = 6 - (col - row)
			} else if col < row {
				value = abs(col - row)
			}
			key[col, row] = value
		}
	}

	part_1(&data, &key)
	part_2(&data, &key)
}

part_2 :: proc(data: ^[]u8, key: ^matrix[6, 6]int) {
	input := string(data^)
	fmt.println(input)

	data_counts := [6]int{}
	for r in input {
		switch r {
		case 'r':
			data_counts[0] += 1
		case 'o':
			data_counts[5] += 1
		case 'y':
			data_counts[4] += 1
		case 'g':
			data_counts[3] += 1
		case 'b':
			data_counts[2] += 1
		case 'v':
			data_counts[1] += 1
		}
	}

	raw := [6]int{}
	copy(raw[:], data_counts[:])
	fmt.println("raw", raw)

	for i in 0 ..< 6 {
		if data_counts[i] > 0 {
			data_counts[i] -= 1
		}
	}

	fmt.println(data_counts)
	values := data_counts * 6
	fmt.println(values)
	movements := math.sum(values[:])

	// NOTE: duh, just reverse the loop dummy
	last_idx := 0
	for i := 5; i >= 0; i -= 1 {
		if raw[i] > 0 {
			dist := key[last_idx, i]
			movements += dist
			fmt.println("jump", last_idx, i, dist)
			last_idx = i
		}
	}

	fmt.println("Part 2:", movements)
}


part_1 :: proc(data: ^[]u8, key: ^matrix[6, 6]int) {
	input := string(data^)
	movements := 0
	last_idx := 0
	for r in input {
		curr_idx := 0
		switch r {
		case 'r':
			curr_idx = 0
		case 'o':
			curr_idx = 1
		case 'y':
			curr_idx = 2
		case 'g':
			curr_idx = 3
		case 'b':
			curr_idx = 4
		case 'v':
			curr_idx = 5
		}

		movements += key[last_idx, curr_idx]
		last_idx = curr_idx
	}

	fmt.println("Part 1:", movements)
}
