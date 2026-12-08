package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

LocationType :: enum {
	Set,
	Relative,
	Between,
}

Location :: struct {
	x, y: int,
	type: LocationType,
	refs: [2]string,
}

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	m := make(map[string]Location)
	defer delete(m)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		slots, _ := strings.split(line, " ")

		loc := Location{}

		// NOTE: I think we can just look at slots[0]
		// to see if it's a position or a the target (shovel)

		if slots[2] == "at" {
			loc.type = .Set
			pos := strings.split(slots[3], ",")
			x, _ := strconv.parse_int(pos[0])
			y, _ := strconv.parse_int(pos[1])
			loc.x = x
			loc.y = y
		} else if slots[2] == "between" {
			loc.type = .Between
			loc.refs[0] = slots[3]
			loc.refs[1] = slots[5]
		} else {
			loc.type = .Relative
			loc.refs[0] = slots[4]
			pos := strings.split(slots[2], ",")
			x, _ := strconv.parse_int(pos[0])
			y, _ := strconv.parse_int(pos[1])
			loc.x = x
			loc.y = y
		}

		m[slots[0]] = loc
	}

	fmt.println("Part 1", get_location_pos(m, "SHOVEL"))
}

get_location_pos :: proc(m: map[string]Location, loc_id: string) -> [2]int {
	loc := &m[loc_id]
	for {
		if loc.type == .Set {
			break
		}
		if loc.type == .Relative {
			pos := get_location_pos(m, loc.refs[0])
			pos.x += loc.x
			pos.y += loc.y
			loc.x = pos.x
			loc.y = pos.y
			loc.type = .Set
			break
		}else if loc.type == .Between {
			pos1 := get_location_pos(m, loc.refs[0])
			pos2 := get_location_pos(m, loc.refs[1])
			loc.x = (pos1.x + pos2.x) / 2
			loc.y = (pos1.y + pos2.y) / 2
			loc.type = .Set
			break
		}
	}
	return [2]int{loc.x, loc.y}
}
