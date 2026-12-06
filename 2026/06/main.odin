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

main :: proc() {
	data, err := os.read_entire_file("data.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	nodes := make(map[int]LightNode)
	defer delete(nodes)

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

		node_id, _ := strconv.parse_int(parts[0])
		assert(!(node_id in nodes))

		node := LightNode{}
		node.alive = true
		for i in 0 ..< len(conns) {
			con_id, _ := strconv.parse_int(conns[i])
			node.connections[i] = con_id
			node.count += 1
		}

		nodes[node_id] = node
	}

	alive := 0
	for key in nodes {
		if nodes[key].alive {
			alive += 1
		}
	}
	fmt.println(alive)
}
