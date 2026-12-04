package main

import "core:math"
import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	instruction_count := 0

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		fmt.printfln(line)
		colors := [dynamic]int{}
		// NOTE: we can index a string in Odin to
		// get the ASCII code (u8) directly
		for i in 0..< len(line) {	
			fmt.printfln("%v", line[i])
			if line[i] != 63 { // NOTE: 63 is the ASCII code for '?'
				append(&colors, int(line[i]))
			}
		}

		if len(colors) == 0 {
			// NOTE: everything was a '?' character
			instruction_count += 1
			continue
		}

		sum := math.sum(colors[:])
		fmt.printfln("SUM:", sum, colors)

		// NOTE: all colors match
		if sum % colors[0] == 0 {
			instruction_count += 1
			continue
		}

		// NOTE: the input "?rv" should become "vr" (2 instructions)
		if line[0] == 63 && line[1] != line[2] && len(colors) == 2 {
			fmt.printfln("Hit 2 swap pattern", line)
			instruction_count += 2
			continue
		}

		// -------- Everything above should be a hack for the simpler calculations

		// TODO: find the missing characters
		// the input "o??v???y" should become "ovyvo" (5 instructions)
		// the input "??bg?v??" should become "bvbg" (4 instructions)
	}

	fmt.printfln("Part 1: %v", instruction_count)
}	