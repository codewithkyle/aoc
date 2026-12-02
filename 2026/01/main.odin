package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

trinket :: struct {
	num:   int,
	count: int,
}

main :: proc() {
	f, err := os.open("data.txt")
	if err != nil {
		// TODO: handle err
	}
	defer os.close(f)

	// NOTE: didn't really need bufio for this but I wanted to use it
	// ¯\_(ツ)_/¯
	r: bufio.Reader
	buffer: [1024]byte
	bufio.reader_init_with_buf(&r, os.to_reader(f), buffer[:])
	defer bufio.reader_destroy(&r)

	sorted := make([dynamic]int)
	defer delete(sorted)

	for {
		line, err := bufio.reader_read_string(&r, '\n', context.allocator)
		if err != nil {
			break
		}
		defer delete(line, context.allocator)
		line = strings.trim_right(line, "\n")
		val, ok := strconv.parse_int(line)
		if !ok {
			panic("wtf?")
		}

		// NOTE: a hash table would have been better but I initially planned to
		// use C and switched to Odin at the last second... 
		insert_online_sort(&sorted, val)
	}

	part_1(&sorted)
	part_2(&sorted)
}

insert_online_sort :: proc(sorted_list: ^[dynamic]int, item: int) {
	append(sorted_list, item)

	i := len(sorted_list) - 1
	for i > 0 && sorted_list[i - 1] > item {
		sorted_list[i] = sorted_list[i - 1]
		i -= 1
	}

	sorted_list[i] = item
}

part_1 :: proc(sorted: ^[dynamic]int) {
	// NOTE: this is fuckin gross but it's part 1 so ¯\_(ツ)_/¯
	trinkets := [3]trinket{}
	trinket := trinket {
		count = 0,
		num   = -1,
	}
	for i in 0 ..< len(sorted) {
		if trinket.num == -1 {
			trinket.count = 1
			trinket.num = sorted[i]
			continue
		}

		if sorted[i] == trinket.num {
			trinket.count += 1
		}

		if i + 1 < len(sorted) && sorted[i + 1] == trinket.num {
			continue
		}

		for j in 0 ..= 2 {
			if trinkets[j].count <= trinket.count {
				if j == 0 {
					trinkets[2] = trinkets[1]
					trinkets[1] = trinkets[0]
					trinkets[0] = trinket
				} else if j == 1 {
					trinkets[2] = trinkets[1]
					trinkets[1] = trinket
				} else {
					trinkets[2] = trinket
				}
				break
			}
		}

		trinket.count = 0
		trinket.num = -1
	}

	answer := 1
	for i in 0 ..= 2 {
		answer *= trinkets[i].num
	}

	fmt.printfln("Part 1: %v", answer)
}

part_2 :: proc(sorted: ^[dynamic]int) {
	// NOTE: eh, I expected part 2 to require something more complex...
	trinkets := make([]trinket, 3)
	slice.fill(trinkets, trinket{num = 0, count = 9999})
	trinket := trinket {
		count = 0,
		num   = -1,
	}
	for i in 0 ..< len(sorted) {
		if trinket.num == -1 {
			trinket.num = sorted[i]
		}
		trinket.count += 1

		if i + 1 < len(sorted) && sorted[i + 1] == trinket.num {
			continue
		}

		// NOTE: this is jank as hell but I assumed I'd need to revise
		// it for the part 2 answer... I did not :/
		for j in 0 ..= 2 {
			if trinkets[j].count >= trinket.count {
				if j == 0 {
					trinkets[2] = trinkets[1]
					trinkets[1] = trinkets[0]
					trinkets[0] = trinket
				} else if j == 1 {
					trinkets[2] = trinkets[1]
					trinkets[1] = trinket
				} else {
					trinkets[2] = trinket
				}
				break
			}
		}

		trinket.count = 0
		trinket.num = -1
	}

	answer := 1
	for i in 0 ..= 2 {
		answer *= trinkets[i].num
	}

	fmt.printfln("Part 2: %v", answer)
}
