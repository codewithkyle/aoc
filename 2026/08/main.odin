package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

PASSWORD_START :: 60
PASSWORD_LENGTH :: 8
PASSWORD_BASE :: "abcde"

main :: proc() {
	data, err := os.read_entire_file("example.txt", context.allocator)
	if err != nil {
		panic("did you forget your data.txt file?")
	}
	defer delete(data, context.allocator)

	scratch := PASSWORD_BASE
	step := 0
	offset := 1
	for {
		temp := scratch[step:step + offset]
		bytes := make([]u8, len(temp))
		copy(bytes, transmute([]u8)temp)
		slice.reverse(bytes[:])
		scratch, err = strings.concatenate({scratch, string(bytes)})
		if err != nil {
			panic("wtf?")
		}
		if len(scratch) >= PASSWORD_START + PASSWORD_LENGTH {
			break
		}
		step += 1
		offset += 1
	}

	fmt.println("Part 1:", scratch[PASSWORD_START-1:PASSWORD_START + PASSWORD_LENGTH - 1])
}
