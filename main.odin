package main

import "base:runtime"
import "core:fmt"
import "core:strconv"
import "core:strings"

// Using core:fmt in a js_wasm32 build crashes the WebKit/Safari tab after ~3300
// calls; Chromium and Gecko are fine. step() runs the MODE operation
// CALLS_PER_FRAME times per requestAnimationFrame (index.html).
//
//   1 fmt.bprintf -> crash     4 strconv.write_int -> ok
//   2 hand-rolled -> ok        5 strings.Builder   -> ok
//   3 fmt.bprint  -> crash
//
// Crashing 1 and 3 but not 2/4/5 narrows it to core:fmt's reflection over `any`.
MODE :: 1
CALLS_PER_FRAME :: 5

n: int
buf: [64]u8

main :: proc() {}

@(export)
step :: proc "contextless" () -> i32 {
	context = runtime.default_context()
	for _ in 0 ..< CALLS_PER_FRAME {
		n += 1
		switch MODE {
		case 1:
			_ = fmt.bprintf(buf[:], "frame %d", n)
		case 2:
			manual(n)
		case 3:
			_ = fmt.bprint(buf[:], "constant")
		case 4:
			_ = strconv.write_int(buf[:], i64(n), 10)
		case 5:
			sb := strings.builder_from_bytes(buf[:])
			strings.write_string(&sb, "constant")
		}
	}
	return i32(buf[0]) // observed so the formatting isn't optimised away
}

@(export)
calls :: proc "contextless" () -> i32 {
	return i32(n)
}

manual :: proc(value: int) {
	v := value
	tmp: [20]u8
	m := 0
	for {
		tmp[m] = u8('0' + (v % 10))
		v /= 10
		m += 1
		if v == 0 do break
	}
	p := 0
	for i := m - 1; i >= 0; i -= 1 {
		buf[p] = tmp[i]
		p += 1
	}
	buf[p] = 0
}
