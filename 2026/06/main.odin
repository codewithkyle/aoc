package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

LightNode :: struct {
	connections: [4]int,
	count:       int,
	is_edge:     bool,
	is_corner:   bool,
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
		for i in 0 ..< len(conns) {
			con_id, _ := strconv.parse_int(conns[i])
			node.connections[i] = con_id
		}
		node.count = len(conns)
		nodes[node_id] = node
	}

	// NOTE: some nodes don't exist in the input data
	// so we need to be able to add them dynamically
	// for the connection linking below
	indexes := make([dynamic]int, len(nodes))
	defer delete(indexes)
	for idx in nodes {
		append(&indexes, idx)
	}

	// NOTE: not every node at parse time knows about
	// it's neighbors so we need to cross check everything
	// in order to get an accurate map
	for idx in indexes {
		node: LightNode = nodes[idx]
		for i in 0 ..< node.count {
			connected_node, ok := &nodes[node.connections[i]]
			if !ok {
				new_node_idx := node.connections[i]
				nodes[new_node_idx] = LightNode {
					count       = 1,
					connections = {idx, 0, 0, 0},
				}
				append(&indexes, new_node_idx)
			} else if !slice.contains(connected_node.connections[:], idx) {
				connected_node.connections[connected_node.count] = idx
				connected_node.count += 1
			}
		}
	}

	// NOTE: I'm thinking if we detect what's a 
	// corner vs edge we can pick a corner to start
	// at and could walk our way to the middle. Regardless
	// of corner orientation the center _should_ always be
	// the center
	num_of_edges := 0
	num_of_corners := 0
	top_left_corner_idx := 0
	for idx in nodes {
		node := &nodes[idx]
		node.is_corner = node.count == 2
		node.is_edge = node.count == 3
		if node.is_edge {
			num_of_edges += 1
		}
		if node.is_corner {
			num_of_corners += 1
			
			// NOTE: AFAIK it doesn't matter how we
			// orient the grid so whatever corner we
			// find first is our starting point
			if top_left_corner_idx == 0 {
				top_left_corner_idx = idx
			}
		}
	}
	assert(num_of_corners == 4)
	assert(num_of_edges % 2 == 0)

	// NOTE: I'm thinking we do something like this:
	// starting from the top left corner we walk one
	// of it's connections and only continue the search path
	// along edge nodes until we hit the corner node.
	// We'll also track the indexes we hit along the way in
	// an array.

	// NOTE: For the vertical movement we can do the
	// same thing (I think). We can loop through the known
	// nodes and look for the 1 connection it has that we haven't
	// visited yet. Then we store those in our visited rows array(s)
	// and continue until we've visisted everything. I'm thinking
	// we could use [][]int as a way to build the grid row by row.

	// NOTE: once we've done that we should have everything mapped
	// relative to the top left corner node and finding the center
	// should be whatever idx is at the center of the array(s).
}
