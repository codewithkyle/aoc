package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:sort"
import "core:math"

// :'( Odin's matrix is hard capped at 64 rows x cols
ROWS :: 141
COLS :: 141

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

	sorted := make([dynamic]int)
	defer delete(sorted)

    // NOTE: not sure about this, I think a [dynamic][dynamic]int array
    // would be better, then we just store the positions of only the trees
    tree_map := matrix[ROWS, COLS]int{}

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
                tree_map[row, col] = 1
            }
            col += 1
        }
        row += 1
	}

    squares := 0

    for row in 0 ..< ROWS {
        for start_idx in 0 ..< COLS {
            if start_idx + 1 >= COLS || tree_map[row, start_idx] != 1 {
                continue
            }
            for col in start_idx + 1 ..< COLS {
                dist := col - start_idx
                if tree_map[row, col] == 1 && seek_column(tree_map, row, start_idx, dist) && seek_column(tree_map, row, col, dist) {
                    squares += 1
                }
            } 
        }
    }

    fmt.println("Part 1:", squares)
}

seek_column :: proc(tree_map: matrix[ROWS, COLS]int, start_row: int, col: int, dist: int) -> bool {
    row := start_row + dist
    if row >= ROWS {
        return false
    }
    return tree_map[row, col] == 1
}
