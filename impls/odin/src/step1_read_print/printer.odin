package main

import "core:strings"

pr_str :: proc(data: MalType, allocator := context.temp_allocator) -> string{
    b := strings.builder_make(allocator)
    write_form(&b, data)
    return strings.to_string(b)
}

write_form :: proc(b: ^strings.Builder, data: MalType) {
    switch d in data {
    case MalSymbol:
        strings.write_string(b, string(d))

    case MalInt:
        strings.write_i64(b, i64(d))
        
    case MalList:
        strings.write_byte(b, '(')
        for item, i in d {
            if i > 0 do strings.write_byte(b, ' ')
            write_form(b, item)
        }
        strings.write_byte(b, ')')
    }
}
