package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file("temp.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		slots, _ := strings.split(line, " ")

		// NOTE: I think we can just look at slots[0]
		// to see if it's a position or a the target (shovel)

		// NOTE: if slots[2] == "at" it's setting the coords
		// for a location

		// NOTE: if slots[2] == "between" it's relative to the
		// location betwen slots 3 and 5

		// NOTE: if slots[2] != "at" or "between" it's a relative
		// location to the location in slots[4]

		// NOTE: locations can be an int parsed on the "," character

		// NOTE: relative positions can be an int parsed on the ","
		// character
	}
}	
