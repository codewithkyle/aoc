package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

LightNode :: struct {
	connections: [4]int,
	count:       int,
	alive:       bool,
}

MAX_NODES :: 1569
//MAX_NODES :: 7

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	nodes := [MAX_NODES]LightNode{}

	it := string(data)
	for line in strings.split_lines_iterator(&it) {

		parts, err := strings.split(line, "-")
		if err != nil || len(parts) != 2 {
			panic("junk data")
		}
		conns, err2 := strings.split(parts[1], ",")
		if err != nil {
			panic("wtf?")
		}

		// BUG: yeah... that didn't work and I don't
		// want to make the nodes array bigger...
		// gotta figure out a different id/idx strat
		node_id, _ := strconv.parse_int(parts[0])
		assert(nodes[node_id].count == 0)

		for i in 0 ..< len(conns) {
			con_id, _ := strconv.parse_int(conns[i])
			nodes[node_id].connections[i] = con_id
			nodes[node_id].count += 1
		}

		nodes[node_id].alive = true
	}

	alive := 0
	for n in nodes {
		if n.alive {
			alive += 1
		}
	}
	fmt.println(alive)
}
