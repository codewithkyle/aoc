package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:sort"
import "core:math"

ROWS :: 5
COLS :: 5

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

    fmt.println(tree_map)

    squares := 0

    // ERROR: we're only looking for the smallest square...
    // we need all possible squares while reusing the starting points
    for row in 0 ..< ROWS {
        start_idx := -1
        for col in 0 ..< COLS {
            if tree_map[row, col] == 1 {
                if start_idx == -1 {
                    start_idx = col
                    continue
                }

                if seek_column(tree_map, row, start_idx) && seek_column(tree_map, row, col) {
                    squares += 1
                }
                start_idx = col
            }
        }
    }

    fmt.println("Part 1:", squares)
}

seek_column :: proc(tree_map: matrix[ROWS, COLS]int, start_row: int, col: int) -> bool {
    for row in start_row + 1 ..< ROWS {
        if tree_map[row, col] == 1 {
            return true
        }
    }

    return false
}
