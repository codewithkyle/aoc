package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

LightNode :: struct {
	connections: [4]int,
	count:       int,
}

main :: proc() {
	data, err := os.read_entire_file("temp.txt", context.allocator)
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

	// NOTE: not really sure how to get the solution so we're
	// exploring ideas on step at a time. I think it might be
	// worth processing all of the nodes to fill in connections.
	// The input data says "7-8" means 7 is connected to 8 and
	// that "7-8" means the same as "2-1" also the input data
	// doesn't include every connection. In the example input
	// 6 (the answer) is only linked to 9 and 8 but it's also
	// actually linked to 1 and 5 which can be derived from the
	// 5 and 1 node inputs.
	for idx in nodes {
		node: LightNode = nodes[idx]
		if node.count == 4 {
			continue
		}
		for i in 0 ..< node.count {
			connected_node, ok := &nodes[node.connections[i]]
			if !ok {
				new_node_idx := node.connections[i]
				nodes[new_node_idx] = LightNode {
					count       = 1,
					connections = {idx, 0, 0, 0},
				}
			} else if !slice.contains(connected_node.connections[:], idx) {
				connected_node.connections[connected_node.count] = idx
				connected_node.count += 1
			}
		}
	}

	// NOTE: welp, that gets the mappings... now we just need
	// to figure out how to arrange things. I think I'll start
	// by deleting anything that doesn't have 4 connections
	// since it can't possibly be in the middle.
	// Might undo this later, i dono... can't seem to find a
	// pattern among the sample puzzle text for how to order
	// or layout the grid.
	for idx in nodes {
		node := nodes[idx]
		if node.count != 4 {
			delete_key(&nodes, idx)
		}
	}
}
