package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strings"

// :'( Odin's matrix is hard capped at 64 rows x cols
ROWS :: 141
COLS :: 141

Point :: struct {
	x: int,
	y: int,
}

CLOCWISE :: matrix[2, 2]int{
	0, -1,
	1, 0,
}

COUNTER_CLOCWISE :: matrix[2, 2]int{
	0, 1,
	-1, 0,
}

main :: proc() {
	f, err := os.open("data.txt")
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer os.close(f)

	r: bufio.Reader
	buffer: [1024]byte
	bufio.reader_init_with_buf(&r, os.to_reader(f), buffer[:])
	defer bufio.reader_destroy(&r)

	// NOTE: not sure about this, I think a [dynamic][dynamic]int array
	// would be better, then we just store the positions of only the trees
	// update: [][]int was correct, not sure about storing only the positons,
	// but it would probably be faster to calculate but the dataset is fairly
	// small so the waste is fine  \_(ツ)_/
	tree_map := [ROWS][COLS]int{}

	// Q: is it worth switching to a point struct? would that be worth doing?
	// would it allow me to use #soa directive? Does it make senes to use #soa?

	row := 0
	for {
		line, err := bufio.reader_read_string(&r, '\n', context.allocator)
		if err != nil {
			break
		}
		defer delete(line, context.allocator)
		line = strings.trim_right(line, "\n")
		col := 0

		fmt.println(line)

		for r in line {
			if r == '#' {
				tree_map[row][col] = 1
			}
			col += 1
		}
		row += 1
	}

	squares := 0

	for row in 0 ..< ROWS {
		for start_idx in 0 ..< COLS {
			if start_idx + 1 >= COLS || tree_map[row][start_idx] != 1 {
				continue
			}
			for col in start_idx + 1 ..< COLS {
				dist := col - start_idx
				if tree_map[row][col] == 1 &&
				   seek_column(&tree_map, row, start_idx, dist) &&
				   seek_column(&tree_map, row, col, dist) {
					squares += 1
				}
			}
		}
	}

	fmt.println("Part 1:", squares)

	// NOTE: part 2 needs both so I can report squares then
	// continue to add to it for the rotated squares

	// NOTE: I realized I can't do the steps below because the
	// pivot point isn't the center of the square. However, I
	// could seek row - 1 and col - 1 to find 2 tree points (L + R)
	// then use that triangle flipped 180deg to check if the new
	// point lands on a tree?

	// NOTE: Tom suggested instead of seeking both sides I could
	// seek one side then rotate 45deg on the start point and on
	// hit pivot 45deg on that point and on hit I have a square

	// NOTE: look again at the trees and once one is found
	// do row + 1 and col + 1 and start seeking next tree
	for row in 0 ..< ROWS {
		for col in 0 ..< COLS {
			if tree_map[row][col] != 1 && row + 1 >= ROWS && col + 1 >= COLS {
				continue
			}

			hits := find_points_right(&tree_map, row, col)
			if len(hits) == 0 {
				continue
			}

			dbl_hit_points := make([dynamic]Point)
			for hit in hits {
				// NOTE: rotate point -90deg and check cell for hit
				m := matrix[2, 2]int{
					row, col,
					hit.y, hit.x,
				}
				rotated_m := m * CLOCWISE
				fmt.printfln("ROT", hit, rotated_m)

				if rotated_m[1, 0] < 0 ||
				   rotated_m[1, 0] >= ROWS ||
				   rotated_m[1, 1] < 0 ||
				   rotated_m[1, 1] >= COLS {
					continue
				}

				if tree_map[rotated_m[1, 0]][rotated_m[1, 1]] == 1 {
					append(&dbl_hit_points, Point{x = rotated_m[1, 1], y = rotated_m[1, 0]})
				}
			}

			for hit in dbl_hit_points {
				// NOTE: rotate point 90deg and check for hit
				m := matrix[2, 2]int{
					hit.y, hit.x,
					row, col,
				}
				rotated_m := m * COUNTER_CLOCWISE

				if rotated_m[1, 0] < 0 ||
				   rotated_m[1, 0] >= ROWS ||
				   rotated_m[1, 1] < 0 ||
				   rotated_m[1, 1] >= COLS {
					continue
				}

				// NOTE: 3rd hit makes a square
				if tree_map[rotated_m[1, 0]][rotated_m[1, 1]] == 1 {
					squares += 1
				}
			}
		}
	}

	fmt.println("Part 2:", squares)
}

seek_column :: proc(tree_map: ^[ROWS][COLS]int, start_row: int, col: int, dist: int) -> bool {
	row := start_row + dist
	if row >= ROWS {
		return false
	}
	return tree_map[row][col] == 1
}

find_points_right :: proc(
	tree_map: ^[ROWS][COLS]int,
	start_row: int,
	start_col: int,
) -> [dynamic]Point {
	points := make([dynamic]Point)
	// NOTE: start seeking down 1 row at a time and all cols to the right
	for y in start_row + 1 ..< ROWS {
		for x in start_col + 1 ..< COLS {
			if tree_map[y][x] != 1 {
				continue
			}
			// NOTE: HIT
			append(&points, Point{x, y})
		}
	}

	return points
}
