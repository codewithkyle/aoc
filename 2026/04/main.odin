package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	part_1(&data)

	part_2(&data)
}

part_2 :: proc(data: ^[]byte) {
	line, ok := strings.remove_all(string(data^), "\n")
	if !ok {
		panic("wtf?")
	}
	fmt.printfln(line)

	colors := [6]int{114, 111, 121, 103, 98, 118}
	instruction_count := 0

	found_match := false
	for i in 0 ..< len(line) {
		if i + 1 >= len(line) {
			break
		}
		key := line[0:i + 1]
		fmt.printfln("KEY", key)
		if pattern_match(key, line, colors[:]) {
			found_match = true
			fmt.printfln("WINDOW", len(key))
			instruction_count = len(key)
			break
		}
	}
	if !found_match {
		fmt.printfln("no pattern", len(line))
		instruction_count = len(line)
	}

	fmt.printfln("Part 2:", instruction_count)
}

part_1 :: proc(data: ^[]byte) {
	instruction_count := 0

	it := string(data^)
	for line in strings.split_lines_iterator(&it) {
		fmt.printfln(line)
		colors := [dynamic]int{}
		// NOTE: we can index a string in Odin to
		// get the ASCII code (u8) directly
		for i in 0 ..< len(line) {
			//fmt.printfln("%v", line[i])
			if line[i] != 63 { 	// NOTE: 63 is the ASCII code for '?'
				append(&colors, int(line[i]))
			}
		}

		if len(colors) == 0 {
			fmt.printfln("all '?' chars", 1)
			instruction_count += 1
			continue
		}

		//sum := math.sum(colors[:])

		//// NOTE: all colors match
		//if sum % colors[0] == 0 {
		//fmt.printfln("full match", 1)
		//instruction_count += 1
		//continue
		//}


		//trim_line := strings.trim(line, "?")

		// NOTE: I think I cracked it? If we trim the '?' off the ends and group
		// the '?' inbetween valid insructions we can just count the instructions?
		// take "o??v???y" if we turn it into "o?v?y" that's 5 instructions
		// take "??bg?v??" if we turn it into "bg?v" that's 4 instructions
		// take "?rv" if we turn it into "rv" that's 2 instructions
		//if len(colors) != len(line) && line[len(line)-1] != 63 {
		//fmt.println(trim_line)
		//temp := 0
		//for j := 0; j < len(trim_line); j += 1 {
		//if trim_line[j] == 63 {
		//// NOTE: probably could use regex to swap /\?+/g with "?" but \_(ツ)_/
		//for k := j + 1; k < len(trim_line); k += 1 {
		//if trim_line[k] != 63 {
		//if k > j + 1 {
		//temp += 1
		//}
		//j = k
		//break
		//}
		//}
		//}
		//temp += 1
		//}
		//fmt.printfln("COMPACT", temp)
		//instruction_count += temp
		//continue
		//}


		// NOTE: then for "rgbrgbrgbr" we can use a sliding window starting at 2 characters
		// to see if the entire thing is a pattern so once it hits "rgb" we've gotten
		// our answer of 3 instructions
		// "?yb??ov?" should be 6 instructions
		// BUG: "vy" broke this, probs need to handle all letters unique
		if all_unique(line) && len(colors) == len(line) {
			fmt.printfln("all unique", len(line))
			instruction_count += len(line)
			continue
		}

		found_match := false
		for i in 0 ..< len(line) {
			if i + 1 >= len(line) {
				break
			}
			key := line[0:i + 1]
			fmt.printfln("KEY", key)
			if pattern_match(key, line, colors[:]) {
				found_match = true
				fmt.printfln("WINDOW", len(key))
				instruction_count += len(key)
				break
			}
		}
		if !found_match {
			fmt.printfln("no pattern", len(line))
			instruction_count += len(line)
		}
	}

	// 8467 was to high, need to find something to compress
	// 8451 was to high
	// 8307 was to high
	// ignoring the "vy" and "rovo" cases still was too high
	// but without those cases we match the sample... I don't
	// think it's the new edge cases from the actual data because
	// when they're skipped the answer _should_ have been "to low"
	fmt.printfln("Part 1", instruction_count)
}

pattern_match :: proc(window: string, line: string, colors: []int) -> bool {
	key := make([]u8, len(window))
	copy(key, window)
	for i := 0; i < len(line); i += len(window) {
		end := i + len(window)
		if end >= len(line) {
			end = len(line)
		}
		segment := line[i:end]
		if len(segment) < len(window) {
			diff := len(window) - len(segment)
			fmt.printfln("DIFF", diff)
			repeat := line[len(window) - diff:len(window)]
			segment = strings.concatenate({segment, repeat})
		}
		fmt.printfln("SEG", segment, i)
		for j in 0 ..< len(window) {
			// NOTE: wildcard in key
			if key[j] == 63 {
				for c in colors {
					if int(segment[j]) == c {
						key[j] = u8(c)
						fmt.printfln("wildcard match", c, key)
						break
					}
				}
			}
			if segment[j] == 63 {
				continue
			}
			if segment[j] != key[j] {
				return false
			}
		}
	}
	return true
}

all_unique :: proc(line: string) -> bool {
	for i in 0 ..< len(line) {
		for j in i + 1 ..< len(line) {
			if line[i] == line[j] {
				return false
			}
		}
	}
	return true
}
