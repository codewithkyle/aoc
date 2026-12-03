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
                if tree_map[row][col] == 1 && seek_column(tree_map, row, start_idx, dist) && seek_column(tree_map, row, col, dist) {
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

    // TODO: look again at the trees and once one is found
    // do row + 1 and col + 1 and start seeking next tree

    // TODO: calculate a triangle between the base tree and the
    // seeked tree points

    // TODO: rotate the triangle 180deg and check the pos vec for trees
    // if found in both we should have a rotated square
}

seek_column :: proc(tree_map: [ROWS][COLS]int, start_row: int, col: int, dist: int) -> bool {
    row := start_row + dist
    if row >= ROWS {
        return false
    }
    return tree_map[row][col] == 1
}
