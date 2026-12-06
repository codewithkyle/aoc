package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

LightNode :: struct {
	connections: [4]int,
	count:       int,
	is_edge:     bool,
	is_corner:   bool,
	is_placed:   bool,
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

		parts, _ := strings.split(line, "-")
		conns, _ := strings.split(parts[1], ",")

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
	keys, _ := slice.map_keys(nodes)
	copy(indexes[:], keys)
	delete(keys)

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
	corners := [4]int{}
	for idx in nodes {
		node := &nodes[idx]
		node.is_corner = node.count == 2
		node.is_edge = node.count == 3
		if node.is_edge {
			num_of_edges += 1
		}
		if node.is_corner {
			corners[num_of_corners] = idx
			num_of_corners += 1
		}
	}
	assert(num_of_corners == 4)
	assert(num_of_edges % 2 == 0)

	slice.sort(corners[:])
	fmt.println(corners)
	// NOTE: AFAIK it doesn't matter how we
	// orient the grid so whatever corner we
	// find first is our starting point.
	// Edit: maybe it does for part 2...
	// Edit: yep, brute force time (yay!) \0/
	top_left_corner_idx = corners[2]


	// NOTE: I'm thinking we do something like this:
	// starting from the top left corner we walk one
	// of it's connections and only continue the search path
	// along edge nodes until we hit the corner node.
	// We'll also track the indexes we hit along the way in
	// an array.
	width := num_of_edges / 4 + 2
	grid := make([]int, width * width) // index as row_offset * total_colums + column_offset
	defer delete(grid)

	first_row := walk_edge(top_left_corner_idx, width, nodes)
	write_row_to_grid(first_row, 0, width, grid)
	delete(first_row)

	// NOTE: For the vertical movement we can do the
	// same thing (I think). We can loop through the known
	// nodes and look for the 1 connection it has that we haven't
	// visited yet. Then we store those in our visited rows array
	// and continue until we've visisted everything.
	for i in 1 ..< width {
		walk_next_row(i, width, nodes, grid)
	}
	//fmt.println(grid)

	// NOTE: once we've done that we should have everything mapped
	// relative to the top left corner node and finding the center
	// should be whatever idx is at the center of the array.
	row_offset := width / 2
	col_offset := width / 2
	center_value := grid[row_offset * width + col_offset]
	fmt.println("Part 1:", center_value)

	loc_1 := find_index_of(1, grid, width)
	diff_x := 47 - loc_1.x
	diff_y := 30 - loc_1.y
	loc_2 := find_index_of(2, grid, width)
	loc_3 := find_index_of(3, grid, width)

	assert(loc_1.x + diff_x == 47 && loc_1.y + diff_y == 30)
	assert(loc_2.x + diff_x == 29 && loc_2.y + diff_y == 59)
	assert(loc_3.x + diff_x == 56 && loc_3.y + diff_y == 35)

	part_2_target_loc := find_index_of(2026, grid, width)
	fmt.printfln("Part 2: %v,%v", part_2_target_loc.x + diff_x, part_2_target_loc.y + diff_y)
}

find_index_of :: proc(id: int, grid: []int, width: int) -> [2]int {
	for row_offset in 0 ..< width {
		for col_offset in 0 ..< width {
			if grid[row_offset * width + col_offset] == id {
				return [2]int{col_offset, row_offset}
			}
		}
	}

	return [2]int{-1, -1}
}

walk_next_row :: proc(row_offset: int, width: int, nodes: map[int]LightNode, grid: []int) {
	// NOTE: loop every node on prev row
	for i in 0 ..< width {
		node_idx := grid[(row_offset - 1) * width + i]
		node := nodes[node_idx]

		// NOTE: check those conns for undiscovered node
		for j in 0 ..< node.count {
			new_node := &nodes[node.connections[j]]
			if !new_node.is_placed {
				// NOTE: should be a new undiscovered node directly
				// below the node we're checking
				grid[row_offset * width + i] = node.connections[j]
				new_node.is_placed = true
				break
			}
		}
	}
}

write_row_to_grid :: proc(row: []int, row_offset: int, width: int, grid: []int) {
	// NOTE: we can copy the data straight in instead of using a loop.
	// for example grid[0 * 4:] says to write the data into
	// grid at the offset until the end of the array. The len(row)
	// keeps it from overwriting data beyond the desired cap.
	assert(width == len(row))
	copy(grid[row_offset * width:], row)
}

walk_edge :: proc(start_idx: int, cols: int, nodes: map[int]LightNode) -> []int {
	rows := make([]int, cols)
	rows[0] = start_idx

	start_node := &nodes[start_idx]
	start_node.is_placed = true

	//fmt.println("start walking edge", start_idx)
	next_idx := min(nodes[start_idx].connections[0], nodes[start_idx].connections[1])
	i := 0
	for {
		i += 1
		node := &nodes[next_idx]
		assert(node.count == 3 || node.count == 2)

		rows[i] = next_idx
		node.is_placed = true

		if node.is_corner {
			//fmt.println("found next corner", start_idx, next_idx)
			break
		}

		for j in 0 ..< node.count {
			node_to_check := &nodes[node.connections[j]]

			// NOTE: prevents us from looking backwards.
			if node_to_check.is_placed {
				continue
			}

			// NOTE: prevents us from looking at the row below
			if node_to_check.is_corner {
				next_idx = node.connections[j]
				break
			} else if node_to_check.is_edge {
				next_idx = node.connections[j]
				//fmt.println("found next edge", node.connections[j])
				break
			}
		}
	}

	assert(rows[0] == start_idx)
	assert(nodes[rows[cols - 1]].is_corner)

	return rows
}
