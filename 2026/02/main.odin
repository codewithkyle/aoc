package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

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
	for col in 0..< 6 {
		for row in 0..<6 {
			value := 6
			if col > row {
				value = 6 - (col - row)
			} else if col < row {
				value = abs(col - row)
			}
			key[col, row] = value
		}
	}

	input := string(data)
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

	fmt.println(movements)
}
