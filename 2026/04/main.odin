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

		// NOTE: all colors match
		if sum % colors[0] == 0 {
			instruction_count += 1
			continue
		}

		// TODO: find the missing characters
		// the input "??bg?v??" should become "bvbg" (4 instructions)

		// NOTE: I think I cracked it? If we trim the '?' off the ends and group
		// the '?' inbetween valid insructions we can just count the instructions?
		// take "o??v???y" if we turn it into "o?v?y" that's 5 instructions
		// take "??bg?v??" if we turn it into "bg?v" that's 4 instructions
		// take "?rv" if we turn it into "rv" that's 2
		if line[0] == 63 && line[len(line)-1] == 63 {
			trim_line := strings.trim(line, "?")
			fmt.println(trim_line)
			temp := 0
			for j := 0; j < len(trim_line); j += 1 {
				if trim_line[j] == 63 {
					for k := j + 1; k < len(trim_line); k += 1 {
						if trim_line[k] != 63 {
							j = k
							temp += 1
							break
						}
					}
				}
				temp += 1
			}
			fmt.printfln("COMPACT", temp)
			instruction_count += temp
		}

		
		// NOTE: then for "rgbrgbrgbr" we can use a sliding window starting at 2 characters
		// to see if the entire thing is a pattern so once it hits "rgb" we've gotten
		// our answer of 3 instructions
	}

	fmt.printfln("Part 1: %v", instruction_count)
}	