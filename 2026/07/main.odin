package main

import "core:math"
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
	id: string,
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

	all_locs := [dynamic]Location{}
	defer delete(all_locs)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		slots, _ := strings.split(line, " ")

		loc := Location{}
		loc.id = slots[0]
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

		append(&all_locs, loc)
	}

	fmt.println("Part 1", get_location_pos(m, "SHOVEL"))
	fmt.println("Part 2", solve_for(all_locs[:], "X"))
}

// WARN: slop coded Gaussian elimination solver
solve_for :: proc(locs: []Location, target: string) -> [2]int {
	index := make(map[string]int)
	defer delete(index)
	for loc in locs {
		names := [3]string{loc.id, loc.refs[0], loc.refs[1]}
		for name in names {
			if name != "" && !(name in index) {
				index[name] = len(index)
			}
		}
	}
	n := len(index)
	mat := make([][]f64, len(locs))
	defer {
		for row in mat {delete(row)}
		delete(mat)
	}
	for loc, i in locs {
		row := make([]f64, n + 2)
		a := index[loc.id]
		switch loc.type {
		case .Set:
			row[a] += 1
			row[n] = f64(loc.x)
			row[n + 1] = f64(loc.y)
		case .Relative:
			row[a] += 1
			row[index[loc.refs[0]]] -= 1
			row[n] = f64(loc.x)
			row[n + 1] = f64(loc.y)
		case .Between:
			row[a] += 2
			row[index[loc.refs[0]]] -= 1
			row[index[loc.refs[1]]] -= 1
		}
		mat[i] = row
	}
	pivot_row := make([]int, n)
	defer delete(pivot_row)
	slice.fill(pivot_row, -1)

	r := 0
	for col in 0 ..< n {
		if r >= len(mat) {break}

		// NOTE: pick the row with the biggest value in this column
		best := r
		for i in r ..< len(mat) {
			if abs(mat[i][col]) > abs(mat[best][col]) {best = i}
		}
		if abs(mat[best][col]) < 1e-9 {continue}
		mat[r], mat[best] = mat[best], mat[r]

		// NOTE: normalize: make the pivot a 1
		p := mat[r][col]
		for c in col ..< n + 2 {mat[r][c] /= p}

		for i in 0 ..< len(mat) {
			if i == r {continue}
			f := mat[i][col]
			if f == 0 {continue}
			for c in col ..< n + 2 {mat[i][c] -= f * mat[r][c]}
		}

		pivot_row[col] = r
		r += 1
	}
	t := index[target]
	pr := pivot_row[t]
	if pr == -1 {
		panic("target is not pinned down")
	}
	for c in 0 ..< n {
		if c != t && abs(mat[pr][c]) > 1e-6 {
			panic("target depends on an unknown")
		}
	}
	return {int(math.round(mat[pr][n])), int(math.round(mat[pr][n + 1]))}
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
		} else if loc.type == .Between {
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
