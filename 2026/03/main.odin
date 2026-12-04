package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strings"

// NOTE: :'( Odin's matrix is hard capped at 64 rows x cols
// so we gotta switch to [][]int
// edit: it was fine
ROWS :: 141
COLS :: 141

Point :: struct {
	x: int,
	y: int,
}

// NOTE: in math clockwise is -90deg
// and counter clockwise is +90deg
// this is for a standard axes of x right and y up
// my grid is x right and y down it holds because
// we use (y, x) for our vectors. Either one would
// flip the direction but both together create a
// cancel out combo.
CLOCWISE :: matrix[2, 2]int{
	0, 1,
	-1, 0
}
COUNTER_CLOCWISE :: matrix[2, 2]int{
	0, -1,
	1, 0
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

		//fmt.println(line)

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
			if tree_map[row][col] != 1 || row + 1 >= ROWS || col + 1 >= COLS {
				continue
			}

			hits := find_points_right(&tree_map, row, col)
			if len(hits) == 0 {
				continue
			}

			dbl_hit_points := make([dynamic]Point)
			for hit in hits {
				//fmt.println("HIT", hit, row, col)
				
				// NOTE: [dy, dx] = point - pivot_point
				// this produces a displacement vector
				dy := hit.y - row
				dx := hit.x - col
				//fmt.println("D", dy, dx)

				// NOTE: rotate the displacement vector
				// 90deg clockwise. We're swinging our
				// directional vector from p1 -> p2 and
				// swinging it to find p3
				m := matrix[2, 1]int{
					dy, dx
				}
				rotated_m := CLOCWISE * m

				//fmt.println("ROT", rotated_m)

				// NOTE: applying the rotated vector
				// produces the expected point for the
				// next tree
				dy = rotated_m[0, 0]
				dx = rotated_m[1, 0]
				x := col + dx
				y := row + dy

				//fmt.println("POINT", y, x)

				if y < 0 ||
				   y >= ROWS ||
				   x < 0 ||
				   x >= COLS {
					continue
				}

				if tree_map[y][x] == 1 {
					//fmt.println("HIT 2", y, x)
					append(&dbl_hit_points, Point{x, y})
				}
			}

			// NOTE: then we run it back
			for hit in dbl_hit_points {
				dy := row - hit.y
				dx := col - hit.x
				//fmt.println("D2", dy, dx)

				// NOTE: We use clockwise again
				// because our direction vector is p3 -> p1
				// and to swing it to p4 we need to go clockwise
				m := matrix[2, 1]int{
					dy, dx
				}
				rotated_m := CLOCWISE * m

				//fmt.println("ROT2", rotated_m)

				dy = rotated_m[0, 0]
				dx = rotated_m[1, 0]

				x := hit.x + dx
				y := hit.y + dy

				//fmt.println("POINT2", y, x)

				if y < 0 ||
				   y >= ROWS ||
				   x < 0 ||
				   x >= COLS {
					continue
				}

				if tree_map[y][x] == 1 {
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
